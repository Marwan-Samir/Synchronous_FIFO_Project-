vlib work
vlog *v  +cover
vsim -voptargs=+acc FIFO_TOB -cover
add wave *
coverage save FIFO_TOB.ucdb -onexit
add wave -radix unsigned /FIFO_TOB/IF/*
run 0
run -all
vcover report FIFO_TOB.ucdb -details -annotate -all -output cvr.txt