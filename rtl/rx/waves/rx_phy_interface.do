onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider System
add wave -noupdate /tb_rx_phy_interface/test_name
add wave -noupdate /tb_rx_phy_interface/DUT/clk
add wave -noupdate /tb_rx_phy_interface/DUT/n_rst
add wave -noupdate -divider Inputs
add wave -noupdate -color Gold /tb_rx_phy_interface/DUT/rx_clk
add wave -noupdate -color Gold /tb_rx_phy_interface/DUT/rxd
add wave -noupdate -color Gold /tb_rx_phy_interface/DUT/rx_er
add wave -noupdate -color Gold /tb_rx_phy_interface/DUT/rx_dv
add wave -noupdate -divider Outputs
add wave -noupdate -color Magenta /tb_rx_phy_interface/DUT/rx_byte
add wave -noupdate -color Magenta /tb_rx_phy_interface/DUT/byte_valid
add wave -noupdate -color Magenta /tb_rx_phy_interface/DUT/frame_start
add wave -noupdate -color Magenta /tb_rx_phy_interface/DUT/frame_end
add wave -noupdate -color Magenta /tb_rx_phy_interface/DUT/phy_er
add wave -noupdate -divider Internals
add wave -noupdate -color Cyan /tb_rx_phy_interface/DUT/state
add wave -noupdate -color Cyan /tb_rx_phy_interface/DUT/rx_byte_n
add wave -noupdate -color Cyan /tb_rx_phy_interface/DUT/byte_valid_n
add wave -noupdate -color Cyan /tb_rx_phy_interface/DUT/frame_start_n
add wave -noupdate -color Cyan /tb_rx_phy_interface/DUT/frame_end_n
add wave -noupdate -color Cyan /tb_rx_phy_interface/DUT/phy_er_n
add wave -noupdate -color Cyan /tb_rx_phy_interface/DUT/rx_tick
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {10629373 ps} 0}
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
WaveRestoreZoom {0 ps} {11151 ns}
