onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group System /tb_tx_top/test_name
add wave -noupdate -expand -group System /tb_tx_top/clk
add wave -noupdate -expand -group System /tb_tx_top/n_rst
add wave -noupdate -expand -group System /tb_tx_top/tx_clk
add wave -noupdate -expand -group PHY -color Orchid /tb_tx_top/txd
add wave -noupdate -expand -group PHY -color Orchid /tb_tx_top/tx_en
add wave -noupdate -expand -group PHY -color Orchid /tb_tx_top/tx_er
add wave -noupdate -expand -group FIFO -color Gold /tb_tx_top/write_fifo
add wave -noupdate -expand -group FIFO -color Gold /tb_tx_top/write_frame_num
add wave -noupdate -expand -group FIFO -color Gold /tb_tx_top/write_frame_len
add wave -noupdate -expand -group FIFO -color Orchid /tb_tx_top/fifo_full
add wave -noupdate -expand -group Memory -color Orchid /tb_tx_top/r_valid
add wave -noupdate -expand -group Memory -color Gold /tb_tx_top/r_ready
add wave -noupdate -expand -group Memory -color Gold /tb_tx_top/r_done
add wave -noupdate -expand -group Memory -color Orchid /tb_tx_top/r_frame
add wave -noupdate -expand -group Memory -color Orchid /tb_tx_top/r_addr
add wave -noupdate -expand -group Memory -color Gold /tb_tx_top/r_data
add wave -noupdate -expand -group Outputs -color Orchid /tb_tx_top/tx_done
add wave -noupdate -expand -group Outputs -color Orchid /tb_tx_top/tx_done_frame
add wave -noupdate -expand -group Internal -color {Cornflower Blue} /tb_tx_top/dut/tx_trans_con/state
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {53640750 ps} 0}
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
WaveRestoreZoom {51918319 ps} {60474068 ps}
