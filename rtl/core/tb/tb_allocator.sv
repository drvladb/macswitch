`timescale 1ns / 10ps
module tb_allocator ();

    localparam time CLK_PERIOD = 10ns;

    logic clk = 1'b0;
    logic n_rst = 1'b1;

    // test signals
    string testname = "startup";
    int testpass = 0;
    int testfail = 0;

    // DUT signals

    // DUT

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

    initial begin
        testname = "Reset";
        reset_dut();
        testname = "";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);

        print_tb_stats();
        #1;
        $finish;
    end

endmodule
