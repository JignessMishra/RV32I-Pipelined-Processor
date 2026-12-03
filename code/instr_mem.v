// instr_mem.v - instruction memory (distributed ROM for Vivado)
`timescale 1 ns / 1 ps

module instr_mem #(parameter DATA_WIDTH = 32, ADDR_WIDTH = 32, MEM_SIZE = 128) (
    input       [ADDR_WIDTH-1:0] instr_addr,
    output      [DATA_WIDTH-1:0] instr
);

// Vivado: "distributed" forces LUTRAM-ROM, same as Quartus MLAB for this shape.
(* rom_style = "distributed" *) reg [DATA_WIDTH-1:0] instr_ram [0:MEM_SIZE-1];

initial begin
    $readmemh("rv32i_test.hex", instr_ram);
end

// word-aligned memory access
assign instr = instr_ram[instr_addr[31:2]];

endmodule