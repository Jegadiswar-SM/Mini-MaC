TOPLEVEL_LANG = verilog
SIM ?= icarus
TOPLEVEL = tt_um_jegadiswar_sm_minimac
MODULE = test
ifeq ($(GATES),yes)
PROJECT_SOURCES = $(PWD)/gate_level_netlist.v
VERILOG_SOURCES = $(PROJECT_SOURCES) $(PDK_ROOT)/$(PDK)/libs.ref/sky130_fd_sc_hd/verilog/primitives.v $(PDK_ROOT)/$(PDK)/libs.ref/sky130_fd_sc_hd/verilog/sky130_fd_sc_hd.v
else
PROJECT_SOURCES = $(PWD)/../src/mac_top.v $(PWD)/../src/mac_regs.v $(PWD)/../src/systolic_array.v $(PWD)/../src/pe.v
VERILOG_SOURCES = $(PROJECT_SOURCES)
endif
COMPILE_ARGS += -g2012
ifeq ($(GATES),yes)
COMPILE_ARGS += -DFUNCTIONAL -DUSE_POWER_PINS
endif
include $(shell cocotb-config --makefiles)/Makefile.sim
