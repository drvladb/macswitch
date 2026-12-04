// Notes:
// 1) The cycle timescale that this operates on is a lot faster
// than data coming in, so even a simple test here well exceeds
// what would happen in a full setup
`timescale 1ns / 10ps
module tb_core_top ();

    import switch_pkg::*;

    localparam time CLK_PERIOD = 10ns; // 100MHz (caps out at 175)
    localparam time OFFSET_POSEDGE = 1ns; // offset from posedge to avoid setup / hold violation

    logic clk = 1'b0;
    logic n_rst = 1'b1;

    // test signals
    string testname = "startup";
    int testpass = 0;
    int testfail = 0;

    // DUT signals
    // RX in
    logic [PORT_NO-1:0] alloc;
    logic [PORT_NO-1:0] frame_done, frame_er;
    logic [PORT_NO-1:0][FRAME_NUM_W-1:0] rx_frame_num;
    logic [PORT_NO-1:0][FRAME_LEN_W-1:0] frame_len;
    logic [PORT_NO-1:0][MAC_W-1:0] src_mac, dst_mac;

    // TX inputs
    logic [PORT_NO-1:0][FRAME_NUM_W-1:0] done_frame_num;
    logic [PORT_NO-1:0] tx_done, fifo_full;

    // Allocation (RX) out
    logic [PORT_NO-1:0][FRAME_NUM_W-1:0] alloc_frame_num;
    logic [PORT_NO-1:0] alloc_ready, alloc_done;
    logic [PORT_NO-1:0] alloc_er;

    // TX outputs
    logic [PORT_NO-1:0] write_fifo;
    logic [PORT_NO-1:0][FRAME_NUM_W-1:0] write_frame_num;
    logic [PORT_NO-1:0][FRAME_LEN_W-1:0] write_frame_len;

    logic [FRAME_NUM_W-1:0] saved_frame;

    // Connects ports to signals with matching names.
    // DUT
    core_top dut (.*);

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

    task advance_one_cycle;
        #CLK_PERIOD;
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

    // tasks for doing things
    task automatic clear_all_inputs; // and for default
        for (int i = 0; i < PORT_NO; i++) begin
            alloc[i] = 0;
            frame_done[i] = 0;
            frame_er[i] = 0;
            rx_frame_num[i] = '0;
            frame_len[i] = '0;
            src_mac[i] = '0;
            dst_mac[i] = '0;
            done_frame_num[i] = '0;
            tx_done[i] = 0;
            fifo_full[i] = 0;
        end
    endtask

    // allocate a frame from a certain port
    task automatic request_allocation_of_frame(
        input logic [PORT_NO_W-1:0] port,
        output logic [FRAME_NUM_W-1:0] frame_num
    );
        advance_for_write();
        // raise alloc flag
        alloc[port] = 1;
        // wait until ready
        advance_for_read();
        while (!alloc_ready[port]) begin
            advance_for_read();
        end
        // lower alloc flag
        advance_for_write();
        alloc[port] = 0;

        // wait for done
        advance_for_read();
        while (!alloc_done[port]) begin
            advance_for_read();
        end
        // if fail
        if (alloc_er[port]) begin
            $display("!! Allocation for port %d failed!", port);
        end

        // return
        frame_num = alloc_er[port] ? 'x : alloc_frame_num[port];
    endtask

    function automatic logic [MAC_W-1:0] gen_mac(int i); // int so that > port macs can be created
        return 48'hAA + i * 48'h11; // simon mac method
    endfunction

    task automatic report_rx_done (
        input logic [PORT_NO_W-1:0] port,
        input logic [FRAME_NUM_W-1:0] frame,
        input logic [FRAME_LEN_W-1:0] len, 
        input logic [MAC_W-1:0] source_mac,
        input logic [MAC_W-1:0] destination_mac,
        input logic has_error
    );
        advance_for_write();
        // set signals as a report (1 cycle only)
        frame_done[port] = 1;
        frame_er[port] = has_error;
        rx_frame_num[port] = frame;
        frame_len[port] = len;
        src_mac[port] = source_mac;
        dst_mac[port] = destination_mac;
        advance_for_write();
        // unset done to avoid further injestion
        frame_done[port] = 0;
        frame_er[port] = 0;
        rx_frame_num[port] = 0; // make zero for waveform cleanliness
        frame_len[port] = 0;
        src_mac[port] = 0;
        dst_mac[port] = 0;
    endtask

    // report that a tx has finished transmitting (1 cycle pulse)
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
                updatetestresults(!write_fifo[i], $sformatf("Self port %0d should not be written to", i));
            end else begin
                // not origin port
                updatetestresults(write_fifo[i], $sformatf("Non-self port %0d should be written to", i));
                updatetestresults(write_frame_len[i] == len, $sformatf("Frame len for port %0d should %0d (is %0d)", i, len, write_frame_len[i]));
                updatetestresults(write_frame_num[i] == frame, $sformatf("Frame num for port %0d should %0d (is %0d)", i, len, write_frame_num[i]));
            end
        end
    endfunction

    logic [FRAME_NUM_W-1:0] out_frame;
    logic [FRAME_NUM_W-1:0] reuse_frame;

    initial begin
        testname = "Init everything to default values";
        clear_all_inputs();

        testname = "Reset";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        reset_dut();
        testpass++;
        
        repeat(2) @(negedge clk);

        testname = "Basic test: request frames";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        request_allocation_of_frame('d0, out_frame);
        $display("(1/2) Got %0d", out_frame);
        updatetestresults(out_frame == 'd0, $sformatf("Got frame that is not 0 (is %0d)", out_frame)); // $sformatf is like sprintf in C
        request_allocation_of_frame('d0, out_frame);
        $display("(2/2) Got %0d", out_frame);
        updatetestresults(out_frame == 'd1, $sformatf("Got frame that is not 1 (is %0d)", out_frame));

        // do full reset
        clear_all_inputs();
        reset_dut();

        testname = "Basic test: End to end switching";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        request_allocation_of_frame('d0, out_frame);
        updatetestresults(out_frame == 'd0, $sformatf("Got frame that is not 0 (is %0d)", out_frame));
        // report it being done, which will trigger flooding
        // from (mac at port) 0 to (mac at port) 1
        report_rx_done('d0, out_frame, 'd123, gen_mac(0), gen_mac(1), 0);
        // wait until stuff starts coming out
        advance_for_read();
        while (!(|write_fifo)) advance_for_read();
        // fifo writes should be available now, check every port
        validate_flooding(0, out_frame, 'd123);

        // report a success for each frame
        for (int i = 0; i < PORT_NO; i++) begin
            report_tx_done(i[FRAME_NUM_W-1:0], out_frame);
        end
        repeat(2) @(negedge clk);
        advance_for_write();
        // check if deallocation occured by allocating another frame
        request_allocation_of_frame('d0, reuse_frame);
        updatetestresults(out_frame == reuse_frame, "frame was not deallocd");

        // do full reset
        clear_all_inputs();
        reset_dut();

        testname = "Basic test: exchange";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        request_allocation_of_frame('d0, out_frame);
        report_rx_done('d0, out_frame, 'd64, gen_mac(0), gen_mac(2), 0);
        advance_for_read();
        while (!(|write_fifo)) advance_for_read();
        validate_flooding(0, out_frame, 'd64);
        for (int i = 1; i < PORT_NO; i++) begin
            report_tx_done(i[PORT_NO_W-1:0], out_frame); // report all dones
        end
        repeat(2) @(negedge clk);

        // reply should go to the learned port 0
        request_allocation_of_frame('d1, out_frame);
        report_rx_done('d1, out_frame, 'd123, gen_mac(2), gen_mac(0), 0);
        advance_for_read();
        while (!(|write_fifo)) advance_for_read();
        for (int i = 0; i < PORT_NO; i++) begin
            if (i == 0) begin
                updatetestresults(write_fifo[i], "port 0 should be written to (it was not)");
            end else begin
                updatetestresults(!write_fifo[i], $sformatf("Only port 0 should be written to (port %0d was written t)", i));
            end
        end
        updatetestresults(write_frame_num[0] == out_frame, "Wrong frame_num sent to port 0");
        updatetestresults(write_frame_len[0] == 'd123, "Wrong frame_len sent to port 0");
        report_tx_done('d0, out_frame);

        repeat(2) @(negedge clk);

        // now both macs should be learned, do exch again
        request_allocation_of_frame('d0, out_frame);
        report_rx_done('d0, out_frame, FRAME_LEN, gen_mac(0), gen_mac(2), 0);
        advance_for_read();

        while (!(|write_fifo)) advance_for_read();
        for (int i = 0; i < PORT_NO; i++) begin
            updatetestresults(write_fifo[i] == (i == 1), $sformatf("Only port 1 should be written to (port %0d)", i));
        end

        updatetestresults(write_frame_num[1] == out_frame, "Wrong fram  num sent to port 1");
        updatetestresults(write_frame_len[1] == FRAME_LEN, "Wrong frame_len sent to port 1");
        report_tx_done('d1, out_frame);

        repeat(2) @(negedge clk);

        request_allocation_of_frame('d0, reuse_frame);
        updatetestresults(out_frame == reuse_frame, "frame was not deallocated after known route");

        clear_all_inputs();
        reset_dut();

        testname = "Learing step (for next)";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        for (int port = 0; port < PORT_NO; port++) begin
            request_allocation_of_frame(port[PORT_NO_W-1:0], out_frame);
            report_rx_done(port[PORT_NO_W-1:0], out_frame, 'd113, gen_mac(port * 2), gen_mac(PORT_NO + 1), 0); // made up dest
            advance_for_read();
            while (!(|write_fifo)) advance_for_read();
            validate_flooding(port, out_frame, 'd113);
            for (int i = 0; i < PORT_NO; i++) begin
                if (i != port) report_tx_done(i[PORT_NO_W-1:0], out_frame);
            end
            repeat(2) @(negedge clk);
        end
        testname = "N way exchange";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        // send to next (which is i + 1 % total for the one that is at the end)
        for (int port = 0; port < PORT_NO; port++) begin
            request_allocation_of_frame(port[PORT_NO_W-1:0], out_frame);
            report_rx_done(port[PORT_NO_W-1:0], out_frame, 'd64, gen_mac(port * 2), gen_mac(((port + 1) % PORT_NO) * 2), 0);
            advance_for_read();
            while (!(|write_fifo)) advance_for_read();
            for (int i = 0; i < PORT_NO; i++) begin
                updatetestresults(write_fifo[i] == (i == (port + 1) % PORT_NO), $sformatf("wrong fifo write for port %0d", i));
            end
            updatetestresults(write_frame_num[(port + 1) % PORT_NO] == out_frame, "Wrong frame sent");
            updatetestresults(write_frame_len[(port + 1) % PORT_NO] == 'd64, "Wrong frame len sent");
            report_tx_done(PORT_NO_W'((port + 1) % PORT_NO), out_frame); // hopefully reasonable cast
            repeat(2) @(negedge clk);
        end

        // do full reset
        clear_all_inputs();
        reset_dut();

        testname = "Full fifos drop frame";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        request_allocation_of_frame('d0, out_frame);
        advance_for_write();
        fifo_full = '1; // '1 = all 1
        report_rx_done('d0, out_frame, 'd123, gen_mac(0), gen_mac(2), 0);
        for (int i = 0; i < 10; i++) begin
            advance_for_read();
            updatetestresults(write_fifo == '0, "full fifos should not be written to");
        end
        advance_for_write();
        fifo_full = '0;
        request_allocation_of_frame('d0, reuse_frame);
        updatetestresults(out_frame == reuse_frame, "dropped frame was not deallocated");

        // do full reset
        clear_all_inputs();
        reset_dut();

        testname = "basic: RX error drops frame";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        request_allocation_of_frame('d0, out_frame);
        report_rx_done('d0, out_frame, 'd123, gen_mac(0), gen_mac(2), 1); // er=1
        for (int i = 0; i < 10; i++) begin
            advance_for_read();
            updatetestresults(write_fifo == '0, "no bad frame");
        end
        request_allocation_of_frame('d0, reuse_frame);
        updatetestresults(out_frame == reuse_frame, "not deallocated!");

        // finish
        print_tb_stats();
        @(negedge clk);
        $finish;
    end

endmodule
