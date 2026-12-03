onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group System /tb_tx_phy_interface/test_name
add wave -noupdate -expand -group System /tb_tx_phy_interface/clk
add wave -noupdate -expand -group System /tb_tx_phy_interface/tx_clk
add wave -noupdate -expand -group System /tb_tx_phy_interface/n_rst
add wave -noupdate -expand -group Inputs -color Gold /tb_tx_phy_interface/phy_byte
add wave -noupdate -expand -group Inputs -color Gold /tb_tx_phy_interface/phy_valid
add wave -noupdate -expand -group Inputs -color Gold /tb_tx_phy_interface/phy_last
add wave -noupdate -expand -group Outputs -color Pink /tb_tx_phy_interface/phy_ready
add wave -noupdate -expand -group Outputs -color Pink /tb_tx_phy_interface/phy_frame_done
add wave -noupdate -expand -group Outputs -color Pink /tb_tx_phy_interface/tx_underrun
add wave -noupdate -expand -group Outputs -color Pink /tb_tx_phy_interface/txd
add wave -noupdate -expand -group Outputs -color Pink /tb_tx_phy_interface/tx_en
add wave -noupdate -expand -group Outputs -color Pink /tb_tx_phy_interface/tx_er
add wave -noupdate -expand -group Internal -color {Light Blue} /tb_tx_phy_interface/dut/current_byte
add wave -noupdate -expand -group Internal -color {Light Blue} /tb_tx_phy_interface/dut/pending_byte
add wave -noupdate -expand -group Internal -color {Light Blue} /tb_tx_phy_interface/dut/nibble_index
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0}
quietly wave cursor active 0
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
WaveRestoreZoom {0 ps} {6956250 ps}
