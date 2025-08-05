module Main_FSM(
    input clk,reset,
    input [6:0] op,
    output reg Branch,PCUpdate,RegWrite,MemWrite,IRWrite,AdrSrc,
    output reg [1:0] ResultSrc,ALUSrcB,ALUSrcA,ALUOp
);
reg [3:0] cState,nState;
localparam Fetch = 0,
           Decode =1,
           MemAdr =2,
           MemRead =3,
           MemWB = 4,
           MemWriteState =5,
           ExecuteR =6,
           ALUWB =7,
           ExecuteI =8,
           JAL = 9,
           BEQ = 10;
           
always@(posedge clk)begin
    if(reset)
        cState  <= Fetch;
    else
        cState <= nState;
end

always@(*) begin
    case (cState)
        Fetch: begin
            Branch = 1'b0; PCUpdate = 1'b1;
            RegWrite =1'b0; MemWrite = 1'b0;
            IRWrite = 1'b1; ALUOp = 2'b00;
            AdrSrc = 1'b0; ResultSrc = 2'b10;
            ALUSrcB = 2'b10; ALUSrcA = 2'b00;
            nState = Decode;
        end
        Decode: begin
            Branch = 1'b0; PCUpdate = 1'b0;
            RegWrite =1'b0; MemWrite = 1'b0;
            IRWrite = 1'b0; ALUOp = 2'b00;
            AdrSrc = 1'bx; ResultSrc = 2'bxx;
            ALUSrcB = 2'b01; ALUSrcA = 2'b01;

            case (op)
                7'b0000011 :  nState = MemAdr; // lw
                7'b0100011 :  nState = MemAdr; // sw
                7'b0110011 :  nState = ExecuteR; // R-type
                7'b1100011 :  nState = BEQ; // R-type
                7'b0010011 :  nState = ExecuteI; // I-type -> addi 
                7'b1101111 :  nState = JAL; // JAL
                default:  nState = Fetch;
            endcase
        end
// to calc the address by add the base addr (rs1) and immidiate offset
        MemAdr: begin
            Branch = 1'b0; PCUpdate = 1'b0;
            RegWrite =1'b0; MemWrite = 1'b0;
            IRWrite = 1'b0; ALUOp = 2'b00;
            AdrSrc = 1'bx; ResultSrc = 2'bxx;
            ALUSrcB = 2'b01; ALUSrcA = 2'b10;
            nState = (op == 7'b0000011) ? MemRead : MemWriteState; 
        end
//to read from memeoru at spesific addr 
        MemRead: begin
            Branch = 1'b0; PCUpdate = 1'b0;
            RegWrite =1'b0; MemWrite = 1'b0;
            IRWrite = 1'b0; ALUOp = 2'bxx;
            AdrSrc = 1'b1; ResultSrc = 2'b00;
            ALUSrcB = 2'bxx; ALUSrcA = 2'bxx;
            nState = MemWB;
        end
// to wite the value readed from memory into the register file
        MemWB: begin
            Branch = 1'b0; PCUpdate = 1'b0;
            RegWrite =1'b1; MemWrite = 1'b0;
            IRWrite = 1'b0; ALUOp = 2'bxx;
            AdrSrc = 2'bxx; ResultSrc = 2'b01;
            ALUSrcB = 2'bxx; ALUSrcA = 2'bxx;
            nState = Fetch;
        end
//to write rhe value readed from the register file into yhe memory
        MemWriteState: begin
            Branch = 1'b0; PCUpdate = 1'b0;
            RegWrite =1'b0; MemWrite = 1'b1;
            IRWrite = 1'b0; ALUOp = 2'bxx;
            AdrSrc = 1'b1; ResultSrc = 2'b00;
            ALUSrcB = 2'bxx; ALUSrcA = 2'bxx;
            nState = Fetch;
        end
// to execute the R-type instructions
        ExecuteR: begin
            Branch = 1'b0; PCUpdate = 1'b0;
            RegWrite =1'b0; MemWrite = 1'b0;
            IRWrite = 1'b0; ALUOp = 2'b10;
            AdrSrc = 1'bx; ResultSrc = 2'bxx;
            ALUSrcB = 2'b00; ALUSrcA = 2'b10;
            nState = ALUWB;
        end
//to write the value calculated from yhe ALU into the register file
        ALUWB : begin
            Branch = 1'b0; PCUpdate = 1'b0;
            RegWrite =1'b1; MemWrite = 1'b0;
            IRWrite = 1'b0; ALUOp = 2'bxx;
            AdrSrc = 1'bx; ResultSrc = 2'b00;
            ALUSrcB = 2'bxx; ALUSrcA = 2'bxx;
            nState = Fetch;
        end
// to compare between the two registers and bransh if it equal
        BEQ: begin
            Branch = 1'b1; PCUpdate = 1'b0;
            RegWrite =1'b0; MemWrite = 1'b0;
            IRWrite = 1'b0; ALUOp = 2'b01;
            AdrSrc = 1'bx; ResultSrc = 2'b00;
            ALUSrcB = 2'b00; ALUSrcA = 2'b10;
            nState = Fetch;
        end
// to execute the I-type instructions
        ExecuteI: begin
            Branch = 1'b0; PCUpdate = 1'b0;
            RegWrite =1'b0; MemWrite = 1'b0;
            IRWrite = 1'b0; ALUOp = 2'b10;
            AdrSrc = 1'bx; ResultSrc = 2'bxx;
            ALUSrcB = 2'b01; ALUSrcA = 2'b10;
            nState = ALUWB;
        end
//to write the pcTarget into pc register and calc pc+4
        JAL: begin
            Branch = 1'b0; PCUpdate = 1'b1;
            RegWrite =1'b0; MemWrite = 1'b0;
            IRWrite = 1'b0; ALUOp = 2'b00;
            AdrSrc = 1'bx; ResultSrc = 2'b00;
            ALUSrcB = 2'b10; ALUSrcA = 2'b01;
            nState = ALUWB;
        end
        default: begin
            Branch = 1'b0; PCUpdate = 1'b0;
            RegWrite =1'b0; MemWrite = 1'b0;
            IRWrite = 1'b0; ALUOp = 2'bxx;
            AdrSrc = 1'bx; ResultSrc = 2'bxx;
            ALUSrcB = 2'bxx; ALUSrcA = 2'bxx;
        end
    endcase
end
endmodule

