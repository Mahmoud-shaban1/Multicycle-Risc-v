module Instr_DataMemory(
    input [31:0] A,WD,
    input WE,clk,
    output [31:0] RD
);
reg [31:0] mem [0:255];

assign RD = mem[A>>2] ; // shift for word alignment
always @(posedge clk) begin
    if(WE)
        mem[A>>2] = WD;
end
endmodule