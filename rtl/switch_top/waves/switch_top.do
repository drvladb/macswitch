onerror {resume}
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\rxd[0][3] , \rxd[0][2] , \rxd[0][1] , \rxd[0][0] }} rxd0
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\txd[0][3] , \txd[0][2] , \txd[0][1] , \txd[0][0] }} txd0
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\w_data[0][31] , \w_data[0][30] , \w_data[0][29] , \w_data[0][28] , \w_data[0][27] , \w_data[0][26] , \w_data[0][25] , \w_data[0][24] , \w_data[0][23] , \w_data[0][22] , \w_data[0][21] , \w_data[0][20] , \w_data[0][19] , \w_data[0][18] , \w_data[0][17] , \w_data[0][16] , \w_data[0][15] , \w_data[0][14] , \w_data[0][13] , \w_data[0][12] , \w_data[0][11] , \w_data[0][10] , \w_data[0][9] , \w_data[0][8] , \w_data[0][7] , \w_data[0][6] , \w_data[0][5] , \w_data[0][4] , \w_data[0][3] , \w_data[0][2] , \w_data[0][1] , \w_data[0][0] }} w_data0
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\w_frame[0][1] , \w_frame[0][0] }} w_frame0
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\w_addr[0][8] , \w_addr[0][7] , \w_addr[0][6] , \w_addr[0][5] , \w_addr[0][4] , \w_addr[0][3] , \w_addr[0][2] , \w_addr[0][1] , \w_addr[0][0] }} w_addr0
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\rx_frame_num[0][1] , \rx_frame_num[0][0] }} frame_num0
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\frame_len[0][10] , \frame_len[0][9] , \frame_len[0][8] , \frame_len[0][7] , \frame_len[0][6] , \frame_len[0][5] , \frame_len[0][4] , \frame_len[0][3] , \frame_len[0][2] , \frame_len[0][1] , \frame_len[0][0] }} frame_len0
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\src_mac[0][47] , \src_mac[0][46] , \src_mac[0][45] , \src_mac[0][44] , \src_mac[0][43] , \src_mac[0][42] , \src_mac[0][41] , \src_mac[0][40] , \src_mac[0][39] , \src_mac[0][38] , \src_mac[0][37] , \src_mac[0][36] , \src_mac[0][35] , \src_mac[0][34] , \src_mac[0][33] , \src_mac[0][32] , \src_mac[0][31] , \src_mac[0][30] , \src_mac[0][29] , \src_mac[0][28] , \src_mac[0][27] , \src_mac[0][26] , \src_mac[0][25] , \src_mac[0][24] , \src_mac[0][23] , \src_mac[0][22] , \src_mac[0][21] , \src_mac[0][20] , \src_mac[0][19] , \src_mac[0][18] , \src_mac[0][17] , \src_mac[0][16] , \src_mac[0][15] , \src_mac[0][14] , \src_mac[0][13] , \src_mac[0][12] , \src_mac[0][11] , \src_mac[0][10] , \src_mac[0][9] , \src_mac[0][8] , \src_mac[0][7] , \src_mac[0][6] , \src_mac[0][5] , \src_mac[0][4] , \src_mac[0][3] , \src_mac[0][2] , \src_mac[0][1] , \src_mac[0][0] }} src_mac0
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\dst_mac[0][47] , \dst_mac[0][46] , \dst_mac[0][45] , \dst_mac[0][44] , \dst_mac[0][43] , \dst_mac[0][42] , \dst_mac[0][41] , \dst_mac[0][40] , \dst_mac[0][39] , \dst_mac[0][38] , \dst_mac[0][37] , \dst_mac[0][36] , \dst_mac[0][35] , \dst_mac[0][34] , \dst_mac[0][33] , \dst_mac[0][32] , \dst_mac[0][31] , \dst_mac[0][30] , \dst_mac[0][29] , \dst_mac[0][28] , \dst_mac[0][27] , \dst_mac[0][26] , \dst_mac[0][25] , \dst_mac[0][24] , \dst_mac[0][23] , \dst_mac[0][22] , \dst_mac[0][21] , \dst_mac[0][20] , \dst_mac[0][19] , \dst_mac[0][18] , \dst_mac[0][17] , \dst_mac[0][16] , \dst_mac[0][15] , \dst_mac[0][14] , \dst_mac[0][13] , \dst_mac[0][12] , \dst_mac[0][11] , \dst_mac[0][10] , \dst_mac[0][9] , \dst_mac[0][8] , \dst_mac[0][7] , \dst_mac[0][6] , \dst_mac[0][5] , \dst_mac[0][4] , \dst_mac[0][3] , \dst_mac[0][2] , \dst_mac[0][1] , \dst_mac[0][0] }} dst_mac0
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\alloc_frame_num[0][1] , \alloc_frame_num[0][0] }} alloc_frame_num0
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\write_frame_len[0][10] , \write_frame_len[0][9] , \write_frame_len[0][8] , \write_frame_len[0][7] , \write_frame_len[0][6] , \write_frame_len[0][5] , \write_frame_len[0][4] , \write_frame_len[0][3] , \write_frame_len[0][2] , \write_frame_len[0][1] , \write_frame_len[0][0] }} write_frame_len0
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\write_frame_num[0][1] , \write_frame_num[0][0] }} write_frame_num0
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\r_frame[0][1] , \r_frame[0][0] }} r_frame0
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\r_addr[0][8] , \r_addr[0][7] , \r_addr[0][6] , \r_addr[0][5] , \r_addr[0][4] , \r_addr[0][3] , \r_addr[0][2] , \r_addr[0][1] , \r_addr[0][0] }} r_addr0
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\r_data[0][31] , \r_data[0][30] , \r_data[0][29] , \r_data[0][28] , \r_data[0][27] , \r_data[0][26] , \r_data[0][25] , \r_data[0][24] , \r_data[0][23] , \r_data[0][22] , \r_data[0][21] , \r_data[0][20] , \r_data[0][19] , \r_data[0][18] , \r_data[0][17] , \r_data[0][16] , \r_data[0][15] , \r_data[0][14] , \r_data[0][13] , \r_data[0][12] , \r_data[0][11] , \r_data[0][10] , \r_data[0][9] , \r_data[0][8] , \r_data[0][7] , \r_data[0][6] , \r_data[0][5] , \r_data[0][4] , \r_data[0][3] , \r_data[0][2] , \r_data[0][1] , \r_data[0][0] }} r_data0
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\done_frame_num[0][1] , \done_frame_num[0][0] }} done_frame_num0
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\rxd[1][3] , \rxd[1][2] , \rxd[1][1] , \rxd[1][0] }} rxd1
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\txd[1][3] , \txd[1][2] , \txd[1][1] , \txd[1][0] }} txd1
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\w_data[1][31] , \w_data[1][30] , \w_data[1][29] , \w_data[1][28] , \w_data[1][27] , \w_data[1][26] , \w_data[1][25] , \w_data[1][24] , \w_data[1][23] , \w_data[1][22] , \w_data[1][21] , \w_data[1][20] , \w_data[1][19] , \w_data[1][18] , \w_data[1][17] , \w_data[1][16] , \w_data[1][15] , \w_data[1][14] , \w_data[1][13] , \w_data[1][12] , \w_data[1][11] , \w_data[1][10] , \w_data[1][9] , \w_data[1][8] , \w_data[1][7] , \w_data[1][6] , \w_data[1][5] , \w_data[1][4] , \w_data[1][3] , \w_data[1][2] , \w_data[1][1] , \w_data[1][0] }} w_data1
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\w_frame[1][1] , \w_frame[1][0] }} w_frame1
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\w_addr[1][8] , \w_addr[1][7] , \w_addr[1][6] , \w_addr[1][5] , \w_addr[1][4] , \w_addr[1][3] , \w_addr[1][2] , \w_addr[1][1] , \w_addr[1][0] }} w_addr1
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\rx_frame_num[1][1] , \rx_frame_num[1][0] }} frame_num1
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\frame_len[1][10] , \frame_len[1][9] , \frame_len[1][8] , \frame_len[1][7] , \frame_len[1][6] , \frame_len[1][5] , \frame_len[1][4] , \frame_len[1][3] , \frame_len[1][2] , \frame_len[1][1] , \frame_len[1][0] }} frame_len1
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\src_mac[1][47] , \src_mac[1][46] , \src_mac[1][45] , \src_mac[1][44] , \src_mac[1][43] , \src_mac[1][42] , \src_mac[1][41] , \src_mac[1][40] , \src_mac[1][39] , \src_mac[1][38] , \src_mac[1][37] , \src_mac[1][36] , \src_mac[1][35] , \src_mac[1][34] , \src_mac[1][33] , \src_mac[1][32] , \src_mac[1][31] , \src_mac[1][30] , \src_mac[1][29] , \src_mac[1][28] , \src_mac[1][27] , \src_mac[1][26] , \src_mac[1][25] , \src_mac[1][24] , \src_mac[1][23] , \src_mac[1][22] , \src_mac[1][21] , \src_mac[1][20] , \src_mac[1][19] , \src_mac[1][18] , \src_mac[1][17] , \src_mac[1][16] , \src_mac[1][15] , \src_mac[1][14] , \src_mac[1][13] , \src_mac[1][12] , \src_mac[1][11] , \src_mac[1][10] , \src_mac[1][9] , \src_mac[1][8] , \src_mac[1][7] , \src_mac[1][6] , \src_mac[1][5] , \src_mac[1][4] , \src_mac[1][3] , \src_mac[1][2] , \src_mac[1][1] , \src_mac[1][0] }} src_mac1
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\dst_mac[1][47] , \dst_mac[1][46] , \dst_mac[1][45] , \dst_mac[1][44] , \dst_mac[1][43] , \dst_mac[1][42] , \dst_mac[1][41] , \dst_mac[1][40] , \dst_mac[1][39] , \dst_mac[1][38] , \dst_mac[1][37] , \dst_mac[1][36] , \dst_mac[1][35] , \dst_mac[1][34] , \dst_mac[1][33] , \dst_mac[1][32] , \dst_mac[1][31] , \dst_mac[1][30] , \dst_mac[1][29] , \dst_mac[1][28] , \dst_mac[1][27] , \dst_mac[1][26] , \dst_mac[1][25] , \dst_mac[1][24] , \dst_mac[1][23] , \dst_mac[1][22] , \dst_mac[1][21] , \dst_mac[1][20] , \dst_mac[1][19] , \dst_mac[1][18] , \dst_mac[1][17] , \dst_mac[1][16] , \dst_mac[1][15] , \dst_mac[1][14] , \dst_mac[1][13] , \dst_mac[1][12] , \dst_mac[1][11] , \dst_mac[1][10] , \dst_mac[1][9] , \dst_mac[1][8] , \dst_mac[1][7] , \dst_mac[1][6] , \dst_mac[1][5] , \dst_mac[1][4] , \dst_mac[1][3] , \dst_mac[1][2] , \dst_mac[1][1] , \dst_mac[1][0] }} dst_mac1
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\alloc_frame_num[1][1] , \alloc_frame_num[1][0] }} alloc_frame_num1
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\write_frame_len[1][10] , \write_frame_len[1][9] , \write_frame_len[1][8] , \write_frame_len[1][7] , \write_frame_len[1][6] , \write_frame_len[1][5] , \write_frame_len[1][4] , \write_frame_len[1][3] , \write_frame_len[1][2] , \write_frame_len[1][1] , \write_frame_len[1][0] }} write_frame_len1
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\write_frame_num[1][1] , \write_frame_num[1][0] }} write_frame_num1
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\r_frame[1][1] , \r_frame[1][0] }} r_frame1
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\r_addr[1][8] , \r_addr[1][7] , \r_addr[1][6] , \r_addr[1][5] , \r_addr[1][4] , \r_addr[1][3] , \r_addr[1][2] , \r_addr[1][1] , \r_addr[1][0] }} r_addr1
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\r_data[1][31] , \r_data[1][30] , \r_data[1][29] , \r_data[1][28] , \r_data[1][27] , \r_data[1][26] , \r_data[1][25] , \r_data[1][24] , \r_data[1][23] , \r_data[1][22] , \r_data[1][21] , \r_data[1][20] , \r_data[1][19] , \r_data[1][18] , \r_data[1][17] , \r_data[1][16] , \r_data[1][15] , \r_data[1][14] , \r_data[1][13] , \r_data[1][12] , \r_data[1][11] , \r_data[1][10] , \r_data[1][9] , \r_data[1][8] , \r_data[1][7] , \r_data[1][6] , \r_data[1][5] , \r_data[1][4] , \r_data[1][3] , \r_data[1][2] , \r_data[1][1] , \r_data[1][0] }} r_data1
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\done_frame_num[1][1] , \done_frame_num[1][0] }} done_frame_num1
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\rxd[2][3] , \rxd[2][2] , \rxd[2][1] , \rxd[2][0] }} rxd2
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\txd[2][3] , \txd[2][2] , \txd[2][1] , \txd[2][0] }} txd2
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\w_data[2][31] , \w_data[2][30] , \w_data[2][29] , \w_data[2][28] , \w_data[2][27] , \w_data[2][26] , \w_data[2][25] , \w_data[2][24] , \w_data[2][23] , \w_data[2][22] , \w_data[2][21] , \w_data[2][20] , \w_data[2][19] , \w_data[2][18] , \w_data[2][17] , \w_data[2][16] , \w_data[2][15] , \w_data[2][14] , \w_data[2][13] , \w_data[2][12] , \w_data[2][11] , \w_data[2][10] , \w_data[2][9] , \w_data[2][8] , \w_data[2][7] , \w_data[2][6] , \w_data[2][5] , \w_data[2][4] , \w_data[2][3] , \w_data[2][2] , \w_data[2][1] , \w_data[2][0] }} w_data2
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\w_frame[2][1] , \w_frame[2][0] }} w_frame2
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\w_addr[2][8] , \w_addr[2][7] , \w_addr[2][6] , \w_addr[2][5] , \w_addr[2][4] , \w_addr[2][3] , \w_addr[2][2] , \w_addr[2][1] , \w_addr[2][0] }} w_addr2
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\rx_frame_num[2][1] , \rx_frame_num[2][0] }} frame_num2
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\frame_len[2][10] , \frame_len[2][9] , \frame_len[2][8] , \frame_len[2][7] , \frame_len[2][6] , \frame_len[2][5] , \frame_len[2][4] , \frame_len[2][3] , \frame_len[2][2] , \frame_len[2][1] , \frame_len[2][0] }} frame_len2
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\src_mac[2][47] , \src_mac[2][46] , \src_mac[2][45] , \src_mac[2][44] , \src_mac[2][43] , \src_mac[2][42] , \src_mac[2][41] , \src_mac[2][40] , \src_mac[2][39] , \src_mac[2][38] , \src_mac[2][37] , \src_mac[2][36] , \src_mac[2][35] , \src_mac[2][34] , \src_mac[2][33] , \src_mac[2][32] , \src_mac[2][31] , \src_mac[2][30] , \src_mac[2][29] , \src_mac[2][28] , \src_mac[2][27] , \src_mac[2][26] , \src_mac[2][25] , \src_mac[2][24] , \src_mac[2][23] , \src_mac[2][22] , \src_mac[2][21] , \src_mac[2][20] , \src_mac[2][19] , \src_mac[2][18] , \src_mac[2][17] , \src_mac[2][16] , \src_mac[2][15] , \src_mac[2][14] , \src_mac[2][13] , \src_mac[2][12] , \src_mac[2][11] , \src_mac[2][10] , \src_mac[2][9] , \src_mac[2][8] , \src_mac[2][7] , \src_mac[2][6] , \src_mac[2][5] , \src_mac[2][4] , \src_mac[2][3] , \src_mac[2][2] , \src_mac[2][1] , \src_mac[2][0] }} src_mac2
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\dst_mac[2][47] , \dst_mac[2][46] , \dst_mac[2][45] , \dst_mac[2][44] , \dst_mac[2][43] , \dst_mac[2][42] , \dst_mac[2][41] , \dst_mac[2][40] , \dst_mac[2][39] , \dst_mac[2][38] , \dst_mac[2][37] , \dst_mac[2][36] , \dst_mac[2][35] , \dst_mac[2][34] , \dst_mac[2][33] , \dst_mac[2][32] , \dst_mac[2][31] , \dst_mac[2][30] , \dst_mac[2][29] , \dst_mac[2][28] , \dst_mac[2][27] , \dst_mac[2][26] , \dst_mac[2][25] , \dst_mac[2][24] , \dst_mac[2][23] , \dst_mac[2][22] , \dst_mac[2][21] , \dst_mac[2][20] , \dst_mac[2][19] , \dst_mac[2][18] , \dst_mac[2][17] , \dst_mac[2][16] , \dst_mac[2][15] , \dst_mac[2][14] , \dst_mac[2][13] , \dst_mac[2][12] , \dst_mac[2][11] , \dst_mac[2][10] , \dst_mac[2][9] , \dst_mac[2][8] , \dst_mac[2][7] , \dst_mac[2][6] , \dst_mac[2][5] , \dst_mac[2][4] , \dst_mac[2][3] , \dst_mac[2][2] , \dst_mac[2][1] , \dst_mac[2][0] }} dst_mac2
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\alloc_frame_num[2][1] , \alloc_frame_num[2][0] }} alloc_frame_num2
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\write_frame_len[2][10] , \write_frame_len[2][9] , \write_frame_len[2][8] , \write_frame_len[2][7] , \write_frame_len[2][6] , \write_frame_len[2][5] , \write_frame_len[2][4] , \write_frame_len[2][3] , \write_frame_len[2][2] , \write_frame_len[2][1] , \write_frame_len[2][0] }} write_frame_len2
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\write_frame_num[2][1] , \write_frame_num[2][0] }} write_frame_num2
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\r_frame[2][1] , \r_frame[2][0] }} r_frame2
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\r_addr[2][8] , \r_addr[2][7] , \r_addr[2][6] , \r_addr[2][5] , \r_addr[2][4] , \r_addr[2][3] , \r_addr[2][2] , \r_addr[2][1] , \r_addr[2][0] }} r_addr2
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\r_data[2][31] , \r_data[2][30] , \r_data[2][29] , \r_data[2][28] , \r_data[2][27] , \r_data[2][26] , \r_data[2][25] , \r_data[2][24] , \r_data[2][23] , \r_data[2][22] , \r_data[2][21] , \r_data[2][20] , \r_data[2][19] , \r_data[2][18] , \r_data[2][17] , \r_data[2][16] , \r_data[2][15] , \r_data[2][14] , \r_data[2][13] , \r_data[2][12] , \r_data[2][11] , \r_data[2][10] , \r_data[2][9] , \r_data[2][8] , \r_data[2][7] , \r_data[2][6] , \r_data[2][5] , \r_data[2][4] , \r_data[2][3] , \r_data[2][2] , \r_data[2][1] , \r_data[2][0] }} r_data2
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\done_frame_num[2][1] , \done_frame_num[2][0] }} done_frame_num2
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\rxd[3][3] , \rxd[3][2] , \rxd[3][1] , \rxd[3][0] }} rxd3
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\txd[3][3] , \txd[3][2] , \txd[3][1] , \txd[3][0] }} txd3
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\w_data[3][31] , \w_data[3][30] , \w_data[3][29] , \w_data[3][28] , \w_data[3][27] , \w_data[3][26] , \w_data[3][25] , \w_data[3][24] , \w_data[3][23] , \w_data[3][22] , \w_data[3][21] , \w_data[3][20] , \w_data[3][19] , \w_data[3][18] , \w_data[3][17] , \w_data[3][16] , \w_data[3][15] , \w_data[3][14] , \w_data[3][13] , \w_data[3][12] , \w_data[3][11] , \w_data[3][10] , \w_data[3][9] , \w_data[3][8] , \w_data[3][7] , \w_data[3][6] , \w_data[3][5] , \w_data[3][4] , \w_data[3][3] , \w_data[3][2] , \w_data[3][1] , \w_data[3][0] }} w_data3
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\w_frame[3][1] , \w_frame[3][0] }} w_frame3
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\w_addr[3][8] , \w_addr[3][7] , \w_addr[3][6] , \w_addr[3][5] , \w_addr[3][4] , \w_addr[3][3] , \w_addr[3][2] , \w_addr[3][1] , \w_addr[3][0] }} w_addr3
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\rx_frame_num[3][1] , \rx_frame_num[3][0] }} frame_num3
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\frame_len[3][10] , \frame_len[3][9] , \frame_len[3][8] , \frame_len[3][7] , \frame_len[3][6] , \frame_len[3][5] , \frame_len[3][4] , \frame_len[3][3] , \frame_len[3][2] , \frame_len[3][1] , \frame_len[3][0] }} frame_len3
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\src_mac[3][47] , \src_mac[3][46] , \src_mac[3][45] , \src_mac[3][44] , \src_mac[3][43] , \src_mac[3][42] , \src_mac[3][41] , \src_mac[3][40] , \src_mac[3][39] , \src_mac[3][38] , \src_mac[3][37] , \src_mac[3][36] , \src_mac[3][35] , \src_mac[3][34] , \src_mac[3][33] , \src_mac[3][32] , \src_mac[3][31] , \src_mac[3][30] , \src_mac[3][29] , \src_mac[3][28] , \src_mac[3][27] , \src_mac[3][26] , \src_mac[3][25] , \src_mac[3][24] , \src_mac[3][23] , \src_mac[3][22] , \src_mac[3][21] , \src_mac[3][20] , \src_mac[3][19] , \src_mac[3][18] , \src_mac[3][17] , \src_mac[3][16] , \src_mac[3][15] , \src_mac[3][14] , \src_mac[3][13] , \src_mac[3][12] , \src_mac[3][11] , \src_mac[3][10] , \src_mac[3][9] , \src_mac[3][8] , \src_mac[3][7] , \src_mac[3][6] , \src_mac[3][5] , \src_mac[3][4] , \src_mac[3][3] , \src_mac[3][2] , \src_mac[3][1] , \src_mac[3][0] }} src_mac3
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\dst_mac[3][47] , \dst_mac[3][46] , \dst_mac[3][45] , \dst_mac[3][44] , \dst_mac[3][43] , \dst_mac[3][42] , \dst_mac[3][41] , \dst_mac[3][40] , \dst_mac[3][39] , \dst_mac[3][38] , \dst_mac[3][37] , \dst_mac[3][36] , \dst_mac[3][35] , \dst_mac[3][34] , \dst_mac[3][33] , \dst_mac[3][32] , \dst_mac[3][31] , \dst_mac[3][30] , \dst_mac[3][29] , \dst_mac[3][28] , \dst_mac[3][27] , \dst_mac[3][26] , \dst_mac[3][25] , \dst_mac[3][24] , \dst_mac[3][23] , \dst_mac[3][22] , \dst_mac[3][21] , \dst_mac[3][20] , \dst_mac[3][19] , \dst_mac[3][18] , \dst_mac[3][17] , \dst_mac[3][16] , \dst_mac[3][15] , \dst_mac[3][14] , \dst_mac[3][13] , \dst_mac[3][12] , \dst_mac[3][11] , \dst_mac[3][10] , \dst_mac[3][9] , \dst_mac[3][8] , \dst_mac[3][7] , \dst_mac[3][6] , \dst_mac[3][5] , \dst_mac[3][4] , \dst_mac[3][3] , \dst_mac[3][2] , \dst_mac[3][1] , \dst_mac[3][0] }} dst_mac3
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\alloc_frame_num[3][1] , \alloc_frame_num[3][0] }} alloc_frame_num3
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\write_frame_len[3][10] , \write_frame_len[3][9] , \write_frame_len[3][8] , \write_frame_len[3][7] , \write_frame_len[3][6] , \write_frame_len[3][5] , \write_frame_len[3][4] , \write_frame_len[3][3] , \write_frame_len[3][2] , \write_frame_len[3][1] , \write_frame_len[3][0] }} write_frame_len3
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\write_frame_num[3][1] , \write_frame_num[3][0] }} write_frame_num3
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\r_frame[3][1] , \r_frame[3][0] }} r_frame3
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\r_addr[3][8] , \r_addr[3][7] , \r_addr[3][6] , \r_addr[3][5] , \r_addr[3][4] , \r_addr[3][3] , \r_addr[3][2] , \r_addr[3][1] , \r_addr[3][0] }} r_addr3
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\r_data[3][31] , \r_data[3][30] , \r_data[3][29] , \r_data[3][28] , \r_data[3][27] , \r_data[3][26] , \r_data[3][25] , \r_data[3][24] , \r_data[3][23] , \r_data[3][22] , \r_data[3][21] , \r_data[3][20] , \r_data[3][19] , \r_data[3][18] , \r_data[3][17] , \r_data[3][16] , \r_data[3][15] , \r_data[3][14] , \r_data[3][13] , \r_data[3][12] , \r_data[3][11] , \r_data[3][10] , \r_data[3][9] , \r_data[3][8] , \r_data[3][7] , \r_data[3][6] , \r_data[3][5] , \r_data[3][4] , \r_data[3][3] , \r_data[3][2] , \r_data[3][1] , \r_data[3][0] }} r_data3
quietly virtual signal -install /tb_switch_top/DUT { (context /tb_switch_top/DUT )&{\done_frame_num[3][1] , \done_frame_num[3][0] }} done_frame_num3
# MAC bit 0 stays zero: reset clears it and learning requires !src_mac[0].
quietly virtual signal -install /tb_switch_top/DUT/core_top/at { (context /tb_switch_top/DUT/core_top/at )&{\mac_table[0][mac][47] , \mac_table[0][mac][46] , \mac_table[0][mac][45] , \mac_table[0][mac][44] , \mac_table[0][mac][43] , \mac_table[0][mac][42] , \mac_table[0][mac][41] , \mac_table[0][mac][40] , \mac_table[0][mac][39] , \mac_table[0][mac][38] , \mac_table[0][mac][37] , \mac_table[0][mac][36] , \mac_table[0][mac][35] , \mac_table[0][mac][34] , \mac_table[0][mac][33] , \mac_table[0][mac][32] , \mac_table[0][mac][31] , \mac_table[0][mac][30] , \mac_table[0][mac][29] , \mac_table[0][mac][28] , \mac_table[0][mac][27] , \mac_table[0][mac][26] , \mac_table[0][mac][25] , \mac_table[0][mac][24] , \mac_table[0][mac][23] , \mac_table[0][mac][22] , \mac_table[0][mac][21] , \mac_table[0][mac][20] , \mac_table[0][mac][19] , \mac_table[0][mac][18] , \mac_table[0][mac][17] , \mac_table[0][mac][16] , \mac_table[0][mac][15] , \mac_table[0][mac][14] , \mac_table[0][mac][13] , \mac_table[0][mac][12] , \mac_table[0][mac][11] , \mac_table[0][mac][10] , \mac_table[0][mac][9] , \mac_table[0][mac][8] , \mac_table[0][mac][7] , \mac_table[0][mac][6] , \mac_table[0][mac][5] , \mac_table[0][mac][4] , \mac_table[0][mac][3] , \mac_table[0][mac][2] , \mac_table[0][mac][1] , 1'b0}} mac_table_mac0
quietly virtual signal -install /tb_switch_top/DUT/core_top/at { (context /tb_switch_top/DUT/core_top/at )&{\mac_table[0][port][1] , \mac_table[0][port][0] }} mac_table_port0
quietly virtual signal -install /tb_switch_top/DUT/core_top/at { (context /tb_switch_top/DUT/core_top/at )&{\mac_table[0][cnt][9] , \mac_table[0][cnt][8] , \mac_table[0][cnt][7] , \mac_table[0][cnt][6] , \mac_table[0][cnt][5] , \mac_table[0][cnt][4] , \mac_table[0][cnt][3] , \mac_table[0][cnt][2] , \mac_table[0][cnt][1] , \mac_table[0][cnt][0] }} mac_table_cnt0
quietly virtual signal -install /tb_switch_top/DUT/core_top/at { (context /tb_switch_top/DUT/core_top/at )&{\mac_table[1][mac][47] , \mac_table[1][mac][46] , \mac_table[1][mac][45] , \mac_table[1][mac][44] , \mac_table[1][mac][43] , \mac_table[1][mac][42] , \mac_table[1][mac][41] , \mac_table[1][mac][40] , \mac_table[1][mac][39] , \mac_table[1][mac][38] , \mac_table[1][mac][37] , \mac_table[1][mac][36] , \mac_table[1][mac][35] , \mac_table[1][mac][34] , \mac_table[1][mac][33] , \mac_table[1][mac][32] , \mac_table[1][mac][31] , \mac_table[1][mac][30] , \mac_table[1][mac][29] , \mac_table[1][mac][28] , \mac_table[1][mac][27] , \mac_table[1][mac][26] , \mac_table[1][mac][25] , \mac_table[1][mac][24] , \mac_table[1][mac][23] , \mac_table[1][mac][22] , \mac_table[1][mac][21] , \mac_table[1][mac][20] , \mac_table[1][mac][19] , \mac_table[1][mac][18] , \mac_table[1][mac][17] , \mac_table[1][mac][16] , \mac_table[1][mac][15] , \mac_table[1][mac][14] , \mac_table[1][mac][13] , \mac_table[1][mac][12] , \mac_table[1][mac][11] , \mac_table[1][mac][10] , \mac_table[1][mac][9] , \mac_table[1][mac][8] , \mac_table[1][mac][7] , \mac_table[1][mac][6] , \mac_table[1][mac][5] , \mac_table[1][mac][4] , \mac_table[1][mac][3] , \mac_table[1][mac][2] , \mac_table[1][mac][1] , 1'b0}} mac_table_mac1
quietly virtual signal -install /tb_switch_top/DUT/core_top/at { (context /tb_switch_top/DUT/core_top/at )&{\mac_table[1][port][1] , \mac_table[1][port][0] }} mac_table_port1
quietly virtual signal -install /tb_switch_top/DUT/core_top/at { (context /tb_switch_top/DUT/core_top/at )&{\mac_table[1][cnt][9] , \mac_table[1][cnt][8] , \mac_table[1][cnt][7] , \mac_table[1][cnt][6] , \mac_table[1][cnt][5] , \mac_table[1][cnt][4] , \mac_table[1][cnt][3] , \mac_table[1][cnt][2] , \mac_table[1][cnt][1] , \mac_table[1][cnt][0] }} mac_table_cnt1
quietly virtual signal -install /tb_switch_top/DUT/core_top/at { (context /tb_switch_top/DUT/core_top/at )&{\mac_table[2][mac][47] , \mac_table[2][mac][46] , \mac_table[2][mac][45] , \mac_table[2][mac][44] , \mac_table[2][mac][43] , \mac_table[2][mac][42] , \mac_table[2][mac][41] , \mac_table[2][mac][40] , \mac_table[2][mac][39] , \mac_table[2][mac][38] , \mac_table[2][mac][37] , \mac_table[2][mac][36] , \mac_table[2][mac][35] , \mac_table[2][mac][34] , \mac_table[2][mac][33] , \mac_table[2][mac][32] , \mac_table[2][mac][31] , \mac_table[2][mac][30] , \mac_table[2][mac][29] , \mac_table[2][mac][28] , \mac_table[2][mac][27] , \mac_table[2][mac][26] , \mac_table[2][mac][25] , \mac_table[2][mac][24] , \mac_table[2][mac][23] , \mac_table[2][mac][22] , \mac_table[2][mac][21] , \mac_table[2][mac][20] , \mac_table[2][mac][19] , \mac_table[2][mac][18] , \mac_table[2][mac][17] , \mac_table[2][mac][16] , \mac_table[2][mac][15] , \mac_table[2][mac][14] , \mac_table[2][mac][13] , \mac_table[2][mac][12] , \mac_table[2][mac][11] , \mac_table[2][mac][10] , \mac_table[2][mac][9] , \mac_table[2][mac][8] , \mac_table[2][mac][7] , \mac_table[2][mac][6] , \mac_table[2][mac][5] , \mac_table[2][mac][4] , \mac_table[2][mac][3] , \mac_table[2][mac][2] , \mac_table[2][mac][1] , 1'b0}} mac_table_mac2
quietly virtual signal -install /tb_switch_top/DUT/core_top/at { (context /tb_switch_top/DUT/core_top/at )&{\mac_table[2][port][1] , \mac_table[2][port][0] }} mac_table_port2
quietly virtual signal -install /tb_switch_top/DUT/core_top/at { (context /tb_switch_top/DUT/core_top/at )&{\mac_table[2][cnt][9] , \mac_table[2][cnt][8] , \mac_table[2][cnt][7] , \mac_table[2][cnt][6] , \mac_table[2][cnt][5] , \mac_table[2][cnt][4] , \mac_table[2][cnt][3] , \mac_table[2][cnt][2] , \mac_table[2][cnt][1] , \mac_table[2][cnt][0] }} mac_table_cnt2
quietly virtual signal -install /tb_switch_top/DUT/core_top/at { (context /tb_switch_top/DUT/core_top/at )&{\mac_table[3][mac][47] , \mac_table[3][mac][46] , \mac_table[3][mac][45] , \mac_table[3][mac][44] , \mac_table[3][mac][43] , \mac_table[3][mac][42] , \mac_table[3][mac][41] , \mac_table[3][mac][40] , \mac_table[3][mac][39] , \mac_table[3][mac][38] , \mac_table[3][mac][37] , \mac_table[3][mac][36] , \mac_table[3][mac][35] , \mac_table[3][mac][34] , \mac_table[3][mac][33] , \mac_table[3][mac][32] , \mac_table[3][mac][31] , \mac_table[3][mac][30] , \mac_table[3][mac][29] , \mac_table[3][mac][28] , \mac_table[3][mac][27] , \mac_table[3][mac][26] , \mac_table[3][mac][25] , \mac_table[3][mac][24] , \mac_table[3][mac][23] , \mac_table[3][mac][22] , \mac_table[3][mac][21] , \mac_table[3][mac][20] , \mac_table[3][mac][19] , \mac_table[3][mac][18] , \mac_table[3][mac][17] , \mac_table[3][mac][16] , \mac_table[3][mac][15] , \mac_table[3][mac][14] , \mac_table[3][mac][13] , \mac_table[3][mac][12] , \mac_table[3][mac][11] , \mac_table[3][mac][10] , \mac_table[3][mac][9] , \mac_table[3][mac][8] , \mac_table[3][mac][7] , \mac_table[3][mac][6] , \mac_table[3][mac][5] , \mac_table[3][mac][4] , \mac_table[3][mac][3] , \mac_table[3][mac][2] , \mac_table[3][mac][1] , 1'b0}} mac_table_mac3
quietly virtual signal -install /tb_switch_top/DUT/core_top/at { (context /tb_switch_top/DUT/core_top/at )&{\mac_table[3][port][1] , \mac_table[3][port][0] }} mac_table_port3
quietly virtual signal -install /tb_switch_top/DUT/core_top/at { (context /tb_switch_top/DUT/core_top/at )&{\mac_table[3][cnt][9] , \mac_table[3][cnt][8] , \mac_table[3][cnt][7] , \mac_table[3][cnt][6] , \mac_table[3][cnt][5] , \mac_table[3][cnt][4] , \mac_table[3][cnt][3] , \mac_table[3][cnt][2] , \mac_table[3][cnt][1] , \mac_table[3][cnt][0] }} mac_table_cnt3
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider System
add wave -noupdate /tb_switch_top/test_name
add wave -noupdate /tb_switch_top/DUT/clk
add wave -noupdate /tb_switch_top/DUT/n_rst
add wave -noupdate -divider {Port 0}
add wave -noupdate -expand -group {rx_mii[0]} -color Gold {/tb_switch_top/DUT/rx_clk[0]}
add wave -noupdate -expand -group {rx_mii[0]} -color Gold -label {rxd[0]} /tb_switch_top/DUT/rxd0
add wave -noupdate -expand -group {rx_mii[0]} -color Gold {/tb_switch_top/DUT/rx_er[0]}
add wave -noupdate -expand -group {rx_mii[0]} -color Gold {/tb_switch_top/DUT/rx_dv[0]}
add wave -noupdate -group {rx_mem[0]} -color Cyan {/tb_switch_top/DUT/w_ready[0]}
add wave -noupdate -group {rx_mem[0]} -color Cyan {/tb_switch_top/DUT/w_valid[0]}
add wave -noupdate -group {rx_mem[0]} -color Cyan -label {w_frame[0]} /tb_switch_top/DUT/w_frame0
add wave -noupdate -group {rx_mem[0]} -color Cyan -label {w_addr[0]} /tb_switch_top/DUT/w_addr0
add wave -noupdate -group {rx_mem[0]} -color Cyan -label {w_data[0]} /tb_switch_top/DUT/w_data0
add wave -noupdate -group {rx_alloc[0]} -color Cyan {/tb_switch_top/DUT/alloc_ready[0]}
add wave -noupdate -group {rx_alloc[0]} -color Cyan {/tb_switch_top/DUT/alloc_done[0]}
add wave -noupdate -group {rx_alloc[0]} -color Cyan {/tb_switch_top/DUT/alloc_er[0]}
add wave -noupdate -group {rx_alloc[0]} -color Cyan -label {alloc_frame_num[0]} /tb_switch_top/DUT/alloc_frame_num0
add wave -noupdate -group {rx_alloc[0]} -color Cyan {/tb_switch_top/DUT/alloc_valid[0]}
add wave -noupdate -group {rx_core[0]} -color Cyan {/tb_switch_top/DUT/frame_done[0]}
add wave -noupdate -group {rx_core[0]} -color Cyan {/tb_switch_top/DUT/frame_er[0]}
add wave -noupdate -group {rx_core[0]} -color Cyan -label {frame_num[0]} /tb_switch_top/DUT/frame_num0
add wave -noupdate -group {rx_core[0]} -color Cyan -label {frame_len[0]} /tb_switch_top/DUT/frame_len0
add wave -noupdate -group {rx_core[0]} -color Cyan -label {src_mac[0]} /tb_switch_top/DUT/src_mac0
add wave -noupdate -group {rx_core[0]} -color Cyan -label {dst_mac[0]} /tb_switch_top/DUT/dst_mac0
add wave -noupdate -expand -group {tx_mii[0]} -color Gold {/tb_switch_top/DUT/tx_clk[0]}
add wave -noupdate -expand -group {tx_mii[0]} -color Magenta -label {txd[0]} /tb_switch_top/DUT/txd0
add wave -noupdate -expand -group {tx_mii[0]} -color Magenta {/tb_switch_top/DUT/tx_er[0]}
add wave -noupdate -expand -group {tx_mii[0]} -color Magenta {/tb_switch_top/DUT/tx_en[0]}
add wave -noupdate -group {tx_fifo[0]} -color Cyan {/tb_switch_top/DUT/write_fifo[0]}
add wave -noupdate -group {tx_fifo[0]} -color Cyan {/tb_switch_top/DUT/fifo_full[0]}
add wave -noupdate -group {tx_fifo[0]} -color Cyan -label {write_frame_num[0]} /tb_switch_top/DUT/write_frame_num0
add wave -noupdate -group {tx_fifo[0]} -color Cyan -label {write_frame_len[0]} /tb_switch_top/DUT/write_frame_len0
add wave -noupdate -group {tx_mem[0]} -color Cyan {/tb_switch_top/DUT/r_ready[0]}
add wave -noupdate -group {tx_mem[0]} -color Cyan {/tb_switch_top/DUT/r_done[0]}
add wave -noupdate -group {tx_mem[0]} -color Cyan {/tb_switch_top/DUT/r_valid[0]}
add wave -noupdate -group {tx_mem[0]} -color Cyan -label {r_frame[0]} /tb_switch_top/DUT/r_frame0
add wave -noupdate -group {tx_mem[0]} -color Cyan -label {r_addr[0]} /tb_switch_top/DUT/r_addr0
add wave -noupdate -group {tx_mem[0]} -color Cyan -label {r_data[0]} /tb_switch_top/DUT/r_data0
add wave -noupdate -group {tx_core[0]} -color Cyan {/tb_switch_top/DUT/tx_done[0]}
add wave -noupdate -group {tx_core[0]} -color Cyan -label {done_frame_num[0]} /tb_switch_top/DUT/done_frame_num0
add wave -noupdate -group {sram[0]} -color Magenta -label {sram_w_enable[0]} {/tb_switch_top/gen_sram[0]/u_sram/w_enable}
add wave -noupdate -group {sram[0]} -color Magenta -label {sram_w_addr[0]} {/tb_switch_top/gen_sram[0]/u_sram/w_addr}
add wave -noupdate -group {sram[0]} -color Magenta -label {sram_w_data[0]} {/tb_switch_top/gen_sram[0]/u_sram/w_data}
add wave -noupdate -group {sram[0]} -color Magenta -label {sram_r_enable[0]} {/tb_switch_top/gen_sram[0]/u_sram/r_enable}
add wave -noupdate -group {sram[0]} -color Magenta -label {sram_r_addr[0]} {/tb_switch_top/gen_sram[0]/u_sram/r_addr}
add wave -noupdate -group {sram[0]} -color Gold -label {sram_r_data[0]} {/tb_switch_top/gen_sram[0]/u_sram/r_data}
add wave -noupdate -divider {Port 1}
add wave -noupdate -expand -group {rx_mii[1]} -color Gold {/tb_switch_top/DUT/rx_clk[1]}
add wave -noupdate -expand -group {rx_mii[1]} -color Gold -label {rxd[1]} /tb_switch_top/DUT/rxd1
add wave -noupdate -expand -group {rx_mii[1]} -color Gold {/tb_switch_top/DUT/rx_er[1]}
add wave -noupdate -expand -group {rx_mii[1]} -color Gold {/tb_switch_top/DUT/rx_dv[1]}
add wave -noupdate -group {rx_mem[1]} -color Cyan {/tb_switch_top/DUT/w_ready[1]}
add wave -noupdate -group {rx_mem[1]} -color Cyan {/tb_switch_top/DUT/w_valid[1]}
add wave -noupdate -group {rx_mem[1]} -color Cyan -label {w_frame[1]} /tb_switch_top/DUT/w_frame1
add wave -noupdate -group {rx_mem[1]} -color Cyan -label {w_addr[1]} /tb_switch_top/DUT/w_addr1
add wave -noupdate -group {rx_mem[1]} -color Cyan -label {w_data[1]} /tb_switch_top/DUT/w_data1
add wave -noupdate -group {rx_alloc[1]} -color Cyan {/tb_switch_top/DUT/alloc_ready[1]}
add wave -noupdate -group {rx_alloc[1]} -color Cyan {/tb_switch_top/DUT/alloc_done[1]}
add wave -noupdate -group {rx_alloc[1]} -color Cyan {/tb_switch_top/DUT/alloc_er[1]}
add wave -noupdate -group {rx_alloc[1]} -color Cyan -label {alloc_frame_num[1]} /tb_switch_top/DUT/alloc_frame_num1
add wave -noupdate -group {rx_alloc[1]} -color Cyan {/tb_switch_top/DUT/alloc_valid[1]}
add wave -noupdate -group {rx_core[1]} -color Cyan {/tb_switch_top/DUT/frame_done[1]}
add wave -noupdate -group {rx_core[1]} -color Cyan {/tb_switch_top/DUT/frame_er[1]}
add wave -noupdate -group {rx_core[1]} -color Cyan -label {frame_num[1]} /tb_switch_top/DUT/frame_num1
add wave -noupdate -group {rx_core[1]} -color Cyan -label {frame_len[1]} /tb_switch_top/DUT/frame_len1
add wave -noupdate -group {rx_core[1]} -color Cyan -label {src_mac[1]} /tb_switch_top/DUT/src_mac1
add wave -noupdate -group {rx_core[1]} -color Cyan -label {dst_mac[1]} /tb_switch_top/DUT/dst_mac1
add wave -noupdate -expand -group {tx_mii[1]} -color Gold {/tb_switch_top/DUT/tx_clk[1]}
add wave -noupdate -expand -group {tx_mii[1]} -color Magenta -label {txd[1]} /tb_switch_top/DUT/txd1
add wave -noupdate -expand -group {tx_mii[1]} -color Magenta {/tb_switch_top/DUT/tx_er[1]}
add wave -noupdate -expand -group {tx_mii[1]} -color Magenta {/tb_switch_top/DUT/tx_en[1]}
add wave -noupdate -group {tx_fifo[1]} -color Cyan {/tb_switch_top/DUT/write_fifo[1]}
add wave -noupdate -group {tx_fifo[1]} -color Cyan {/tb_switch_top/DUT/fifo_full[1]}
add wave -noupdate -group {tx_fifo[1]} -color Cyan -label {write_frame_num[1]} /tb_switch_top/DUT/write_frame_num1
add wave -noupdate -group {tx_fifo[1]} -color Cyan -label {write_frame_len[1]} /tb_switch_top/DUT/write_frame_len1
add wave -noupdate -group {tx_mem[1]} -color Cyan {/tb_switch_top/DUT/r_ready[1]}
add wave -noupdate -group {tx_mem[1]} -color Cyan {/tb_switch_top/DUT/r_done[1]}
add wave -noupdate -group {tx_mem[1]} -color Cyan {/tb_switch_top/DUT/r_valid[1]}
add wave -noupdate -group {tx_mem[1]} -color Cyan -label {r_frame[1]} /tb_switch_top/DUT/r_frame1
add wave -noupdate -group {tx_mem[1]} -color Cyan -label {r_addr[1]} /tb_switch_top/DUT/r_addr1
add wave -noupdate -group {tx_mem[1]} -color Cyan -label {r_data[1]} /tb_switch_top/DUT/r_data1
add wave -noupdate -group {tx_core[1]} -color Cyan {/tb_switch_top/DUT/tx_done[1]}
add wave -noupdate -group {tx_core[1]} -color Cyan -label {done_frame_num[1]} /tb_switch_top/DUT/done_frame_num1
add wave -noupdate -group {sram[1]} -color Magenta -label {sram_w_enable[1]} {/tb_switch_top/gen_sram[1]/u_sram/w_enable}
add wave -noupdate -group {sram[1]} -color Magenta -label {sram_w_addr[1]} {/tb_switch_top/gen_sram[1]/u_sram/w_addr}
add wave -noupdate -group {sram[1]} -color Magenta -label {sram_w_data[1]} {/tb_switch_top/gen_sram[1]/u_sram/w_data}
add wave -noupdate -group {sram[1]} -color Magenta -label {sram_r_enable[1]} {/tb_switch_top/gen_sram[1]/u_sram/r_enable}
add wave -noupdate -group {sram[1]} -color Magenta -label {sram_r_addr[1]} {/tb_switch_top/gen_sram[1]/u_sram/r_addr}
add wave -noupdate -group {sram[1]} -color Gold -label {sram_r_data[1]} {/tb_switch_top/gen_sram[1]/u_sram/r_data}
add wave -noupdate -divider {Port 2}
add wave -noupdate -expand -group {rx_mii[2]} -color Gold {/tb_switch_top/DUT/rx_clk[2]}
add wave -noupdate -expand -group {rx_mii[2]} -color Gold -label {rxd[2]} /tb_switch_top/DUT/rxd2
add wave -noupdate -expand -group {rx_mii[2]} -color Gold {/tb_switch_top/DUT/rx_er[2]}
add wave -noupdate -expand -group {rx_mii[2]} -color Gold {/tb_switch_top/DUT/rx_dv[2]}
add wave -noupdate -group {rx_mem[2]} -color Cyan {/tb_switch_top/DUT/w_ready[2]}
add wave -noupdate -group {rx_mem[2]} -color Cyan {/tb_switch_top/DUT/w_valid[2]}
add wave -noupdate -group {rx_mem[2]} -color Cyan -label {w_frame[2]} /tb_switch_top/DUT/w_frame2
add wave -noupdate -group {rx_mem[2]} -color Cyan -label {w_addr[2]} /tb_switch_top/DUT/w_addr2
add wave -noupdate -group {rx_mem[2]} -color Cyan -label {w_data[2]} /tb_switch_top/DUT/w_data2
add wave -noupdate -group {rx_alloc[2]} -color Cyan {/tb_switch_top/DUT/alloc_ready[2]}
add wave -noupdate -group {rx_alloc[2]} -color Cyan {/tb_switch_top/DUT/alloc_done[2]}
add wave -noupdate -group {rx_alloc[2]} -color Cyan {/tb_switch_top/DUT/alloc_er[2]}
add wave -noupdate -group {rx_alloc[2]} -color Cyan -label {alloc_frame_num[2]} /tb_switch_top/DUT/alloc_frame_num2
add wave -noupdate -group {rx_alloc[2]} -color Cyan {/tb_switch_top/DUT/alloc_valid[2]}
add wave -noupdate -group {rx_core[2]} -color Cyan {/tb_switch_top/DUT/frame_done[2]}
add wave -noupdate -group {rx_core[2]} -color Cyan {/tb_switch_top/DUT/frame_er[2]}
add wave -noupdate -group {rx_core[2]} -color Cyan -label {frame_num[2]} /tb_switch_top/DUT/frame_num2
add wave -noupdate -group {rx_core[2]} -color Cyan -label {frame_len[2]} /tb_switch_top/DUT/frame_len2
add wave -noupdate -group {rx_core[2]} -color Cyan -label {src_mac[2]} /tb_switch_top/DUT/src_mac2
add wave -noupdate -group {rx_core[2]} -color Cyan -label {dst_mac[2]} /tb_switch_top/DUT/dst_mac2
add wave -noupdate -expand -group {tx_mii[2]} -color Gold {/tb_switch_top/DUT/tx_clk[2]}
add wave -noupdate -expand -group {tx_mii[2]} -color Magenta -label {txd[2]} /tb_switch_top/DUT/txd2
add wave -noupdate -expand -group {tx_mii[2]} -color Magenta {/tb_switch_top/DUT/tx_er[2]}
add wave -noupdate -expand -group {tx_mii[2]} -color Magenta {/tb_switch_top/DUT/tx_en[2]}
add wave -noupdate -group {tx_fifo[2]} -color Cyan {/tb_switch_top/DUT/write_fifo[2]}
add wave -noupdate -group {tx_fifo[2]} -color Cyan {/tb_switch_top/DUT/fifo_full[2]}
add wave -noupdate -group {tx_fifo[2]} -color Cyan -label {write_frame_num[2]} /tb_switch_top/DUT/write_frame_num2
add wave -noupdate -group {tx_fifo[2]} -color Cyan -label {write_frame_len[2]} /tb_switch_top/DUT/write_frame_len2
add wave -noupdate -group {tx_mem[2]} -color Cyan {/tb_switch_top/DUT/r_ready[2]}
add wave -noupdate -group {tx_mem[2]} -color Cyan {/tb_switch_top/DUT/r_done[2]}
add wave -noupdate -group {tx_mem[2]} -color Cyan {/tb_switch_top/DUT/r_valid[2]}
add wave -noupdate -group {tx_mem[2]} -color Cyan -label {r_frame[2]} /tb_switch_top/DUT/r_frame2
add wave -noupdate -group {tx_mem[2]} -color Cyan -label {r_addr[2]} /tb_switch_top/DUT/r_addr2
add wave -noupdate -group {tx_mem[2]} -color Cyan -label {r_data[2]} /tb_switch_top/DUT/r_data2
add wave -noupdate -group {tx_core[2]} -color Cyan {/tb_switch_top/DUT/tx_done[2]}
add wave -noupdate -group {tx_core[2]} -color Cyan -label {done_frame_num[2]} /tb_switch_top/DUT/done_frame_num2
add wave -noupdate -group {sram[2]} -color Magenta -label {sram_w_enable[2]} {/tb_switch_top/gen_sram[2]/u_sram/w_enable}
add wave -noupdate -group {sram[2]} -color Magenta -label {sram_w_addr[2]} {/tb_switch_top/gen_sram[2]/u_sram/w_addr}
add wave -noupdate -group {sram[2]} -color Magenta -label {sram_w_data[2]} {/tb_switch_top/gen_sram[2]/u_sram/w_data}
add wave -noupdate -group {sram[2]} -color Magenta -label {sram_r_enable[2]} {/tb_switch_top/gen_sram[2]/u_sram/r_enable}
add wave -noupdate -group {sram[2]} -color Magenta -label {sram_r_addr[2]} {/tb_switch_top/gen_sram[2]/u_sram/r_addr}
add wave -noupdate -group {sram[2]} -color Gold -label {sram_r_data[2]} {/tb_switch_top/gen_sram[2]/u_sram/r_data}
add wave -noupdate -divider {Port 3}
add wave -noupdate -expand -group {rx_mii[3]} -color Gold {/tb_switch_top/DUT/rx_clk[3]}
add wave -noupdate -expand -group {rx_mii[3]} -color Gold -label {rxd[3]} /tb_switch_top/DUT/rxd3
add wave -noupdate -expand -group {rx_mii[3]} -color Gold {/tb_switch_top/DUT/rx_er[3]}
add wave -noupdate -expand -group {rx_mii[3]} -color Gold {/tb_switch_top/DUT/rx_dv[3]}
add wave -noupdate -group {rx_mem[3]} -color Cyan {/tb_switch_top/DUT/w_ready[3]}
add wave -noupdate -group {rx_mem[3]} -color Cyan {/tb_switch_top/DUT/w_valid[3]}
add wave -noupdate -group {rx_mem[3]} -color Cyan -label {w_frame[3]} /tb_switch_top/DUT/w_frame3
add wave -noupdate -group {rx_mem[3]} -color Cyan -label {w_addr[3]} /tb_switch_top/DUT/w_addr3
add wave -noupdate -group {rx_mem[3]} -color Cyan -label {w_data[3]} /tb_switch_top/DUT/w_data3
add wave -noupdate -group {rx_alloc[3]} -color Cyan {/tb_switch_top/DUT/alloc_ready[3]}
add wave -noupdate -group {rx_alloc[3]} -color Cyan {/tb_switch_top/DUT/alloc_done[3]}
add wave -noupdate -group {rx_alloc[3]} -color Cyan {/tb_switch_top/DUT/alloc_er[3]}
add wave -noupdate -group {rx_alloc[3]} -color Cyan -label {alloc_frame_num[3]} /tb_switch_top/DUT/alloc_frame_num3
add wave -noupdate -group {rx_alloc[3]} -color Cyan {/tb_switch_top/DUT/alloc_valid[3]}
add wave -noupdate -group {rx_core[3]} -color Cyan {/tb_switch_top/DUT/frame_done[3]}
add wave -noupdate -group {rx_core[3]} -color Cyan {/tb_switch_top/DUT/frame_er[3]}
add wave -noupdate -group {rx_core[3]} -color Cyan -label {frame_num[3]} /tb_switch_top/DUT/frame_num3
add wave -noupdate -group {rx_core[3]} -color Cyan -label {frame_len[3]} /tb_switch_top/DUT/frame_len3
add wave -noupdate -group {rx_core[3]} -color Cyan -label {src_mac[3]} /tb_switch_top/DUT/src_mac3
add wave -noupdate -group {rx_core[3]} -color Cyan -label {dst_mac[3]} /tb_switch_top/DUT/dst_mac3
add wave -noupdate -expand -group {tx_mii[3]} -color Gold {/tb_switch_top/DUT/tx_clk[3]}
add wave -noupdate -expand -group {tx_mii[3]} -color Magenta -label {txd[3]} /tb_switch_top/DUT/txd3
add wave -noupdate -expand -group {tx_mii[3]} -color Magenta {/tb_switch_top/DUT/tx_er[3]}
add wave -noupdate -expand -group {tx_mii[3]} -color Magenta {/tb_switch_top/DUT/tx_en[3]}
add wave -noupdate -group {tx_fifo[3]} -color Cyan {/tb_switch_top/DUT/write_fifo[3]}
add wave -noupdate -group {tx_fifo[3]} -color Cyan {/tb_switch_top/DUT/fifo_full[3]}
add wave -noupdate -group {tx_fifo[3]} -color Cyan -label {write_frame_num[3]} /tb_switch_top/DUT/write_frame_num3
add wave -noupdate -group {tx_fifo[3]} -color Cyan -label {write_frame_len[3]} /tb_switch_top/DUT/write_frame_len3
add wave -noupdate -group {tx_mem[3]} -color Cyan {/tb_switch_top/DUT/r_ready[3]}
add wave -noupdate -group {tx_mem[3]} -color Cyan {/tb_switch_top/DUT/r_done[3]}
add wave -noupdate -group {tx_mem[3]} -color Cyan {/tb_switch_top/DUT/r_valid[3]}
add wave -noupdate -group {tx_mem[3]} -color Cyan -label {r_frame[3]} /tb_switch_top/DUT/r_frame3
add wave -noupdate -group {tx_mem[3]} -color Cyan -label {r_addr[3]} /tb_switch_top/DUT/r_addr3
add wave -noupdate -group {tx_mem[3]} -color Cyan -label {r_data[3]} /tb_switch_top/DUT/r_data3
add wave -noupdate -group {tx_core[3]} -color Cyan {/tb_switch_top/DUT/tx_done[3]}
add wave -noupdate -group {tx_core[3]} -color Cyan -label {done_frame_num[3]} /tb_switch_top/DUT/done_frame_num3
add wave -noupdate -group {sram[3]} -color Magenta -label {sram_w_enable[3]} {/tb_switch_top/gen_sram[3]/u_sram/w_enable}
add wave -noupdate -group {sram[3]} -color Magenta -label {sram_w_addr[3]} {/tb_switch_top/gen_sram[3]/u_sram/w_addr}
add wave -noupdate -group {sram[3]} -color Magenta -label {sram_w_data[3]} {/tb_switch_top/gen_sram[3]/u_sram/w_data}
add wave -noupdate -group {sram[3]} -color Magenta -label {sram_r_enable[3]} {/tb_switch_top/gen_sram[3]/u_sram/r_enable}
add wave -noupdate -group {sram[3]} -color Magenta -label {sram_r_addr[3]} {/tb_switch_top/gen_sram[3]/u_sram/r_addr}
add wave -noupdate -group {sram[3]} -color Gold -label {sram_r_data[3]} {/tb_switch_top/gen_sram[3]/u_sram/r_data}
add wave -noupdate -divider {MAC Table}
add wave -noupdate -expand -group {mac_table[0]} -color Cyan -label valid -radix binary {/tb_switch_top/DUT/core_top/at/\mac_table[0][valid] }
add wave -noupdate -expand -group {mac_table[0]} -color Cyan -label mac -radix hexadecimal /tb_switch_top/DUT/core_top/at/mac_table_mac0
add wave -noupdate -expand -group {mac_table[0]} -color Cyan -label port -radix unsigned /tb_switch_top/DUT/core_top/at/mac_table_port0
add wave -noupdate -expand -group {mac_table[0]} -color Cyan -label cnt -radix unsigned /tb_switch_top/DUT/core_top/at/mac_table_cnt0
add wave -noupdate -expand -group {mac_table[1]} -color Cyan -label valid -radix binary {/tb_switch_top/DUT/core_top/at/\mac_table[1][valid] }
add wave -noupdate -expand -group {mac_table[1]} -color Cyan -label mac -radix hexadecimal /tb_switch_top/DUT/core_top/at/mac_table_mac1
add wave -noupdate -expand -group {mac_table[1]} -color Cyan -label port -radix unsigned /tb_switch_top/DUT/core_top/at/mac_table_port1
add wave -noupdate -expand -group {mac_table[1]} -color Cyan -label cnt -radix unsigned /tb_switch_top/DUT/core_top/at/mac_table_cnt1
add wave -noupdate -expand -group {mac_table[2]} -color Cyan -label valid -radix binary {/tb_switch_top/DUT/core_top/at/\mac_table[2][valid] }
add wave -noupdate -expand -group {mac_table[2]} -color Cyan -label mac -radix hexadecimal /tb_switch_top/DUT/core_top/at/mac_table_mac2
add wave -noupdate -expand -group {mac_table[2]} -color Cyan -label port -radix unsigned /tb_switch_top/DUT/core_top/at/mac_table_port2
add wave -noupdate -expand -group {mac_table[2]} -color Cyan -label cnt -radix unsigned /tb_switch_top/DUT/core_top/at/mac_table_cnt2
add wave -noupdate -expand -group {mac_table[3]} -color Cyan -label valid -radix binary {/tb_switch_top/DUT/core_top/at/\mac_table[3][valid] }
add wave -noupdate -expand -group {mac_table[3]} -color Cyan -label mac -radix hexadecimal /tb_switch_top/DUT/core_top/at/mac_table_mac3
add wave -noupdate -expand -group {mac_table[3]} -color Cyan -label port -radix unsigned /tb_switch_top/DUT/core_top/at/mac_table_port3
add wave -noupdate -expand -group {mac_table[3]} -color Cyan -label cnt -radix unsigned /tb_switch_top/DUT/core_top/at/mac_table_cnt3
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {200600000 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ps} {278701500 ps}
