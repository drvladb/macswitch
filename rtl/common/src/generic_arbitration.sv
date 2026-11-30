/*
function oneone2id([N-1:0] bus) -> [SN-1:0]
=> get the index of the one high value in a
bus, 0 if all values are 0, ub if more then one
function lowestone([N-1:0] bus) -> [N-1:0] =>
return the lowest (lsb) one, all other zeros
function barrel([N-1:0] bus, [SN-1:0] i) -> [N1:0] =>
k = val >> i | val << (len - i)
ret k[N-1:0]
grant_valid = |request
giw = lowestone(barrel(request, prev + 1)) //
prev causes an overlap
gi = recover original id
grant = gi
grant_id = oneone2id(gi)
if (|requests) n_prev = grant_id else n_prev
= prev
*/
// Generic Aribitrator of resources
// Compatable with the ready / valid pattern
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
    // functions

    // Compute a one hot to an array ID
    // todo: can this be replaced with math? should it
    function automatic logic [SN-1:0] oneone2id(logic [N-1:0] val);
        for (int i = 0; i < N; i++) begin
            if ((1 << i) == val) return i[SN-1:0];
        end
        $display("Reached invalid condition for oneone2id");
        return '0; // catch in sim
    endfunction

endmodule
