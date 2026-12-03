// pl_reg_mw.v - pipeline register: Memory -> Writeback (MEM/WB)

module pl_reg_mw (
    input             clk,
    input      [31:0] ALUResultM, ReadDataM, WriteDataM, PCPlus4M,
    input      [ 4:0] RdM,
    input             RegWriteM,
    input      [ 1:0] ResultSrcM,

    output reg [31:0] ALUResultW, ReadDataW, WriteDataW, PCPlus4W,
    output reg [ 4:0] RdW,
    output reg        RegWriteW,
    output reg [ 1:0] ResultSrcW
);

initial begin
    ALUResultW = 32'b0; ReadDataW  = 32'b0; WriteDataW = 32'b0;
    PCPlus4W   = 32'b0;
    RdW        = 5'b0;
    RegWriteW  = 0;
    ResultSrcW = 2'b0;
end

always @(posedge clk) begin
    ALUResultW <= ALUResultM;
    ReadDataW  <= ReadDataM;
    WriteDataW <= WriteDataM;
    PCPlus4W   <= PCPlus4M;
    RdW        <= RdM;
    RegWriteW  <= RegWriteM;
    ResultSrcW <= ResultSrcM;
end

endmodule