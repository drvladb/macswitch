// Generic Aribitrator of resources
// Compatable with the ready / valid pattern
`timescale 1ns / 10ps
module generic_arbitration #(
    parameter N = 4,
    localparam int SN = $clog2(N)
) (
    input logic clk, n_rst,
    input logic [N-1:0] requests,
    output logic grant_valid,
    output logic [N-1:0] grant,
    output logic [SN-1:0] grant_id
);
    typedef struct {
        logic [N-1:0] val;
        logic [SN-1:0] id;
    } val_id;
    // functions

    // Compute a one hot to an array ID
    // todo: can this be replaced with math? should it
    function automatic logic [SN-1:0] oneone2id(logic [N-1:0] val);
        for (int i = 0; i < N; i++) begin
            if ((1 << i) == val) return i[SN-1:0];
        end
        $display("Reached 0 condition for oneone2id");
        return '0; // catch in sim
    endfunction

    function automatic val_id lowestone(logic [N-1:0] val);
        val_id r;
        r.val = '0;
        r.id = '0;
        for (int i = 0; i < N; i++) begin
            if (val[i]) begin
                r.val[i] = 1;
                r.id = i[SN-1:0];
                break;
            end
        end
        return r;
    endfunction

    function automatic logic [N-1:0] barrel(logic [N-1:0] val, logic [SN-1:0] i);
        return val >> i | val << (N - i);
    endfunction

    // actual arb logic
    // this is probably really bad time wise (fix, register?)
    val_id giw;
    logic [SN-1:0] prev, n_prev;
    logic [SN:0] sum;
    always_comb begin : ga_main
        grant_valid = |requests;
        giw = lowestone(barrel(requests, prev + 1)); // prev causes an overlap
        sum = {1'b0, giw.id} + {1'b0, prev} + (SN+1)'(1); // recover original id after shift
        grant_id = SN'(sum % N); // bad?
        grant = {N{1'b0}};
        grant[grant_id] = 1;
        if (grant_valid) begin
            n_prev = grant_id;
        end else begin
            n_prev = prev;
        end
    end

    // save previous
    always_ff @( posedge clk or negedge n_rst ) begin : ff_prev
        if (!n_rst) begin
            prev <= SN'(N-1); // make sure to reset to the last value
            // so that it works when N isn't pow(2)
        end else begin
            prev <= n_prev;
        end
    end
endmodule
