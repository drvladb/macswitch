`timescale 1ns / 10ps
module tb_tx_fifo ();
    import switch_pkg::*;
    parameter int DEPTH = FIFO_DEPTH;
    parameter int FRAME_W = FRAME_NUM_W;
    parameter int LEN_W = FRAME_LEN_W;
    localparam time CLK_PERIOD = 10ns;

    string test_name = "Instantiate DUT";
    logic clk = 1'b0;
    logic n_rst = 1'b1;

    // Inputs 
    logic push, pop;
    logic [FRAME_W-1:0] frame_in;
    logic [LEN_W-1:0] length_in;

    // Outputs
    logic [FRAME_W-1:0] frame_out;
    logic [LEN_W-1:0] length_out;
    logic full, empty;



    // DUT
    tx_fifo #(
        .DEPTH(DEPTH),
        .FRAME_W(FRAME_W),
        .LEN_W(LEN_W)
    ) dut (
        .clk(clk), .n_rst(n_rst),
        .push(push), .pop(pop),
        .frame_in(frame_in), .length_in(length_in),
        .frame_out(frame_out), .length_out(length_out),
        .full(full), .empty(empty)
    );

    always #(CLK_PERIOD / 2) clk = ~clk;

    

    task automatic reset_dut;
        @(negedge clk);
        n_rst = 1'b0;
        repeat (2) @(negedge clk);
        n_rst = 1'b1;
        repeat (2) @(negedge clk);
    endtask

    task automatic pushtask(input logic [FRAME_W-1:0] frame, input logic [LEN_W-1:0] length);
        frame_in = frame;
        length_in = length;
        push = 1'b1;
        @(negedge clk);
        push = 1'b0;
    endtask

    task automatic poptask();
        pop = 1'b1;
        @(negedge clk);
        pop = 1'b0;
    endtask
    

    initial begin
        push = 1'b0;
        pop = 1'b0;
        frame_in = '0;
        length_in = '0;
        reset_dut();

        // Test 1: Push and Pop 1 Descriptor
        test_name = "Test 1: Push and Pop 1 Descriptor";
        pushtask(8'hAA, 16'h1234);
        @(negedge clk);
        poptask();
        @(negedge clk);

        // Test 2: Push Until Full
        test_name = "Test 2: Push Until Full";
        for (int i = 1; i < DEPTH + 1; i++) begin
            pushtask(8'h10 + i, 16'h1000 + i);
        end
        @(negedge clk);

        // Test 3: Overpush
        test_name = "Test 3: Overpush";
        pushtask(8'hFF, 16'hFFFF);
        @(negedge clk);

        // Test 4: Pop Until Empty
        test_name = "Test 4: Pop Until Empty";
        for (int i = 0; i < DEPTH; i++) begin
            poptask();
        end
        @(negedge clk);

        // Test 5: Overpop
        test_name = "Test 5: Overpop";
        poptask();

        $finish;
    end

endmodule