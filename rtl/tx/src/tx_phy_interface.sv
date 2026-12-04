`timescale 1ns / 10ps

module tx_phy_interface (
    input logic clk, n_rst,
    input logic tx_clk,

    input logic [7:0] phy_byte,
    input logic phy_valid, phy_last,
    output logic phy_ready, phy_frame_done, tx_underrun,

    output logic [3:0] txd,
    output logic tx_en, tx_er
);
    logic active;
    logic pending_done;
    logic [7:0] current_byte; // Collecting the current byte.
    logic current_last; // Flag indicating that the current byte is the last byte of the frame.
    logic [3:0] txd_next; // Next nibble to be sent to the PHY.

    // One-byte lookahead for uninterrupted TX_EN during a frame.
    logic pending_valid, pending_last;
    logic [7:0] pending_byte;

    logic nibble_index;  // 0 = low nibble, 1 = high nibble.
    logic tx_tick; // Split clock for nibble serialization.
    logic nibble_done, byte_done, accept_byte; 

    rising_edge_det edge_det (.clk(clk), .n_rst(n_rst), .in(tx_clk), .det(tx_tick));

    assign nibble_done = active && tx_tick; // A nibble is sent every TX clock cycle.
    assign byte_done = nibble_done && nibble_index; // A byte is sent every two TX clock cycles.
    // The PHY is ready to accept a new byte if the interface is not currently active, or if the current byte is not the last byte of the frame and either there is no pending byte or the pending byte has been consumed.
    assign phy_ready = !active ||(!current_last && (!pending_valid || byte_done)); 
    assign accept_byte = phy_valid && phy_ready;

    // Send the low nibble first.
    always_comb begin
        txd_next = 4'b0000;
        if (active) txd_next = nibble_index ? current_byte[7:4] : current_byte[3:0];
    end

    assign tx_er = 1'b0;

    always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
            active <= 1'b0;
            pending_done <= 1'b0;
            current_byte <= '0;
            current_last <= 1'b0;
            pending_valid <= 1'b0;
            pending_byte <= '0;
            pending_last <= 1'b0;
            nibble_index <= 1'b0;
            phy_frame_done <= 1'b0;
            tx_underrun <= 1'b0;
            txd <= 'b0;
            tx_en <= 1'b0;
        end else begin
            txd <= txd;
            phy_frame_done <= 1'b0;
            tx_underrun <= 1'b0;
            tx_en <= tx_en;

            if (tx_tick) begin
                txd <= txd_next;
                tx_en <= active;
                phy_frame_done <= pending_done;
                pending_done <= 1'b0;
            end

            if (!active) begin
                if (accept_byte) begin
                    active <= 1'b1;
                    current_byte <= phy_byte; // Sample current byte.
                    current_last <= phy_last; // Sample last byte flag.
                    nibble_index <= 1'b0; // Start at low nibble.
                    pending_valid <= 1'b0; // Clear pending byte.
                end
            end else begin
                // Store the next byte while serializing the current byte.
                if (accept_byte && !byte_done) begin
                    pending_valid <= 1'b1;
                    pending_byte <= phy_byte;
                    pending_last <= phy_last;
                end

                if (nibble_done) begin
                    if (!byte_done) begin
                        nibble_index <= 1'b1;
                    end else begin
                        nibble_index <= 1'b0;

                        if (current_last) begin
                            active <= 1'b0;
                            pending_done <= 1'b1;
                        end else if (pending_valid) begin
                            current_byte <= pending_byte;
                            current_last <= pending_last;

                            // Refill lookahead on the same edge.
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
                            // Truncated frame: no next byte available.
                            active <= 1'b0;
                            pending_valid <= 1'b0;
                            tx_underrun <= 1'b1;
                        end
                    end
                end
            end
        end
    end
endmodule

