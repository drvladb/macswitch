onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group System /tb_tx_transmission_controller/test_name
add wave -noupdate -expand -group System /tb_tx_transmission_controller/tx_clk
add wave -noupdate -expand -group System /tb_tx_transmission_controller/clk
add wave -noupdate -expand -group System /tb_tx_transmission_controller/n_rst
add wave -noupdate -expand -group {Read Controller} /tb_tx_transmission_controller/frame_start
add wave -noupdate -expand -group {Read Controller} /tb_tx_transmission_controller/frame_num
add wave -noupdate -expand -group {Read Controller} /tb_tx_transmission_controller/frame_len
add wave -noupdate -expand -group {Read Controller} /tb_tx_transmission_controller/tx_byte
add wave -noupdate -expand -group {Read Controller} /tb_tx_transmission_controller/tx_valid
add wave -noupdate -expand -group {Read Controller} /tb_tx_transmission_controller/tx_ready
add wave -noupdate -expand -group {Read Controller} /tb_tx_transmission_controller/frame_data_done
add wave -noupdate -expand -group {Read Controller} /tb_tx_transmission_controller/tx_frame_complete
add wave -noupdate -expand -group CRC /tb_tx_transmission_controller/crc_init
add wave -noupdate -expand -group CRC /tb_tx_transmission_controller/crc_en
add wave -noupdate -expand -group CRC /tb_tx_transmission_controller/crc_data_i
add wave -noupdate -expand -group CRC /tb_tx_transmission_controller/crc_done
add wave -noupdate -expand -group CRC /tb_tx_transmission_controller/crc_out
add wave -noupdate -expand -group Phy /tb_tx_transmission_controller/phy_byte
add wave -noupdate -expand -group Phy /tb_tx_transmission_controller/phy_valid
add wave -noupdate -expand -group Phy /tb_tx_transmission_controller/phy_last
add wave -noupdate -expand -group Phy /tb_tx_transmission_controller/phy_ready
add wave -noupdate -expand -group Phy /tb_tx_transmission_controller/phy_frame_done
add wave -noupdate -expand -group Phy /tb_tx_transmission_controller/tx_underrun
add wave -noupdate -expand -group Outputs /tb_tx_transmission_controller/tx_done
add wave -noupdate -expand -group Outputs /tb_tx_transmission_controller/tx_drop
add wave -noupdate -expand -group Outputs /tb_tx_transmission_controller/tx_done_frame
add wave -noupdate -expand -group Internal /tb_tx_transmission_controller/data
add wave -noupdate -expand -group Internal /tb_tx_transmission_controller/accepted_byte
add wave -noupdate -expand -group Internal /tb_tx_transmission_controller/accepted_last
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
WaveRestoreZoom {0 ps} {1 ns}
