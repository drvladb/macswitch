`timescale 1ns / 10ps
/* TX FIFO Documentation:
    The TX FIFO is a storage module for the transmission of frame descriptors.
    The FIFO stores 2 adjacent info: the frame index and the frame length, which are both used by the TX read controller/buffer to transmit a frame.
    It acts as a first-in-first-out (FIFO) queue, reading items in the order they were written.
    The FIFO's depth (amount of items stored), width (amount of bits per index), and length (amount of bits per item) are parameterized.
    The FIFO works similarly to a circular buffer, with read and write pointers that wrap around when they reach the end of the memory.
    This module feeds directly into the TX read controller/buffer, which loads a frame descriptor from the FIFO and transmits the corresponding frame.
*/ 

module tx_fifo import switch_pkg::*; #(
    parameter int DEPTH = FIFO_DEPTH,
    parameter int FRAME_W = FRAME_NUM_W,
    parameter int LEN_W = FRAME_LEN_W
)(
    input logic clk, n_rst,
    input logic push, pop,
    input logic [FRAME_W-1:0] frame_in,
    input logic [LEN_W-1:0] length_in,

    output logic [FRAME_W-1:0] frame_out,
    output logic [LEN_W-1:0] length_out,
    output logic full, empty
);

    localparam int PTR_W = (DEPTH > 1) ? $clog2(DEPTH) : 1; // The width of the read/write pointers, which is the minimum number of bits needed to address the FIFO depth.
    localparam int COUNT_W = $clog2(DEPTH + 1); // The width of the count register, which is the minimum number of bits needed to count the number of items in the FIFO.    

    logic [FRAME_W-1:0] frame_mem [0:DEPTH-1]; // Memory array to store frame descriptors.
    logic [LEN_W-1:0] length_mem [0:DEPTH-1]; // Memory array to store frame lengths.

    logic [PTR_W-1:0] read_ptr;
    logic [PTR_W-1:0] write_ptr;
    logic [COUNT_W-1:0] count;

    logic do_push;
    logic do_pop;

    assign full = (count == DEPTH);
    assign empty = (count == 0);

    assign do_pop = pop && !empty; // Pop requested, but only if the FIFO is not empty.
    assign do_push = push && (!full || do_pop); // Push requested, but if the FIFO is full, pop must also be requested to make room for the new item.

    always_comb begin
        frame_out = '0;
        length_out = '0;

        if (!empty) begin // Read the latest frame descriptor from the FIFO memory, if not empty.
            frame_out = frame_mem[read_ptr];
            length_out = length_mem[read_ptr];
        end
    end

    always_ff @(posedge clk, negedge n_rst) begin
        if (!n_rst) begin
            read_ptr <= '0;
            write_ptr <= '0;
            count <= '0;
            frame_mem <= '{default: '0};
            length_mem <= '{default: '0};
        end
        else begin
            if (do_push) begin
                frame_mem[write_ptr] <= frame_in;
                length_mem[write_ptr] <= length_in;

                if (write_ptr == PTR_W'(DEPTH - 1)) // Wrap around logic.
                    write_ptr <= '0;
                else
                    write_ptr <= write_ptr + 1'b1;
            end

            if (do_pop) begin
                if (read_ptr == PTR_W'(DEPTH - 1)) // Wrap around logic.
                    read_ptr <= '0;
                else
                    read_ptr <= read_ptr + 1'b1;
            end

            case ({do_push, do_pop})
                2'b10: count <= count + 1'b1; // Increment the count when an item is pushed.
                2'b01: count <= count - 1'b1; // Decrement the count when an item is popped.
                default: count <= count; // Keep the count unchanged.
            endcase
        end
    end

endmodule
