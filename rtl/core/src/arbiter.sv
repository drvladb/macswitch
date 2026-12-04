`timescale 1ns / 10ps
/* verilator lint_off UNUSEDPARAM */
/* verilator lint_off UNUSEDSIGNAL */
/* verilator lint_off VARHIDDEN */
module arbiter import switch_pkg::*;
#(
    parameter PORT_NO = switch_pkg::PORT_NO,
    parameter PORT_NO_W = switch_pkg::PORT_NO_W,
    parameter FRAME_LEN = switch_pkg::FRAME_LEN,
    parameter SRAM_ADDR_W = switch_pkg::SRAM_ADDR_W,
    parameter FRAME_NUM = switch_pkg::FRAME_NUM,
    parameter FRAME_NUM_W = switch_pkg::FRAME_NUM_W
) (
    // system
    input logic clk, n_rst,

    // requests (inputs) from RX <= writes only
    input logic [PORT_NO-1:0][SRAM_ADDR_W-1:0] rx_addr,
    input logic [PORT_NO-1:0][31:0] rx_data,
    input logic [PORT_NO-1:0][FRAME_NUM_W-1:0] rx_frame,
    input logic [PORT_NO-1:0] rx_valid,

    // requests (inputs) from TX <= reads only
    input logic [PORT_NO-1:0][SRAM_ADDR_W-1:0] tx_addr,
    input logic [PORT_NO-1:0][FRAME_NUM_W-1:0] tx_frame,
    input logic [PORT_NO-1:0] tx_valid,

    // responses (outputs) to RX <= writes
    output logic [PORT_NO-1:0] rx_ready,

    // responses (outputs) to TX <= reads
    output logic [PORT_NO-1:0] tx_ready,
    output logic [PORT_NO-1:0] tx_done,
    output logic [PORT_NO-1:0][31:0] tx_data,

    // sram signals
    output logic [FRAME_NUM-1:0] r_enable,
    output logic [FRAME_NUM-1:0] w_enable,
    output logic [FRAME_NUM-1:0][SRAM_ADDR_W-1:0] w_addr,
    output logic [FRAME_NUM-1:0][SRAM_ADDR_W-1:0] r_addr,
    input logic [FRAME_NUM-1:0][31:0] r_data,
    output logic [FRAME_NUM-1:0][31:0] w_data
);
    // pack requests into the format of
    // frame 0: ports 0000001 where port 0 is 1 = has a request on that frame
    // array needs to be double packed or else it isn't language complient 
    // (i suppose you can also use an output var to clean it up)
    function automatic logic [FRAME_NUM-1:0][PORT_NO-1:0] pack_requests (
        logic [PORT_NO-1:0] request_ready,
        logic [PORT_NO-1:0][FRAME_NUM_W-1:0] request_frame
    );
        logic [FRAME_NUM-1:0][PORT_NO-1:0] packedv;
        packedv = '0; // avoid x
        for (int i = 0; i < PORT_NO; i++) begin
            if (request_ready[i]) begin
                packedv[request_frame[i]][i] = 1'b1;
            end
        end
        return packedv;
    endfunction

    // pack requests
    // importantly, only one rx will be writing to a frame at a time
    // so no arbitration is required and it's request can be passed through directly
    // make sure to verify this with $onehot in tb
    logic [FRAME_NUM-1:0][PORT_NO-1:0] tx_req;
    always_comb begin : packreqs
        tx_req = pack_requests(tx_valid, tx_frame);
    end

    // arbitration, only for tx, see above
    logic [FRAME_NUM-1:0] a_grant_valid;
    logic [FRAME_NUM-1:0][PORT_NO_W-1:0] a_grant_id;
    genvar g;
    generate
        for (g = 0; g < FRAME_NUM; g++) begin
            /* verilator lint_off PINCONNECTEMPTY */
            generic_arbitration #(.N(PORT_NO)) ga (.clk, .n_rst, .requests(tx_req[g]), .grant_valid(a_grant_valid[g]), .grant_id(a_grant_id[g]), .grant());
            /* verilator lint_on PINCONNECTEMPTY */
        end
    endgenerate

    // unpack not needed since it's an where [i] (i = frame num) corrisponds to id of frame to grant

    // prev_winner saving
    // each frame has a winner saved, and bit 0 is whether there was a winner
    // todo: use a struct?
    prev_win_t [FRAME_NUM-1:0] prev_winner;
    prev_win_t [FRAME_NUM-1:0] n_prev_winner;

    always_ff @(posedge clk, negedge n_rst) begin
        if (!n_rst) begin
            for (int i = 0; i < FRAME_NUM; i++) prev_winner[i] <= prev_win_reset;
        end else begin
            prev_winner <= n_prev_winner;
        end
    end

    // do mem access, todo: if this is the critical path, as long as all 
    // paths are registered than it will still work (no timing guarantees)
    always_comb begin : sram_and_data
        // sram defaults
        for (int i = 0; i < FRAME_NUM; i++) begin
            r_enable[i] = 1'b0;
            w_enable[i] = 1'b0;
            r_addr[i] = '0;
            w_addr[i] = '0;
            w_data[i] = 32'hDEADBEEF;
            // clean winners from previous round
            n_prev_winner[i] = prev_win_reset;
        end
        // port defaults
        for (int i = 0; i < PORT_NO; i++) begin
            rx_ready[i] = 1'b0;
            tx_ready[i] = 1'b0;
            tx_done[i] = 1'b0;
            tx_data[i] = 32'hDEADBEEF;
        end
        // set read per mem
        for (int mem = 0; mem < FRAME_NUM; mem++) begin
            // set read on mem
            if (a_grant_valid[mem]) begin
                // there is a valid arbitrated read
                r_enable[mem] = 1'b1;
                r_addr[mem] = tx_addr[a_grant_id[mem]];

                // save the winners of this cycle
                n_prev_winner[mem].tx_winner = 1'b1;
                n_prev_winner[mem].tx_winner_id = a_grant_id[mem];
                // let the tx know we accepted its request
                tx_ready[a_grant_id[mem]] = 1'b1; // use current grant id
            end
            // return previous read if any
            if (prev_winner[mem].tx_winner) begin
                // there was a previous winner
                // let the tx know we finished its request
                tx_done[prev_winner[mem].tx_winner_id] = 1'b1;
                tx_data[prev_winner[mem].tx_winner_id] = r_data[mem];
                // will get reset automatically
            end
        end
        // set write per port
        for (int port = 0; port < PORT_NO; port++) begin
            // write on mem, see note above, guaranteed to be unique
            if (rx_valid[port]) begin
                w_enable[rx_frame[port]] = 1'b1;
                w_addr[rx_frame[port]] = rx_addr[port];
                w_data[rx_frame[port]] = rx_data[port];

                // save the winners of this cycle
                // NOT NEEDED
                // n_prev_winner[rx_frame[port]].rx_winner = 1'b1;
                // n_prev_winner[rx_frame[port]].rx_winner_id = port;
                // hack: ack same cycle to avoid having to store
                // might not be hack
                rx_ready[port] = 1'b1;
            end
        end
    end
endmodule
/* verilator lint_on UNUSEDPARAM */
/* verilator lint_on UNUSEDSIGNAL */
/* verilator lint_on VARHIDDEN */
