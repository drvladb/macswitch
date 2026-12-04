module switch_top import switch_pkg::*;
(
    input logic clk,
    input logic n_rst,
    // rx
    input logic [PORT_NO-1:0] rx_clk,
    input logic [PORT_NO-1:0][3:0] rxd,
    input logic [PORT_NO-1:0] rx_er,
    input logic [PORT_NO-1:0] rx_dv,
    // tx
    input logic [PORT_NO-1:0] tx_clk,
    output logic [PORT_NO-1:0][3:0] txd,
    output logic [PORT_NO-1:0] tx_er,
    output logic [PORT_NO-1:0] tx_en,
    // sram
    input logic [FRAME_NUM-1:0][31:0] sram_r_data,
    output logic [FRAME_NUM-1:0] sram_w_enable,
    output logic [FRAME_NUM-1:0] sram_r_enable,
    output logic [FRAME_NUM-1:0][SRAM_ADDR_W-1:0] sram_w_addr,
    output logic [FRAME_NUM-1:0][SRAM_ADDR_W-1:0] sram_r_addr,
    output logic [FRAME_NUM-1:0][31:0] sram_w_data
);

    logic [PORT_NO-1:0] w_ready;
    logic [PORT_NO-1:0] w_valid;
    logic [PORT_NO-1:0][FRAME_NUM_W-1:0] w_frame;
    logic [PORT_NO-1:0][SRAM_ADDR_W-1:0] w_addr;
    logic [PORT_NO-1:0][31:0] w_data;

    logic [PORT_NO-1:0] r_ready;
    logic [PORT_NO-1:0] r_done;
    logic [PORT_NO-1:0] r_valid;
    logic [PORT_NO-1:0][FRAME_NUM_W-1:0] r_frame;
    logic [PORT_NO-1:0][SRAM_ADDR_W-1:0] r_addr;
    logic [PORT_NO-1:0][31:0] r_data;

    logic [PORT_NO-1:0] fifo_full;
    logic [PORT_NO-1:0] write_fifo;
    logic [PORT_NO-1:0][FRAME_NUM_W-1:0] write_frame_num;
    logic [PORT_NO-1:0][FRAME_LEN_W-1:0] write_frame_len;
    logic [PORT_NO-1:0] tx_done;
    logic [PORT_NO-1:0][FRAME_NUM_W-1:0] done_frame_num;

    logic [PORT_NO-1:0] alloc_valid;
    logic [PORT_NO-1:0] alloc_ready;
    logic [PORT_NO-1:0] alloc_done;
    logic [PORT_NO-1:0] alloc_er;
    logic [PORT_NO-1:0][FRAME_NUM_W-1:0] alloc_frame_num;

    logic [PORT_NO-1:0] frame_done;
    logic [PORT_NO-1:0] frame_er;
    logic [PORT_NO-1:0][FRAME_NUM_W-1:0] rx_frame_num;
    logic [PORT_NO-1:0][FRAME_LEN_W-1:0] frame_len;
    logic [PORT_NO-1:0][MAC_W-1:0] src_mac;
    logic [PORT_NO-1:0][MAC_W-1:0] dst_mac;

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
        .tx_done(r_done),
        .tx_data(r_data),
        .r_enable(sram_r_enable),
        .w_enable(sram_w_enable),
        .w_addr(sram_w_addr),
        .r_addr(sram_r_addr),
        .r_data(sram_r_data),
        .w_data(sram_w_data)
    );

endmodule
