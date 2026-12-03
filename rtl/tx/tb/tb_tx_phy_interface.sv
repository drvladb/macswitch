`timescale 1ns / 10ps
module tb_tx_phy_interface ();
    localparam time CLK_PERIOD = 10ns;
    localparam int DIV = 40;
    string test_name = "Instantiate DUT";
    logic clk = 1'b0;
    logic n_rst = 1'b1;
    logic tx_clk = 1'b0;

    // Inputs
    logic [7:0] phy_byte;
    logic phy_valid, phy_last;

    // Outputs
    logic phy_ready, phy_frame_done, tx_underrun;
    logic [3:0] txd;
    logic tx_en, tx_er;

    tx_phy_interface dut (
        .clk(clk), .n_rst(n_rst), .tx_clk(tx_clk),
        .phy_byte(phy_byte), .phy_valid(phy_valid), .phy_last(phy_last),
        .phy_ready(phy_ready), .phy_frame_done(phy_frame_done), .tx_underrun(tx_underrun),
        .txd(txd), .tx_en(tx_en), .tx_er(tx_er)
    );

    always #(CLK_PERIOD / 2) clk = ~clk;
    always begin
        repeat (DIV / 2) @(negedge clk);
        tx_clk <= ~tx_clk;
    end

    task automatic reset_dut;
        @(negedge clk);
        n_rst = 1'b0;
        repeat (2) @(negedge clk);
        n_rst = 1'b1;
        repeat (2) @(negedge clk);
    endtask

    task automatic send_byte(input logic [7:0] data, input logic last, input logic valid);
        @(negedge clk);
        phy_byte = data;
        phy_valid = valid;
        phy_last = last;
        if (valid) begin
            do begin
                @(negedge clk);
            end while (!phy_ready);
        end
        @(negedge clk);
        phy_valid = 1'b0;
        phy_last = 1'b0;
        phy_byte = 8'h00;
    endtask

    task automatic wait_for_done();
    for (int i = 0; i < 200; i++) begin
        @(posedge clk); 

        if (phy_frame_done) begin
            $display("PASS: Frame completed at time %t", $time);
            return;
        end
        if (tx_underrun) begin
            $display("UNDERRUN: TX underrun at time %t", $time);
            return;
        end
    end
    $display("TIMEOUT: No Results");
    endtask

     initial begin
        phy_byte = 8'h00;
        phy_valid = 1'b0;
        phy_last = 1'b0;
        reset_dut();

        //Test 1: Send a Single Byte
        test_name = "Test 1: Send a Single Byte";
        send_byte(8'hBA, 1'b1, 1'b1);
        wait_for_done();

        // Test 2: Send Multiple Bytes
        test_name = "Test 2: Send Multiple Bytes";
        send_byte(8'hDC, 1'b0, 1'b1);
        send_byte(8'hFE, 1'b1, 1'b1);
        wait_for_done();

        //Test 3: Invalid Byte
        test_name = "Test 3: Invalid Byte";
        send_byte(8'h1F, 1'b0, 1'b0);
        wait_for_done();

        //Test 4: Send Bytes with Underrun
        test_name = "Test 4: Send Bytes with Underrun";
        send_byte(8'h21, 1'b0, 1'b1);
        send_byte(8'h43, 1'b0, 1'b1);
        wait_for_done();
        send_byte(8'h65, 1'b1, 1'b1);
        wait_for_done();
        $finish;
     end

endmodule
