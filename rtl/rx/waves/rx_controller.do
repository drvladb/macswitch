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
add wave -noupdate -expand -group Memory -divider Inputs
add wave -noupdate -expand -group Memory -color Gold /tb_rx_controller/DUT/w_ready
add wave -noupdate -expand -group Memory -divider Outputs
add wave -noupdate -expand -group Memory -color Magenta /tb_rx_controller/DUT/w_valid
add wave -noupdate -expand -group Memory -color Magenta /tb_rx_controller/DUT/w_frame
add wave -noupdate -expand -group Memory -color Magenta -radixshowbase 0 /tb_rx_controller/DUT/w_addr
add wave -noupdate -expand -group Memory -color Magenta /tb_rx_controller/DUT/w_data
add wave -noupdate -expand -group Memory -divider Internals
add wave -noupdate -expand -group Memory -color Cyan /tb_rx_controller/DUT/w_valid_n
add wave -noupdate -expand -group Memory -color Cyan /tb_rx_controller/DUT/w_drop
add wave -noupdate -expand -group Memory -color Cyan /tb_rx_controller/DUT/w_frame_n
add wave -noupdate -expand -group Memory -color Cyan /tb_rx_controller/DUT/w_addr_n
add wave -noupdate -expand -group Memory -color Cyan /tb_rx_controller/DUT/w_data_n
add wave -noupdate -expand -group Memory -color Cyan /tb_rx_controller/DUT/w_buf
add wave -noupdate -expand -group Memory -color Cyan /tb_rx_controller/DUT/w_buf_n
add wave -noupdate -expand -group Memory -divider TB
add wave -noupdate -expand -group Memory -radix unsigned /tb_rx_controller/w_delay
add wave -noupdate -expand -group Memory -radix unsigned /tb_rx_controller/w_cur_delay
add wave -noupdate -expand -group Allocator -divider Inputs
add wave -noupdate -expand -group Allocator -color Gold /tb_rx_controller/DUT/alloc_ready
add wave -noupdate -expand -group Allocator -color Gold /tb_rx_controller/DUT/alloc_done
add wave -noupdate -expand -group Allocator -color Gold /tb_rx_controller/DUT/alloc_er
add wave -noupdate -expand -group Allocator -color Gold /tb_rx_controller/DUT/alloc_frame_num
add wave -noupdate -expand -group Allocator -divider Outputs
add wave -noupdate -expand -group Allocator -color Magenta /tb_rx_controller/DUT/alloc_valid
add wave -noupdate -expand -group Allocator -divider Internals
add wave -noupdate -expand -group Allocator -color Cyan /tb_rx_controller/DUT/allocated
add wave -noupdate -expand -group Allocator -color Cyan /tb_rx_controller/DUT/alloc_rsvp
add wave -noupdate -expand -group Allocator -color Cyan /tb_rx_controller/DUT/alloc_drop
add wave -noupdate -expand -group Allocator -color Cyan /tb_rx_controller/DUT/alloc_valid_n
add wave -noupdate -expand -group Allocator -color Cyan /tb_rx_controller/DUT/allocated_n
add wave -noupdate -expand -group Allocator -color Cyan /tb_rx_controller/DUT/alloc_rsvp_n
add wave -noupdate -expand -group Allocator -divider TB
add wave -noupdate -expand -group Allocator -radix unsigned /tb_rx_controller/alloc_delay
add wave -noupdate -expand -group Allocator -radix unsigned /tb_rx_controller/alloc_cur_delay
add wave -noupdate -expand -group Allocator /tb_rx_controller/alloc_fail
add wave -noupdate -expand -group Core -color Magenta /tb_rx_controller/DUT/frame_done
add wave -noupdate -expand -group Core -color Magenta /tb_rx_controller/DUT/frame_er
add wave -noupdate -expand -group Core -color Magenta /tb_rx_controller/DUT/frame_num
add wave -noupdate -expand -group Core -color Magenta -radix unsigned /tb_rx_controller/DUT/frame_len
add wave -noupdate -expand -group Core -color Magenta /tb_rx_controller/DUT/src_mac
add wave -noupdate -expand -group Core -color Magenta /tb_rx_controller/DUT/dst_mac
add wave -noupdate -expand -group Core -color Cyan /tb_rx_controller/DUT/frame_done_n
add wave -noupdate -expand -group Core -color Cyan /tb_rx_controller/DUT/frame_er_n
add wave -noupdate -expand -group Core -color Cyan -radix unsigned /tb_rx_controller/DUT/frame_len_n
add wave -noupdate -expand -group Core -color Cyan /tb_rx_controller/DUT/src_mac_n
add wave -noupdate -expand -group Core -color Cyan /tb_rx_controller/DUT/dst_mac_n
add wave -noupdate -expand -group CRC -color Gold /tb_rx_controller/DUT/crc_i
add wave -noupdate -expand -group CRC -color Magenta /tb_rx_controller/DUT/crc_init
add wave -noupdate -expand -group CRC -color Magenta /tb_rx_controller/DUT/crc_en
add wave -noupdate -expand -group Internals -color Cyan /tb_rx_controller/DUT/state
add wave -noupdate -expand -group Internals -color Cyan /tb_rx_controller/DUT/state_n
add wave -noupdate -expand -group Internals -color Cyan /tb_rx_controller/DUT/error
add wave -noupdate -expand -group Internals -color Cyan -radix unsigned -radixshowbase 0 /tb_rx_controller/DUT/word_cnt
add wave -noupdate -expand -group Internals -color Cyan -radix unsigned -radixshowbase 0 /tb_rx_controller/DUT/byte_cnt
add wave -noupdate -expand -group Internals -color Cyan -radix unsigned -radixshowbase 0 /tb_rx_controller/DUT/field_cnt
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {51260178 ps} 0}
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
WaveRestoreZoom {51169861 ps} {51770035 ps}
