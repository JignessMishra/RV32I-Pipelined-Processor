// pl_reg_de.v - pipeline register: Decode -> Execute (ID/EX)

module pl_reg_de (
    input             clk, stall, flush,

    input      [31:0] RD1D, RD2D, ImmExtD, PCD,
    input      [ 4:0] Rs1D, Rs2D, RdD,
    input      [ 2:0] funct3D,
    input             IsLuiD,

    input             RegWriteD, MemWriteD, JumpD, JalrD, BranchD,
                      ALUSrcD, PC_SrcAD,
    input      [ 1:0] ResultSrcD,
    input      [ 3:0] ALUControlD,

    output reg [31:0] RD1E, RD2E, ImmExtE, PCE,
    output reg [ 4:0] Rs1E, Rs2E, RdE,
    output reg [ 2:0] funct3E,
    output reg        IsLuiE,

    output reg        RegWriteE, MemWriteE, JumpE, JalrE, BranchE,
                      ALUSrcE, PC_SrcAE,
    output reg [ 1:0] ResultSrcE,
    output reg [ 3:0] ALUControlE
);

initial begin
    RD1E = 32'b0; RD2E = 32'b0; ImmExtE = 32'b0;
    PCE  = 32'b0;
    Rs1E = 5'b0;  Rs2E = 5'b0;  RdE = 5'b0;
    funct3E = 3'b0;
    IsLuiE = 1'b0;
    RegWriteE = 0; MemWriteE = 0; JumpE = 0; JalrE = 0; BranchE = 0;
    ALUSrcE = 0; PC_SrcAE = 0;
    ResultSrcE = 2'b0;
    ALUControlE = 4'b0;
end

always @(posedge clk) begin
    if (flush) begin
        RD1E <= 32'b0; RD2E <= 32'b0; ImmExtE <= 32'b0;
        PCE  <= 32'b0; 
        Rs1E <= 5'b0;  Rs2E <= 5'b0;  RdE <= 5'b0;
        funct3E <= 3'b0;
        IsLuiE <= 1'b0; 
        RegWriteE <= 0; MemWriteE <= 0; 
        JumpE <= 0; JalrE <= 0; BranchE <= 0; 
        ALUSrcE <= 0; PC_SrcAE <= 0;
        ResultSrcE <= 2'b0;
        ALUControlE <= 4'b0;
    end
    else if (!stall) begin
        RD1E <= RD1D; RD2E <= RD2D; ImmExtE <= ImmExtD;
        PCE  <= PCD; 
        Rs1E <= Rs1D; Rs2E <= Rs2D; RdE <= RdD;
        funct3E <= funct3D;
        IsLuiE <= IsLuiD; 
        RegWriteE <= RegWriteD; MemWriteE <= MemWriteD;
        JumpE <= JumpD; JalrE <= JalrD; BranchE <= BranchD; 
        ALUSrcE <= ALUSrcD; PC_SrcAE <= PC_SrcAD;
        ResultSrcE <= ResultSrcD;
        ALUControlE <= ALUControlD;
    end
end

endmodule