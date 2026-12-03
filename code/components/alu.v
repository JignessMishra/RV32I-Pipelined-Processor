
// alu.v - ALU module

module alu #(parameter WIDTH = 32) (
    input       [WIDTH-1:0] a, b,       // operands
    input       [3:0] alu_ctrl,         // ALU control
    output reg  [WIDTH-1:0] alu_out,    // ALU output
    output      zero,                   // zero flag
	 output      alu_slt,                //< signed
	 output      ltu                    //< unsigned
);


// wires
wire             is_sub  = alu_ctrl[3];
wire [WIDTH-1:0] b_op    = is_sub ? ~b : b;
wire [WIDTH:0]   add_sub = {1'b0, a} + {1'b0, b_op} + is_sub;
wire [WIDTH-1:0] sum     = add_sub[WIDTH-1:0];
wire             carry   = add_sub[WIDTH];
wire             zero_int = ~|sum;
wire             overflow = (a[WIDTH-1] ^ b[WIDTH-1]) &
                            (a[WIDTH-1] ^ sum[WIDTH-1]);
wire             slt_int  = sum[WIDTH-1] ^ overflow;
wire             ltu_int  = ~carry;

assign zero    = zero_int;
assign alu_slt = slt_int;
assign ltu     = ltu_int;

wire [4:0]       shamt = b[4:0];
wire [WIDTH-1:0] shl   = a << shamt;
wire [WIDTH-1:0] shr   = a >> shamt;
wire [WIDTH-1:0] sra   = $signed(a) >>> shamt;

//proc bloxk
always @(*) begin
    casez (alu_ctrl)
        4'b?000: alu_out = sum;                              // ADD, SUB
        4'b1001: alu_out = {{(WIDTH-1){1'b0}}, slt_int};     // SLT
        4'b1010: alu_out = {{(WIDTH-1){1'b0}}, ltu_int};     // SLTU
        4'b0001: alu_out = a & b;                            // AND
        4'b0010: alu_out = a | b;                            // OR
        4'b0011: alu_out = a ^ b;                            // XOR
        4'b0100: alu_out = shl;                              // SLL
        4'b0101: alu_out = shr;                              // SRL
        4'b0110: alu_out = sra;                              // SRA
        default: alu_out = {WIDTH{1'b0}};
    endcase
end

endmodule