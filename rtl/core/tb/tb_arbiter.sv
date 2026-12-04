`timescale 1ns / 10ps
module tb_arbiter ();

    import switch_pkg::*;

    localparam time CLK_PERIOD = 10ns;
    localparam time OFFSET_POSEDGE = 1ns;

    logic clk = 1'b0;
    logic n_rst = 1'b1;

    // test signals
    string testname = "startup";
    int testpass = 0;
    int testfail = 0;

    // DUT signals
    logic [PORT_NO-1:0][SRAM_ADDR_W-1:0] rx_addr, tx_addr;
    logic [PORT_NO-1:0][31:0] rx_data, tx_data;
    logic [PORT_NO-1:0][FRAME_NUM_W-1:0] rx_frame, tx_frame;
    logic [PORT_NO-1:0] rx_valid, tx_valid;
    logic [PORT_NO-1:0] rx_ready, tx_ready, tx_done;
    logic [FRAME_NUM-1:0] r_enable, w_enable;
    logic [FRAME_NUM-1:0][SRAM_ADDR_W-1:0] w_addr, r_addr;
    logic [FRAME_NUM-1:0][31:0] r_data, w_data;
    logic [PORT_NO-1:0] saved_ready;

    // DUT
    arbiter dut (.*);

    // clock gen
    always #(CLK_PERIOD / 2) clk = ~clk;

    // reset task
    task automatic reset_dut;
        @(negedge clk);
        n_rst = 1'b0;
        repeat (2) @(negedge clk);
        n_rst = 1'b1;
        @(posedge clk);
    endtask
    // advance to approprate location for writing
    task advance_for_write;
        @(posedge clk);
        #OFFSET_POSEDGE;
    endtask
    // and reading
    task advance_for_read;
        @(negedge clk);
        #(CLK_PERIOD / 2 - OFFSET_POSEDGE);
    endtask

    task print_tb_stats;
        if (testpass + testfail != 0) begin
            $display("=== Testbench finished");
            $display("Test stats: %0d/%0d", testpass, testpass + testfail);
            if (testfail != 0) begin
                $display("(!) FAIL!");
            end else begin
                $display("Success");
            end
        end else begin
            $display("(!) No tests ran");
        end
    endtask

    function automatic void updatetestresults(logic success_case, string fail_message);
        if (success_case) begin
            testpass++;
        end else begin
            $display(fail_message);
            testfail++;
        end
    endfunction

    task automatic clear_all_inputs;
        rx_addr = '0;
        tx_addr = '0;
        rx_data = '0;
        rx_frame = '0;
        tx_frame = '0;
        rx_valid = '0;
        tx_valid = '0;
        r_data = '0;
    endtask

    initial begin
        clear_all_inputs();
        testname = "Reset";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        reset_dut();
        advance_for_read();
        updatetestresults(rx_ready == '0 && tx_ready == '0 && tx_done == '0, "idle bug");
        updatetestresults(r_enable == '0 && w_enable == '0, "idle bug");

        testname = "Basic test: Write from each port";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        for (int i = 0; i < PORT_NO; i++) begin
            advance_for_write();
            rx_valid[i] = 1;
            rx_frame[i] = FRAME_NUM_W'(i % FRAME_NUM);
            rx_addr[i] = SRAM_ADDR_W'(i);
            rx_data[i] = 32'hAA + i;
            advance_for_read();
            updatetestresults(rx_ready == (PORT_NO'(1) << i), "Wrong port ");
            updatetestresults(w_enable == (FRAME_NUM'(1) << (i % FRAME_NUM)), "Wrong fframe");
            updatetestresults(w_addr[i % FRAME_NUM] == SRAM_ADDR_W'(i), "Wrong write address");
            updatetestresults(w_data[i % FRAME_NUM] == 32'hAA + i, "Wrong write data");
            advance_for_write();
            rx_valid[i] = 0; // reset back to 0
        end

        testname = "Basic test: Read from each port";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        for (int i = 0; i < FRAME_NUM; i++) begin
            advance_for_write();
            tx_valid[i] = 1;
            tx_frame[i] = FRAME_NUM_W'(i);
            tx_addr[i] = SRAM_ADDR_W'(i);
            r_data[i] = 32'hAA + i;
            advance_for_read();
            // casting is aids, but will work because it's a constant (or guaranteed to be positive)
            updatetestresults(tx_ready == (PORT_NO'(1) << i), "Wrong port");
            updatetestresults(r_enable == (FRAME_NUM'(1) << i), "Wrong frame");
            updatetestresults(r_addr[i] == SRAM_ADDR_W'(i), "Wrong read address");
            advance_for_write();
            tx_valid[i] = 0;
            advance_for_read();
            updatetestresults(tx_done == (PORT_NO'(1) << i), "Wrong port finishreading");
            updatetestresults(tx_data[i] == 32'hAA + i, "Wrong read data");
        end

        testname = "Basic test: All ports read the same frame";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        advance_for_write();
        tx_valid = '1; // all valid
        tx_frame = '0;
        tx_addr = '0;
        r_data[0] = 32'h1923;
        for (int i = 0; i < PORT_NO; i++) begin
            advance_for_read();
            saved_ready = tx_ready;
            updatetestresults($onehot(tx_ready), "onehot invlaid");
            updatetestresults((tx_ready & tx_valid) == tx_ready, "port without a request was served");
            advance_for_write();
            tx_valid &= ~saved_ready;
            updatetestresults(tx_done == saved_ready, "Wrong port finished");
            for (int port = 0; port < PORT_NO; port++) begin
                if (saved_ready[port]) begin
                    updatetestresults(tx_data[port] == 32'h1923, "wrong data");
                end
            end
        end

        // finish
        print_tb_stats();
        @(negedge clk);
        $finish;
    end

endmodule
