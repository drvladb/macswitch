`timescale 1ns / 10ps

module tb_switch_top ();

    import switch_pkg::*;

    localparam time CLK_PERIOD = 10ns;
    localparam int DIV = 40;
    localparam logic [15:0] ETHERTYPE = 16'h88B5;
    string test_name;

    typedef struct packed {
        logic [FRAME_LEN+8:0][7:0] data;
        logic [FRAME_LEN_W-1:0] length;
        logic [PORT_NO_W-1:0] port;
    } frame_t;

    frame_t exp_frames [PORT_NO][$];
    logic [PORT_NO-1:0][MAC_W-1:0] mac_table;

    logic clk = 1'b0;
    logic n_rst = 1'b1;

    // rx
    logic [PORT_NO-1:0] rx_clk;
    logic [PORT_NO-1:0][3:0] rxd;
    logic [PORT_NO-1:0] rx_er;
    logic [PORT_NO-1:0] rx_dv;
    // tx
    logic [PORT_NO-1:0] tx_clk;
    logic [PORT_NO-1:0][3:0] txd;
    logic [PORT_NO-1:0] tx_er;
    logic [PORT_NO-1:0] tx_en;
    // sram
    logic [FRAME_NUM-1:0][31:0] sram_r_data;
    logic [FRAME_NUM-1:0] sram_w_enable;
    logic [FRAME_NUM-1:0] sram_r_enable;
    logic [FRAME_NUM-1:0][SRAM_ADDR_W-1:0] sram_w_addr;
    logic [FRAME_NUM-1:0][SRAM_ADDR_W-1:0] sram_r_addr;
    logic [FRAME_NUM-1:0][31:0] sram_w_data;

    switch_top DUT (.*);

    genvar i;
    generate
        for (i = 0; i < FRAME_NUM; i++) begin : gen_sram
            sram u_sram (
                .clk(clk),
                .n_rst(n_rst),
                .w_enable(sram_w_enable[i]),
                .r_enable(sram_r_enable[i]),
                .w_addr(sram_w_addr[i]),
                .r_addr(sram_r_addr[i]),
                .w_data(sram_w_data[i]),
                .r_data(sram_r_data[i])
            );
        end
    endgenerate

    always #(CLK_PERIOD / 2) clk = ~clk;

    always begin
        repeat (DIV / 2) @(negedge clk);
        for (int i = 0; i < PORT_NO; i++) begin
            rx_clk[i] <= ~rx_clk[i];
            tx_clk[i] <= ~tx_clk[i];
        end
    end

    task automatic reset_dut;
        n_rst = 1'b0;
        repeat (2) @(negedge clk);
        n_rst = 1'b1;
        repeat (2) @(negedge clk);
    endtask

    function automatic [31:0] crc_next(
        input logic [7:0] data_i,
        input logic [31:0] crc_i
    );
        integer i;
        logic [31:0] crc;

        crc = crc_i;

        for (int i = 0; i < 8; i++) begin
            if (crc[0] ^ data_i[i]) crc = (crc >> 1) ^ CRC_POLY;
            else crc = crc >> 1;
        end

        return crc;
    endfunction

    task automatic build_frame(
        input int frame_len,
        input int src_port,
        input int dst_port,
        input logic crc_pass,
        output logic [FRAME_LEN+8:0][7:0] frame
    );
        logic [31:0] crc = 32'hFFFFFFFF;
        int fcs_idx = frame_len + 4;

        frame = '0;

        // preamble and SFD
        for (int i = 0; i < 7; i++) begin
            frame[i] = 8'h55;
        end
        frame[7] = 8'hD5;

        // dst_mac and src_mac
        for (int i = 0; i < 6; i++) begin
            frame[i+8]  = mac_table[dst_port][i*8+:8];
            frame[i+14] = mac_table[src_port][i*8+:8];
        end

        // ethertype
        frame[20] = ETHERTYPE[15:8];
        frame[21] = ETHERTYPE[7:0];

        // payload
        for (int i = 22; i < fcs_idx; i++) begin
            frame[i] = $urandom();
        end

        // crc
        for (int i = 8; i < fcs_idx; i++) begin
            crc = crc_next(frame[i], crc);
        end
        crc = crc_pass ? ~crc : 32'hDEADBEEF;
        for (int i = 0; i < 4; i++) begin
            frame[i+fcs_idx] = crc[i*8+:8];
        end
    endtask

    task automatic send_nibble(
        input int port,
        input logic [3:0] data,
        input logic er,
        input logic dv
    );
        @(negedge rx_clk[port]);
        rxd[port] = data;
        rx_er[port] = er;
        rx_dv[port] = dv;
        @(posedge rx_clk[port]);
        // wait 3 neg edges for rising edge det and registered outputs
        repeat (3) @(negedge clk);
    endtask

    task automatic send_frame(
        input int src_port,
        input int dst_port,
        input int length,
        input logic phy_er_en,
        input int phy_er_delay,
        input logic crc_pass
    );
        frame_t frame;
        logic phy_er;

        build_frame(length, src_port, dst_port, crc_pass, frame.data);
        frame.length = FRAME_LEN_W'(length + 8);
        frame.port = src_port;
        // make sure to account for all conditions that cause invalid frames
        if (crc_pass && !phy_er_en && length >= MIN_LEN && length <= FRAME_LEN) begin
            exp_frames[dst_port].push_back(frame);
        end
        @(negedge clk);
        $display("RX[%0d] started receiving frame for TX[%0d] at %0t", src_port, dst_port, $time());
        for (int i = 0; i < frame.length; i++) begin
            phy_er = phy_er_en && i - 8 == phy_er_delay;
            send_nibble(src_port, frame.data[i][3:0], phy_er, 1'b1);
            send_nibble(src_port, frame.data[i][7:4], phy_er, 1'b1);
        end
        send_nibble(src_port, 4'h0, 1'b0, 1'b0);
        test_name = "96 bits IFG";
        repeat (960) @(negedge clk); // 96 bits IFG
    endtask

    task automatic send_learning_frame(
        input int port,
        input frame_t frame
    );
        repeat (port) @(negedge rx_clk[port]);
        $display("RX[%0d] started receiving frame for multicast at %0t", port, $time());
        for (int i = 0; i < frame.length; i++) begin
            send_nibble(port, frame.data[i][3:0], 1'b0, 1'b1);
            send_nibble(port, frame.data[i][7:4], 1'b0, 1'b1);
        end
        send_nibble(port, 4'h0, 1'b0, 1'b0);
        repeat (960) @(negedge clk);
    endtask

    task automatic learn_mac_table;
        frame_t [PORT_NO-1:0] frames;
        logic [31:0] crc;

        for (int i = 0; i < PORT_NO; i++) begin
            build_frame(MIN_LEN, i, i, 1'b1, frames[i].data);
            frames[i].length = FRAME_LEN_W'(MIN_LEN + 8);
            frames[i].port = i;

            // dst_mac = multicast (0xFFFFFFFF)
            for (int j = 0; j < 6; j++) begin
                frames[i].data[j+8] = 8'hFF;
            end

            crc = 32'hFFFFFFFF;
            for (int j = 8; j < MIN_LEN + 4; j++) begin
                crc = crc_next(frames[i].data[j], crc);
            end
            crc = ~crc;
            for (int j = 0; j < 4; j++) begin
                frames[i].data[MIN_LEN+4+j] = crc[j*8+:8];
            end

            for (int j = 0; j < PORT_NO; j++) begin
                if (i != j) begin
                    exp_frames[j].push_back(frames[i]);
                end
            end
        end

        fork
            send_learning_frame(0, frames[0]);
            send_learning_frame(1, frames[1]);
            send_learning_frame(2, frames[2]);
            send_learning_frame(3, frames[3]);
        join
    endtask

    task automatic monitor(
        input int port
    );
        int idx = 0;
        logic [FRAME_LEN+7:0][7:0] frame = '0;
        frame_t exp_frame;

        wait (tx_en[port]);
        $display("TX[%0d] started sending frame at %0t", port, $time());

        if (exp_frames[port].size() == 0) begin
            $error("Unexpected TX[%0d] Transmission at %dt", port, $time());
        end

        exp_frame = exp_frames[port][0];
        while (tx_en[port]) begin
            @(negedge tx_clk[port]);
            frame[idx][3:0] = txd[port];
            @(negedge tx_clk[port]);
            frame[idx][7:4] = txd[port];
            idx++;
        end

        if (frame !== exp_frame.data) begin
            $error("Incorrect TX[%0d] frame from RX[%0d] at %0t", port, exp_frame.port, $time());
        end else begin
            $display("Correct TX[%0d] frame from RX[%0d] at %0t", port, exp_frame.port, $time());
        end
        exp_frame = exp_frames[port].pop_front();

    endtask

    task automatic wait_tx;
        while (tx_en !== '0 || exp_frames[0].size() != 0 || exp_frames[1].size() != 0 ||
                exp_frames[2].size() != 0 || exp_frames[3].size() != 0) begin
            @(negedge clk);
        end
    endtask

    initial begin
        for (int i = 0; i < PORT_NO; i++) begin
            rx_clk[i] = 1'b0;
            rxd[i] = 4'h0;
            rx_er[i] = 1'b0;
            rx_dv[i] = 1'b0;
            tx_clk[i] = 1'b0;
        end
        for (int i = 0; i < PORT_NO; i++) begin
            mac_table[i] = 48'hA0 + i * 48'h10;
        end
        test_name = "Reset";
        $display("Test Case: %s", test_name);
        reset_dut();

        // initialize tx port monitors
        fork
            forever monitor(0);
            forever monitor(1);
            forever monitor(2);
            forever monitor(3);
        join_none

        test_name = "MAC Learning";
        $display("Test Case: %s", test_name);
        learn_mac_table();
        wait_tx();

        test_name = "MAC Eviction";
        $display("Test Case: %s", test_name);
        mac_table[0] = 48'hEE;
        send_frame(0, 1, 100, 1'b0, 0, 1'b1);
        wait_tx();

        test_name = "Invalid FCS Error";
        $display("Test Case: %s", test_name);
        send_frame(2, 3, 64, 1'b0, 0, 1'b0);
        wait_tx();

        test_name = "PHY Error";
        $display("Test Case: %s", test_name);
        send_frame(3, 0, 64, 1'b1, 32, 1'b1);
        // will never tx
        repeat(1000) @(negedge clk);

        test_name = "Below Min Length Error";
        $display("Test Case: %s", test_name);
        send_frame(0, 2, 63, 1'b0, 32, 1'b1);
        // ibid
        repeat(1000) @(negedge clk);

        test_name = "Above Max Length Error";
        $display("Test Case: %s", test_name);
        send_frame(1, 2, 1519, 1'b0, 32, 1'b1);
        // ibid
        repeat(1000) @(negedge clk);

        test_name = "Max Length Frame";
        $display("Test Case: %s", test_name);
        send_frame(3, 0, 1518, 1'b0, 32, 1'b1);
        wait_tx();

        test_name = "Sequential Frames";
        $display("Test Case: %s", test_name);
        for (int i = 0; i < 4; i++) begin
            send_frame(0, 1, 64, 1'b0, 0, 1'b1);
        end
        wait_tx();

        $finish;
    end

endmodule
