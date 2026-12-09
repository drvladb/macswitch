`timescale 1ns / 10ps

package switch_pkg;
    /* verilator lint_off UNUSEDPARAM */

    // shared
    localparam PORT_NO = 4;
    localparam PORT_NO_W = $clog2(PORT_NO);
    localparam FRAME_LEN = 1518;
    localparam FRAME_LEN_W = $clog2(FRAME_LEN + 1);
    localparam MAC_W = 48;

    // rx
    localparam FRAME_MIN_LEN = 64;

    // tx
    localparam FIFO_DEPTH = 4;

    // mac
    localparam TABLE_SIZE = 4;
    localparam MAC_MAX_CNT = 1000;
    localparam MAC_ROLLOVER = 1000;
    localparam MAC_ROLLOVER_W = $clog2(MAC_ROLLOVER + 1);
    typedef struct packed {
        logic valid;
        logic [47:0] mac;
        logic [PORT_NO_W-1:0] port;
        logic [$clog2(MAC_MAX_CNT)-1:0] cnt;
    } mac_entry_t;

    // sram
    localparam SRAM_NUM = 4;
    localparam SRAM_NUM_W = $clog2(SRAM_NUM);
    localparam SRAM_DEPTH = (FRAME_LEN / 4) + 1;
    localparam SRAM_ADDR_W = $clog2(SRAM_DEPTH);

    // crc
    localparam logic [31:0] CRC_POLY = 32'hEDB88320;
    localparam logic [31:0] CRC_RESIDUAL = 32'h2144DF1C;

    // struct for prev_winners in arbiter
    // should be one per port
    typedef struct packed {
        logic rx_winner;
        logic [PORT_NO_W-1:0] rx_winner_id;
        logic tx_winner;
        logic [PORT_NO_W-1:0] tx_winner_id;
    } prev_win_t;
    localparam prev_win_t prev_win_reset = '{rx_winner: 1'b0, rx_winner_id: '0, tx_winner: 1'b0, tx_winner_id: '0};
    /* verilator lint_on UNUSEDPARAM */
endpackage
