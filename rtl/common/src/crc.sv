module crc (
    input logic clk,
    input logic n_rst,
    input logic init,
    input logic en,
    input logic [7:0] data_i,
    output logic [31:0] crc_o
);

    localparam logic [31:0] POLY = 32'hEDB88320;

    logic [31:0] crc_reg, crc_reg_n;

    always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
            crc_reg <= 32'hFFFFFFFF;
        end else if (init) begin
            crc_reg <= 32'hFFFFFFFF;
        end else if (en) begin
            crc_reg <= crc_reg_n;
        end
    end

    always_comb begin
        crc_reg_n = crc_reg;
        for (int i = 0; i < 8; i++) begin
            if (crc_reg_n[0] ^ data_i[i]) crc_reg_n = (crc_reg_n >> 1) ^ POLY;
            else crc_reg_n = crc_reg_n >> 1;
        end
    end

    assign crc_o = ~crc_reg;

endmodule
