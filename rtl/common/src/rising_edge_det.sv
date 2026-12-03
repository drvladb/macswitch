`timescale 1ns / 10ps

module rising_edge_det (
    input logic clk,
    input logic n_rst,
    input logic in,
    output logic det
);

    logic in_prev;

    always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
            in_prev <= 1'b0;
            det <= 1'b0;
        end else begin
            in_prev <= in;
            det <= in && !in_prev;
        end
    end

endmodule
