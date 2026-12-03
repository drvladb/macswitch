module switch_top import switch_pkg::*;
(
    input logic clk,
    input logic n_rst,
    // rx
    input logic rx_clk [PORT_NO_W-1:0],
    input logic [3:0] rxd [PORT_NO_W-1:0],
    input logic rx_er [PORT_NO_W-1:0],
    input logic rx_dv [PORT_NO_W-1:0],
    // tx
    input logic tx_clk [PORT_NO_W-1:0],
    output logic [3:0] txd [PORT_NO_W-1:0],
    output logic tx_er [PORT_NO_W-1:0],
    output logic tx_en [PORT_NO_W-1:0],
    // sram
    input logic [31:0] sram_r_data [FRAME_NUM-1:0],
    output logic [FRAME_NUM-1:0] sram_w_enable,
    output logic [FRAME_NUM-1:0] sram_r_enable,
    output logic [SRAM_ADDR_W-1:0] sram_w_addr [FRAME_NUM-1:0],
    output logic [SRAM_ADDR_W-1:0] sram_r_addr [FRAME_NUM-1:0],
    output logic [31:0] sram_w_data [FRAME_NUM-1:0]
);

    rx_top rx_top (

    );

    tx_top tx_top (

    );

    router_top router_top (

    );

    arbiter arbiter (

    );

endmodule
