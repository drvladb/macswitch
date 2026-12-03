`timescale 1ns / 10ps

module tb_template ();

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
        repeat (2) @(negedge clk);
    endtask

    initial begin
        reset_dut();

        $finish;
    end

endmodule
