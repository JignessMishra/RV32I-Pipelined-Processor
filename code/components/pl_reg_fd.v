// pl_reg_fd.v - pipeline registers -> fetch | decode stage

module pl_reg_fd (
    input             clk, stall, flush,
    input      [31:0] InstrF, PCF,
    output reg [31:0] InstrD, PCD
);

initial begin
    InstrD   = 32'b0;
    PCD      = 32'b0;
end

always @(posedge clk) begin
    if (flush) begin
        InstrD   <= 32'b0;
        PCD      <= 32'b0;
    end else if (!stall) begin
        InstrD   <= InstrF;
        PCD      <= PCF;
    end
end

endmodule