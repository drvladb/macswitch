module tick_gen #(
    parameter int unsigned DIV = 40
) (
    input  logic clk,
    input  logic rst,
    output logic tick
);

    localparam int COUNT_W = $clog2(DIV);

    logic [COUNT_W-1:0] cnt;

    always_ff @(posedge clk) begin
        if (rst) begin
            cnt  <= '0;
            tick <= 1'b0;
        end else if (cnt == COUNT_W'(DIV - 1)) begin
            cnt  <= '0;
            tick <= 1'b1;
        end else begin
            cnt  <= cnt + 1'b1;
            tick <= 1'b0;
        end
    end

endmodule
