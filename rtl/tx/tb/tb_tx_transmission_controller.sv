module tb_tx_transmission_controller ();
    import switch_pkg::*;
    parameter int FRAME_W = FRAME_NUM_W;
    parameter int LEN_W = FRAME_LEN_W;
    localparam time CLK_PERIOD = 10ns;

    string test_name = "Instantiate DUT";
    logic clk = 1'b0;
    logic n_rst = 1'b1;

    // TX Read Controller
    logic frame_start; // Input
    logic [FRAME_W-1:0] frame_num; // Input
    logic [LEN_W-1:0] frame_len; // Input
    logic [7:0] tx_byte; // Input
    logic tx_valid; // Input
    logic tx_ready; // Output
    logic frame_data_done; // Input
    logic tx_frame_complete; // Output

    // CRC-32 (8 clock cycles / byte)
    logic crc_init, crc_en; // Output
    logic [7:0] crc_data_i; // Output
    logic crc_done; // Input
    logic [31:0] crc_out; // Input

    // TX PHY Interface
    logic [7:0] phy_byte; // Output
    logic phy_valid, phy_last; // Output
    logic phy_ready, phy_frame_done, tx_underrun; // Input

    // Router and configuration
    logic tx_done, tx_drop; // Output
    logic [FRAME_W-1:0] tx_done_frame; // Output

    always #(CLK_PERIOD / 2) clk = ~clk;

    tx_transmission_controller dut (
        .clk(clk), .n_rst(n_rst),
        .frame_start(frame_start), .frame_num(frame_num), .frame_len(frame_len),
        .tx_byte(tx_byte), .tx_valid(tx_valid), .tx_ready(tx_ready),
        .frame_data_done(frame_data_done), .tx_frame_complete(tx_frame_complete),
        .crc_init(crc_init), .crc_en(crc_en), .crc_data_i(crc_data_i),
        .crc_done(crc_done), .crc_out(crc_out),
        .phy_byte(phy_byte), .phy_valid(phy_valid), .phy_last(phy_last),
        .phy_ready(phy_ready), .phy_frame_done(phy_frame_done), .tx_underrun(tx_underrun),
        .tx_done(tx_done), .tx_drop(tx_drop), .tx_done_frame(tx_done_frame)
    );

    task automatic reset_dut;
        @(negedge clk);
        n_rst = 1'b0;
        repeat (2) @(negedge clk);
        n_rst = 1'b1;
        repeat (2) @(negedge clk);
    endtask

    task automatic send_frame(
        input logic [FRAME_W-1:0] frame,
        input logic [LEN_W-1:0] length,
        input logic [7:0] data[],
        input int data_len
    );
        frame_start = 1'b1;
        frame_num = frame;
        frame_len = length;
        @(negedge clk);
        frame_start = 1'b0;

        for (int i = 0; i < data_len; i++) begin
            tx_byte = data[i];
            tx_valid = 1'b1;
            @(negedge clk);
            while (!tx_ready) begin
                @(negedge clk);
            end
            tx_valid = 1'b0;
            @(negedge clk);
        end

        frame_data_done = 1'b1;
        @(negedge clk);
        frame_data_done = 1'b0;
    endtask

    task automatic crc_completion(input logic [31:0] crc);
        @(negedge clk);
        crc_done = 1'b1;
        crc_out = crc;
        @(negedge clk);
        crc_done = 1'b0;
        crc_out = 32'h00000000;
    endtask

    initial begin
        reset_dut();
        // Additional testbench stimulus can be added here
        $finish;
    end



endmodule