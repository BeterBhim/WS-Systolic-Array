# cocotb testbench for processing_element and sys_array

SIM ?= icarus 
TOPLEVEL_LANG ?= verilog 

VERILOG_SOURCES += $(PWD)/../rtl/sys_array.sv
VERILOG_SOURCES += $(PWD)/../rtl/processing_element.sv

COCOTB_TOPLEVEL ?= sys_array
SIM_BUILD = sim_build_$(COCOTB_TOPLEVEL)

COCOTB_TEST_MODULES ?= tb_array
WAVES = 1


include $(shell cocotb-config --makefiles)/Makefile.sim