onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group System /tb_tx_read_controller/test_name
add wave -noupdate -expand -group System /tb_tx_read_controller/clk
add wave -noupdate -expand -group System /tb_tx_read_controller/n_rst
add wave -noupdate -expand -group FIFO /tb_tx_read_controller/fifo_empty
add wave -noupdate -expand -group FIFO /tb_tx_read_controller/fifo_frame
add wave -noupdate -expand -group FIFO /tb_tx_read_controller/fifo_length
add wave -noupdate -expand -group FIFO /tb_tx_read_controller/fifo_pop
add wave -noupdate -expand -group Arbiter /tb_tx_read_controller/r_valid
add wave -noupdate -expand -group Arbiter /tb_tx_read_controller/r_ready
add wave -noupdate -expand -group Arbiter /tb_tx_read_controller/r_done
add wave -noupdate -expand -group Arbiter /tb_tx_read_controller/r_frame
add wave -noupdate -expand -group Arbiter /tb_tx_read_controller/r_addr
add wave -noupdate -expand -group Arbiter /tb_tx_read_controller/r_data
add wave -noupdate -expand -group Transmission -color Gold /tb_tx_read_controller/tx_byte
add wave -noupdate -expand -group Transmission /tb_tx_read_controller/tx_valid
add wave -noupdate -expand -group Transmission /tb_tx_read_controller/tx_ready
add wave -noupdate -expand -group {Frame Control} /tb_tx_read_controller/frame_start
add wave -noupdate -expand -group {Frame Control} /tb_tx_read_controller/frame_buffer_ready
add wave -noupdate -expand -group {Frame Control} /tb_tx_read_controller/frame_data_done
add wave -noupdate -expand -group {Frame Control} /tb_tx_read_controller/frame_num
add wave -noupdate -expand -group {Frame Control} /tb_tx_read_controller/frame_len
add wave -noupdate -expand -group {Frame Control} /tb_tx_read_controller/tx_frame_complete
add wave -noupdate -expand -group Internal /tb_tx_read_controller/dut/current
add wave -noupdate -expand -group Internal /tb_tx_read_controller/dut/active
add wave -noupdate -expand -group Internal /tb_tx_read_controller/dut/word_count
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {1045000 ps} 0}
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
WaveRestoreZoom {0 ps} {1113 ns}
