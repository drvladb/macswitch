module switch_top import switch_pkg::*;
(
    input logic clk,
    input logic n_rst,
    // rx
    input logic rx_clk [PORT_NO],
    input logic [3:0] rxd [PORT_NO],
    input logic rx_er [PORT_NO],
    input logic rx_dv [PORT_NO],
    // tx
    input logic tx_clk [PORT_NO],
    output logic [3:0] txd [PORT_NO],
    output logic tx_er [PORT_NO],
    output logic tx_en [PORT_NO],
    // sram
    input logic [31:0] sram_r_data [FRAME_NUM],
    output logic sram_w_enable [FRAME_NUM],
    output logic sram_r_enable [FRAME_NUM],
    output logic [SRAM_ADDR_W-1:0] sram_w_addr [FRAME_NUM],
    output logic [SRAM_ADDR_W-1:0] sram_r_addr [FRAME_NUM],
    output logic [31:0] sram_w_data [FRAME_NUM]
);

    logic w_ready [PORT_NO];
    logic w_valid [PORT_NO];
    logic [FRAME_NUM_W-1:0] w_frame [PORT_NO];
    logic [SRAM_ADDR_W-1:0] w_addr [PORT_NO];
    logic [31:0] w_data [PORT_NO];

    logic r_ready [PORT_NO];
    logic r_done [PORT_NO];
    logic r_valid [PORT_NO];
    logic [FRAME_NUM_W-1:0] r_frame [PORT_NO];
    logic [SRAM_ADDR_W-1:0] r_addr [PORT_NO];
    logic [31:0] r_data [PORT_NO];

    logic fifo_full [PORT_NO];
    logic write_fifo [PORT_NO];
    logic [FRAME_NUM_W-1:0] write_frame_num [PORT_NO];
    logic [FRAME_LEN_W-1:0] write_frame_len [PORT_NO];
    logic tx_done [PORT_NO];
    logic [FRAME_NUM_W-1:0] done_frame_num [PORT_NO];
    logic tx_drop [PORT_NO];

    logic alloc_valid [PORT_NO];
    logic alloc_ready [PORT_NO];
    logic alloc_done [PORT_NO];
    logic alloc_er [PORT_NO];
    logic [FRAME_NUM_W-1:0] alloc_frame_num [PORT_NO];

    logic frame_done [PORT_NO];
    logic frame_er [PORT_NO];
    logic [FRAME_NUM_W-1:0] rx_frame_num [PORT_NO];
    logic [FRAME_LEN_W-1:0] frame_len [PORT_NO];
    logic [MAC_W-1:0] src_mac [PORT_NO];
    logic [MAC_W-1:0] dst_mac [PORT_NO];

    genvar i;
    generate
        for (i = 0; i < PORT_NO; i++) begin : gen_port
            rx_top u_rx (
                .clk(clk),
                .n_rst(n_rst),
                .rx_clk(rx_clk[i]),
                .rxd(rxd[i]),
                .rx_er(rx_er[i]),
                .rx_dv(rx_dv[i]),
                .w_ready(w_ready[i]),
                .w_valid(w_valid[i]),
                .w_frame(w_frame[i]),
                .w_addr(w_addr[i]),
                .w_data(w_data[i]),
                .alloc_ready(alloc_ready[i]),
                .alloc_done(alloc_done[i]),
                .alloc_er(alloc_er[i]),
                .alloc_frame_num(alloc_frame_num[i]),
                .alloc_valid(alloc_valid[i]),
                .frame_done(frame_done[i]),
                .frame_er(frame_er[i]),
                .frame_num(rx_frame_num[i]),
                .frame_len(frame_len[i]),
                .src_mac(src_mac[i]),
                .dst_mac(dst_mac[i])
            );

            tx_top u_tx (
                .clk(clk),
                .n_rst(n_rst),
                .tx_clk(tx_clk[i]),
                .txd(txd[i]),
                .tx_en(tx_en[i]),
                .tx_er(tx_er[i]),
                .write_fifo(write_fifo[i]),
                .write_frame_num(write_frame_num[i]),
                .write_frame_len(write_frame_len[i]),
                .fifo_full(fifo_full[i]),
                .r_valid(r_valid[i]),
                .r_ready(r_ready[i]),
                .r_done(r_done[i]),
                .r_frame(r_frame[i]),
                .r_addr(r_addr[i]),
                .r_data(r_data[i]),
                .tx_done(tx_done[i]),
                .tx_drop(tx_drop[i]),
                .tx_done_frame(done_frame_num[i])
            );
        end
    endgenerate

    core_top core_top (
        .clk(clk),
        .n_rst(n_rst),
        .alloc(alloc_valid),
        .alloc_ready(alloc_ready),
        .frame_done(frame_done),
        .frame_er(frame_er),
        .rx_frame_num(rx_frame_num),
        .frame_len(frame_len),
        .src_mac(src_mac),
        .dst_mac(dst_mac),
        .alloc_frame_num(alloc_frame_num),
        .alloc_done(alloc_done),
        .alloc_er(alloc_er),
        .done_frame_num(done_frame_num),
        .tx_done(tx_done),
        .fifo_full(fifo_full),
        .write_fifo(write_fifo),
        .write_frame_num(write_frame_num),
        .write_frame_len(write_frame_len)
    );

    arbiter arbiter (
        .clk(clk),
        .n_rst(n_rst),
        .rx_addr(w_addr),
        .rx_data(w_data),
        .rx_frame(w_frame),
        .rx_valid(w_valid),
        .tx_addr(r_addr),
        .tx_frame(r_frame),
        .tx_valid(r_valid),
        .rx_ready(w_ready),
        .tx_ready(r_ready),
        .r_done(r_done),
        .tx_data(r_data),
        .r_enable(sram_r_enable),
        .w_enable(sram_w_enable),
        .w_addr(sram_w_addr),
        .r_addr(sram_r_addr),
        .r_data(sram_r_data),
        .w_data(sram_w_data)
    );

endmodule
