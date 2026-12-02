module allocator #(
    parameter PORT_NO = switch_pkg::PORT_NO,
    parameter MEM_SIZE = switch_pkg::FRAME_NUM,
    localparam MEM_SIZE_W = switch_pkg::FRAME_NUM_W
) (
    input logic clk, n_rst
);
    // https://chipverify.com/systemverilog/systemverilog-package
    import switch_pkg::PORT_NO, switch_pkg::FRAME_NUM, switch_pkg::FRAME_NUM_W;

endmodule
