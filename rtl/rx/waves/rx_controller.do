onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group System /tb_rx_controller/test_name
add wave -noupdate -expand -group System /tb_rx_controller/DUT/clk
add wave -noupdate -expand -group System /tb_rx_controller/DUT/n_rst
add wave -noupdate -expand -group {PHY Interface} -color Gold /tb_rx_controller/DUT/rx_byte
add wave -noupdate -expand -group {PHY Interface} -color Gold /tb_rx_controller/DUT/byte_valid
add wave -noupdate -expand -group {PHY Interface} -color Gold /tb_rx_controller/DUT/frame_start
add wave -noupdate -expand -group {PHY Interface} -color Gold /tb_rx_controller/DUT/frame_end
add wave -noupdate -expand -group {PHY Interface} -color Gold /tb_rx_controller/DUT/phy_er
add wave -noupdate -expand -group Memory -color Gold /tb_rx_controller/DUT/w_ready
add wave -noupdate -expand -group Memory -color Magenta /tb_rx_controller/DUT/w_valid
add wave -noupdate -expand -group Memory -color Magenta /tb_rx_controller/DUT/w_frame
add wave -noupdate -expand -group Memory -color Magenta -radixshowbase 0 /tb_rx_controller/DUT/w_addr
add wave -noupdate -expand -group Memory -color Magenta /tb_rx_controller/DUT/w_data
add wave -noupdate -expand -group Allocator -color Gold /tb_rx_controller/DUT/alloc_ready
add wave -noupdate -expand -group Allocator -color Gold /tb_rx_controller/DUT/alloc_done
add wave -noupdate -expand -group Allocator -color Gold /tb_rx_controller/DUT/alloc_er
add wave -noupdate -expand -group Allocator -color Gold /tb_rx_controller/DUT/alloc_frame_num
add wave -noupdate -expand -group Allocator -color Magenta /tb_rx_controller/DUT/alloc_valid
add wave -noupdate -expand -group Core -color Magenta /tb_rx_controller/DUT/frame_done
add wave -noupdate -expand -group Core -color Magenta /tb_rx_controller/DUT/frame_er
add wave -noupdate -expand -group Core -color Magenta /tb_rx_controller/DUT/frame_num
add wave -noupdate -expand -group Core -color Magenta -radix unsigned /tb_rx_controller/DUT/frame_len
add wave -noupdate -expand -group Core -color Magenta /tb_rx_controller/DUT/src_mac
add wave -noupdate -expand -group Core -color Magenta /tb_rx_controller/DUT/dst_mac
add wave -noupdate -expand -group CRC -color Gold /tb_rx_controller/DUT/crc_i
add wave -noupdate -expand -group CRC -color Gold /tb_rx_controller/DUT/crc_done
add wave -noupdate -expand -group CRC -color Magenta /tb_rx_controller/DUT/crc_init
add wave -noupdate -expand -group CRC -color Magenta /tb_rx_controller/DUT/crc_en
add wave -noupdate -expand -group Internals -color Cyan /tb_rx_controller/DUT/state
add wave -noupdate -expand -group Internals -color Cyan -radix unsigned /tb_rx_controller/DUT/byte_cnt
add wave -noupdate -expand -group Internals -color Cyan -radix unsigned /tb_rx_controller/DUT/field_cnt
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {610007696 ps} 0}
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
WaveRestoreZoom {0 ps} {1952653500 ps}
