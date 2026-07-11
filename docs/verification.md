# Verification

The Mini-MaC accelerator is verified using a C++-based testbench leveraging **Verilator**.

## Testbench Overview

The verification environment (`dv/`) is designed to validate the RTL's functionality by simulating the accelerator's interaction with a memory subsystem.

- **`dv/tb_mac.cpp`**: The primary C++ testbench. It simulates the APB bus transactions and the memory bus master behavior. It handles the loading of weights/activations and validates the results produced by the `mac_top` module.
- **`dv/Makefile`**: Orchestrates the compilation and simulation using Verilator.

## Verification Strategy

1. **Standalone RTL Simulation**: Compiles the Verilog RTL (`rtl/accel/*.v`) with the C++ testbench.
2. **Matrix Multiplication Tests**:
   - **Identity Matrix (`A × I`)**: Verifies correct row-wise data preservation.
   - **All-Ones Matrix (`A × J`)**: Verifies correct accumulation of row sums.
3. **Trace Generation**: Supports VCD trace dumping (`-DVCD_TRACE`) for debugging signal behavior during simulation.

## Running Tests

To build and execute the simulation:

```bash
cd dv
# Build the simulation binary (ensure Verilator 5.026 is in PATH)
verilator --cc --exe --top-module mac_top -Wno-fatal -Wno-lint --build \
  -Wno-UNOPTFLAT --trace -DVCD_TRACE \
  ../rtl/accel/mac_top.v ../rtl/accel/systolic_array.v \
  ../rtl/accel/pe.v ../rtl/accel/mac_regs.v \
  ../dv/tb_mac.cpp

# Run the generated simulation binary
./obj_dir/Vmac_top
```

## Regression Notes

- The testbench must actively grant memory requests (`m_gnt_i`) in the simulation loop. Failure to do so will cause the FSM in `mac_top` to hang in the `WGT_LOAD` state.
- Simulation results verify the correct behavior of the systolic array and the APB register readback logic.
