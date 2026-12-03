`timescale 1ns / 10ps
module tb_generic_arbitration ();

    localparam time CLK_PERIOD = 10ns;

    logic clk = 1'b0;
    logic n_rst = 1'b1;

    // test signals
    string testname = "startup";
    int testpass = 0;
    int testfail = 0;

    // params
    localparam int N = 4;
    localparam int SN = 2; // ($clog(4))
    localparam int NUM_TESTS = 1000; // number of random tests to run

    // DUT data
    logic [N-1:0] requests;
    logic grant_valid;
    logic [N-1:0] grant;
    logic [SN-1:0] grant_id;

    // DUT
    generic_arbitration DUT(.*);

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

    // 1 = pass
    function automatic logic check_lowestone(logic [N-1:0] val, logic [N-1:0] lowestonly, logic [SN-1:0] lowestid);
        // check that val and id are equivalent, and only 1 1 is asserted
        logic [N-1:0] lowestvalfromid = {N{1'b0}};
        lowestvalfromid[lowestid] = 1;
        if (lowestonly != lowestvalfromid) return 0;

        // verify that the value is in fact the lowest value
        // if (~!val[lowestid-1:0]) return 0;
        // more valid interp
        for (int i = 0; i < lowestid; i++) begin
            if (val[i]) return 0;
        end
        if (!val[lowestid]) return 0;
        // should be correct
        return 1;
    endfunction

    // local vars
    logic [31:0] v;
    logic [SN-1:0] id;
    logic [N-1:0] generic_input;
    logic [3:0] data;
    initial begin
        testname = "Reset";
        reset_dut();

        // Test 1
        testname = "Internal: oneone2id function";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);

        for (int i = 0; i < N; i++) begin
            v = 1 << i;
            id = DUT.oneone2id(v[N-1:0]);
            if (id == i[SN-1:0]) begin // n shifts = value is n
                testpass++;
            end else begin 
                $display("failed %s, i=%0d", testname, i);
                testfail++;
            end
        end

        // todo: test 0 case
        testname = "Internal: lowest 1 function";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        for (int i = 1; i < 2**N; i++) begin
            // $display("%b", i);
            if (check_lowestone(i[N-1:0], DUT.lowestone(i[N-1:0]).val, DUT.lowestone(i[N-1:0]).id)) begin
                testpass++;
            end else begin
                $display("failed %s, i=%0d", testname, i);
                testfail++;
            end
        end

        testname = "Internal: barrel function";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);
        data = 4'b0001;
        for (int i = 0; i < N; i++) begin
            // $display("%b =(%0d)> %b", data, i, DUT.barrel(data, i[1:0]));
            // good enough for now
            if ($onehot(DUT.barrel(data, i[1:0]))) begin
                testpass++;
            end else begin
                $display("barrel failed %0d", i);
                testfail++;
            end
        end

        @(negedge clk);

        // real tests
        testname = "At reset";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);

        requests = '0;
        @(negedge clk);

        if (!grant_valid) begin
            testpass++;
        end else begin
            $display("%s fail", testname);
            testfail++;
        end

        testname = "Full Grant";
        $display("Test %s (%0d)", testname, testpass + testfail + 1);

        requests = {N{1'b1}};
        for (int i = 0; i < 100; i++) begin
            if (SN'(grant_id % N) == SN'(i)) begin
                testpass++;
            end else begin
                testfail++;
            end
            @(negedge clk);
            // $display("request_id: %d", grant_id);
        end


        print_tb_stats();

        @(negedge clk);
        $finish;
    end

endmodule
