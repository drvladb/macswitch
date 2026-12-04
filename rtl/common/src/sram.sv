`timescale 1ns / 10ps

module sram import switch_pkg::*;
(
    input logic clk,
    input logic n_rst,
    input logic w_enable,
    input logic r_enable,
    input logic [SRAM_ADDR_W-1:0] w_addr,
    input logic [SRAM_ADDR_W-1:0] r_addr,
    input logic [31:0] w_data,
    output logic [31:0] r_data
);

    localparam logic[31:0] BAD = 32'hDEADBEEF;

    logic [SRAM_DEPTH-1:0][31:0] mem;

    always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
            mem <= {SRAM_DEPTH{BAD}};
            r_data <= BAD;
        end else begin
            if (w_enable) begin
                mem[w_addr] <= w_data;
            end
            if (r_enable) begin
                r_data <= mem[r_addr];
            end
        end
    end

endmodule
