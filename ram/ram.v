
module ram (
    input [14:0] addr,
    input [15:0] din,
    input write_en, clk,
    output reg [15:0] dout
    );



        reg [15:0] mem [32767:0];
    
   always @(posedge clk)
   begin
    if (write_en == 1)    begin
        mem[addr[14:0]] <= din;
    end
    else
	dout <= mem[addr[14:0]];
    end
endmodule
