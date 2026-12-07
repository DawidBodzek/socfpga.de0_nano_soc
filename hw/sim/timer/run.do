vlog -sv \
	../../rtl/ltc2308_pkg.sv \
	../../rtl/timer.sv \
	tb_timer.sv
	
vsim -voptargs="+acc" tb_timer

add wave \
	sim:/tb_timer/clk \
	sim:/tb_timer/rst_n 
	
add wave \
	-divider "enable timer" \
		sim:/tb_timer/t_en
	
add wave \
	-divider "timer done" \
		sim:/tb_timer/t_done
	
add wave \
	-divider "internal signals" \
		sim:/tb_timer/dut/counter \
		sim:/tb_timer/dut/state

run -all	
