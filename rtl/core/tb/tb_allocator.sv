`timescale 1ns / 10ps
module tb_allocator ();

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
    logic en;
    logic [PORT_NO-1:0][FRAME_NUM_W:0] inv;
    logic [FRAME_NUM-1:0] dealloc_k;
    logic alloc_done, alloc_err;
    logic [FRAME_NUM_W-1:0] alloc_frame;

    // DUT
    allocator dut (.*);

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
        en = 0;
        inv = '0;
        dealloc_k = '0;
    endtask

    initial begin
        clear_all_inputs();
        testname = "Reset";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        reset_dut();
        advance_for_read();
        updatetestresults(!alloc_done && !alloc_err, "idle");

        testname = "Allocate until full";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        for (int i = 0; i < FRAME_NUM; i++) begin
            advance_for_write();
            en = 1;
            advance_for_read();
            updatetestresults(alloc_done && !alloc_err, "Allocation failed");
            updatetestresults(alloc_frame == i[FRAME_NUM_W-1:0], $sformatf("Wrong frame allocated (is %0d)", alloc_frame));
            advance_for_write();
            en = 0;
        end

        testname = "Basic test: Allocation when full";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        advance_for_write();
        en = 1;
        advance_for_read();
        updatetestresults(alloc_done && alloc_err, "Full allocator should report an error");
        advance_for_write();
        en = 0;

        testname = "Basic test: Deallocate and reuse frame";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        advance_for_write();
        dealloc_k[0] = 1;
        advance_for_write();
        dealloc_k[0] = 0;
        en = 1;
        advance_for_read();
        updatetestresults(alloc_done && !alloc_err, "Allocation after deallocation failed");
        updatetestresults(alloc_frame == 'd0, "Deallocated frame was not reused");
        advance_for_write();
        en = 0;

        testname = "Basic test: Invalidate and reuse frame";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        advance_for_write();
        inv[0] = {FRAME_NUM_W'(0), 1'b1};
        advance_for_write();
        inv[0] = '0;
        en = 1;
        advance_for_read();
        updatetestresults(alloc_done && !alloc_err, "Allocation after invalidation failed");
        updatetestresults(alloc_frame == 'd0, "Invalidated frame was not reused");
        advance_for_write();
        en = 0;

        // finish
        print_tb_stats();
        @(negedge clk);
        $finish;
    end

endmodule
