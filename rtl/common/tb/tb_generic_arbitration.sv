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

    // local vars
    logic [31:0] v;
    logic [SN-1:0] id;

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
                testfail++;
            end
        end

        print_tb_stats();
        #1;
        $finish;
    end

endmodule
