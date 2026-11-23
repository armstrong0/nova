
module ram (din, addr, write_en, clk, dout);// 8196 x 12 + 2048 x 12
    localparam data_width = 16;
    input [14:0] addr;
    input [data_width-1:0] din;
    input write_en, clk;
    output reg [data_width-1:0] dout;


`include "../parameters.v"

        reg [data_width-1:0] mem [MAX_ADDRESS:0];
    
   always @(posedge clk)
   begin
    if (write_en == 1)    begin
        mem[addr[13:0]] <= din;
    end
    else
	dout <= mem[addr[13:0]];
    end
endmodule
