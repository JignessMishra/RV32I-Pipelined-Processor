
// branching_unit.v - logic for branching in execute stage

module branching_unit (
    input  [2:0] funct3,
    input        is_branch,   // decode flag from ID/EX
    input        Zero,        // ALU zero flag
    input        Slt,         // ALU signed less-than
    input        Ltu,         // ALU unsigned less-than
    output reg   Branch       // 1 -> branch taken
);

    always @(*) begin
	 
        Branch = 1'b0;
        if (is_branch) begin
            case (funct3)
                3'b000: Branch =    Zero;   // beq
                3'b001: Branch =   !Zero;   // bne
                3'b100: Branch =    Slt;    // blt
                3'b101: Branch =   !Slt;    // bge
                3'b110: Branch =    Ltu;    // bltu
                3'b111: Branch =   !Ltu;    // bgeu
                default: Branch = 1'b0;     // unused
            endcase
        end
    end

endmodule