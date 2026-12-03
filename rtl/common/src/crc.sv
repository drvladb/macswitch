`timescale 1ns / 10ps

module crc import switch_pkg::*;
(
    input logic clk,
    input logic n_rst,
    input logic init,
    input logic en,
    input logic [7:0] data_i,
    output logic done,
    output logic [31:0] crc_o
);

    logic [31:0] crc_reg;
    logic [31:0] crc_next;
    logic [7:0] data_reg;
    logic [2:0] stage;
    logic busy;
    logic selected_bit;

    // Process bit 0 directly on the acceptance edge to prevent delays.
    assign selected_bit = busy ? data_reg[stage] : data_i[0];

    always_comb begin
        if (crc_reg[0] ^ selected_bit)
            crc_next = (crc_reg >> 1) ^ CRC_POLY;
        else
            crc_next = crc_reg >> 1;
    end

    always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
            crc_reg  <= 32'hFFFFFFFF;
            data_reg <= '0;
            stage    <= '0;
            busy     <= 1'b0;
            done     <= 1'b0;
        end
        else begin
            done <= 1'b0;

            if (init) begin
                crc_reg <= 32'hFFFFFFFF;
                stage   <= '0;
                busy    <= 1'b0;
            end
            else if (!busy && en) begin
                // Capture new byte and process its first bit.
                data_reg <= data_i;
                crc_reg  <= crc_next;
                stage    <= 3'd1;
                busy     <= 1'b1;
            end
            else if (busy) begin
                // Process one additional bit per clock.
                crc_reg <= crc_next;

                if (stage == 3'd7) begin
                    busy  <= 1'b0;
                    stage <= '0;
                    done  <= 1'b1;
                end
                else begin
                    stage <= stage + 1'b1;
                end
            end
        end
    end

    // Final Ethernet CRC complement.
    assign crc_o = ~crc_reg;

endmodule
