module flex_counter #(
    parameter SIZE = 8
) (
    input logic clk,
    input logic n_rst,
    input logic clear,
    input logic count_enable,
    output logic [SIZE-1:0] count_out,
);

    logic [SIZE-1:0] out_n;

    always_comb begin : NEXT_STATE
        if (clear) begin
            out_n = 'b0;
        end else if (count_enable) begin
            out_n = count_out + 1'b1;
        end else begin
            out_n = count_out;
        end
    end

    always_ff @(posedge clk or negedge n_rst) begin : REG
        if (!n_rst) begin
            count_out <= 'b0;
        end else begin
            count_out <= out_n;
        end
    end

endmodule

