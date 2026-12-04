`timescale 1ns / 10ps

/* verilator lint_off UNUSEDPARAM */
/* verilator lint_off UNUSEDSIGNAL */
/* verilator lint_off VARHIDDEN */
module allocator import switch_pkg::*;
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
    // allocation input (one per, controlled by arbitration)
    input logic en, // do allocation
    // deallocation of frames by error on rx input
    input logic [FRAME_NUM_W:0] inv [PORT_NO],
    // deallocation of frames by them being done according to the router
    // input logic dealloc,
    input logic [FRAME_NUM-1:0] dealloc_k,

    // output of an allocation
    output logic alloc_done,
    output logic alloc_err,
    output logic [FRAME_NUM_W-1:0] alloc_frame
);
    logic [FRAME_NUM-1:0] n_allocated, allocated;

    // allocation saving
    always_ff @(posedge clk or negedge n_rst) begin
        if (!n_rst) begin
            allocated <= '0;
        end else begin
            allocated <= n_allocated;
        end
    end

    // allocation comb
    // TODO: alloc_* can be registered if it is the crit path (unlikely)
    // but if you do, register the mux in core_top
    always_comb begin : alloc_comb
        // preserve the allocated table
        n_allocated = allocated;
        alloc_done = 0;
        alloc_err = 0;
        alloc_frame = '0;

        // invalidate on inv
        // inv[i] = {frame_num, done & er}
        for (int i = 0; i < PORT_NO; i++) begin
            if (inv[PORT_NO_W'(i)][0]) begin
                $display("Invalidating frame %d because of a request from port %d", inv[PORT_NO_W'(i)][FRAME_NUM_W:1], i);
                n_allocated[inv[PORT_NO_W'(i)][FRAME_NUM_W:1]] = 1'b0;
            end
        end

        // deallocate on the request of the router
        for (int i = 0; i < FRAME_NUM; i++) begin
            if (dealloc_k[FRAME_NUM_W'(i)]) begin
                n_allocated[FRAME_NUM_W'(i)] = 1'b0;
            end
        end

        // create new allocations
        if (en) begin
            // check if full
            alloc_done = 1;
            alloc_err = 0;
            if (&n_allocated) begin
                // full
                alloc_err = 1;
            end else begin
                // can do an allocation
                for (int i = 0; i < FRAME_NUM; i++) begin
                    if (!n_allocated[FRAME_NUM_W'(i)]) begin
                        n_allocated[FRAME_NUM_W'(i)] = 1;
                        alloc_frame = FRAME_NUM_W'(i);
                        break;
                    end
                end
            end
        end
    end
endmodule

/* verilator lint_on UNUSEDPARAM */
/* verilator lint_on UNUSEDSIGNAL */
/* verilator lint_on VARHIDDEN */
