RTL = ../rtl/processing_element.sv
TB  = tb_pe.sv

.PHONY: sim waves clean

sim:
	verilator --binary --timing --trace -Wall -Wno-fatal --top-module tb_pe $(RTL) $(TB)
	./obj_dir/Vtb_pe

waves:
	gtkwave tb_pe.vcd

clean:
	rm -rf obj_dir tb_pe.vcd