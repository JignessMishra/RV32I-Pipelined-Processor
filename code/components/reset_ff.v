
// reset_ff.v - 32-bit resettable D flip-flop

module reset_ff #(parameter WIDTH = 32) (
    input                   clk, rst, stall, // stall was updated later for reasons I cannot explain in a comment, fuck yourself
    input      [WIDTH-1:0]  d,
    output reg [WIDTH-1:0]  q
);

initial q = {WIDTH{1'b0}};

always @(posedge clk) begin
    if      (rst)   q <= {WIDTH{1'b0}};
    else if (!stall) q <= d;
end

endmodule