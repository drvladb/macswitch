module tb_rx_phy_interface ();

    localparam time CLK_PERIOD = 10ns;

    logic clk = 1'b0;
    logic n_rst = 1'b1;

    // DUT

    always #(CLK_PERIOD / 2) clk = ~clk;

    task automatic reset_dut;
        @(negedge clk);
        n_rst = 1'b0;
        repeat (2) @(negedge clk);
        n_rst = 1'b1;
        @(posedge clk);
        #1ps;
    endtask

    task automatic check(
        input logic exp,
        input logic actual
    );
        if (exp !== actual)
            $error("FAILED at %0t", $time);
    endtask

    initial begin
        reset_dut();

        $finish;
    end

    initial begin
        #(CLK_PERIOD * 10000);
        $fatal(1, "Testbench timeout");
    end

endmodule


