# Roadmap

This roadmap captures the current status and future direction for the Mini-MaC accelerator based on development notes.

## Current Status
- **MAC Subsystem Verified**: The 4x4 systolic array, APB control, and memory arbiter are functional.
- **Verification Environment**: Standalone C++ testbench using Verilator is fully functional with successful matrix multiplication regressions.
- **Port-Mapping Workaround**: An active workaround for a Verilator-specific port-mapping issue is implemented in `mac_top.v`.

## Planned Improvements

### Phase 1: SoC Integration
- [ ] Integrate with Ibex RISC-V core.
- [ ] Update `mem_subsystem.v` and `soc_top.v` to support MAC as a bus master with defined arbitration priorities (CPU > MAC > DMA).

### Phase 2: Firmware Development
- [ ] Finalize the C firmware driver in `sw/main.c`.
- [ ] Implement interrupt-based completion handling instead of polling.
- [ ] Optimize memory access patterns in the driver to fully saturate the systolic array.

### Phase 3: Hardware Refinement
- [ ] Address the Verilator port-mapping workaround (revisit the root cause).
- [ ] Evaluate area/timing performance using a synthesis tool.
- [ ] Expand the systolic array size (e.g., parameterized 8x8 configuration).

## Limitations & Known Issues
- **Simulator Compatibility**: The current RTL relies on a pre-shift workaround for Verilator. Porting to other simulators (e.g., Questa, VCS) will require validation of port connectivity.
- **Parameters**: While the systolic array module supports parameterized `ROWS` and `COLS`, the `mac_top` FSM and register interface are hardcoded for 4x4.
