vlib work
vlog proc.v inst_mem.v part2.v part2_tb.v
vsim -voptargs=+acc work.part2_tb
add wave -r /*
run -all
