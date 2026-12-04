`timescale 1ns / 10ps

module tb_tx_top ();
    import switch_pkg::*;
    localparam time CLK_PERIOD = 10ns;
    string test_name = "Instantiate DUT";
    logic clk = 1'b0;
    logic n_rst = 1'b1;
    logic tx_clk = 1'b0;
    
    // TX Phy Signals (All Outputs)
    logic [3:0] txd;
    logic tx_en, tx_er;

    // FIFO Signals 
    logic write_fifo; // Input
    logic [FRAME_NUM_W-1:0] write_frame_num; // Input
    logic [FRAME_LEN_W-1:0] write_frame_len; // Input
    logic fifo_full; // Output

    // Memory/Arbiter Signals
    logic r_valid; // Output
    logic r_ready, r_done; // Input
    logic [FRAME_NUM_W-1:0] r_frame; // Output
    logic [SRAM_ADDR_W-1:0] r_addr; // Output
    logic [31:0] r_data; // Input
    
    // Core Signals
    logic tx_done; // Output
    logic [FRAME_NUM_W-1:0] tx_done_frame; // Output

    logic [31:0] crc_reg;

    always #(CLK_PERIOD / 2) clk = ~clk;
    localparam int DIV = 40;
    always begin
        repeat (DIV / 2) @(negedge clk);
        tx_clk <= ~tx_clk;
    end

    tx_top dut (
        // Clock and Reset
        .clk(clk),
        .n_rst(n_rst),
        .tx_clk(tx_clk),

        // TX PHY Outputs
        .txd(txd),
        .tx_en(tx_en),
        .tx_er(tx_er),

        // Descriptor FIFO
        .write_fifo(write_fifo),
        .write_frame_num(write_frame_num),
        .write_frame_len(write_frame_len),
        .fifo_full(fifo_full),

        // Memory Arbiter
        .r_valid(r_valid),
        .r_ready(r_ready),
        .r_done(r_done),
        .r_frame(r_frame),
        .r_addr(r_addr),
        .r_data(r_data),

        // Transmission Completion
        .tx_done(tx_done),
        .tx_done_frame(tx_done_frame)
    );

    task automatic return_word(
        input logic [SRAM_ADDR_W-1:0] expected_addr,
        input logic [FRAME_NUM_W-1:0] expected_frame,
        input logic [31:0] word // 4 bytes of data to return
        );
        // Wait until DUT requests memory through r_valid.
        do begin
            @(negedge clk);
        end while (!r_valid); 

        // Check that the address and frame number match the expected values.    
        if (r_addr !== expected_addr)
            $display("Wrong address: expected %0d, got %0d", expected_addr, r_addr);
        if (r_frame !== expected_frame)
            $display("Wrong frame index: expected %0d, got %0d", expected_frame, r_frame);

        r_ready = 1'b1; // Indicate that the memory is ready to return data.
        @(posedge clk);
        // Return memory data on following cycle.
        @(negedge clk);
        r_ready = 1'b0;
        r_data = word;
        r_done = 1'b1;
        @(posedge clk);
        // DUT captures r_data while r_done is high.
        @(negedge clk);
        r_done = 1'b0;
    endtask
    
    task automatic send_descriptor(
        input logic [FRAME_NUM_W-1:0] frame,
        input logic [FRAME_LEN_W-1:0] length
    );
        // Wait until FIFO has space.
        do begin
            @(negedge clk);
        end while (fifo_full !== 1'b0);

        write_frame_num = frame;
        write_frame_len = length;
        write_fifo = 1'b1;
        @(posedge clk);
        @(negedge clk);
        write_fifo = 1'b0;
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

    task automatic reset_dut;
        n_rst = 1'b0;
        repeat (2) @(negedge clk);
        n_rst = 1'b1;
        repeat (2) @(negedge clk);
    endtask


    initial begin
        write_fifo = 1'b0;
        write_frame_num = '0;
        write_frame_len = '0;
        r_ready = 1'b0;
        r_done = 1'b0;
        r_data = '0;
        reset_dut();

        // Test 1: Single Frame
        test_name = "Test 1: Single Frame";
        crc_reg = 32'hFFFFFFFF;
        send_descriptor(FRAME_NUM_W'(1), FRAME_LEN_W'(64)); // Send a 64-byte frame, requests 60 bytes.
        for (int w = 0; w < 15; w++) begin // 1 word is 4 bytes, therefore should return 15 words. Each word contains the byte it should be transmitting.
            return_word(
                SRAM_ADDR_W'(w),
                FRAME_NUM_W'(1),
                {8'(4*w + 3), 8'(4*w + 2), 8'(4*w + 1), 8'(4*w)}
            );
            for (int k = 0; k <= 3; k++)
                crc_reg = crc_next({8'((4*w) + k)}, crc_reg);
        end

        // Wait until entire frame is transmitted
        @(posedge tx_done);

        if (tx_done_frame !== FRAME_NUM_W'(1))
            $fatal(1, "Incorrect completed frame");

        $display("Frame 1 completed!");
        $display("CRC is %h", ~crc_reg);

        test_name = "Test 2: Same Frame";
        crc_reg = 32'hFFFFFFFF;
        send_descriptor(FRAME_NUM_W'(2), FRAME_LEN_W'(64)); // Send a 64-byte frame, requests 60 bytes.
        for (int w = 0; w < 15; w++) begin // 1 word is 4 bytes, therefore should return 15 words. Each word contains the byte it should be transmitting.
            return_word(
                SRAM_ADDR_W'(w),
                FRAME_NUM_W'(2),
                {8'(4*w + 3), 8'(4*w + 2), 8'(4*w + 1), 8'(4*w)}
            );
            for (int k = 0; k <= 3; k++)
                crc_reg = crc_next({8'((4*w) + k)}, crc_reg);
        end

        // Wait until entire frame is transmitted
        @(posedge tx_done);

        if (tx_done_frame !== FRAME_NUM_W'(2))
            $fatal(1, "Incorrect completed frame");

        $display("Frame 1 completed!");
        $display("CRC is %h", ~crc_reg);

        $finish;
    end



endmodule;










































