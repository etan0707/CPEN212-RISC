onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /lab7_top_tb2/KEY
add wave -noupdate /lab7_top_tb2/SW
add wave -noupdate /lab7_top_tb2/LEDR
add wave -noupdate /lab7_top_tb2/HEX0
add wave -noupdate /lab7_top_tb2/HEX1
add wave -noupdate /lab7_top_tb2/HEX2
add wave -noupdate /lab7_top_tb2/HEX3
add wave -noupdate /lab7_top_tb2/HEX4
add wave -noupdate /lab7_top_tb2/HEX5
add wave -noupdate /lab7_top_tb2/err
add wave -noupdate /lab7_top_tb2/DUT/KEY
add wave -noupdate /lab7_top_tb2/DUT/SW
add wave -noupdate /lab7_top_tb2/DUT/LEDR
add wave -noupdate /lab7_top_tb2/DUT/HEX0
add wave -noupdate /lab7_top_tb2/DUT/HEX1
add wave -noupdate /lab7_top_tb2/DUT/HEX2
add wave -noupdate /lab7_top_tb2/DUT/HEX3
add wave -noupdate /lab7_top_tb2/DUT/HEX4
add wave -noupdate /lab7_top_tb2/DUT/HEX5
add wave -noupdate /lab7_top_tb2/DUT/mem_cmd
add wave -noupdate /lab7_top_tb2/DUT/read_data
add wave -noupdate /lab7_top_tb2/DUT/mem_addr
add wave -noupdate /lab7_top_tb2/DUT/write
add wave -noupdate /lab7_top_tb2/DUT/enable
add wave -noupdate /lab7_top_tb2/DUT/msel
add wave -noupdate /lab7_top_tb2/DUT/rsel
add wave -noupdate /lab7_top_tb2/DUT/wsel
add wave -noupdate /lab7_top_tb2/DUT/write_address
add wave -noupdate /lab7_top_tb2/DUT/read_address
add wave -noupdate /lab7_top_tb2/DUT/din
add wave -noupdate /lab7_top_tb2/DUT/dout
add wave -noupdate /lab7_top_tb2/DUT/write_data
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0}
quietly wave cursor active 0
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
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
WaveRestoreZoom {0 ps} {622 ps}
