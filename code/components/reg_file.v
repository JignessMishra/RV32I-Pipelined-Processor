// reg_file.v - register file for single-cycle RISC-V CPU
//              (32 registers x 32 bits)
//              two combinational read ports, one synchronous write port
//              register 0 is hardwired to 0 on read
`timescale 1 ns / 1 ps

module reg_file #(parameter DATA_WIDTH = 32) (
    input                       clk,
    input                       wr_en,
    input      [4:0]            rd_addr1, rd_addr2, wr_addr,
    input      [DATA_WIDTH-1:0] wr_data,
    output     [DATA_WIDTH-1:0] rd_data1, rd_data2
);

    (* ram_style = "distributed" *) reg [DATA_WIDTH-1:0] reg_file_arr [0:31];

    always @(negedge clk) begin
        if (wr_en)
            reg_file_arr[wr_addr] <= wr_data;
    end

    assign rd_data1 = (rd_addr1 != 5'd0) ? reg_file_arr[rd_addr1] : {DATA_WIDTH{1'b0}};
    assign rd_data2 = (rd_addr2 != 5'd0) ? reg_file_arr[rd_addr2] : {DATA_WIDTH{1'b0}};

endmodule