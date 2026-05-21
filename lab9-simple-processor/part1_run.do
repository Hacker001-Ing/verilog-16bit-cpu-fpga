vlib work
vlog proc.v part1_tb.v
vsim -voptargs=+acc work.part1_tb
add wave -r /*
run -all
