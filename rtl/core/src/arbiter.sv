`timescale 1ns / 10ps
/* verilator lint_off UNUSEDPARAM */
/* verilator lint_off UNUSEDSIGNAL */
/* verilator lint_off VARHIDDEN */
module arbiter import switch_pkg::*;
#(
    parameter PORT_NO = switch_pkg::PORT_NO,
    parameter PORT_NO_W = switch_pkg::PORT_NO_W,
    parameter FRAME_LEN = switch_pkg::FRAME_LEN,
    parameter FRAME_LEN_W = switch_pkg::FRAME_LEN_W,
    parameter FRAME_NUM = switch_pkg::FRAME_NUM,
    parameter FRAME_NUM_W = switch_pkg::FRAME_NUM_W
) (
    // system
    input logic clk, n_rst,

    // requests (inputs) from RX <= writes only
    input logic [FRAME_LEN_W-1:0] rx_addr [PORT_NO],
    input logic [31:0] rx_data [PORT_NO],
    input logic [FRAME_NUM_W-1:0] rx_frame [PORT_NO],
    input logic rx_valid [PORT_NO],

    // requests (inputs) from TX <= reads only
    input logic [FRAME_LEN_W-1:0] tx_addr [PORT_NO],
    input logic [FRAME_NUM_W-1:0] tx_frame [PORT_NO],
    input logic tx_valid [PORT_NO],

    // responses (outputs) to RX <= writes
    output logic rx_ready [PORT_NO],

    // responses (outputs) to TX <= reads
    output logic tx_ready [PORT_NO],
    output logic [31:0] tx_data [PORT_NO],

    // sram signals
    output logic r_enable [FRAME_NUM],
    output logic w_enable [FRAME_NUM],
    output logic [FRAME_LEN_W-1:0] w_addr [FRAME_NUM],
    output logic [FRAME_LEN_W-1:0] r_addr [FRAME_NUM],
    input logic [31:0] r_data [PORT_NO],
    output logic [31:0] w_data [PORT_NO]
);
    // function automatic logic [FRAME_NUM_W-1:0] pack_requests(
    //     logic request_ready [PORT_NO], 
    //     logic [FRAME_NUM_W-1:0] request_frame [PORT_NO]
    // );
    //     for (int i = 0; i < PORT_NO; i++) begin
    //         if (request_ready[PORT_NO_W'(i)]) begin
                
    //         end
    //     end    
    // endfunction
    // pack requests

    // arbitration

    // unpack requests and hand over to mem access

    // do mem access, todo: if this is the critical path, as long as all 
    // paths are registered than it will still work (no timing guarantees)
endmodule
/* verilator lint_on UNUSEDPARAM */
/* verilator lint_on UNUSEDSIGNAL */
/* verilator lint_on VARHIDDEN */
