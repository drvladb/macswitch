onerror {resume}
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
add wave -noupdate -expand -group Internals -color Cyan /tb_address_table/DUT/req_done_n
add wave -noupdate -expand -group Internals -color Cyan /tb_address_table/DUT/dst_hit_n
add wave -noupdate -expand -group Internals -color Cyan /tb_address_table/DUT/dst_port_n
add wave -noupdate -expand -group Internals -color Cyan /tb_address_table/DUT/free_idx
add wave -noupdate -expand -group Internals -color Cyan /tb_address_table/DUT/smallest_idx
add wave -noupdate -expand -group Internals -color Cyan /tb_address_table/DUT/smallest_cnt
add wave -noupdate -expand -group Internals -color Cyan /tb_address_table/DUT/src_hit
add wave -noupdate -expand -group Internals -color Cyan /tb_address_table/DUT/cnt_tick
add wave -noupdate -expand -group {MAC Table} /tb_address_table/DUT/mac_table
add wave -noupdate -expand -group {MAC Table} /tb_address_table/DUT/mac_table_n
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {21051 ps} 0}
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
WaveRestoreZoom {0 ps} {73500 ps}
