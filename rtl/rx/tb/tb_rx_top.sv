`timescale 1ns / 10ps

module tb_rx_top ();

    import switch_pkg::*;

    localparam time CLK_PERIOD = 10ns;
    localparam time MODEL_DELAY = 1ns;
    localparam int DIV = 40;
    string test_name;

    int alloc_delay, alloc_cur_delay;
    logic alloc_fail;
    int w_delay, w_cur_delay;
    logic exp_frame_er;
    logic [FRAME_NUM_W-1:0] exp_frame_num;
    logic [FRAME_LEN_W-1:0] exp_frame_len;
    logic [47:0] exp_dst_mac, exp_src_mac;
    logic [31:0] crc_reg;

    logic clk = 1'b0;
    logic n_rst = 1'b1;

    // rx phy interface
    logic rx_clk = 1'b0;
    logic [3:0] rxd;
    logic rx_er, rx_dv;
    // memory
    logic w_ready, w_valid;
    logic [FRAME_NUM_W-1:0] w_frame;
    logic [FRAME_LEN_W-1:0] w_addr;
    logic [31:0] w_data;
    // allocator
    logic alloc_ready, alloc_done, alloc_er;
    logic [FRAME_NUM_W-1:0] alloc_frame_num;
    logic alloc_valid;
    // switch core
    logic frame_done, frame_er;
    logic [FRAME_NUM_W-1:0] frame_num;
    logic [FRAME_LEN_W-1:0] frame_len;
    logic [47:0] src_mac, dst_mac;

    rx_top DUT (.*);

    always #(CLK_PERIOD / 2) clk = ~clk;

    always begin
        repeat (DIV / 2) @(negedge clk);
        rx_clk <= ~rx_clk;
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

    task automatic send_nibble(
        input logic [3:0] data,
        input logic er,
        input logic dv
    );
        @(negedge rx_clk);
        rxd = data;
        rx_er = er;
        rx_dv = dv;
        @(posedge rx_clk);
        // wait 3 neg edges for rising edge det and registered outputs
        repeat (3) @(negedge clk);
    endtask

    task automatic send_frame(
        input int length,
        input logic phy_er_en,
        input int phy_er_delay,
        input logic crc_pass
    );
        crc_reg = 32'hFFFFFFFF;
        @(negedge clk);
        send_nibble(4'h5, 1'b0, 1'b1);
        send_nibble(4'hD, 1'b0, 1'b1);
        for (int i = 0; i < length - 4; i++) begin
            logic phy_er = phy_er_en & i == phy_er_delay;
            if (i < 6) begin
                send_nibble(exp_dst_mac[i*8+:4], phy_er, 1'b1);
                send_nibble(exp_dst_mac[i*8+4+:4], phy_er, 1'b1);
                crc_reg = crc_next(exp_dst_mac[i*8+:8], crc_reg);
            end else if (i < 12) begin
                send_nibble(exp_src_mac[(i-6)*8+:4], phy_er, 1'b1);
                send_nibble(exp_src_mac[(i-6)*8+4+:4], phy_er, 1'b1);
                crc_reg = crc_next(exp_src_mac[(i-6)*8+:8], crc_reg);
            end else begin
                logic [7:0] next_byte = $urandom();
                send_nibble(next_byte[3:0], phy_er, 1'b1);
                send_nibble(next_byte[7:4], phy_er, 1'b1);
                crc_reg = crc_next(next_byte, crc_reg);
            end
        end
        crc_reg = crc_pass ? ~crc_reg : 32'hDEADBEEF;
        for (int i = 0; i < 8; i++) begin
            send_nibble(crc_reg[i*4+:4], 1'b0, 1'b1);
        end
        send_nibble(4'h0, 1'b0, 1'b0);
        @(negedge clk);
        test_name = "96 bits IFG";
        repeat (960) @(negedge clk); // 96 bits IFG
    endtask

    task automatic check_frame;
        if (frame_er !== exp_frame_er)
            $error("frame_er: expected %b, got %b", exp_frame_er, frame_er);
        if (frame_num !== exp_frame_num)
            $error("frame_num: expected %b, got %b", exp_frame_num, frame_num);
        if (frame_len !== exp_frame_len)
            $error("frame_len: expected %b, got %b", exp_frame_len, frame_len);
        if (!exp_frame_er && src_mac !== exp_src_mac)
            $error("src_mac: expected %b, got %b", exp_src_mac, src_mac);
        if (!exp_frame_er && dst_mac !== exp_dst_mac)
            $error("dst_mac: expected %b, got %b", exp_dst_mac, dst_mac);
    endtask

    always_ff @(posedge clk or negedge n_rst) begin // allocation model
        if (!n_rst) begin
            alloc_ready <= 1'b0;
            alloc_cur_delay <= 0;
            alloc_done <= 1'b0;
            alloc_er <= 1'b0;
            alloc_frame_num <= '0;
        end else begin
            alloc_done <= #(MODEL_DELAY) 1'b0;
            if (alloc_valid && alloc_ready) begin // handshake
                alloc_ready <= #(MODEL_DELAY) 1'b0;
                alloc_cur_delay <= 0;
                alloc_done <= #(MODEL_DELAY) 1'b1;
                alloc_er <= #(MODEL_DELAY) alloc_fail;
                alloc_frame_num <= #(MODEL_DELAY) alloc_fail ? '0 : '1;
            end else if (alloc_cur_delay != 0) begin // allocation queued
                alloc_cur_delay <= alloc_cur_delay - 1;
                if (alloc_cur_delay == 1) begin
                    alloc_ready <= #(MODEL_DELAY) 1'b1;
                end
            end else if (alloc_valid && !alloc_ready) begin // queue allocation
                alloc_cur_delay <= alloc_delay;
                if (alloc_delay == 0) begin
                    alloc_ready <= #(MODEL_DELAY) 1'b1;
                end
            end
        end
    end

    always_ff @(posedge clk or negedge n_rst) begin // memory model
        if (!n_rst) begin
            w_ready <= 1'b0;
            w_cur_delay <= 0;
        end else begin
            if (w_valid && w_ready) begin // handshake
                w_ready <= #(MODEL_DELAY) 1'b0;
                w_cur_delay <= 0;
            end else if (w_cur_delay != 0) begin // write queued
                w_cur_delay <= w_cur_delay - 1;
                if (w_cur_delay == 1) begin
                    w_ready <= #(MODEL_DELAY) 1'b1;
                end
            end else if (w_valid && !w_ready) begin // queue write
                w_cur_delay <= w_delay;
                if (w_delay == 0) begin
                    w_ready <= #(MODEL_DELAY) 1'b1;
                end
            end
        end
    end

    always_ff @(posedge clk) begin // output checking
        if (frame_done) begin
            check_frame();
        end
    end

    initial begin
        rxd = 4'h0;
        rx_er = 1'b0;
        rx_dv = 1'b0;

        test_name = "Reset";
        reset_dut();
        exp_src_mac = 48'hAABBCCDDEEFF;
        exp_dst_mac = 48'hFFEEDDCCBBAA;

        test_name = "PHY Error";
        exp_frame_er = 1'b1;
        exp_frame_num = '1;
        exp_frame_len = 'd64;
        alloc_delay = 10;
        alloc_fail = 1'b0;
        w_delay = 10;
        send_frame(exp_frame_len, 1'b1, 32, 1'b1);

        test_name = "Min Length Error";
        exp_frame_er = 1'b1;
        exp_frame_num = '1;
        exp_frame_len = 'd10;
        alloc_delay = 10;
        alloc_fail = 1'b0;
        w_delay = 10;
        send_frame(exp_frame_len, 1'b0, 0, 1'b1);

        test_name = "Max Length Error";
        exp_frame_er = 1'b1;
        exp_frame_num = '1;
        exp_frame_len = 'd1600;
        alloc_delay = 10;
        alloc_fail = 1'b0;
        w_delay = 10;
        send_frame(exp_frame_len, 1'b0, 0, 1'b1);

        test_name = "Invalid FCS";
        exp_frame_er = 1'b1;
        exp_frame_num = '1;
        exp_frame_len = 'd64;
        alloc_delay = 10;
        alloc_fail = 1'b0;
        w_delay = 10;
        send_frame(exp_frame_len, 1'b0, 0, 1'b0);

        test_name = "Allocation Failure";
        exp_frame_er = 1'b1;
        exp_frame_num = '0;
        exp_frame_len = 'd64;
        alloc_delay = 10;
        alloc_fail = 1'b1;
        w_delay = 10;
        send_frame(exp_frame_len, 1'b0, 0, 1'b1);

        test_name = "Allocation Handshake Error";
        exp_frame_er = 1'b1;
        exp_frame_num = '1;
        exp_frame_len = 'd64;
        alloc_delay = 350;
        alloc_fail = 1'b0;
        w_delay = 10;
        send_frame(exp_frame_len, 1'b0, 0, 1'b1);

        test_name = "Memory Handshake Error";
        exp_frame_er = 1'b1;
        exp_frame_num = '1;
        exp_frame_len = 'd64;
        alloc_delay = 10;
        alloc_fail = 1'b0;
        w_delay = 350;
        send_frame(exp_frame_len, 1'b0, 0, 1'b1);

        test_name = "Correct Frame - 64";
        exp_frame_er = 1'b0;
        exp_frame_num = '1;
        exp_frame_len = 'd64;
        alloc_delay = 10;
        alloc_fail = 1'b0;
        w_delay = 10;
        send_frame(exp_frame_len, 1'b0, 0, 1'b1);

        test_name = "Correct Frame - 65";
        exp_frame_er = 1'b0;
        exp_frame_num = '1;
        exp_frame_len = 'd65;
        alloc_delay = 40;
        alloc_fail = 1'b0;
        w_delay = 60;
        send_frame(exp_frame_len, 1'b0, 0, 1'b1);

        test_name = "Correct Frame - 66";
        exp_frame_er = 1'b0;
        exp_frame_num = '1;
        exp_frame_len = 'd66;
        alloc_delay = 0;
        alloc_fail = 1'b0;
        w_delay = 0;
        send_frame(exp_frame_len, 1'b0, 0, 1'b1);

        test_name = "Correct Frame - 67";
        exp_frame_er = 1'b0;
        exp_frame_num = '1;
        exp_frame_len = 'd67;
        alloc_delay = 80;
        alloc_fail = 1'b0;
        w_delay = 10;
        send_frame(exp_frame_len, 1'b0, 0, 1'b1);

        repeat (10) @(negedge clk);

        $finish;
    end

endmodule

