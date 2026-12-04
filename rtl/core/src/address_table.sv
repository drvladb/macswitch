`timescale 1ns / 10ps

/* verilator lint_off VARHIDDEN */
module address_table import switch_pkg::*;
(
    input logic clk,
    input logic n_rst,
    input logic req_valid,
    input logic [PORT_NO_W-1:0] src_port,
    input logic [47:0] src_mac,
    input logic [47:0] dst_mac,
    output logic req_done,
    output logic dst_hit,
    output logic [PORT_NO_W-1:0] dst_port
);

    logic req_done_n, dst_hit_n;
    logic [PORT_NO_W-1:0] dst_port_n;
    mac_entry_t mac_table [TABLE_SIZE], mac_table_n [TABLE_SIZE];
    logic [$clog2(TABLE_SIZE)-1:0] free_idx, smallest_idx;
    logic [$clog2(MAC_MAX_CNT)-1:0] smallest_cnt;
    logic src_hit;
    logic cnt_tick;

    flex_counter #(
        .SIZE(MAC_ROLLOVER_W)
    ) U1 (
        .clk(clk),
        .n_rst(n_rst),
        .clear(1'b0),
        .count_enable(1'b1),
        .rollover_val(MAC_ROLLOVER_W'(MAC_ROLLOVER)),
        /* verilator lint_off PINCONNECTEMPTY */
        .count_out(),
        /* verilator lint_on PINCONNECTEMPTY */
        .rollover_flag(cnt_tick)
    );

    always_comb begin
        req_done_n = req_valid;
        dst_hit_n = 1'b0;
        dst_port_n = '0;
        mac_table_n = mac_table;
        src_hit = 1'b0;
        for (int i = 0; i < TABLE_SIZE; i++) begin
            if (cnt_tick && mac_table[i].valid) begin
                if (mac_table[i].cnt <= 1) begin
                    mac_table_n[i].valid = 1'b0;
                    mac_table_n[i].cnt = '0;
                end else begin
                    mac_table_n[i].cnt = mac_table[i].cnt - 1;
                end
            end
            if (req_valid && mac_table[i].valid && mac_table[i].mac == src_mac) begin
                src_hit = 1'b1;
                mac_table_n[i].valid = 1'b1;
                mac_table_n[i].port = src_port;
                mac_table_n[i].cnt = MAC_MAX_CNT;
            end
        end
        if (req_valid) begin
            if (!src_hit && src_mac[40]) begin
                mac_table_n[free_idx].valid = 1'b1;
                mac_table_n[free_idx].mac = src_mac;
                mac_table_n[free_idx].port = src_port;
                mac_table_n[free_idx].cnt = MAC_MAX_CNT;
            end
            for (int i = 0; i < TABLE_SIZE; i++) begin
                if (mac_table[i].valid && mac_table[i].mac == dst_mac) begin
                    dst_hit_n = 1'b1;
                    dst_port_n = mac_table[i].port;
                end
            end
        end
    end

    always_comb begin : NEXT_IDX
        smallest_idx = '0;
        smallest_cnt = mac_table[0].cnt;
        for (int i = 0; i < TABLE_SIZE; i++) begin
            if (mac_table[i].cnt < smallest_cnt) begin
                smallest_idx = i[$clog2(TABLE_SIZE)-1:0];
                smallest_cnt = mac_table[i].cnt;
            end
        end
        free_idx = smallest_idx;
        for (int i = 0; i < TABLE_SIZE; i++) begin
            if (!mac_table[i].valid) begin
                free_idx = i[$clog2(TABLE_SIZE)-1:0];
                break;
            end
        end
    end : NEXT_IDX

    always_ff @(posedge clk or negedge n_rst) begin : REG
        if (!n_rst) begin
            req_done <= 1'b0;
            dst_hit <= 1'b0;
            dst_port <= '0;
            mac_table <= '{default: '0};
        end else begin
            req_done <= req_done_n;
            dst_hit <= dst_hit_n;
            dst_port <= dst_port_n;
            mac_table <= mac_table_n;
        end
    end : REG

endmodule

/* verilator lint_off VARHIDDEN */
