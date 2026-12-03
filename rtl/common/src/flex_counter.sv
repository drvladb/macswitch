`timescale 1ns / 10ps

module flex_counter #(
    parameter SIZE = 8
) (
    input logic clk,
    input logic n_rst,
    input logic clear,
    input logic count_enable,
    input logic [SIZE-1:0] rollover_val,
    output logic [SIZE-1:0] count_out,
    output logic rollover_flag
);

    logic [SIZE-1:0] out_n;
    logic rollover_flag_n;

    always_comb begin : NEXT_STATE
        if (clear) begin
            out_n = 'b0;
            rollover_flag_n = 1'b0;
        end else if (count_enable) begin
            out_n = count_out >= rollover_val ? 1 : count_out + 1'b1;
            rollover_flag_n = count_out + 1 == rollover_val;
        end else begin
            out_n = count_out;
            rollover_flag_n = rollover_flag;
        end
    end

    always_ff @(posedge clk or negedge n_rst) begin : REG
        if (!n_rst) begin
            count_out <= 'b0;
            rollover_flag <= 1'b0;
        end else begin
            count_out <= out_n;
            rollover_flag <= rollover_flag_n;
        end
    end

endmodule
