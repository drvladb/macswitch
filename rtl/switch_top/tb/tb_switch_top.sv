`timescale 1ns / 10ps

module tb_switch_top ();

    import switch_pkg::*;

    localparam time CLK_PERIOD = 10ns;
    localparam int DIV = 40;
    string test_name;

    logic clk = 1'b0;
    logic n_rst = 1'b1;

    // rx
    logic rx_clk [PORT_NO] = `{default: `0};
    logic [3:0] rxd [PORT_NO];
    logic rx_er [PORT_NO];
    logic rx_dv [PORT_NO];
    // tx
    logic tx_clk [PORT_NO] = `{default: `0};
    logic [3:0] txd [PORT_NO];
    logic tx_er [PORT_NO];
    logic tx_en [PORT_NO];
    // sram
    logic [31:0] sram_r_data [FRAME_NUM];
    logic sram_w_enable [FRAME_NUM];
    logic sram_r_enable [FRAME_NUM];
    logic [SRAM_ADDR_W-1:0] sram_w_addr [FRAME_NUM];
    logic [SRAM_ADDR_W-1:0] sram_r_addr [FRAME_NUM];
    logic [31:0] sram_w_data [FRAME_NUM];

    switch_top DUT (.*);

    genvar i;
    generate
        for (i = 0; i < FRAME_NUM; i++) begin : gen_sram
            sram u_sram (
                .clk(clk),
                .n_rst(n_rst),
                .w_enable(sram_w_enable[i]),
                .r_enable(sram_r_enable[i]),
                .w_addr(sram_w_addr[i]),
                .r_addr(sram_r_addr[i]),
                .w_data(sram_w_data[i]),
                .r_data(sram_r_data[i])
            );
        end
    endgenerate

    always #(CLK_PERIOD / 2) clk = ~clk;

    always begin
        repeat (DIV / 2) @(negedge clk);
        rx_clk <= ~rx_clk;
        tx_clk <= ~tx_clk;
    end

    task automatic reset_dut;
        n_rst = 1'b0;
        repeat (2) @(negedge clk);
        n_rst = 1'b1;
        repeat (2) @(negedge clk);
    endtask

    task automatic send_frame(

    );

    endtask

    task automatic monitor(

    );

    endtask

    initial begin
        test_name = "Reset";
        reset_dut();

        $finish;
    end

endmodule

