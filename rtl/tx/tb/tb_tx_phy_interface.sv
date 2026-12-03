`timescale 1ns / 10ps

module tb_tx_phy_interface ();

    localparam time CLK_PERIOD = 10ns;
    localparam int DIV = 40;
    string test_name;

    logic clk = 1'b0;
    logic n_rst = 1'b1;

    logic tx_clk = 1'b0;
    logic [7:0] phy_byte;
    logic phy_valid, phy_last;

    logic phy_ready, phy_frame_done, tx_underrun;
    logic [3:0] txd;
    logic tx_er, tx_en;

    tx_phy_interface DUT (.*);

    always #(CLK_PERIOD / 2) clk = ~clk;

    always begin
        repeat (DIV / 2) @(posedge clk);
        tx_clk <= ~tx_clk;
    end

    task automatic reset_dut;
        @(negedge clk);
        n_rst = 1'b0;
        repeat (2) @(negedge clk);
        n_rst = 1'b1;
        repeat (2) @(negedge clk);
    endtask

    task automatic send_byte(
        input logic [7:0] data,
        input logic last
    );
        @(negedge tx_clk);
        phy_byte = data;
        phy_valid = 1'b1;
        phy_last = last;
        @(posedge tx_clk);
        // wait 3 neg edges for rising edge det and registered outputs
        repeat (3) @(negedge clk);
    endtask

    task automatic check_outputs(

    );

    endtask

    initial begin
        phy_byte = 8'h0;
        phy_valid = 1'b0;
        phy_last = 1'b0;

        test_name = "Reset";
        reset_dut();

        $finish;
    end

endmodule

