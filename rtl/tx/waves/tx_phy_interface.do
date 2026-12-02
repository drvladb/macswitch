onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group System /tb_tx_phy_interface/test_name
add wave -noupdate -expand -group System /tb_tx_phy_interface/DUT/clk
add wave -noupdate -expand -group System /tb_tx_phy_interface/DUT/n_rst
add wave -noupdate -expand -group Inputs -color Gold /tb_tx_phy_interface/DUT/tx_clk
add wave -noupdate -expand -group Inputs -color Gold /tb_tx_phy_interface/DUT/phy_byte
add wave -noupdate -expand -group Inputs -color Gold /tb_tx_phy_interface/DUT/phy_valid
add wave -noupdate -expand -group Inputs -color Gold /tb_tx_phy_interface/DUT/phy_last
add wave -noupdate -expand -group Outputs -color Magenta /tb_tx_phy_interface/DUT/phy_ready
add wave -noupdate -expand -group Outputs -color Magenta /tb_tx_phy_interface/DUT/phy_frame_done
add wave -noupdate -expand -group Outputs -color Magenta /tb_tx_phy_interface/DUT/tx_underrun
add wave -noupdate -expand -group Outputs -color Magenta /tb_tx_phy_interface/DUT/txd
add wave -noupdate -expand -group Outputs -color Magenta /tb_tx_phy_interface/DUT/tx_en
add wave -noupdate -expand -group Outputs -color Magenta /tb_tx_phy_interface/DUT/tx_er
add wave -noupdate -expand -group Internals -color Cyan /tb_tx_phy_interface/DUT/active
add wave -noupdate -expand -group Internals -color Cyan /tb_tx_phy_interface/DUT/current_byte
add wave -noupdate -expand -group Internals -color Cyan /tb_tx_phy_interface/DUT/current_last
add wave -noupdate -expand -group Internals -color Cyan /tb_tx_phy_interface/DUT/pending_valid
add wave -noupdate -expand -group Internals -color Cyan /tb_tx_phy_interface/DUT/pending_last
add wave -noupdate -expand -group Internals -color Cyan /tb_tx_phy_interface/DUT/pending_byte
add wave -noupdate -expand -group Internals -color Cyan /tb_tx_phy_interface/DUT/nibble_index
add wave -noupdate -expand -group Internals -color Cyan /tb_tx_phy_interface/DUT/tx_tick
add wave -noupdate -expand -group Internals -color Cyan /tb_tx_phy_interface/DUT/nibble_done
add wave -noupdate -expand -group Internals -color Cyan /tb_tx_phy_interface/DUT/byte_done
add wave -noupdate -expand -group Internals -color Cyan /tb_tx_phy_interface/DUT/accept_byte
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {39992 ps} 0}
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
WaveRestoreZoom {0 ps} {52500 ps}
