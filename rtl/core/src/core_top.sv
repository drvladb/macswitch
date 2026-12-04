`timescale 1ns / 10ps
// https://chipverify.com/systemverilog/systemverilog-package, might need a lint disable?
/* verilator lint_off UNUSEDPARAM */
/* verilator lint_off UNUSEDSIGNAL */
/* verilator lint_off VARHIDDEN */
module core_top import switch_pkg::*;
#(
    parameter PORT_NO = switch_pkg::PORT_NO,
    parameter PORT_NO_W = switch_pkg::PORT_NO_W,
    parameter FRAME_LEN = switch_pkg::FRAME_LEN,
    parameter FRAME_LEN_W = switch_pkg::FRAME_LEN_W,
    parameter FRAME_NUM = switch_pkg::FRAME_NUM,
    parameter FRAME_NUM_W = switch_pkg::FRAME_NUM_W
) (
    input logic clk, n_rst,
    // rx inputs 
    input logic alloc [PORT_NO],
    input logic frame_done [PORT_NO],
    input logic frame_er [PORT_NO],
    input logic [FRAME_NUM_W-1:0] rx_frame_num [PORT_NO],
    input logic [FRAME_LEN_W-1:0] frame_len [PORT_NO],
    input logic [MAC_W-1:0] src_mac [PORT_NO],
    input logic [MAC_W-1:0] dst_mac [PORT_NO],
    // rx ouputs
    output logic [FRAME_NUM_W-1:0] alloc_frame_num [PORT_NO],
    output logic alloc_ready [PORT_NO], // this is when they first handshake, extract from arb
    output logic alloc_done [PORT_NO],
    output logic alloc_er [PORT_NO],
    // tx inputs
    input logic [FRAME_NUM_W-1:0] done_frame_num [PORT_NO],
    input logic tx_done [PORT_NO],
    input logic fifo_full [PORT_NO],
    // rx ouputs
    output logic write_fifo [PORT_NO],
    output logic [FRAME_NUM_W-1:0] write_frame_num [PORT_NO],
    output logic [FRAME_LEN_W-1:0] write_frame_len [PORT_NO]
);
    // arbitration for the allocator
    // repack the requests
    logic [PORT_NO-1:0] alloc_rp;
    always_comb begin
        for (int i = 0; i < PORT_NO; i++) begin
            alloc_rp[i] = alloc[i];
        end
    end


    // en grant ports
    logic alloc_en;
    logic [PORT_NO_W-1:0] alloc_grant_id;
    /* verilator lint_off PINCONNECTEMPTY */
    generic_arbitration #(.N(PORT_NO), .DO_NOT_RESERVE(1'b1)) ga_alloc ( // do not reserve here to avoid timing issues with multiple frames issued
        .clk, .n_rst, 
        .requests(alloc_rp), 
        .grant_valid(alloc_en), 
        .grant(), 
        .grant_id(alloc_grant_id)
    );
    /* verilator lint_on PINCONNECTEMPTY */

    // allocator infra
    // in: invalidate on error from phy signals
    logic [FRAME_NUM_W:0] alloc_err_inval [PORT_NO-1:0];
    always_comb begin
        for (int port = 0; port < PORT_NO; port++) begin
            alloc_err_inval[PORT_NO_W'(port)] = {
                rx_frame_num[PORT_NO_W'(port)], 
                frame_done[PORT_NO_W'(port)] & frame_er[PORT_NO_W'(port)]
            };
        end
    end
    // in: specify logics for router => alloc
    logic router_dealloc;
    logic [FRAME_NUM-1:0] router_dealloc_k;

    // out: output logics
    logic i_alloc_done;
    logic i_alloc_err;
    logic [FRAME_NUM_W-1:0] i_alloc_frame;

    // alloc itself
    allocator alloc_m(
        .clk, 
        .n_rst, 
        .en(alloc_en), 
        .inv(alloc_err_inval), 
        .dealloc_k(router_dealloc_k),
        // outputs
        .alloc_done(i_alloc_done),
        .alloc_err(i_alloc_err),
        .alloc_frame(i_alloc_frame)
    );

    // todo: implement a cleaner version of this? using a struct
    // internal: register ready 1 cycle and the data 2 cycles
    // save alloc_grant_id, alloc_en, err, frame for two cycles
    logic prev_alloc_en, prev_alloc_err, prev_alloc_done;
    logic prev_prev_alloc_en, prev_prev_alloc_err, prev_prev_alloc_done;
    logic [FRAME_NUM_W-1:0] prev_alloc_frame, prev_prev_alloc_frame;
    logic [PORT_NO_W-1:0] prev_alloc_grant_id, prev_prev_alloc_grant_id;

    always_ff @( posedge clk, negedge n_rst ) begin : blockName
        if (!n_rst) begin
            // reset
            prev_alloc_en <= 1'b0;
            prev_alloc_err <= 1'b0;
            prev_alloc_done <= 1'b0;
            prev_prev_alloc_en <= 1'b0;
            prev_prev_alloc_err <= 1'b0;
            prev_prev_alloc_done <= 1'b0;

            prev_alloc_frame <= '0;
            prev_prev_alloc_frame <= '0;

            prev_alloc_grant_id <= '0;
            prev_prev_alloc_grant_id <= '0;
        end else begin
            // update, prevprev
            prev_prev_alloc_en <= prev_alloc_en;
            prev_prev_alloc_err <= prev_alloc_err;
            prev_prev_alloc_frame <= prev_alloc_frame;
            prev_prev_alloc_grant_id <= prev_alloc_grant_id;
            prev_prev_alloc_done <= prev_alloc_done;
            // prev
            prev_alloc_en <= alloc_en;
            prev_alloc_err <= i_alloc_err;
            prev_alloc_done <= i_alloc_done;
            prev_alloc_frame <= i_alloc_frame;
            prev_alloc_grant_id <= alloc_grant_id;
        end
    end

    // out: supply ready (1 cycle delay)
    // out: mux data to correct info (2 cycle delay)
    always_comb begin : ready_data_alloc
        // default zero everything
        for (int i = 0; i < PORT_NO; i++) begin
            alloc_ready[i] = 1'b0;
            alloc_done[i] = 1'b0;
            alloc_er[i] = 1'b0;
            alloc_frame_num[i] = '0;
        end
        // set the correct ones
        // 1 cycle ready
        if (prev_alloc_en) begin
            alloc_ready[prev_alloc_grant_id] = 1'b1;
        end
        // 2 cycle done/data
        if (prev_prev_alloc_en) begin
            alloc_done[prev_prev_alloc_grant_id] = prev_prev_alloc_done;
            alloc_er[prev_prev_alloc_grant_id] = prev_prev_alloc_err;
            alloc_frame_num[prev_prev_alloc_grant_id] = prev_prev_alloc_frame;
        end
    end

    // arbitration for router
    logic [PORT_NO-1:0] route_req;
    logic route_grant_valid;
    logic [PORT_NO_W-1:0] route_grant_id;

    // generate route request bus
    always_comb begin : routereqbus
        for (int port = 0; port < PORT_NO; port++) begin
            route_req[PORT_NO_W'(port)] = frame_done[PORT_NO_W'(port)] & !frame_er[PORT_NO_W'(port)];
        end
    end

    // arbiter
    /* verilator lint_off PINCONNECTEMPTY */
    generic_arbitration #(.N(PORT_NO)) ga_route (.clk, .n_rst, .requests(route_req), .grant_valid(route_grant_valid), .grant(), .grant_id(route_grant_id));
    /* verilator lint_on PINCONNECTEMPTY */

    // internal: router singals from mac table
    logic at_req_done;
    logic at_dest_hit;
    logic [PORT_NO_W-1:0] at_dest_port;

    // mac lookup table
    address_table at (
        .clk, .n_rst,
        .req_valid(route_grant_valid),
        .src_port(route_grant_id),
        .src_mac(src_mac[route_grant_id]),
        .dst_mac(dst_mac[route_grant_id]),
        // outputs
        .req_done(at_req_done),
        .dst_hit(at_dest_hit),
        .dst_port(at_dest_port)
    );
    // todo: potential issue if 2 one cycle pulses finish at the same time (1 could get dropped)
    // router
    router router_m (
        .clk, .n_rst,
        // cache
        .cache_done(at_req_done),
        .cache_hit(at_dest_hit),
        .dest_port(at_dest_port),
        // arb grant
        .grant({route_grant_id, route_grant_valid}), // {id, valid}
        // rx inputs (when it's done recieving), depends on which one is chosen by arb
        .rx_frame_num(rx_frame_num[route_grant_id]),
        .frame_len(frame_len[route_grant_id]), // rx frame length
        // tx inputs (when it's done sending), processes all
        .done_frame_num(done_frame_num),
        .tx_done(tx_done),
        .fifo_full(fifo_full),

        // outputs
        // tx outputs directly to txs
        .write_fifo(write_fifo),
        .write_frame_num(write_frame_num),
        .write_frame_len(write_frame_len),
        // deallocation requests to allocator
        .dealloc_k(router_dealloc_k)
    );
    // no router out mux needed since it handles that itself
endmodule

/* verilator lint_off UNUSEDPARAM */
/* verilator lint_off UNUSEDSIGNAL */
/* verilator lint_off VARHIDDEN */
