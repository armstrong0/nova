module front_panel (
    input clk,
    input reset,
    input AC0_dep,
    input AC1_dep,
    input AC2_dep,
    input AC3_dep,
    input AC0_exam,
    input AC1_exam,
    input AC2_exam,
    input AC3_exam,
    input Mreset,
    input stop,
    input start,
    input cont,
    input deposit,
    input deposit_next,
    input exam,
    input exam_next,
    input memory_step,
    input inst_step,
    input program_load,
    input fp_cont,
    output reg triggerd,
    output reg AC0_depd,
    output reg AC1_depd,
    output reg AC2_depd,
    output reg AC3_depd,
    output reg AC0_examd,
    output reg AC1_examd,
    output reg AC2_examd,
    output reg AC3_examd,
    output reg Mresetd,
    output reg stopd,
    output reg startd,
    output reg contd,
    output reg depositd,
    output reg examd,
    output reg memory_stepd,
    output reg inst_stepd,
    output reg sw_active,
    output reg deposit_nextd,
    output reg exam_nextd,
    output reg program_loadd,
    output reg fp_trigger




);


  //  `include "../parameters.v"


  reg [18:0] switchl;
  reg [18:0] switchr;
  reg [ 3:0] trig_state;
  reg [ 9:0] cntr;

  parameter reg [2:0]  //integer
  LATCH = 3'b000,
      WAIT  = 3'b001,
      TRIG1 = 3'b010,
      TRIG2 = 3'b011,
      TRIG3 = 3'b100,
      DELAY = 3'b101,
      REENABLE = 3'b110;


  always @(posedge clk) begin
    if (reset) begin
      {AC0_depd, AC1_depd, AC2_depd, AC3_depd} <= 0;
      {AC0_examd, AC1_examd, AC2_examd, AC3_examd} <= 0;
      {Mresetd, startd, contd, depositd, deposit_nextd} <= 0;
      {examd, exam_nextd, memory_stepd, inst_stepd, stopd, program_loadd} <= 0;
      switchr <= 0;
      switchl <= 0;
      sw_active <= 1'b0;
      trig_state <= LATCH;
      fp_trigger <= 0;
      triggerd <=0;
    end else begin
      case (trig_state)
        LATCH: begin
          switchl[3:0]   <= switchl[3:0]   | {AC0_dep, AC1_dep, AC2_dep, AC3_dep};
          switchl[7:4]   <= switchl[7:4]   | {AC0_exam, AC1_exam, AC2_exam, AC3_exam};
	  switchl[11:8]  <= switchl[11:8]  | {Mreset, start, cont, deposit};
	  switchl[15:12] <= switchl[15:12] | {deposit_next,exam, exam_next, memory_step}; 
          switchl[18:16] <= switchl[18:16] | {inst_step,stop, program_load};

          // latch inputs
          if (switchl == 0) trig_state <= LATCH;
          else begin
            trig_state <= WAIT;
          end

        end
        WAIT: begin
          trig_state <= TRIG1;
          {AC0_depd, AC1_depd, AC2_depd, AC3_depd}     <= switchl[3:0];
          {AC0_examd, AC1_examd, AC2_examd, AC3_examd} <= switchl[7:4];
          {Mresetd, startd, contd, depositd}           <= switchl[11:8];
	  {deposit_nextd ,examd, exam_nextd, memory_stepd} <= switchl[15:12];
	  {inst_stepd, stopd, program_loadd}           <= switchl[18:16];
          switchr <= switchl;
	  triggerd <= 1;
          switchl <= 0;
        end
        TRIG1: begin
          trig_state <= TRIG2;
        end
        TRIG2: begin
          trig_state <= TRIG3;
	  triggerd <= 0;
          fp_trigger <= 1;
        end
        TRIG3: begin
          trig_state <= DELAY;
          sw_active  <= 1'b1;
        end
        DELAY: begin
          if (fp_cont == 1) begin
            trig_state <= REENABLE;
            fp_trigger <= 0;
            sw_active  <= 1'b0;
            // {AC0_depd,AC1_depd,AC2_depd,AC3_depd}<= 0; 
            //{AC0_examd,AC1_examd,AC2_examd,AC3_examd}<= 0;
            //{Mresetd,startd, contd, depositd, deposit_nextd}<= 0; 
            //{examd, exam_nextd, memory_stepd, inst_stepd,stopd, program_loadd}<= 0; 

            triggerd   <= 0;
          end else begin
            trig_state <= DELAY;
          end
          {AC0_depd, AC1_depd, AC2_depd, AC3_depd} <= 0;
          {AC0_examd, AC1_examd, AC2_examd, AC3_examd} <= 0;
  {Mresetd, startd, contd, depositd } <= 0;
   {deposit_nextd,examd, exam_nextd, memory_stepd} <= 0;
      {inst_stepd, stopd, program_loadd} <= 0;

          triggerd <= 0;

        end
        REENABLE: begin
          trig_state <= LATCH;
          fp_trigger <= 0;
        end
        default: trig_state <= LATCH;

      endcase
    end
  end
endmodule




