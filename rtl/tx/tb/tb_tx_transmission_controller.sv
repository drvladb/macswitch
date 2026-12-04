`timescale 1ns / 10ps

module tb_tx_transmission_controller ();
    import switch_pkg::*;
    parameter int FRAME_W = FRAME_NUM_W;
    parameter int LEN_W = FRAME_LEN_W;
    localparam time CLK_PERIOD = 10ns;
    parameter int DIV = 40;

    string test_name = "Instantiate DUT";
    logic tx_clk = 1'b0;
    logic clk = 1'b0;
    logic n_rst = 1'b1;

    // TX Read Controller
    logic frame_start; // Input
    logic [FRAME_W-1:0] frame_num; // Input
    logic [LEN_W-1:0] frame_len; // Input
    logic [7:0] tx_byte; // Input
    logic tx_valid; // Input
    logic tx_ready; // Output
    logic frame_data_done; // Input
    logic tx_frame_complete; // Output

    // CRC-32 (8 clock cycles / byte)
    logic crc_init, crc_en; // Output
    logic [7:0] crc_data_i; // Output
    logic crc_done; // Input
    logic [31:0] crc_out; // Input

    // TX PHY Interface
    logic [7:0] phy_byte; // Output
    logic phy_valid, phy_last; // Output
    logic phy_ready, phy_frame_done, tx_underrun; // Input

    // Router and configuration
    logic tx_done, tx_drop; // Output
    logic [FRAME_W-1:0] tx_done_frame; // Output

    always #(CLK_PERIOD / 2) clk = ~clk;
    always begin
        repeat (DIV / 2) @(negedge clk);
        tx_clk <= ~tx_clk;
    end

    tx_transmission_controller dut (
        .clk(clk), .n_rst(n_rst),
        .frame_start(frame_start), .frame_num(frame_num), .frame_len(frame_len),
        .tx_byte(tx_byte), .tx_valid(tx_valid), .tx_ready(tx_ready),
        .frame_data_done(frame_data_done), .tx_frame_complete(tx_frame_complete),
        .crc_init(crc_init), .crc_en(crc_en), .crc_data_i(crc_data_i),
        .crc_done(crc_done), .crc_out(crc_out),
        .phy_byte(phy_byte), .phy_valid(phy_valid), .phy_last(phy_last),
        .phy_ready(phy_ready), .phy_frame_done(phy_frame_done), .tx_underrun(tx_underrun),
        .tx_done(tx_done), .tx_drop(tx_drop), .tx_done_frame(tx_done_frame)
    );

    task automatic reset_dut;
        @(negedge clk);
        n_rst = 1'b0;
        repeat (2) @(negedge clk);
        n_rst = 1'b1;
        repeat (2) @(negedge clk);
    endtask

     logic [7:0] data [0:FRAME_LEN-1]; // Data bus for testing.

    task automatic init_data(input int length);
        for (int i = 0; i < length - 4; i++)
            data[i] = 8'(i);
    endtask

    task automatic send_frame(
        input logic [FRAME_W-1:0] frame,
        input logic [LEN_W-1:0] length
        );
        int data_bytes = int'(length) - 4;
        
        @(negedge clk);
        frame_start = 1'b1; // Indicate new frame from memory.
        frame_num = frame;
        frame_len = length;
        @(negedge clk);
        frame_start = 0;

        // Simulate read controller spitting bytes from memory.
        for (int i = 0; i < data_bytes; i++) begin
            tx_byte = data[i];
            tx_valid = 1'b1;

            do begin
                @(posedge clk);
            end while (!(tx_valid && tx_ready));


            @(negedge clk);
            tx_valid = 1'b0;
        end

        frame_data_done = 1'b1;
        @(negedge clk);
        frame_data_done = 1'b0;
    endtask

    always @(posedge clk) begin
        if (n_rst && tx_valid && tx_ready) begin
            $display("[%0t] DATA BYTE: %02h", $time, tx_byte);
        end
        if (n_rst && phy_valid && phy_ready) begin
            $display("[%0t] PHY BYTE: %02h LAST: %b", $time, phy_byte, phy_last);
        end
    end

    task automatic crc_completion(input logic [31:0] crc);
        @(negedge clk);
        crc_done = 1'b1;
        crc_out = crc;
        @(negedge clk);
        crc_done = 1'b0;
        crc_out = 32'h00000000;
    endtask

    task automatic frame_completion(input int num);
        time start;
        time finish;
        // Waits for all data to finish transmitting.
        @(posedge tx_done);
        start = $time;
        if (tx_done_frame !== FRAME_W'(num))
            $display("Incorrect completed frame number, expected %0d got %0d", num, tx_done_frame);
        // Completes and checks how long IFG is.
        @(posedge tx_frame_complete);
        finish = $time;
        $display("IFG duration: %0t", finish - start);

    endtask

    logic [7:0] accepted_byte; // Indicates the byte the phy took.
    logic accepted_last; // "Last" flag for Phy to output frame_done.

    initial begin
        phy_ready      = 1'b0;
        phy_frame_done = 1'b0;
        tx_underrun    = 1'b0;

        forever begin
            // Ready to accept a byte
            @(negedge clk);
            while (!phy_valid)
                @(negedge clk);
            
            phy_ready = 1'b1;

            @(posedge clk);
            accepted_byte = phy_byte;
            accepted_last = phy_last;

            @(negedge clk);
            phy_ready = 1'b0;

            // Simulate two PHY clock cycles per byte
            repeat (2) @(posedge tx_clk);

            if (accepted_last) begin
                @(negedge clk);
                phy_frame_done = 1'b1;

                @(negedge clk);
                phy_frame_done = 1'b0;
            end
        end
    end

    initial begin  
        frame_start = 0;
        frame_num = '0;
        frame_len = '0;
        tx_byte = '0;
        tx_valid = '0;
        frame_data_done = '0;
        crc_done = '0;
        crc_out = '0;

        reset_dut();
        
        

        // Test 1: Standard Frame
        init_data(64);
        test_name = "Standard Frame, length 64 including FCS";
        // Send frame data
        send_frame(FRAME_W'(1), LEN_W'(64));
        // Data complete, send CRC
        crc_completion(32'h12345678);
        // CRC complete, finish frame
        frame_completion(1);

        // Test 2: Consecutive Frame
        init_data(124);
        test_name = "Consecutive Frame, length 124 including FCS";
        // Send frame data
        send_frame(FRAME_W'(2), LEN_W'(124));
        // Data complete, send CRC
        crc_completion(32'hDEEEEEED);
        // CRC complete, finish frame
        frame_completion(2);

        // Test 3: New Frame during Frame
        init_data(36);
        test_name = "Consecutive Frame, length 36 including FCS";
        // Send frame data
        send_frame(FRAME_W'(3), LEN_W'(36));
        // Data complete, send CRC
        // nuh uh we're gonna send another frame and try to pulse it;
        frame_start = 1'b1; // Indicate new frame from memory.
        @(posedge clk);
        frame_start = 1'b0; // Nothingburger should have happened.
        crc_completion(32'hDEEEEEED);
        // CRC complete, finish frame
        frame_completion(3);

        $finish;
    end



endmodule