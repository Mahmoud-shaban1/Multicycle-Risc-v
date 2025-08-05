module ControlUnit(
    input clk,reset,func7_5,zero,
    input [6:0] op,
    input [2:0] func3,
    output  PCWrite,AdrSrc,MemWrite,IRWrite,RegWrite,
    output  [1:0] ResultSrc,ALUSrcB,ALUSrcA,ImmSrc,
    output  [2:0] ALUControl
);
wire Branch,PCUpdate;
wire [1:0] ALUOp;
    InstrDecoder Instr_DecoderUnit(op,ImmSrc);
     ALU_decoder u2(
        .ALU_op(ALUOp),
        .func3(func3),
        .op5(op[5]),
        .func7_5(func7_5),
        .ALU_ctl(ALUControl)
    );

    Main_FSM MainFSMUnit(clk,reset, op, Branch,PCUpdate,RegWrite,MemWrite,IRWrite,AdrSrc,ResultSrc,ALUSrcB,ALUSrcA,ALUOp);

    assign PCWrite = (zero&Branch) | PCUpdate;
endmodule