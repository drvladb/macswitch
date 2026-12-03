// TX PHY byte serializer for a synchronous 100 MHz simulation design.
// The actual MII/RMII PHY clock/reference-clock interface is external and
// requires its own clocking/timing implementation for physical hardware.
//
// Controller handshake: one byte accepted on phy_valid && phy_ready.
// phy_last marks the final FCS byte of the frame.
// phy_frame_done pulses after that byte's final PHY symbol interval.
// tx_underrun pulses if there is no next byte at a nonfinal byte boundary.
module tx_phy_interface (
    input logic clk, n_rst,
    input logic tx_clk,
    input logic mode_rmii,    // 0 = MII (4 bits), 1 = RMII (2 bits)
    input logic speed_100,   // 0 = 10 Mbps, 1 = 100 Mbps

    input logic [7:0] phy_byte,
    input logic phy_valid, phy_last,
    output logic phy_ready, phy_frame_done, tx_underrun,

    output logic [3:0] txd,
    output logic tx_en, tx_er
);
    logic tx_tick;
    logic active;
    logic [7:0] current_byte;
    logic current_last;

    // One-byte lookahead for uninterrupted TX_EN during a frame.
    logic pending_valid, pending_last;
    logic [7:0] pending_byte;

    logic mode_q, speed_q;
    logic [1:0] symbol_index;    // 0..1 for MII, 0..3 for RMII
    logic [1:0] final_symbol;
    logic symbol_done, byte_done, accept_byte;

    rising_edge_det edge_det (.clk(clk), .n_rst(n_rst), .in(rx_clk), .det(rx_tick));

    always_comb begin
        if (speed_q)
            cycles_per_symbol = mode_q ? 6'd2 : 6'd4;
        else
            cycles_per_symbol = mode_q ? 6'd20 : 6'd40;
    end

    assign final_symbol = mode_q ? 2'd3 : 2'd1;
    assign symbol_done = active && (cycle_count == cycles_per_symbol - 1'b1);
    assign byte_done = symbol_done && (symbol_index == final_symbol);

    // Can accept a byte if the lookahead register is empty, or if it will
    // be freed on this very edge when we move to the next current byte.
    // No further bytes may be accepted after phy_last is in progress.
    assign phy_ready = !active || (!current_last && (!pending_valid || byte_done));
    assign accept_byte = phy_valid && phy_ready;

    // Bits within a byte are sent least-significant first.
    always_comb begin
        txd = 4'b0000;
        if (active) begin
            if (mode_q)
                txd = {2'b00, current_byte[2*symbol_index +: 2]};
            else
                txd = current_byte[4*symbol_index +: 4];
        end
    end

    assign tx_en = active;
    assign tx_er = 1'b0;   // No deliberate PHY error insertion.

    always_ff @(posedge clk, negedge n_rst) begin
        if (!n_rst) begin
            active <= 1'b0;
            current_byte <= '0;
            current_last <= 1'b0;
            pending_valid <= 1'b0;
            pending_byte <= '0;
            pending_last <= 1'b0;
            mode_q <= 1'b0;
            speed_q <= 1'b1;
            symbol_index <= '0;
            cycle_count <= '0;
            phy_frame_done <= 1'b0;
            tx_underrun <= 1'b0;
        end else begin
            phy_frame_done <= 1'b0;
            tx_underrun <= 1'b0;

            if (!active) begin
                if (accept_byte) begin
                    active <= 1'b1;
                    current_byte <= phy_byte;
                    current_last <= phy_last;
                    mode_q <= mode_rmii;
                    speed_q <= speed_100;
                    symbol_index <= '0;
                    cycle_count <= '0;
                    pending_valid <= 1'b0;
                end
            end else begin
                // A newly accepted byte can be stored while the previous
                // byte is still being serialized.
                if (accept_byte && !byte_done) begin
                    pending_valid <= 1'b1;
                    pending_byte <= phy_byte;
                    pending_last <= phy_last;
                end

                if (symbol_done) begin
                    cycle_count <= '0;
                    if (!byte_done) begin
                        symbol_index <= symbol_index + 1'b1;
                    end else begin
                        symbol_index <= '0;
                        if (current_last) begin
                            active <= 1'b0;
                            phy_frame_done <= 1'b1;
                        end else if (pending_valid) begin
                            current_byte <= pending_byte;
                            current_last <= pending_last;
                            // Directly refill lookahead if a new byte is
                            // accepted on the same edge that it is freed.
                            pending_valid <= accept_byte;
                            if (accept_byte) begin
                                pending_byte <= phy_byte;
                                pending_last <= phy_last;
                            end
                        end else if (accept_byte) begin
                            // Byte arrives exactly at the boundary.
                            current_byte <= phy_byte;
                            current_last <= phy_last;
                            pending_valid <= 1'b0;
                        end else begin
                            // Truncated frame: no next byte was available.
                            active <= 1'b0;
                            pending_valid <= 1'b0;
                            tx_underrun <= 1'b1;
                        end
                    end
                end else begin
                    cycle_count <= cycle_count + 1'b1;
                end
            end
        end
    end
endmodule