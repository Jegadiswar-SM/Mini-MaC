RTL_DIR  := ../rtl
ACCEL_DIR := $(RTL_DIR)/accel
BUS_DIR  := $(RTL_DIR)/bus
CORE_DIR := $(RTL_DIR)/core
MACRO_DIR := $(RTL_DIR)/macros

ACCEL_SRC := $(ACCEL_DIR)/pe.v $(ACCEL_DIR)/systolic_array.v $(ACCEL_DIR)/mac_core.v $(ACCEL_DIR)/mac_multicore.v $(ACCEL_DIR)/mac_multicore_regs.v
BUS_SRC   := $(BUS_DIR)/obi_to_apb.v $(BUS_DIR)/apb_bus.v
CORE_SRC  := $(CORE_DIR)/boot_rom.v $(CORE_DIR)/dma_master.v $(CORE_DIR)/dma_regs.v $(CORE_DIR)/mem_subsystem.v $(CORE_DIR)/telemetry.v
MACRO_SRC := $(MACRO_DIR)/sram_wrapper.v
ALL_SRC   := $(ACCEL_SRC) $(BUS_SRC) $(CORE_SRC) $(MACRO_SRC)

# ============================================================
# Verilator Builds
# ============================================================

.PHONY: lint_mac lint_all

lint_mac:
	verilator --lint-only -Wall -Wno-UNUSEDSIGNAL \
		$(ACCEL_DIR)/pe.v \
		$(ACCEL_DIR)/systolic_array.v \
		$(ACCEL_DIR)/mac_core.v \
		$(ACCEL_DIR)/mac_multicore.v \
		$(ACCEL_DIR)/mac_multicore_regs.v \
		$(CORE_DIR)/dma_master.v \
		$(CORE_DIR)/mem_subsystem.v \
		$(CORE_DIR)/telemetry.v \
		$(CORE_DIR)/boot_rom.v \
		$(BUS_DIR)/apb_bus.v \
		$(MACRO_DIR)/sram_wrapper.v \
		2>&1

lint_all: lint_mac

# ============================================================
# Icarus Verilog + Cocotb
# ============================================================

.PHONY: test_pe test_sanity

test_pe:
	rm -rf sim_build
	MODULE=test_pe TOPLEVEL=pe_wrapper TOPLEVEL_LANG=verilog \
	VERILOG_SOURCES="$(ACCEL_DIR)/pe.v $(CURDIR)/pe_wrapper.v" \
	$(MAKE) -f $(shell cocotb-config --makefiles)/Makefile.sim \
	SIM=icarus TOPLEVEL=pe_wrapper MODULE=test_pe 2>&1

test_sanity:
	rm -rf sim_build
	MODULE=test_sanity TOPLEVEL=sanity_check TOPLEVEL_LANG=verilog \
	VERILOG_SOURCES=$(shell pwd)/../rtl/sanity_check.v \
	$(MAKE) -f $(shell cocotb-config --makefiles)/Makefile.sim \
	SIM=icarus TOPLEVEL=sanity_check MODULE=test_sanity 2>&1

# ============================================================
# Formal Verification
# ============================================================

.PHONY: formal_pe formal_clean

formal_clean:
	rm -rf formal_pe formal_mac

formal_pe:
	cd formal && PATH=$(HOME)/local/bin:$(HOME)/.local/bin:$$PATH && \
	sby -f formal_pe.sby 2>&1

# ============================================================
# Full regression
# ============================================================

.PHONY: test_all formal_all regression

test_all: test_pe test_sanity

formal_all: formal_pe

regression: lint_all test_all formal_all
	@echo "========================================="
	@echo "  REGRESSION COMPLETE"
	@echo "========================================="
