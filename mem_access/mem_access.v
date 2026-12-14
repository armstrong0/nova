
`include "../ram/ram.v"


module mem_access (
    input clk,
    input reset,
    input exam,
    input exam_next,
    input deposit,
    input deposit_next,
    input [0:15] csw,
    input [4:0] state,
    input [0:15] min,
    output [0:14] address,
    output [0:14] instruction,
    output [0:15] mout

);
`include "../states.v"

  reg [0:14] pc;
  reg write_en;
  assign address = pc;

ram RAM (.clk (clk),
	    .din (csw),  // temporary to test things
	    .dout (mout),
	    .addr (address),
	    .write_en (write_en)
    );
  // program load loads 32 16 bit instructions
  reg [15:0] PL_data[0:31];   
  reg [4:0] data_idx;
// program load from how to use nova
  initial begin  
    PL_data[0] = 16'o62677;  
    PL_data[1] = 16'o060477;  // 
    PL_data[2] = 16'o24026;  // 
    PL_data[3] = 16'o107400;  // 
    PL_data[4] = 16'o124000;  // 
    PL_data[5] = 16'o010014;  // 
    PL_data[6] = 16'o010030;  // 
    PL_data[7] = 16'o010032;  // 
    PL_data[8] = 16'o125404;  // 
    PL_data[9] = 16'o000005;  // 
    PL_data[10] = 16'o030016;  // 
    PL_data[11] = 16'o050377;  // 
    PL_data[12] = 16'o060077;  // 
    PL_data[13] = 16'o101102;  // 
    PL_data[14] = 16'o000377;  // 
    PL_data[15] = 16'o004030;  // 
    PL_data[16] = 16'o101065;  // 
    PL_data[17] = 16'o000017;  // 
    PL_data[18] = 16'o004027;  // 
    PL_data[19] = 16'o046026;  // 
    PL_data[20] = 16'o010100;  // 
    PL_data[21] = 16'o000022;  // 
    PL_data[22] = 16'o000077;  // 
    PL_data[23] = 16'o126420;  // 
    PL_data[24] = 16'o063577;  // 
    PL_data[25] = 16'o000030;  // 
    PL_data[26] = 16'o060477;  // 
    PL_data[27] = 16'o107363;  // 
    PL_data[28] = 16'o000030;  // 
    PL_data[29] = 16'o125300;  // 
    PL_data[30] = 16'o001400;  // 
    PL_data[31] = 16'o000000;  // 
 end

  always @(posedge clk) begin
    if (reset == 1) begin
      pc <= 0;
      write_en <=0;
    end else
      case (state)
        H0: if (exam == 1) pc <= csw;
	H1: if ((deposit ==1)| (deposit_next ==1)) write_en <=1; 
        H2:  write_en <=0; 
        H3: if ((exam_next == 1) | (deposit_next == 1)) pc <= pc + 1;
        default: ;
      endcase

  end
endmodule
