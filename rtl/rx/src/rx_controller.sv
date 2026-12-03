`timescale 1ns / 10ps

module rx_controller import switch_pkg::*;
#(
    parameter FRAME_NUM_W = switch_pkg::FRAME_NUM_W,
    parameter FRAME_LEN_W = switch_pkg::FRAME_LEN_W
) (
    input logic clk,
    input logic n_rst,
    // rx phy interface
    input logic [7:0] rx_byte,
    input logic byte_valid,
    input logic frame_start,
    input logic frame_end,
    input logic phy_er,
    // memory
    input logic w_ready,
    output logic w_valid,
    output logic [FRAME_NUM_W-1:0] w_frame,
    output logic [FRAME_LEN_W-1:0] w_addr,
    output logic [31:0] w_data,
    // allocator
    input logic alloc_ready,
    input logic alloc_done,
    input logic alloc_er,
    input logic [FRAME_NUM_W-1:0] alloc_frame_num,
    output logic alloc_valid,
    // switch core
    output logic frame_done,
    output logic frame_er,
    output logic [FRAME_NUM_W-1:0] frame_num,
    output logic [FRAME_LEN_W-1:0] frame_len,
    output logic [47:0] src_mac,
    output logic [47:0] dst_mac,
    // crc
    input logic [31:0] crc_i,
    input logic crc_done,
    output logic crc_init,
    output logic crc_en
);

    typedef enum logic [2:0] {
        IDLE,
        DST_MAC,
        SRC_MAC,
        LEN,
        PAYLOAD,
        FLUSH,
        FINALIZE,
        DROP
    } state_t;

    state_t state, state_n;
    logic frame_done_n, frame_er_n;
    logic [FRAME_LEN_W-1:0] frame_len_n;
    logic [47:0] src_mac_n, dst_mac_n;
    logic error, crc_valid, crc_valid_n;

    logic allocated, alloc_rsvp, alloc_drop;
    logic alloc_valid_n, allocated_n, alloc_rsvp_n;

    logic w_valid_n, w_drop;
    logic [FRAME_NUM_W-1:0] w_frame_n;
    logic [FRAME_LEN_W-1:0] w_addr_n;
    logic [31:0] w_data_n, w_buf, w_buf_n;
    logic [1:0] word_cnt;

    logic [FRAME_LEN_W-1:0] byte_cnt, field_cnt;

    flex_counter #(
        .SIZE(FRAME_LEN_W)
    ) U1 (
        .clk(clk),
        .n_rst(n_rst),
        .clear(state != DST_MAC && state_n == DST_MAC),
        .count_enable(byte_valid),
        .rollover_val('1),
        .count_out(byte_cnt),
        .rollover_flag()
    );

    flex_counter #(
        .SIZE(FRAME_LEN_W)
    ) U2 (
        .clk(clk),
        .n_rst(n_rst),
        .clear(state_n != state),
        .count_enable(byte_valid),
        .rollover_val('1),
        .count_out(field_cnt),
        .rollover_flag()
    );

    always_comb begin : FSM
        state_n = state;
        crc_init = 1'b0;
        crc_en = byte_valid;
        frame_done_n = 1'b0;
        frame_er_n = frame_er;
        frame_len_n = frame_len;
        src_mac_n = src_mac;
        dst_mac_n = dst_mac;
        error = phy_er | alloc_drop | w_drop | (byte_valid && byte_cnt >= FRAME_LEN);
        casez (state)
            IDLE: begin
                if (frame_start) begin
                    state_n = DST_MAC;
                    crc_init = 1'b1;
                end
                frame_er_n = 1'b0;
            end
            DST_MAC: begin
                if (frame_end) begin
                    state_n = FINALIZE;
                    frame_er_n = 1'b1;
                end else if (error) begin
                    state_n = DROP;
                    frame_er_n = 1'b1;
                end else if (byte_valid) begin
                    if (byte_cnt == 5) state_n = SRC_MAC;
                    dst_mac_n[field_cnt*8+:8] = rx_byte;
                end
            end
            SRC_MAC: begin
                if (frame_end) begin
                    state_n = FINALIZE;
                    frame_er_n = 1'b1;
                end else if (error) begin
                    state_n = DROP;
                    frame_er_n = 1'b1;
                end else if (byte_valid) begin
                    if (byte_cnt == 11) state_n = LEN;
                    src_mac_n[field_cnt*8+:8] = rx_byte;
                end
            end
            LEN: begin
                if (frame_end) begin
                    state_n = FINALIZE;
                    frame_er_n = 1'b1;
                end else if (error) begin
                    state_n = DROP;
                    frame_er_n = 1'b1;
                end else if (byte_valid && byte_cnt == 13) begin
                    state_n = PAYLOAD;
                end
            end
            PAYLOAD: begin
                if (frame_end) begin
                    state_n = FLUSH;
                    frame_er_n = error;
                end else if (error) begin
                    state_n = DROP;
                    frame_er_n = 1'b1;
                end
            end
            FLUSH: begin
                if (word_cnt == 0 || !w_valid || w_ready) state_n = FINALIZE;
            end
            FINALIZE: begin
                if (!w_valid && alloc_rsvp) begin
                    state_n = IDLE;
                    frame_done_n = 1'b1;
                end
                if (error || byte_cnt < MIN_LEN || crc_i != CRC_RESIDUAL) begin
                    frame_er_n = 1'b1;
                end
                frame_len_n = byte_cnt;
            end
            DROP: begin
                if (frame_end) state_n = FINALIZE;
            end
            default: state_n = state;
        endcase
    end : FSM

    always_comb begin : ALLOC
        alloc_valid_n = alloc_valid;
        allocated_n = allocated;
        alloc_rsvp_n = alloc_rsvp;
        w_frame_n = w_frame;
        alloc_drop = 1'b0;
        if (state != DST_MAC && state_n == DST_MAC) begin
            alloc_valid_n = 1'b1;
        end else if (alloc_valid && alloc_ready) begin
            alloc_valid_n = 1'b0;
        end
        if (alloc_done) begin
            alloc_rsvp_n = 1'b1;
            if (alloc_er) begin
                alloc_drop = 1'b1;
            end else begin
                w_frame_n = alloc_frame_num;
                allocated_n = 1'b1;
            end
        end
        if (!allocated_n && word_cnt == 3 && byte_valid) begin
            alloc_drop = 1'b1;
        end
        if (state == IDLE) begin
            allocated_n = 1'b0;
            alloc_rsvp_n = 1'b0;
            w_frame_n = '0;
        end
    end : ALLOC

    always_comb begin : MEM
        w_valid_n = w_valid;
        w_addr_n = w_addr;
        w_data_n = w_data;
        w_buf_n = w_buf;
        w_drop = 1'b0;
        if (w_valid && w_ready) begin
            w_valid_n = 1'b0;
        end
        if (byte_valid && state != IDLE && state != DROP) begin
            w_buf_n[word_cnt*8+:8] = rx_byte;
            if (word_cnt == 3) begin
                if (!w_valid_n && allocated_n) begin
                    w_addr_n = byte_cnt >> 2;
                    w_data_n = w_buf_n;
                    w_valid_n = 1'b1;
                end else begin
                    w_drop = 1'b1;
                end
            end
        end else if (state == FLUSH && word_cnt != 0 && !w_valid_n) begin
            w_addr_n = byte_cnt >> 2;
            w_data_n = w_buf_n;
            w_valid_n = 1'b1;
        end
    end : MEM

    always_comb begin : CRC
        crc_valid_n = crc_valid;
        if (crc_init || crc_en) begin
            crc_valid_n = 1'b0;
        end else if (crc_done) begin
            crc_valid_n = 1'b1;
        end
    end : CRC

    assign word_cnt = byte_cnt[1:0];

    always_ff @(posedge clk or negedge n_rst) begin : REG
        if (!n_rst) begin
            state <= IDLE;
            frame_done <= 1'b0;
            frame_er <= 1'b0;
            frame_num <= '0;
            frame_len <= '0;
            src_mac <= 48'h0;
            dst_mac <= 48'h0;
            allocated <= 1'b0;
            alloc_rsvp <= 1'b0;
            alloc_valid <= 1'b0;
            w_valid <= 1'b0;
            w_frame <= '0;
            w_addr <= '0;
            w_data <= 32'h0;
            w_buf <= 32'h0;
            crc_valid <= 1'b0;
        end else begin
            state <= state_n;
            frame_done <= frame_done_n;
            frame_er <= frame_er_n;
            frame_len <= frame_len_n;
            frame_num <= w_frame_n;
            src_mac <= src_mac_n;
            dst_mac <= dst_mac_n;
            allocated <= allocated_n;
            alloc_rsvp <= alloc_rsvp_n;
            alloc_valid <= alloc_valid_n;
            w_valid <= w_valid_n;
            w_frame <= w_frame_n;
            w_addr <= w_addr_n;
            w_data <= w_data_n;
            w_buf <= w_buf_n;
            crc_valid <= crc_valid_n;
        end
    end : REG

endmodule
