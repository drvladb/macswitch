`timescale 1ns / 10ps

module tx_top import switch_pkg::*;
(
    input logic clk,
    input logic n_rst,
    // tx phy interface
    input logic tx_clk,
    output logic [3:0] txd,
    output logic tx_en,
    output logic tx_er,
    // fifo
    input logic write_fifo,
    input logic [FRAME_NUM_W-1:0] write_frame_num,
    input logic [FRAME_LEN_W-1:0] write_frame_len,
    output logic fifo_full,
    // memory
    output logic r_valid,
    input logic r_ready,
    input logic r_done,
    output logic [FRAME_NUM_W-1:0] r_frame,
    output logic [SRAM_ADDR_W-1:0] r_addr,
    input logic [31:0] r_data,
    // core
    output logic tx_done,
    output logic tx_drop,
    output logic [FRAME_NUM_W-1:0] tx_done_frame
);

    logic fifo_empty, fifo_pop;
    logic [FRAME_NUM_W-1:0] fifo_frame;
    logic [FRAME_LEN_W-1:0] fifo_length;

    logic [7:0] tx_byte;
    logic tx_valid, tx_ready;
    logic frame_start, frame_data_done, tx_frame_complete;
    logic [FRAME_NUM_W-1:0] frame_num;
    logic [FRAME_LEN_W-1:0] frame_len;

    logic crc_init, crc_en, crc_done;
    logic [7:0] crc_data;
    logic [31:0] crc_out;

    logic [7:0] phy_byte;
    logic phy_valid, phy_last, phy_ready;
    logic phy_frame_done, tx_underrun;

    tx_fifo tx_fifo (
        .clk(clk),
        .n_rst(n_rst),
        .push(write_fifo),
        .pop(fifo_pop),
        .frame_in(write_frame_num),
        .length_in(write_frame_len),
        .frame_out(fifo_frame),
        .length_out(fifo_length),
        .full(fifo_full),
        .empty(fifo_empty)
    );

    tx_read_controller tx_read_con (
        .clk(clk),
        .n_rst(n_rst),
        .fifo_empty(fifo_empty),
        .fifo_frame(fifo_frame),
        .fifo_length(fifo_length),
        .fifo_pop(fifo_pop),
        .r_valid(r_valid),
        .r_ready(r_ready),
        .r_done(r_done),
        .r_frame(r_frame),
        .r_addr(r_addr),
        .r_data(r_data),
        .tx_byte(tx_byte),
        .tx_valid(tx_valid),
        .tx_ready(tx_ready),
        .frame_start(frame_start),
        .frame_data_done(frame_data_done),
        .frame_num(frame_num),
        .frame_len(frame_len),
        .tx_frame_complete(tx_frame_complete)
    );

    tx_transmission_controller tx_trans_con (
        .clk(clk),
        .n_rst(n_rst),
        .frame_start(frame_start),
        .frame_num(frame_num),
        .frame_len(frame_len),
        .tx_byte(tx_byte),
        .tx_valid(tx_valid),
        .tx_ready(tx_ready),
        .frame_data_done(frame_data_done),
        .tx_frame_complete(tx_frame_complete),
        .crc_init(crc_init),
        .crc_en(crc_en),
        .crc_data_i(crc_data),
        .crc_done(crc_done),
        .crc_out(crc_out),
        .phy_byte(phy_byte),
        .phy_valid(phy_valid),
        .phy_last(phy_last),
        .phy_ready(phy_ready),
        .phy_frame_done(phy_frame_done),
        .tx_underrun(tx_underrun),
        .tx_done(tx_done),
        .tx_drop(tx_drop),
        .tx_done_frame(tx_done_frame)
    );

    crc tx_crc (
        .clk(clk),
        .n_rst(n_rst),
        .init(crc_init),
        .en(crc_en),
        .data_i(crc_data),
        .done(crc_done),
        .crc_o(crc_out)
    );

    tx_phy_interface tx_phy (
        .clk(clk),
        .n_rst(n_rst),
        .tx_clk(tx_clk),
        .phy_byte(phy_byte),
        .phy_valid(phy_valid),
        .phy_last(phy_last),
        .phy_ready(phy_ready),
        .phy_frame_done(phy_frame_done),
        .tx_underrun(tx_underrun),
        .txd(txd),
        .tx_en(tx_en),
        .tx_er(tx_er)
    );

endmodule
>>>>>>> Stashed changes
