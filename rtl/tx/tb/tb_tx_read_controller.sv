`timescale 1ns / 10ps

module tb_tx_read_controller ();
    import switch_pkg::*;
    parameter int FRAME_W = FRAME_NUM_W;
    parameter int LEN_W = FRAME_LEN_W;
    parameter int ADDR_W = FRAME_LEN_W;
    localparam time CLK_PERIOD = 10ns;

    string test_name = "Instantiate DUT";
    logic clk = 1'b0;
    logic n_rst = 1'b1;

    // Descriptor FIFO
    logic fifo_empty; //Input 
    logic [FRAME_W-1:0] fifo_frame; //Input
    logic [LEN_W-1:0] fifo_length; //Input
    logic fifo_pop; //Output

    // Memory Arbiter
    logic r_valid; //Output
    logic r_ready, r_done; //Input
    logic [FRAME_W-1:0] r_frame; //Output
    logic [ADDR_W-1:0] r_addr; //Output
    logic [31:0] r_data; //Input

    // TX Controller
    logic [7:0] tx_byte; //Output
    logic tx_valid; //Output
    logic tx_ready; //Input

    // Frame Control
    logic frame_start; //Output
    logic frame_buffer_ready; //Output
    logic frame_data_done; //Output
    logic [FRAME_W-1:0] frame_num; //Output
    logic [LEN_W-1:0] frame_len; //Output
    logic tx_frame_complete; //Input

    always #(CLK_PERIOD / 2) clk = ~clk;

    tx_read_controller dut (
        .clk(clk), .n_rst(n_rst),
        .fifo_empty(fifo_empty), .fifo_frame(fifo_frame), .fifo_length(fifo_length), .fifo_pop(fifo_pop),
        .r_valid(r_valid), .r_ready(r_ready), .r_done(r_done), .r_frame(r_frame), .r_addr(r_addr), .r_data(r_data),
        .tx_byte(tx_byte), .tx_valid(tx_valid), .tx_ready(tx_ready),
        .frame_start(frame_start), .frame_buffer_ready(frame_buffer_ready), .frame_data_done(frame_data_done),
        .frame_num(frame_num), .frame_len(frame_len), .tx_frame_complete(tx_frame_complete)
    );

    task automatic reset_dut;
        @(negedge clk);
        n_rst = 1'b0;
        repeat (2) @(negedge clk);
        n_rst = 1'b1;
        repeat (2) @(negedge clk);
    endtask

    task automatic send_descriptor(
        input logic [FRAME_W-1:0] frame,
        input logic [LEN_W-1:0] length
        );
        @(negedge clk);
        fifo_frame = frame;
        fifo_length = length;
        fifo_empty = 1'b0;

        // Simulates a FIFO holding the descriptor until the DUT pops it.
        do begin
            @(posedge clk);
        end while (!fifo_pop); // Wait for fifo_pop to be asserted by the DUT.

        @(negedge clk);
        fifo_empty = 1'b1;

    endtask

    task automatic return_word(
        input logic [ADDR_W-1:0] expected_addr,
        input logic [FRAME_W-1:0] expected_frame,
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

    task finish_frame();
        @(negedge clk);
        tx_ready = 1'b1;
        // Once frame_data_done is asserted, the DUT has finished sending all bytes for the current frame.
        @(posedge frame_data_done);
        @(negedge clk);
        // Deassert tx_ready to simulate the TX controller being unable to accept more bytes.
        tx_ready = 1'b0;
        // Assert tx_frame_complete to indicate that the frame has been fully transmitted.
        tx_frame_complete = 1'b1;
        @(negedge clk);
        tx_frame_complete = 1'b0;
    endtask

    always @(posedge clk) begin
        if (n_rst && r_done) begin
            $display("Memory Word Received: %08h", r_data);
        end
    end

    always @(posedge clk) begin
            if (n_rst && tx_valid && tx_ready)
                $display("[%0t] TX Byte: %02h", $time, tx_byte);
    end

    initial begin 
        // Initialize Inputs
        fifo_empty = 1'b1;
        fifo_frame = '0;
        fifo_length = '0;

        r_ready = 1'b0;
        r_done = 1'b0;
        r_data = '0;

        tx_ready = 1'b0; // Required to be 1 to consume a byte.
        tx_frame_complete = 1'b0;

        reset_dut();

        // Test 1: Send a single descriptor and return a single word.
        test_name = "Test 1: Single Descriptor, Single Word";
        send_descriptor(FRAME_W'(1), LEN_W'(8)); // Frame 1, length 8 bytes
        return_word(ADDR_W'(0), FRAME_W'(1), 32'hDEADBEEF); // Return 8 bytes of data
        finish_frame();

        // Test 2: Send a single descriptor and return multiple words.
        test_name = "Test 2: Multiple Words";
        send_descriptor(FRAME_W'(2), LEN_W'(16));
        // Allow the Read Controller to consume buffered bytes.
        @(negedge clk);
        tx_ready = 1'b1;

        return_word(ADDR_W'(0), FRAME_W'(2), 32'hABCDEF12);
        return_word(ADDR_W'(1), FRAME_W'(2), 32'h34567890);
        return_word(ADDR_W'(2), FRAME_W'(2), 32'hDEADC0DE);
        finish_frame();

        // Test 3: Memory Delay
        test_name = "Test 3: Memory Delay";
        send_descriptor(FRAME_W'(3), LEN_W'(8));
        repeat (5) @(negedge clk); // Simulate a delay before returning the word.
        return_word(ADDR_W'(0), FRAME_W'(3), 32'hCAFEBABE);
        finish_frame();

        // Test 4: Backpressure from TX Transmitter
        test_name = "Test 4: Backpressure from TX Transmitter";
        send_descriptor(FRAME_W'(4), LEN_W'(8));
        return_word(ADDR_W'(0), FRAME_W'(4), 32'hFEEDFACE);
        repeat (3) @(negedge clk); // Simulate backpressure by not asserting tx_ready immediately.
        finish_frame();

        // Test 5: Buffer Full
        test_name = "Test 5: Buffer Full";
        send_descriptor(FRAME_W'(5), LEN_W'(16)); // 16 - 4 bytes total, 4 bytes per word, therefore 3 words.
        return_word(ADDR_W'(0), FRAME_W'(5), 32'h44332211);
        return_word(ADDR_W'(1), FRAME_W'(5), 32'h88776655);
        repeat (3) @(negedge clk); // Check buffer full condition.
        tx_ready = 1'b1; // Allow the DUT to consume bytes.
        return_word(ADDR_W'(2), FRAME_W'(5), 32'hAABBCCDD);
        finish_frame();

        // Test 6: Odd Length Frame
        test_name = "Test 6: Odd Length Frame";
        send_descriptor(FRAME_W'(6), LEN_W'(11)); // 11 - 4 bytes total, 4 bytes per word, therefore 2 words, with 3 bytes in the last word.
        return_word(ADDR_W'(0), FRAME_W'(6), 32'h44332211);
        return_word(ADDR_W'(1), FRAME_W'(6), 32'h88776655); // 88 should be ignored in serial, last byte is 77.
        finish_frame();

        $finish;
    end

    initial begin
        #100000;  // 100,000 ns = 100 us
        $display("TESTBENCH TIMEOUT: Test '%s' stalled", test_name);
    end

endmodule