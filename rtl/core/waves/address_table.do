onerror {resume}
quietly virtual signal -install /tb_address_table/DUT { (context /tb_address_table/DUT )&{\mac_table[3][cnt][3] , \mac_table[3][cnt][2] , \mac_table[3][cnt][1] , \mac_table[3][cnt][0] }} sdsad
quietly virtual signal -install /tb_address_table/DUT {/tb_address_table/DUT/sdsad  } table_3_cnt
quietly virtual signal -install /tb_address_table/DUT { (context /tb_address_table/DUT )&{\mac_table[3][mac][47] , \mac_table[3][mac][46] , \mac_table[3][mac][45] , \mac_table[3][mac][44] , \mac_table[3][mac][43] , \mac_table[3][mac][42] , \mac_table[3][mac][41] , \mac_table[3][mac][40] , \mac_table[3][mac][39] , \mac_table[3][mac][38] , \mac_table[3][mac][37] , \mac_table[3][mac][36] , \mac_table[3][mac][35] , \mac_table[3][mac][34] , \mac_table[3][mac][33] , \mac_table[3][mac][32] , \mac_table[3][mac][31] , \mac_table[3][mac][30] , \mac_table[3][mac][29] , \mac_table[3][mac][28] , \mac_table[3][mac][27] , \mac_table[3][mac][26] , \mac_table[3][mac][25] , \mac_table[3][mac][24] , \mac_table[3][mac][23] , \mac_table[3][mac][22] , \mac_table[3][mac][21] , \mac_table[3][mac][20] , \mac_table[3][mac][19] , \mac_table[3][mac][18] , \mac_table[3][mac][17] , \mac_table[3][mac][16] , \mac_table[3][mac][15] , \mac_table[3][mac][14] , \mac_table[3][mac][13] , \mac_table[3][mac][12] , \mac_table[3][mac][11] , \mac_table[3][mac][10] , \mac_table[3][mac][9] , \mac_table[3][mac][8] , \mac_table[3][mac][7] , \mac_table[3][mac][6] , \mac_table[3][mac][5] , \mac_table[3][mac][4] , \mac_table[3][mac][3] , \mac_table[3][mac][2] , \mac_table[3][mac][1] , \mac_table[3][mac][0] }} table_3_mac
quietly virtual signal -install /tb_address_table/DUT { (context /tb_address_table/DUT )&{\mac_table[3][port][1] , \mac_table[3][port][0] }} table_3_port
quietly virtual signal -install /tb_address_table/DUT { (context /tb_address_table/DUT )&{\mac_table[3][cnt][3] , \mac_table[3][cnt][2] , \mac_table[3][cnt][1] , \mac_table[3][cnt][0] }} table_3_cnt001
quietly virtual signal -install /tb_address_table/DUT { (context /tb_address_table/DUT )&{\mac_table[2][mac][47] , \mac_table[2][mac][46] , \mac_table[2][mac][45] , \mac_table[2][mac][44] , \mac_table[2][mac][43] , \mac_table[2][mac][42] , \mac_table[2][mac][41] , \mac_table[2][mac][40] , \mac_table[2][mac][39] , \mac_table[2][mac][38] , \mac_table[2][mac][37] , \mac_table[2][mac][36] , \mac_table[2][mac][35] , \mac_table[2][mac][34] , \mac_table[2][mac][33] , \mac_table[2][mac][32] , \mac_table[2][mac][31] , \mac_table[2][mac][30] , \mac_table[2][mac][29] , \mac_table[2][mac][28] , \mac_table[2][mac][27] , \mac_table[2][mac][26] , \mac_table[2][mac][25] , \mac_table[2][mac][24] , \mac_table[2][mac][23] , \mac_table[2][mac][22] , \mac_table[2][mac][21] , \mac_table[2][mac][20] , \mac_table[2][mac][19] , \mac_table[2][mac][18] , \mac_table[2][mac][17] , \mac_table[2][mac][16] , \mac_table[2][mac][15] , \mac_table[2][mac][14] , \mac_table[2][mac][13] , \mac_table[2][mac][12] , \mac_table[2][mac][11] , \mac_table[2][mac][10] , \mac_table[2][mac][9] , \mac_table[2][mac][8] , \mac_table[2][mac][7] , \mac_table[2][mac][6] , \mac_table[2][mac][5] , \mac_table[2][mac][4] , \mac_table[2][mac][3] , \mac_table[2][mac][2] , \mac_table[2][mac][1] , \mac_table[2][mac][0] }} table_2_mac
quietly virtual signal -install /tb_address_table/DUT { (context /tb_address_table/DUT )&{\mac_table[2][port][1] , \mac_table[2][port][0] }} table_2_port
quietly virtual signal -install /tb_address_table/DUT { (context /tb_address_table/DUT )&{\mac_table[2][cnt][3] , \mac_table[2][cnt][2] , \mac_table[2][cnt][1] , \mac_table[2][cnt][0] }} table_2_cnt
quietly virtual signal -install /tb_address_table/DUT { (context /tb_address_table/DUT )&{\mac_table[1][mac][47] , \mac_table[1][mac][46] , \mac_table[1][mac][45] , \mac_table[1][mac][44] , \mac_table[1][mac][43] , \mac_table[1][mac][42] , \mac_table[1][mac][41] , \mac_table[1][mac][40] , \mac_table[1][mac][39] , \mac_table[1][mac][38] , \mac_table[1][mac][37] , \mac_table[1][mac][36] , \mac_table[1][mac][35] , \mac_table[1][mac][34] , \mac_table[1][mac][33] , \mac_table[1][mac][32] , \mac_table[1][mac][31] , \mac_table[1][mac][30] , \mac_table[1][mac][29] , \mac_table[1][mac][28] , \mac_table[1][mac][27] , \mac_table[1][mac][26] , \mac_table[1][mac][25] , \mac_table[1][mac][24] , \mac_table[1][mac][23] , \mac_table[1][mac][22] , \mac_table[1][mac][21] , \mac_table[1][mac][20] , \mac_table[1][mac][19] , \mac_table[1][mac][18] , \mac_table[1][mac][17] , \mac_table[1][mac][16] , \mac_table[1][mac][15] , \mac_table[1][mac][14] , \mac_table[1][mac][13] , \mac_table[1][mac][12] , \mac_table[1][mac][11] , \mac_table[1][mac][10] , \mac_table[1][mac][9] , \mac_table[1][mac][8] , \mac_table[1][mac][7] , \mac_table[1][mac][6] , \mac_table[1][mac][5] , \mac_table[1][mac][4] , \mac_table[1][mac][3] , \mac_table[1][mac][2] , \mac_table[1][mac][1] , \mac_table[1][mac][0] }} table_1_mac
quietly virtual signal -install /tb_address_table/DUT { (context /tb_address_table/DUT )&{\mac_table[1][port][1] , \mac_table[1][port][0] }} table_1_port
quietly virtual signal -install /tb_address_table/DUT { (context /tb_address_table/DUT )&{\mac_table[1][cnt][3] , \mac_table[1][cnt][2] , \mac_table[1][cnt][1] , \mac_table[1][cnt][0] }} table_1_cnt
quietly virtual signal -install /tb_address_table/DUT { (context /tb_address_table/DUT )&{\mac_table[0][mac][47] , \mac_table[0][mac][46] , \mac_table[0][mac][45] , \mac_table[0][mac][44] , \mac_table[0][mac][43] , \mac_table[0][mac][42] , \mac_table[0][mac][41] , \mac_table[0][mac][40] , \mac_table[0][mac][39] , \mac_table[0][mac][38] , \mac_table[0][mac][37] , \mac_table[0][mac][36] , \mac_table[0][mac][35] , \mac_table[0][mac][34] , \mac_table[0][mac][33] , \mac_table[0][mac][32] , \mac_table[0][mac][31] , \mac_table[0][mac][30] , \mac_table[0][mac][29] , \mac_table[0][mac][28] , \mac_table[0][mac][27] , \mac_table[0][mac][26] , \mac_table[0][mac][25] , \mac_table[0][mac][24] , \mac_table[0][mac][23] , \mac_table[0][mac][22] , \mac_table[0][mac][21] , \mac_table[0][mac][20] , \mac_table[0][mac][19] , \mac_table[0][mac][18] , \mac_table[0][mac][17] , \mac_table[0][mac][16] , \mac_table[0][mac][15] , \mac_table[0][mac][14] , \mac_table[0][mac][13] , \mac_table[0][mac][12] , \mac_table[0][mac][11] , \mac_table[0][mac][10] , \mac_table[0][mac][9] , \mac_table[0][mac][8] , \mac_table[0][mac][7] , \mac_table[0][mac][6] , \mac_table[0][mac][5] , \mac_table[0][mac][4] , \mac_table[0][mac][3] , \mac_table[0][mac][2] , \mac_table[0][mac][1] , \mac_table[0][mac][0] }} table_0_mac
quietly virtual signal -install /tb_address_table/DUT { (context /tb_address_table/DUT )&{\mac_table[0][port][1] , \mac_table[0][port][0] }} table_0_port
quietly virtual signal -install /tb_address_table/DUT { (context /tb_address_table/DUT )&{\mac_table[0][cnt][3] , \mac_table[0][cnt][2] , \mac_table[0][cnt][1] , \mac_table[0][cnt][0] }} table_0_cnt
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group System /tb_address_table/test_name
add wave -noupdate -expand -group System /tb_address_table/DUT/clk
add wave -noupdate -expand -group System /tb_address_table/DUT/n_rst
add wave -noupdate -expand -group Inputs -color Gold /tb_address_table/DUT/req_valid
add wave -noupdate -expand -group Inputs -color Gold /tb_address_table/DUT/src_port
add wave -noupdate -expand -group Inputs -color Gold /tb_address_table/DUT/src_mac
add wave -noupdate -expand -group Inputs -color Gold /tb_address_table/DUT/dst_mac
add wave -noupdate -expand -group Outputs -color Magenta /tb_address_table/DUT/req_done
add wave -noupdate -expand -group Outputs -color Magenta /tb_address_table/DUT/dst_hit
add wave -noupdate -expand -group Outputs -color Magenta /tb_address_table/DUT/dst_port
add wave -noupdate -expand -group Internals -color Cyan /tb_address_table/DUT/cnt_tick
add wave -noupdate -expand -group Internals -color Cyan /tb_address_table/DUT/dst_port_n
add wave -noupdate -expand -group {table[3]} -color Cyan -label table_3_valid {/tb_address_table/DUT/\mac_table[3][valid] }
add wave -noupdate -expand -group {table[3]} -color Cyan /tb_address_table/DUT/table_3_mac
add wave -noupdate -expand -group {table[3]} -color Cyan /tb_address_table/DUT/table_3_port
add wave -noupdate -expand -group {table[3]} -color Cyan /tb_address_table/DUT/table_3_cnt
add wave -noupdate -expand -group {table[2]} -color Cyan -label table_2_valid {/tb_address_table/DUT/\mac_table[2][valid] }
add wave -noupdate -expand -group {table[2]} -color Cyan /tb_address_table/DUT/table_2_mac
add wave -noupdate -expand -group {table[2]} -color Cyan /tb_address_table/DUT/table_2_port
add wave -noupdate -expand -group {table[2]} -color Cyan /tb_address_table/DUT/table_2_cnt
add wave -noupdate -expand -group {table[1]} -color Cyan -label table_1_valid {/tb_address_table/DUT/\mac_table[1][valid] }
add wave -noupdate -expand -group {table[1]} -color Cyan /tb_address_table/DUT/table_1_mac
add wave -noupdate -expand -group {table[1]} -color Cyan /tb_address_table/DUT/table_1_port
add wave -noupdate -expand -group {table[1]} -color Cyan /tb_address_table/DUT/table_1_cnt
add wave -noupdate -expand -group {table[0]} -color Cyan -label table_0_valid {/tb_address_table/DUT/\mac_table[0][valid] }
add wave -noupdate -expand -group {table[0]} -color Cyan /tb_address_table/DUT/table_0_mac
add wave -noupdate -expand -group {table[0]} -color Cyan /tb_address_table/DUT/table_0_port
add wave -noupdate -expand -group {table[0]} -color Cyan /tb_address_table/DUT/table_0_cnt
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {1025650 ps} 0}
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
configure wave -timelineunits ps
update
WaveRestoreZoom {0 ps} {105094500 ps}
