
// alu_decoder.v - logic for ALU decoder

module alu_decoder (
    input            opb5,
    input [2:0]      funct3,
    input            funct7b5,
    input [1:0]      ALUOp,
    output reg [3:0] ALUControl
);

always @(*) begin
    case (ALUOp)
        2'b00:   ALUControl = 4'b0000;   // ADD
        2'b01:   ALUControl = 4'b1000;   // SUB
        default: begin
            case (funct3)
                3'b000: begin
                    // SUB for true R-type
                    if (funct7b5 & opb5) ALUControl = 4'b1000; // SUB
                    else                 ALUControl = 4'b0000; // ADD / ADDI
                end
                3'b001:  ALUControl = 4'b0100;   // SLL  / SLLI
                3'b010:  ALUControl = 4'b1001;   // SLT  / SLTI
                3'b011:  ALUControl = 4'b1010;   // SLTU / SLTIU
                3'b100:  ALUControl = 4'b0011;   // XOR  / XORI
                3'b101: begin
                    if (funct7b5) ALUControl = 4'b0110; // SRA / SRAI
                    else          ALUControl = 4'b0101; // SRL / SRLI
                end
                3'b110:  ALUControl = 4'b0010;   // OR  / ORI
                3'b111:  ALUControl = 4'b0001;   // AND / ANDI
                default: ALUControl = 4'b0000;   // idk bhai
            endcase
        end
    endcase
end

endmodule
