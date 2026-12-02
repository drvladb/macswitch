onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group System /tb_rx_top/test_name
add wave -noupdate -expand -group System /tb_rx_top/DUT/clk
add wave -noupdate -expand -group System /tb_rx_top/DUT/n_rst
add wave -noupdate -expand -group {PHY Interface} -color Gold /tb_rx_top/DUT/rx_clk
add wave -noupdate -expand -group {PHY Interface} -color Gold /tb_rx_top/DUT/rxd
add wave -noupdate -expand -group {PHY Interface} -color Gold /tb_rx_top/DUT/rx_er
add wave -noupdate -expand -group {PHY Interface} -color Gold /tb_rx_top/DUT/rx_dv
add wave -noupdate -expand -group Memory -color Gold /tb_rx_top/DUT/w_ready
add wave -noupdate -expand -group Memory -color Magenta /tb_rx_top/DUT/w_valid
add wave -noupdate -expand -group Memory -color Magenta /tb_rx_top/DUT/w_frame
add wave -noupdate -expand -group Memory -color Magenta /tb_rx_top/DUT/w_addr
add wave -noupdate -expand -group Memory -color Magenta /tb_rx_top/DUT/w_data
add wave -noupdate -expand -group Allocator -color Gold /tb_rx_top/DUT/alloc_ready
add wave -noupdate -expand -group Allocator -color Gold /tb_rx_top/DUT/alloc_done
add wave -noupdate -expand -group Allocator -color Gold /tb_rx_top/DUT/alloc_er
add wave -noupdate -expand -group Allocator -color Gold /tb_rx_top/DUT/alloc_frame_num
add wave -noupdate -expand -group Allocator -color Magenta /tb_rx_top/DUT/alloc_valid
add wave -noupdate -expand -group Core -color Magenta /tb_rx_top/DUT/frame_done
add wave -noupdate -expand -group Core -color Magenta /tb_rx_top/DUT/frame_er
add wave -noupdate -expand -group Core -color Magenta /tb_rx_top/DUT/frame_num
add wave -noupdate -expand -group Core -color Magenta /tb_rx_top/DUT/frame_len
add wave -noupdate -expand -group Core -color Magenta /tb_rx_top/DUT/src_mac
add wave -noupdate -expand -group Core -color Magenta /tb_rx_top/DUT/dst_mac
add wave -noupdate -expand -group Internals -color Cyan /tb_rx_top/DUT/rx_con/state
add wave -noupdate -expand -group Internals -color Cyan /tb_rx_top/DUT/rx_byte
add wave -noupdate -expand -group Internals -color Cyan /tb_rx_top/DUT/byte_valid
add wave -noupdate -expand -group Internals -color Cyan /tb_rx_top/DUT/frame_start
add wave -noupdate -expand -group Internals -color Cyan /tb_rx_top/DUT/frame_end
add wave -noupdate -expand -group Internals -color Cyan /tb_rx_top/DUT/phy_er
add wave -noupdate -expand -group Internals -color Cyan /tb_rx_top/DUT/crc_reg
add wave -noupdate -expand -group Internals -color Cyan /tb_rx_top/DUT/crc_init
add wave -noupdate -expand -group Internals -color Cyan /tb_rx_top/DUT/crc_en
add wave -noupdate -expand -group Internals -color Cyan /tb_rx_top/DUT/crc_done
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {360295000 ps} 0}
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
WaveRestoreZoom {0 ps} {1966366500 ps}
