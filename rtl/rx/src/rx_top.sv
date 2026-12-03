`timescale 1ns / 10ps

module rx_top import switch_pkg::*;
#(
    parameter FRAME_NUM_W = switch_pkg::FRAME_NUM_W,
    parameter FRAME_LEN_W = switch_pkg::FRAME_LEN_W
) (
    input logic clk,
    input logic n_rst,
    // rx phy interface
    input logic rx_clk,
    input logic [3:0] rxd,
    input logic rx_er,
    input logic rx_dv,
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
    output logic [47:0] dst_mac
);

    logic [7:0] rx_byte;
    logic byte_valid;
    logic frame_start;
    logic frame_end;
    logic phy_er;
    logic [31:0] crc_reg;
    logic crc_init;
    logic crc_en;
    logic crc_done;

    rx_phy_interface rx_phy (
        .clk(clk),
        .n_rst(n_rst),
        .rx_clk(rx_clk),
        .rxd(rxd),
        .rx_er(rx_er),
        .rx_dv(rx_dv),
        .rx_byte(rx_byte),
        .byte_valid(byte_valid),
        .frame_start(frame_start),
        .frame_end(frame_end),
        .phy_er(phy_er)
    );

    rx_controller #(
        .FRAME_NUM_W(FRAME_NUM_W),
        .FRAME_LEN_W(FRAME_LEN_W)
    ) rx_con (
        .clk(clk),
        .n_rst(n_rst),
        .rx_byte(rx_byte),
        .byte_valid(byte_valid),
        .frame_start(frame_start),
        .frame_end(frame_end),
        .phy_er(phy_er),
        .w_ready(w_ready),
        .w_frame(w_frame),
        .w_addr(w_addr),
        .w_data(w_data),
        .w_valid(w_valid),
        .alloc_ready(alloc_ready),
        .alloc_done(alloc_done),
        .alloc_er(alloc_er),
        .alloc_frame_num(alloc_frame_num),
        .alloc_valid(alloc_valid),
        .frame_done(frame_done),
        .frame_er(frame_er),
        .frame_num(frame_num),
        .frame_len(frame_len),
        .src_mac(src_mac),
        .dst_mac(dst_mac),
        .crc_i(crc_reg),
        .crc_done(crc_done),
        .crc_init(crc_init),
        .crc_en(crc_en)
    );

    crc rx_crc (
        .clk(clk),
        .n_rst(n_rst),
        .init(crc_init),
        .en(crc_en),
        .data_i(rx_byte),
        .done(crc_done),
        .crc_o(crc_reg)
    );

endmodule
