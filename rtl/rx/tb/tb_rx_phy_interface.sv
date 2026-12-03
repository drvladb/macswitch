`timescale 1ns / 10ps

module tb_rx_phy_interface ();

    localparam time CLK_PERIOD = 10ns;
    localparam int DIV = 40;
    string test_name;

    logic clk = 1'b0;
    logic n_rst = 1'b1;

    logic rx_clk = 1'b0;
    logic [3:0] rxd;
    logic rx_er;
    logic rx_dv;
    
    logic [7:0] rx_byte;
    logic byte_valid;
    logic frame_start;
    logic frame_end;
    logic phy_er;

    rx_phy_interface DUT (.*);

    always #(CLK_PERIOD / 2) clk = ~clk;

    always begin
        repeat (DIV / 2) @(posedge clk);
        rx_clk <= ~rx_clk;
    end

    task automatic reset_dut;
        @(negedge clk);
        n_rst = 1'b0;
        repeat (2) @(negedge clk);
        n_rst = 1'b1;
        repeat (2) @(negedge clk);
    endtask

    task automatic check_outputs(
        input logic exp_byte_valid,
        input logic [7:0] exp_byte,
        input logic exp_frame_start,
        input logic exp_frame_end,
        input logic exp_phy_er
    );
        if (byte_valid !== exp_byte_valid)
            $error("byte_valid: expected %b, got %b",
                   exp_byte_valid, byte_valid);
        if (exp_byte_valid && rx_byte !== exp_byte)
            $error("rx_byte: expected %02h, got %02h",
                   exp_byte, rx_byte);
        if (frame_start !== exp_frame_start)
            $error("frame_start mismatch");
        if (frame_end !== exp_frame_end)
            $error("frame_end mismatch");
        if (phy_er !== exp_phy_er)
            $error("phy_er mismatch");
    endtask

    task automatic send_nibble(
        input logic [3:0] data,
        input logic er,
        input logic dv
    );
        @(negedge rx_clk);
        rxd = data;
        rx_er = er;
        rx_dv = dv;
        @(posedge rx_clk);
        // wait 3 neg edges for rising edge det and registered outputs
        repeat (3) @(negedge clk);
    endtask

    initial begin
        rxd = 4'h0;
        rx_er = 1'b0;
        rx_dv = 1'b0;

        test_name = "Reset";
        reset_dut();

        test_name = "SOF Detection";
        send_nibble(4'h5, 1'b0, 1'b1);
        check_outputs(1'b0, 8'h05, 1'b0, 1'b0, 1'b0);
        send_nibble(4'h5, 1'b0, 1'b1);
        check_outputs(1'b0, 8'h05, 1'b0, 1'b0, 1'b0);
        send_nibble(4'h5, 1'b0, 1'b1);
        send_nibble(4'h5, 1'b0, 1'b1);
        send_nibble(4'hD, 1'b0, 1'b1);
        check_outputs(1'b0, 8'h0D, 1'b1, 1'b0, 1'b0);

        test_name = "EOF Detection";
        for (int i = 0; i < 5; i++) begin
            send_nibble(4'hA, 1'b0, 1'b1);
            send_nibble(4'hB, 1'b0, 1'b1);
            check_outputs(1'b1, 8'hBA, 1'b0, 1'b0, 1'b0);
            send_nibble(4'hC, 1'b0, 1'b1);
            send_nibble(4'hD, 1'b0, 1'b1);
            check_outputs(1'b1, 8'hDC, 1'b0, 1'b0, 1'b0);
        end
        send_nibble(4'h0, 1'b0, 1'b0);
        check_outputs(1'b0, 8'h00, 1'b0, 1'b1, 1'b0);

        test_name = "PHY Error";
        send_nibble(4'h5, 1'b0, 1'b1);
        send_nibble(4'hD, 1'b0, 1'b1);
        check_outputs(1'b0, 8'h0D, 1'b1, 1'b0, 1'b0);
        send_nibble(4'hA, 1'b0, 1'b1);
        send_nibble(4'hB, 1'b0, 1'b1);
        check_outputs(1'b1, 8'hBA, 1'b0, 1'b0, 1'b0);
        send_nibble(4'hC, 1'b0, 1'b1);
        send_nibble(4'hD, 1'b1, 1'b1);
        check_outputs(1'b1, 8'hDC, 1'b0, 1'b0, 1'b1);

        repeat (10) @(negedge clk);

        $finish;
    end

endmodule

