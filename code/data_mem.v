// data_mem.v - data memory (Byte-Split LUTRAM for Vivado)
`timescale 1 ns / 1 ps

module data_mem #(parameter DATA_WIDTH = 32, ADDR_WIDTH = 32, MEM_SIZE = 32) (
    input                       clk, wr_en,
    input      [ 2:0]           funct3,
    input      [ADDR_WIDTH-1:0] wr_addr, wr_data,
    output reg [DATA_WIDTH-1:0] rd_data_mem
);

    // Vivado: force distributed (LUTRAM) instead of block RAM.
    // "distributed" is the Vivado equivalent of Quartus's "MLAB".
    (* ram_style = "distributed" *) reg [7:0] mem_b0 [0:MEM_SIZE-1];
    (* ram_style = "distributed" *) reg [7:0] mem_b1 [0:MEM_SIZE-1];
    (* ram_style = "distributed" *) reg [7:0] mem_b2 [0:MEM_SIZE-1];
    (* ram_style = "distributed" *) reg [7:0] mem_b3 [0:MEM_SIZE-1];

    localparam WORD_ADDR_BITS = $clog2(MEM_SIZE);
    wire [WORD_ADDR_BITS-1:0] word_addr = wr_addr[WORD_ADDR_BITS+1:2];

    wire we_b0 = wr_en & (funct3 == 3'b010 || (funct3 == 3'b000 && wr_addr[1:0] == 2'b00) || (funct3 == 3'b001 && wr_addr[1:0] == 2'b00));
    wire we_b1 = wr_en & (funct3 == 3'b010 || (funct3 == 3'b000 && wr_addr[1:0] == 2'b01) || (funct3 == 3'b001 && wr_addr[1:0] == 2'b00));
    wire we_b2 = wr_en & (funct3 == 3'b010 || (funct3 == 3'b000 && wr_addr[1:0] == 2'b10) || (funct3 == 3'b001 && wr_addr[1:0] == 2'b10));
    wire we_b3 = wr_en & (funct3 == 3'b010 || (funct3 == 3'b000 && wr_addr[1:0] == 2'b11) || (funct3 == 3'b001 && wr_addr[1:0] == 2'b10));

    always @(posedge clk) begin
        if (we_b0) mem_b0[word_addr] <= wr_data[7:0];
        if (we_b1) mem_b1[word_addr] <= (funct3 == 3'b000) ? wr_data[7:0] : wr_data[15:8];
        if (we_b2) mem_b2[word_addr] <= (funct3 == 3'b010) ? wr_data[23:16] : wr_data[7:0];
        if (we_b3) mem_b3[word_addr] <= (funct3 == 3'b010) ? wr_data[31:24] : ((funct3 == 3'b001) ? wr_data[15:8] : wr_data[7:0]);
    end

    wire [31:0] full_word = {mem_b3[word_addr], mem_b2[word_addr], mem_b1[word_addr], mem_b0[word_addr]};

    always @(*) begin
        case (funct3)
            3'b000: begin // lb
                case (wr_addr[1:0])
                    2'b00: rd_data_mem = {{24{full_word[ 7]}}, full_word[ 7: 0]};
                    2'b01: rd_data_mem = {{24{full_word[15]}}, full_word[15: 8]};
                    2'b10: rd_data_mem = {{24{full_word[23]}}, full_word[23:16]};
                    2'b11: rd_data_mem = {{24{full_word[31]}}, full_word[31:24]};
                endcase
            end
            3'b001: begin // lh
                case (wr_addr[1:0])
                    2'b00: rd_data_mem = {{16{full_word[15]}}, full_word[15: 0]};
                    2'b10: rd_data_mem = {{16{full_word[31]}}, full_word[31:16]};
                    default: rd_data_mem = 32'b0;
                endcase
            end
            3'b010: rd_data_mem = full_word; // lw
            3'b100: begin // lbu
                case (wr_addr[1:0])
                    2'b00: rd_data_mem = {24'b0, full_word[ 7: 0]};
                    2'b01: rd_data_mem = {24'b0, full_word[15: 8]};
                    2'b10: rd_data_mem = {24'b0, full_word[23:16]};
                    2'b11: rd_data_mem = {24'b0, full_word[31:24]};
                endcase
            end
            3'b101: begin // lhu
                case (wr_addr[1:0])
                    2'b00: rd_data_mem = {16'b0, full_word[15: 0]};
                    2'b10: rd_data_mem = {16'b0, full_word[31:16]};
                    default: rd_data_mem = 32'b0;
                endcase
            end
            default: rd_data_mem = 32'b0;
        endcase
    end

endmodule