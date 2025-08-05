module register(input [31:0] In, input EN,clk,output reg [31:0] out);

always @(posedge clk) begin
    if(EN)
        out <= In;
end

endmodule