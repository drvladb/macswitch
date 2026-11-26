module tb_rx_controller ();

    import switch_pkg::*;

    localparam time CLK_PERIOD = 10ns;

    logic clk = 1'b0;
    logic n_rst = 1'b1;

    logic [7:0] rx_byte;
    logic byte_valid, frame_start, frame_end, phy_er;
    // arbiter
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
    // crc
    logic [31:0] crc_i;
    logic crc_init, crc_en;

    rx_controller DUT (.*);

    always #(CLK_PERIOD / 2) clk = ~clk;

    task automatic reset_dut;
        @(negedge clk);
        n_rst = 1'b0;
        repeat (2) @(negedge clk);
        n_rst = 1'b1;
        @(posedge clk);
    endtask

    initial begin
        reset_dut();

        $finish;
    end

endmodule

