onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group System /tb_tx_fifo/test_name
add wave -noupdate -expand -group System /tb_tx_fifo/clk
add wave -noupdate -expand -group System /tb_tx_fifo/n_rst
add wave -noupdate -expand -group Inputs /tb_tx_fifo/push
add wave -noupdate -expand -group Inputs /tb_tx_fifo/pop
add wave -noupdate -expand -group Inputs /tb_tx_fifo/frame_in
add wave -noupdate -expand -group Inputs /tb_tx_fifo/length_in
add wave -noupdate -expand -group Outputs /tb_tx_fifo/frame_out
add wave -noupdate -expand -group Outputs /tb_tx_fifo/length_out
add wave -noupdate -expand -group Outputs /tb_tx_fifo/full
add wave -noupdate -expand -group Outputs /tb_tx_fifo/empty
add wave -noupdate -expand -group Memory -expand /tb_tx_fifo/dut/frame_mem
add wave -noupdate -expand -group Memory -expand /tb_tx_fifo/dut/length_mem
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {188812 ps} 0}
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
WaveRestoreZoom {140200 ps} {224200 ps}
