module mac_table # (
    parameter SIZE = 16,
    parameter EVICT = 0
) (
    input logic clk,
    input logic n_rst,
    input logic req_valid,
    input logic [PORT_NO-1:0] src_port,
    input logic [47:0] src_mac,
    input logic [47:0] dst_mac,
    output logic req_done,
    output logic dst_hit,
    output logic [PORT_NO-1:0] dst_port
);

    import switch_pkg::*;

endmodule
