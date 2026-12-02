// https://chipverify.com/systemverilog/systemverilog-package, might need a lint disable?
module core_top import switch_pkg::*;
#(
    parameter PORT_NO = switch_pkg::PORT_NO,
    // parameter MEM_SIZE = switch_pkg::FRAME_NUM, // MEM_SIZE == FRAME_NUM
    parameter FRAME_LEN = switch_pkg::FRAME_LEN,
    parameter FRAME_LEN_W = switch_pkg::FRAME_LEN_W,
    localparam FRAME_NUM = switch_pkg::FRAME_NUM,
    localparam FRAME_NUM_W = switch_pkg::FRAME_NUM_W,
    localparam MAC_LENGTH = 48
) (
    input logic clk, n_rst,
    // rx inputs 
    input logic alloc [PORT_NO],
    input logic frame_done [PORT_NO],
    input logic frame_er [PORT_NO],
    input logic [FRAME_NUM_W-1:0] rx_frame_num [PORT_NO],
    input logic [FRAME_LEN-1:0] frame_len [PORT_NO],
    input logic [MAC_LENGTH-1:0] src_mac [PORT_NO],
    input logic [MAC_LENGTH-1:0] dst_mac [PORT_NO],
    // rx ouputs
    output logic [FRAME_NUM_W-1:0] alloc_frame_num [PORT_NO],
    output logic alloc_done [PORT_NO],
    output logic alloc_er [PORT_NO],
    // tx inputs
    input logic [FRAME_NUM_W-1:0] done_frame_num [PORT_NO],
    input logic tx_done [PORT_NO],
    input logic fifo_full [PORT_NO],
    // rx ouputs
    output logic write_fifo [PORT_NO],
    output logic [FRAME_NUM_W-1:0] write_frame_num [PORT_NO],
    output logic [FRAME_LEN_W-1:0] write_frame_len [PORT_NO]
);

endmodule
