TOPLEVEL_LANG = verilog
SIM ?= icarus
TOPLEVEL = tt_um_jegadiswar_sm_minimac
MODULE = test
PROJECT_SOURCES = $(PWD)/../src/mac_top.v $(PWD)/../src/mac_regs.v $(PWD)/../src/systolic_array.v $(PWD)/../src/pe.v
VERILOG_SOURCES = $(PROJECT_SOURCES)
COMPILE_ARGS += -g2012
include $(shell cocotb-config --makefiles)/Makefile.sim
