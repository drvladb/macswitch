`timescale 1ns / 10ps

module tb_address_table ();

    import switch_pkg::*;

    localparam time CLK_PERIOD = 10ns;
    string test_name;

    logic clk = 1'b0;
    logic n_rst = 1'b1;

    // inputs
    logic req_valid;
    logic [PORT_NO_W-1:0] src_port;
    logic [47:0] src_mac, dst_mac;
    // outputs
    logic req_done, dst_hit;
    logic [PORT_NO_W-1:0] dst_port;

    address_table #(.SIZE(MAC_TABLE_SIZE)) DUT (.*);

    always #(CLK_PERIOD / 2) clk = ~clk;

    task automatic reset_dut;
        @(negedge clk);
        n_rst = 1'b0;
        repeat (2) @(negedge clk);
        n_rst = 1'b1;
        repeat (2) @(negedge clk);
    endtask

    task automatic send_req(
        input logic [PORT_NO_W-1:0] src_port_i,
        input logic [47:0] src_mac_i,
        input logic [47:0] dst_mac_i
    );
        src_port = src_port_i;
        src_mac = src_mac_i;
        dst_mac = dst_mac_i;
        req_valid = 1'b1;
        @(negedge clk);
        req_valid = 1'b0;
    endtask

    task automatic check_outputs(
        input logic exp_req_done,
        input logic exp_dst_hit,
        input logic [PORT_NO_W-1:0] exp_dst_port
    );
        if (req_done !== exp_req_done)
            $error("req_done: expected %b, got %b", exp_req_done, req_done);
        if (dst_hit !== exp_dst_hit)
            $error("dst_hit: expected %b, got %b", exp_dst_hit, dst_hit);
        if (exp_dst_hit && dst_port !== exp_dst_port)
            $error("dst_port: expected %b, got %b", exp_dst_port, dst_port);
    endtask

    initial begin
        req_valid = 1'b0;
        src_port = '0;
        src_mac = 48'h0;
        dst_mac = 48'h0;
        test_name = "Reset";
        reset_dut();

        test_name = "AA, BB";
        send_req(0, 48'hAA, 48'hBB);
        check_outputs(1'b1, 1'b0, 'X);

        test_name = "CC, AA";
        send_req(2, 48'hCC, 48'hAA);
        check_outputs(1'b1, 1'b1, 0);

        test_name = "BB, CC";
        send_req(1, 48'hBB, 48'hCC);
        check_outputs(1'b1, 1'b1, 2);

        test_name = "DD, BB";
        send_req(3, 48'hDD, 48'hBB);
        check_outputs(1'b1, 1'b1, 1);

        test_name = "EE Evict AA";
        send_req(1, 48'hEE, 48'hDD);
        check_outputs(1'b1, 1'b1, 3);

        test_name = "Age Out";
        repeat(10000) @(negedge clk);

        $finish;
    end

endmodule

