module topLevel(input clk, reset);
    wire  PCWrite,AdrSrc,MemWrite,IRWrite,RegWrite,zero;
    wire  [1:0] ResultSrc,ALUSrcB,ALUSrcA,ImmSrc;
    wire  [2:0] ALUControl;
    wire [31:0] pc,pcNext,RD,Instr,oldpc,RD1,RD2,ARegOut,WriteDataRegOut;
    wire [31:0] ALUResult,ImmExtOut,srcA,srcB,ALUOutReg,ReadData,Result,Adr;
    assign pcNext = Result;
    ControlUnit Control_Unit(
    .clk(clk),.reset(reset),.func7_5(Instr[30]),.zero(zero),.op(Instr[6:0]),.func3(Instr[14:12]),
    .PCWrite(PCWrite),.AdrSrc(AdrSrc),.MemWrite(MemWrite),.IRWrite(IRWrite),.RegWrite(RegWrite),
    .ResultSrc(ResultSrc),.ALUSrcB(ALUSrcB),.ALUSrcA(ALUSrcA),.ImmSrc(ImmSrc),.ALUControl(ALUControl));

    register pc_reg(.In(pcNext),.EN(PCWrite),.clk(clk),.out(pc)),
             IR(.In(RD),.EN(IRWrite),.clk(clk),.out(Instr)),
             OldPc(.In(pc),.EN(IRWrite),.clk(clk),.out(oldpc)),
             A(.In(RD1),.EN(1'b1),.clk(clk),.out(ARegOut)),
             WriteData(.In(RD2),.EN(1'b1),.clk(clk),.out(WriteDataRegOut)),
             ALUOut(.In(ALUResult),.EN(1'b1),.clk(clk),.out(ALUOutReg)),
             Data(.In(RD),.EN(1'b1),.clk(clk),.out(ReadData));

    mux3_1 SrcA_mux(.I0(pc),.I1(oldpc),.I2(ARegOut),.sel(ALUSrcA),.out(srcA)),
           SrcB_mux(.I0(WriteDataRegOut),.I1(ImmExtOut),.I2('d4),.sel(ALUSrcB),.out(srcB)),
           Result_mux(.I0(ALUOutReg),.I1(ReadData),.I2(ALUResult),.sel(ResultSrc),.out(Result));

    mux2_1 Adr_mux(.I0(pc),.I1(Result),.sel(AdrSrc),.out(Adr));

    Instr_DataMemory InstrDataMemory_unit(.A(Adr),.WD(WriteDataRegOut),.WE(MemWrite),.clk(clk),.RD(RD));

    RegFeile RegFeile_unit(.A1(Instr[19:15]),.A2(Instr[24:20]),.A3(Instr[11:7]),.WD3(Result),.CLK(clk)
    ,.WE3(RegWrite),.RD1(RD1),.RD2(RD2));

    main_ALU mainALU_unit(
        .srcA(srcA)
        ,.srcB(srcB)
        ,.ALU_control(ALUControl)
        ,.zero(zero)
        ,.result(ALUResult)
    );

    Imm_Ext ImmExt_unit(
        .instr(Instr[31:7]),.ImmSrc(ImmSrc),.ImmExtOut(ImmExtOut)
    );
endmodule