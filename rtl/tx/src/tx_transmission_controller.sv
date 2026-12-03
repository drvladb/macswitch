`timescale 1ns / 10ps

/* TX Transmission Controller Documentation:
    The transmission controller manages the transmission and framing from the TX read controller to the PHY interface. 
    It handles the preamble, start frame delimiter (SFD), data bytes, CRC calculation, and inter-frame gap (IFG) timing between frames.
    Firstly, valid frames are assumed to be received from the RX, then stored in the memory, then obtained by the TX read controller.
        This implies thaht the payload length is valid, as the RX would deny any invalid packets.

*/

module tx_transmission_controller import switch_pkg::*;#(
    parameter int FRAME_W = FRAME_NUM_W,
    parameter int LEN_W = FRAME_LEN_W
    )(
    input logic clk, n_rst,

    // TX Read Controller
    input logic frame_start,
    input logic [FRAME_W-1:0] frame_num,
    input logic [LEN_W-1:0] frame_len,
    input logic [7:0] tx_byte,
    input logic tx_valid,
    output logic tx_ready,
    input logic frame_data_done,
    output logic tx_frame_complete,

    // CRC-32 (8 clock cycles / byte)
    output logic crc_init, crc_en,
    output logic [7:0] crc_data_i,
    input logic crc_done,
    input logic [31:0] crc_out,

    // TX PHY Interface
    output logic [7:0] phy_byte,
    output logic phy_valid, phy_last,
    input logic phy_ready, phy_frame_done, tx_underrun,

    // Router and configuration
    output logic tx_done, tx_drop,
    output logic [FRAME_W-1:0] tx_done_frame
    );

    typedef enum logic [3:0] {
        IDLE, 
        PREFETCH,
        PREAMBLE,
        SFD,
        DATA,
        WAIT_CRC,
        FCS,
        WAIT_PHY,
        IFG 
    } state_t;

    state_t state;

    logic [FRAME_W-1:0] frame_q;
    logic [2:0] preamble_count;
    logic [1:0] fcs_count;
    logic [31:0] fcs_q;
    logic [9:0] ifg_count;

    logic phy_accept;
    logic data_accept;

    // Reset CRC once per descriptor, before sending frame bytes.
    assign crc_init = (state == IDLE) && frame_start;
    assign crc_data_i = tx_byte;

    // One data-byte acceptance must be shared by Read Controller,
    // CRC, and PHY on the same rising edge.
    assign tx_ready = (state == DATA) && phy_ready;
    assign data_accept = tx_valid && tx_ready;
    assign crc_en = data_accept;

    // Select the next outgoing byte.
    always_comb begin
        phy_byte = 8'h00;
        phy_valid = 1'b0;
        phy_last = 1'b0;

        case (state)
            PREAMBLE: begin
                phy_byte = 8'h55;
                phy_valid = 1'b1;
            end
            SFD: begin
                phy_byte = 8'hD5;
                phy_valid = 1'b1;
            end
            DATA: begin
                phy_byte = tx_byte;
                phy_valid = tx_valid;
            end
            FCS: begin
                // Ethernet FCS: least-significant byte first.
                phy_byte = fcs_q[8*fcs_count +: 8];
                phy_valid = 1'b1;
                phy_last = (fcs_count == 2'd3);
            end
            default: begin
                phy_byte = 8'h00;
                phy_valid = 1'b0;
                phy_last = 1'b0;
            end
        endcase
    end

    assign phy_accept = phy_valid && phy_ready;
    assign tx_done_frame = frame_q;

    // Transmission sequencing.
    always_ff @(posedge clk, negedge n_rst) begin
        if (!n_rst) begin
            state <= IDLE;
            frame_q <= '0;
            preamble_count <= '0;
            fcs_count <= '0;
            fcs_q <= '0;
            ifg_count <= '0;
            tx_done <= 1'b0;
            tx_drop <= 1'b0;
            tx_frame_complete <= 1'b0;
        end
        else begin
            tx_done <= 1'b0;
            tx_drop <= 1'b0;
            tx_frame_complete <= 1'b0;

            // PHY can abort a partially transmitted frame on underrun.
            // Observe errors only while an actual frame is in progress.
            if (tx_underrun && (state == PREAMBLE || state == SFD || state == DATA || 
            state == WAIT_CRC || state == FCS || state == WAIT_PHY)) begin
                tx_drop <= 1'b1;
                ifg_count <= '0;
                state <= IFG;
            end
            else begin
                case (state)
                    IDLE: begin
                        if (frame_start) begin
                            frame_q <= frame_num;
                            preamble_count <= '0;
                            fcs_count <= '0;
                            state <= PREFETCH;
                        end
                    end

                    PREFETCH: begin
                        // Current Read Controller has no 'buffer ready' port.
                        // read_valid means at least one byte is available.
                        // Memory timing must guarantee later bytes arrive.
                        if (tx_valid)
                            state <= PREAMBLE;
                    end

                    PREAMBLE: begin
                        if (phy_accept) begin
                            if (preamble_count == 3'd6)
                                state <= SFD;
                            else
                                preamble_count <= preamble_count + 1'b1;
                        end
                    end

                    SFD: begin
                        if (phy_accept)
                            state <= DATA;
                    end

                    DATA: begin
                        // Registered pulse from Read Controller, generated
                        // after acceptance of the LAST stored data byte.
                        if (frame_data_done)
                            state <= WAIT_CRC;
                    end

                    WAIT_CRC: begin
                        // Only the final byte's crc_done can arrive here.
                        if (crc_done) begin
                            fcs_q <= crc_out;
                            fcs_count <= '0;
                            state <= FCS;
                        end
                    end

                    FCS: begin
                        if (phy_accept) begin
                            if (fcs_count == 2'd3)
                                state <= WAIT_PHY;
                            else
                                fcs_count <= fcs_count + 1'b1;
                        end
                    end

                    WAIT_PHY: begin
                        if (phy_frame_done) begin
                            tx_done <= 1'b1;
                            ifg_count <= '0;
                            state <= IFG;
                        end
                    end

                    IFG: begin
                        // 960 cycles at 10 Mbps (100 MHz core).
                        if (ifg_count == 10'd(960-1)) begin
                            tx_frame_complete <= 1'b1;
                            state <= IDLE;
                        end
                        else begin
                            ifg_count <= ifg_count + 1'b1;
                        end
                    end

                    default: state <= IDLE;
                endcase
            end
        end
    end
endmodule
