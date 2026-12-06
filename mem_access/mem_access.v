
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
 

  always @(posedge clk) begin
    if (reset == 1) begin
      pc <= 0;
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
