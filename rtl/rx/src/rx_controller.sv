module rx_controller # (
    parameter FRAME_NUM = 16,
    parameter FRAME_LEN = 1518
) (
    input logic clk,
    input logic n_rst,
    // rx phy interface
    input logic [7:0] rx_byte,
    input logic byte_valid,
    input logic frame_start,
    input logic frame_end,
    input logic phy_er,
    // arbiter
    input logic w_ready,
    // input logic w_done,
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
    output logic crc_init,
    output logic crc_en
);

    localparam FRAME_NUM_W = $clog2(FRAME_NUM);
    localparam FRAME_LEN_W = $clog2(FRAME_LEN);
    localparam logic [FRAME_LEN_W-1:0] MIN_LEN = 'd64;
    localparam logic [31:0] RESIDUAL = 32'h2144DF1C;

    typedef enum logic [2:0] {
        IDLE,
        DST_MAC,
        SRC_MAC,
        LEN,
        PAYLOAD,
        FINALIZE,
        DROP
    } state_t;

    logic [FRAME_LEN_W-1:0] byte_cnt, field_cnt;

    flex_counter #(.SIZE(FRAME_LEN_W)) U1 (.clk(clk), .n_rst(n_rst), .clear(state_n == DST_MAC), .count_enable(byte_valid), .count_out(byte_cnt));
    flex_counter #(.SIZE(FRAME_LEN_W)) U2 (.clk(clk), .n_rst(n_rst), .clear(state_n != state), .count_enable(byte_valid), .count_out(field_cnt));

    state_t state, state_n;
    logic frame_done_n, frame_er_n;
    logic [FRAME_LEN_W-1:0] frame_len_n;
    logic [47:0] src_mac_n, dst_mac_n;
    logic error;

    always_comb begin : FSM
        state_n = state;
        crc_init = 1'b0;
        crc_en = 1'b0;
        frame_done_n = 1'b0;
        frame_er_n = frame_er;
        frame_len_n = frame_len;
        src_mac_n = src_mac;
        dst_mac_n = dst_mac;
        error = phy_er | alloc_drop | w_drop;
        casez (state)
            IDLE: begin
                if (frame_start) begin
                    state_n = DST_MAC;
                    crc_init = 1'b1;
                end
            end
            DST_MAC: begin
                if (byte_valid) begin
                    if (byte_cnt == 5) state_n = SRC_MAC;
                    dst_mac_n[field_cnt*8+:8] = rx_byte;
                end else if (frame_end) begin
                    state_n = FINALIZE;
                    frame_er_n = 1'b1;
                end else if (error) begin
                    state_n = DROP;
                    frame_er_n = 1'b1;
                end
            end
            SRC_MAC: begin
                if (byte_valid) begin
                    if (byte_cnt == 11) state_n = LEN;
                    src_mac_n[field_cnt*8+:8] = rx_byte;
                end else if (frame_end) begin
                    state_n = FINALIZE;
                    frame_er_n = 1'b1;
                end else if (error) begin
                    state_n = DROP;
                    frame_er_n = 1'b1;
                end
            end
            LEN: begin
                if (byte_valid && byte_cnt == 13) state_n = PAYLOAD;
                else if (frame_end) begin
                    state_n = FINALIZE;
                    frame_er_n = 1'b1;
                end else if (error) begin
                    state_n = DROP;
                    frame_er_n = 1'b1;
                end
            end
            PAYLOAD: begin
                if (frame_end) state_n = FINALIZE;
                else if (error) begin
                    state_n = DROP;
                    frame_er_n = 1'b1;
                end
            end
            FINALIZE: begin
                if (w_last) begin
                    state_n = IDLE;
                    frame_done_n = 1'b1;
                end
                if (error || byte_cnt < MIN_LEN || byte_cnt > FRAME_LEN || crc_i != RESIDUAL) begin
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

    logic allocated, alloc_drop;
    logic alloc_valid_n, allocated_n;

    always_comb begin : ALLOC
        alloc_valid_n = alloc_valid;
        allocated_n = allocated;
        w_frame_n = w_frame;
        alloc_drop = 1'b0;
        if (state_n == DST_MAC) begin
            alloc_valid_n = 1'b1;
        end else if (alloc_valid && alloc_ready) begin
            alloc_valid_n = 1'b0;
        end
        if (alloc_done) begin
            if (alloc_er) begin
                alloc_drop = 1'b1;
            end else begin
                w_frame_n = alloc_frame_num;
                allocated_n = 1'b1;
            end
        end
        if (!allocated && field_cnt == 3 && byte_valid) begin
            alloc_drop = 1'b1;
        end
    end : ALLOC

    logic w_valid_n, w_drop, w_last;
    logic [FRAME_NUM_W-1:0] w_frame_n;
    logic [FRAME_LEN_W-1:0] w_addr_n;
    logic [31:0] w_data_n, w_buf, w_buf_n;
    logic [1:0] word_cnt;

    always_comb begin : MEM
        w_valid_n = w_valid;
        w_addr_n = w_addr;
        w_data_n = w_data;
        w_buf_n = w_buf;
        w_drop = 1'b0;
        w_last = 1'b0;
        word_cnt = byte_cnt[1:0];
        if (w_valid && w_ready) begin
            w_valid_n = 1'b0;
            if (state == FINALIZE) begin
                w_last = 1'b1;
            end
        end
        if (byte_valid && state != IDLE && state != DROP) begin
            w_buf_n[word_cnt*8+:8] = rx_byte;
            if (word_cnt == 3) begin
                if (!w_valid || (w_valid && w_ready)) begin
                    w_addr_n = byte_cnt >> 2;
                    w_data_n = w_buf_n;
                    w_valid_n = 1'b1;
                end else begin
                    w_drop = 1'b1;
                end
            end
        end else if (state == FINALIZE && word_cnt != 0 && (!w_valid || (w_valid && w_ready))) begin
            w_addr_n = byte_cnt >> 2;
            w_data_n = w_buf_n;
            w_valid_n = 1'b1;
        end
    end : MEM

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
            alloc_valid <= 1'b0;
            w_valid <= 1'b0;
            w_frame <= '0;
            w_addr <= '0;
            w_data <= 32'h0;
            w_buf <= 32'h0;
        end else begin
            state <= state_n;
            frame_done <= frame_done_n;
            frame_er <= frame_er_n;
            frame_len <= frame_len_n;
            frame_num <= w_frame_n;
            src_mac <= src_mac_n;
            dst_mac <= dst_mac_n;
            allocated <= allocated_n;
            alloc_valid <= alloc_valid_n;
            w_valid <= w_valid_n;
            w_frame <= w_frame_n;
            w_addr <= w_addr_n;
            w_data <= w_data_n;
            w_buf <= w_buf_n;
        end
    end : REG

endmodule
