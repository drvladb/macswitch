`timescale 1ns / 10ps

module rx_phy_interface (
    input logic clk,
    input logic n_rst,
    input logic rx_clk,
    input logic [3:0] rxd,
    input logic rx_er,
    input logic rx_dv,
    output logic [7:0] rx_byte,
    output logic byte_valid,
    output logic frame_start,
    output logic frame_end,
    output logic phy_er
);

    typedef enum logic [1:0] {
        IDLE,
        SFD, // Search for SFD bytes
        RX_LOW, // Save rxd into lower 4 bits
        RX_HIGH // Save rxd ino higher 4 bits and assert byte_valid
    } state_t;

    state_t state, state_n;
    logic [7:0] rx_byte_n;
    logic byte_valid_n, frame_start_n, frame_end_n, phy_er_n;
    logic rx_tick;
   
    // Registered enable signal rx_tick
    rising_edge_det edge_det (.clk(clk), .n_rst(n_rst), .in(rx_clk), .det(rx_tick));

    always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
            state <= IDLE;
            rx_byte <= 8'h0;
            byte_valid <= 1'b0;
            frame_start <= 1'b0;
            frame_end <= 1'b0;
            phy_er <= 1'b0;
        end else begin
            state <= state_n;
            rx_byte <= rx_byte_n;
            byte_valid <= byte_valid_n;
            frame_start <= frame_start_n;
            frame_end <= frame_end_n;
            phy_er <= phy_er_n;
        end
    end

    always_comb begin
        state_n = state;
        rx_byte_n = rx_byte;
        byte_valid_n = 1'b0;
        frame_start_n = 1'b0;
        frame_end_n = 1'b0;
        if (rx_tick) begin
            if (!rx_dv) begin
                state_n = IDLE;
                frame_end_n = (state == RX_LOW || state == RX_HIGH);
            end else begin
                casez (state)
                    IDLE: begin
                        if (rx_dv) begin
                            state_n = SFD;
                            rx_byte_n = {4'h0, rxd};
                        end
                    end
                    SFD: begin
                        if (rxd == 4'hD && rx_byte_n[3:0] == 4'h5) begin
                            state_n = RX_LOW;
                            frame_start_n = 1'b1;
                        end
                        rx_byte_n[3:0] = rxd;
                    end
                    RX_LOW: begin
                        state_n = RX_HIGH;
                        rx_byte_n[3:0] = rxd;
                    end
                    RX_HIGH: begin
                        state_n = RX_LOW;
                        rx_byte_n[7:4] = rxd;
                        byte_valid_n = 1'b1;
                    end
                endcase
            end
        end
    end

    always_comb begin // Latch rx_er to phy_er and reset on IDLE
        phy_er_n = phy_er;
        if (rx_tick && rx_dv) begin
            if (state == IDLE) phy_er_n = rx_er;
            else phy_er_n = phy_er | rx_er;
        end
    end

endmodule
