`timescale 1ns / 10ps
module tb_router ();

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
    logic cache_done, cache_hit;
    logic [PORT_NO_W-1:0] dest_port;
    logic [PORT_NO_W:0] grant;
    logic [FRAME_NUM_W-1:0] rx_frame_num;
    logic [FRAME_LEN_W-1:0] frame_len;
    logic [PORT_NO-1:0][FRAME_NUM_W-1:0] done_frame_num;
    logic [PORT_NO-1:0] tx_done, fifo_full;
    logic [PORT_NO-1:0] write_fifo;
    logic [PORT_NO-1:0][FRAME_NUM_W-1:0] write_frame_num;
    logic [PORT_NO-1:0][FRAME_LEN_W-1:0] write_frame_len;
    logic [FRAME_NUM-1:0] dealloc_k;

    // DUT
    router dut (.*);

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
        cache_done = 0;
        cache_hit = 0;
        dest_port = '0;
        grant = '0;
        rx_frame_num = '0;
        frame_len = '0;
        done_frame_num = '0;
        tx_done = '0;
        fifo_full = '0;
    endtask

    task automatic route_frame (
        input logic [PORT_NO_W-1:0] port,
        input logic [FRAME_NUM_W-1:0] frame,
        input logic [FRAME_LEN_W-1:0] len,
        input logic known_mac,
        input logic [PORT_NO_W-1:0] destination_port
    );
        // 3 stage (write, write, write)
        advance_for_write();
        grant = {port, 1'b1};
        rx_frame_num = frame;
        frame_len = len;

        advance_for_write();
        grant = '0;
        cache_done = 1;
        cache_hit = known_mac;
        dest_port = destination_port;

        advance_for_write();
        cache_done = 0;
        cache_hit = 0;
        rx_frame_num = '0;
        frame_len = '0;
    endtask

    // report that a tx has finished transmitting (1 cycle pluse only)
    task automatic report_tx_done (
        input logic [PORT_NO_W-1:0] port,
        input logic [FRAME_NUM_W-1:0] frame
    );
        advance_for_write();
        tx_done[port] = 1;
        done_frame_num[port] = frame;
        advance_for_write();

        tx_done[port] = 0;
        done_frame_num[port] = '0;
    endtask

    // function to validate flooding
    function automatic void validate_flooding (
        input int source_port,
        input logic [FRAME_NUM_W-1:0] frame,
        input logic [FRAME_LEN_W-1:0] len
    );
        for (int i = 0; i < PORT_NO; i++) begin
            if (i == source_port) begin
                // origin port, should have no tx output
                updatetestresults(!write_fifo[i], $sformatf("Self port %0d  written (bad)", i));
            end else begin
                // not origin port
                updatetestresults(write_fifo[i], $sformatf("Should flood %0d excluded", i));
                updatetestresults(write_frame_len[i] == len, $sformatf("Frame len for port %0d should be %0d (found %0d)", i, len, write_frame_len[i]));
                updatetestresults(write_frame_num[i] == frame, $sformatf("Frame num for port %0d should be %0d (found %0d)", i, len, write_frame_num[i]));
            end
        end
    endfunction

    initial begin
        clear_all_inputs();
        testname = "Reset";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        reset_dut();
        advance_for_read();
        updatetestresults(write_fifo == '0, "Router should be idle");
        updatetestresults(dealloc_k == '0, "No frames should be deallocated");

        testname = "Basic test: Known MAC routing";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        route_frame('d0, 'd0, 'd123, 1, 'd1);
        advance_for_read();
        for (int i = 0; i < PORT_NO; i++) begin
            updatetestresults(write_fifo[i] == (i == 1), $sformatf("Only port 1 should be written to (port %0d)", i));
        end
        updatetestresults(write_frame_num[1] == 'd0, "Wrong frame sent to port 1");
        updatetestresults(write_frame_len[1] == 'd123, "Wrong frame len sent to port 1");
        updatetestresults(dealloc_k == '0, "Frame was deallocated before tx finished");
        report_tx_done('d1, 'd0);
        advance_for_read();
        updatetestresults(dealloc_k == 'd1, "Frame was not deallocated after tx finished");

        testname = "Basic test: Unknown MAC routing";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        route_frame('d0, 'd0, 'd64, 0, 'd0);
        advance_for_read();
        validate_flooding(0, 'd0, 'd64);
        updatetestresults(dealloc_k == '0, "Flooded frame was deallocated before tx finished");
        for (int i = 1; i < PORT_NO; i++) begin
            report_tx_done(i[PORT_NO_W-1:0], 'd0);
            advance_for_read();
            updatetestresults(dealloc_k == FRAME_NUM'(i == PORT_NO - 1), "Flooded frame should be deallocated after the last tx");
        end

        testname = "Basic test: Full fifos shoudl drop frame";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        advance_for_write();
        fifo_full = '1;
        route_frame('d0, 'd0, 'd123, 0, 'd0);
        advance_for_read();
        updatetestresults(write_fifo == '0, "Full fifos should not be written to");
        updatetestresults(dealloc_k == 'd1, "Dropped frame was not deallocated");

        // finish
        print_tb_stats();
        @(negedge clk);
        $finish;
    end

endmodule
