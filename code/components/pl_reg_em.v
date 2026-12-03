// pl_reg_em.v - pipeline register: Execute -> Memory (EX/MEM)

module pl_reg_em (
    input             clk,
    input      [31:0] ALUResultE, WriteDataE, PCPlus4E,
    input      [ 4:0] RdE,
    input      [ 2:0] funct3E,
    input             RegWriteE, MemWriteE,
    input      [ 1:0] ResultSrcE,
    output reg [31:0] ALUResultM, WriteDataM, PCPlus4M,
    output reg [ 4:0] RdM,
    output reg [ 2:0] funct3M,
    output reg        RegWriteM, MemWriteM,
    output reg [ 1:0] ResultSrcM
);

initial begin
    ALUResultM = 32'b0; WriteDataM = 32'b0; PCPlus4M = 32'b0;
    RdM        = 5'b0;
    funct3M    = 3'b0;
    RegWriteM  = 0; MemWriteM = 0;
    ResultSrcM = 2'b0;
end

always @(posedge clk) begin
    ALUResultM <= ALUResultE;
    WriteDataM <= WriteDataE;
    PCPlus4M   <= PCPlus4E; 
    RdM        <= RdE;
    RegWriteM  <= RegWriteE;
    MemWriteM  <= MemWriteE;
    ResultSrcM <= ResultSrcE;
    funct3M    <= funct3E;
end

endmodule