`timescale 1ns / 10ps
/* verilator lint_off UNUSEDPARAM */
/* verilator lint_off UNUSEDSIGNAL */
/* verilator lint_off VARHIDDEN */
module router import switch_pkg::*;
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
    // inputs
    // cache table input
    input logic cache_done, cache_hit,
    input logic [PORT_NO_W-1:0] dest_port,
    // routering input, arb
    input logic [PORT_NO_W:0] grant,
    // routering input, port
    input logic [FRAME_NUM_W-1:0] rx_frame_num,
    input logic [FRAME_LEN_W-1:0] frame_len,
    // tx inputs
    input logic [PORT_NO-1:0][FRAME_NUM_W-1:0] done_frame_num,
    input logic [PORT_NO-1:0] tx_done,
    input logic [PORT_NO-1:0] fifo_full,

    // outputs
    // tx fifo putter
    output logic [PORT_NO-1:0] write_fifo,
    output logic [PORT_NO-1:0][FRAME_NUM_W-1:0] write_frame_num,
    output logic [PORT_NO-1:0][FRAME_LEN_W-1:0] write_frame_len,
    // deallocation
    output logic [FRAME_NUM-1:0] dealloc_k
);
    // local parameter
    // localparam PORT_NO_X_FRAME_NUM = switch_pkg::FRAME_NUM * switch_pkg::FRAME_NUM;

    // grant unpack
    logic [PORT_NO_W-1:0] prev_grant_id;
    logic prev_grant_valid;

    // ports working on tracker
    logic [FRAME_NUM-1:0][PORT_NO-1:0] port_work;
    logic [FRAME_NUM-1:0][PORT_NO-1:0] n_port_work;

    // port tracker reg
    always_ff @(posedge clk or negedge n_rst) begin : pw_reg
        if (!n_rst) begin
            // init for, to all 0
            for (int i = 0; i < FRAME_NUM; i++) port_work[i] <= '0;
        end else begin
            port_work <= n_port_work;
        end
    end

    // we need to make the timing match for the mac table, whose outputs are registered
    // to do this, we need to register the inputs from the winner rx

    // routering input, arb
    logic [PORT_NO_W:0] prev_grant;
    // routering input, port
    logic [FRAME_NUM_W-1:0] prev_rx_frame_num;
    logic [FRAME_LEN_W-1:0] prev_frame_len;

    always_ff @(posedge clk or negedge n_rst) begin : prev_route_reg
        if (!n_rst) begin
            prev_grant <= '0; // ensure [0] = 0 so that it is not valid
            prev_rx_frame_num <= '0;
            prev_frame_len <= '0;
        end else begin
            prev_grant <= grant;
            prev_rx_frame_num <= rx_frame_num;
            prev_frame_len <= frame_len;
        end
    end

    assign {prev_grant_id, prev_grant_valid} = prev_grant;

    // also register fifo writes & dealloc writes to reduce critical path
    logic [PORT_NO-1:0] n_write_fifo;
    logic [PORT_NO-1:0][FRAME_NUM_W-1:0] n_write_frame_num;
    logic [PORT_NO-1:0][FRAME_LEN_W-1:0] n_write_frame_len;
    // deallocation
    logic [FRAME_NUM-1:0] n_dealloc_k;

    always_ff @(posedge clk or negedge n_rst) begin : out_reg
        if (!n_rst) begin
            for (int i = 0; i < PORT_NO; i++) write_fifo[i] <= '0;
            for (int i = 0; i < PORT_NO; i++) write_frame_num[i] <= '0;
            for (int i = 0; i < PORT_NO; i++) write_frame_len[i] <= '0;
            dealloc_k <= '0;
        end else begin
            write_fifo <= n_write_fifo;
            write_frame_num <= n_write_frame_num;
            write_frame_len <= n_write_frame_len;
            dealloc_k <= n_dealloc_k;
        end
    end

    logic frame_routed; // NEW: make sure frames are dropped if no tx takes it. Extreamly unlikely.

    // big routah (uses registered values) & tx processor (uses current values)
    always_comb begin : route_com
        // default for frame routed
        frame_routed = 1'b0;
        // keep port_work
        n_port_work = port_work;
        // set default values to the outputs
        for (int i = 0; i < PORT_NO; i++) begin
            n_write_fifo[i] = 0; // don't write
            n_write_frame_num[i] = '0; // doesnt matter
            n_write_frame_len[i] = '0; // doesnt matter
        end

        // deallocation
        n_dealloc_k = '0;

        // routing (use prev for everything except mac table outputs)
        if (prev_grant_valid) begin
            $display("[router]: > Doing a route of frame %0d (len %0d)", prev_rx_frame_num, prev_frame_len);
            // do rounting
            if (cache_hit && !fifo_full[dest_port]) begin
                $display("[router]: Known route to port %0d", dest_port);
                // not a flooding request
                n_write_frame_num[dest_port] = prev_rx_frame_num;
                n_write_frame_len[dest_port] = prev_frame_len;
                n_write_fifo[dest_port] = 1'b1;
                n_port_work[prev_rx_frame_num][dest_port] = 1'b1;
            end 
            
            if (cache_hit && fifo_full[dest_port]) begin
                // deallocate frame since the receving fifo is cooked
                n_dealloc_k[prev_rx_frame_num] = 1'b1;
            end

            // check flooding
            if (!cache_hit) begin
                $display("[router]: Flooding");
                frame_routed = 1'b0;
                // flooding request
                for (int i = 0; i < PORT_NO; i++) begin
                    // flood to each frame, exclude to the original port
                    if (!fifo_full[i] && i[PORT_NO_W-1:0] != prev_grant_id) begin
                        frame_routed = 1'b1;
                        n_write_frame_num[i] = prev_rx_frame_num;
                        n_write_frame_len[i] = prev_frame_len;
                        n_write_fifo[i] = 1'b1;
                        n_port_work[prev_rx_frame_num][i] = 1'b1;
                    end
                end
                if (!frame_routed) begin
                    // drop frame
                    n_dealloc_k[prev_rx_frame_num] = 1'b1;
                end
            end
        end

        // tx deallocation processing
        for (int i = 0; i < PORT_NO; i++) begin
            if (tx_done[i]) begin
                $display("[router]: port %0d tx finished transmitting frame %0d", i, done_frame_num[i]);
                n_port_work[done_frame_num[i]][i] = 0;
            end
        end

        // frame deallocation
        // check if any non zero rows are now zero
        // and if any are, deallocate them
        for (int i = 0; i < FRAME_NUM; i++) begin
            if (!(|n_port_work[i]) && |port_work[i]) begin
                n_dealloc_k[i] = 1'b1;
            end
        end
    end

endmodule
/* verilator lint_on UNUSEDPARAM */
/* verilator lint_on UNUSEDSIGNAL */
/* verilator lint_on VARHIDDEN */
