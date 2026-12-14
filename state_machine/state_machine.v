module state_machine (
    input clk,
    input reset,
    input trigger,
    input inst_step,
    input memory_step,
    input stop,
    input start,
    input Mreset,
    input program_load,
    input cont,
    /* verilator lint_off ASCRANGE */
    input [0:14] instruction,
    input index,  // auto increment occuring
    output reg [4:0] state,
    output reg run_ff
);

  reg [4:0] next_state;
  reg [4:0] pl_load;

  `include "../states.v"


  always @(posedge clk) begin
    if (reset) begin
      state  <= H0;
      pl_load <= 0;
      run_ff <= 0;
    end else
      case (state)

        // fetch cycle
        F0: begin
          // NOTE should chck for single step here as  well
          if (run_ff == 0) begin
            if (cont == 1) begin
              state  <= FW;
              run_ff <= 1;
            end else if (trigger == 1) state <= H0;
            else state <= F0;
          end else begin
            state <= FW;
          end
        end
        FW: state <= F1;
        F1: begin
          run_ff <= 1;
        end
        F2: state <= F3;
        F3: ;
        D0: begin
          if (~memory_step | cont) state <= D1;
          else state <= D0;
        end
        // DW:
        // if (index == 1) state <= D1;
        //  else state <= D3;
        D1: state <= D2;
        D2: state <= D3;
        D3: ;

        // execute cycle
        E0: begin
          if (~memory_step | cont) state <= EW;
          else state <= E0;
        end
        EW: state <= E1;
        E1: state <= E2;
        E2: state <= E3;
        E3: begin
          state <= F0;
          if (stop == 1) run_ff <= 0;
        end
        H0: begin
	     if (trigger) state <= H1;
	     else if (pl_load) state <= H1;
	end
        H1:begin
		if (program_load)
		pl_load <= 31;
		state <= H2;
	end
        H2: state <= H3;
        H3: begin
		if (pl_load > 0) pl_load <= pl_load -1;
		state <= H0;
	end

`ifdef RK8E
        // data break
        DB0: state <= DB1;
        DB1: state <= DB2;
        DB2: begin
          state <= F0;
          break_in_prog <= 1'b0;
        end
`endif
        default: state <= F0;
      endcase
  end
endmodule

