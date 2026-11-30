package switch_pkg;

    localparam PORT_NO = 4;
    localparam FRAME_NUM = 16;
    localparam FRAME_LEN = 1518;
    localparam FRAME_NUM_W = $clog2(FRAME_NUM);
    localparam FRAME_LEN_W = $clog2(FRAME_LEN + 1);

    localparam logic [FRAME_LEN_W-1:0] MIN_LEN = 'd64;
    localparam logic [31:0] CRC_POLY = 32'hEDB88320;
    localparam logic [31:0] CRC_RESIDUAL = 32'h2144DF1C;

endpackage
