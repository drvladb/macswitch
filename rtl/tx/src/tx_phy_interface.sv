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
    logic [7:0] current_byte;
    logic current_last;

    // One-byte lookahead for uninterrupted TX_EN during a frame.
    logic pending_valid, pending_last;
    logic [7:0] pending_byte;

    logic nibble_index;  // 0 = low nibble, 1 = high nibble
    logic tx_tick;
    logic nibble_done, byte_done, accept_byte;

    rising_edge_det edge_det (
        .clk(clk),
        .n_rst(n_rst),
        .in(tx_clk),
        .det(tx_tick)
    );

    assign nibble_done = active && tx_tick;
    assign byte_done = nibble_done && nibble_index;

    assign phy_ready = !active ||
                       (!current_last && (!pending_valid || byte_done));
    assign accept_byte = phy_valid && phy_ready;

    // Send the low nibble first.
    always_comb begin
        txd = 4'b0000;
        if (active)
            txd = nibble_index ? current_byte[7:4] : current_byte[3:0];
    end

    assign tx_en = active;
    assign tx_er = 1'b0;

    always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
            active <= 1'b0;
            current_byte <= '0;
            current_last <= 1'b0;
            pending_valid <= 1'b0;
            pending_byte <= '0;
            pending_last <= 1'b0;
            nibble_index <= 1'b0;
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
                    nibble_index <= 1'b0;
                    pending_valid <= 1'b0;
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
                            phy_frame_done <= 1'b1;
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

