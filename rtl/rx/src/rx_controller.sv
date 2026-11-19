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
    input logic w_done,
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

    typedef enum logic [2:0] {
        IDLE,
        DST_MAC,
        SRC_MAC,
        LEN,
        PAYLOAD,
        FINALIZE,
        DROP
    } state_t;

    state_t state, state_n;

    always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
            state <= IDLE;
        end else begin
            state <= state_n;
        end
    end

endmodule
