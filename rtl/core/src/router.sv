module router import switch_pkg::*;
#(
    parameter PORT_NO = switch_pkg::PORT_NO,
    parameter FRAME_LEN = switch_pkg::FRAME_LEN,
    parameter FRAME_LEN_W = switch_pkg::FRAME_LEN_W,
    localparam FRAME_NUM = switch_pkg::FRAME_NUM,
    localparam FRAME_NUM_W = switch_pkg::FRAME_NUM_W,
    localparam MAC_LENGTH = 48
) (
    // // system
    // input logic clk, n_rst,
    // // cache table input
    // input logic cache_done, cache_hit,
    // input logic cache_port
);
endmodule
