# Mini-MaC: 4x4 Systolic Array MAC Accelerator

Mini-MaC is a synthesizable 4x4 systolic array Multiply-Accumulate (MAC) accelerator designed for high-performance matrix operations. It features an APB control interface, a dedicated memory subsystem arbiter, and a 3-stage Int8 pipeline per processing element.

## Features
- **4x4 Systolic Array**: Efficient hardware implementation of matrix multiplication.
- **Int8 Data Path**: Each processing element (PE) performs 8-bit integer multiplication and 32-bit accumulation.
- **APB Interface**: Standard APB bus interface for configuration and control (Start/Stop, Address pointers, Status readback).
- **SoC Integration**: Designed to be integrated with a RISC-V CPU (e.g., Ibex) as a master on the system bus.
- **Verification-Ready**: Includes a robust C++ testbench using Verilator, facilitating simulation and result verification against known test cases.

## System Architecture

```mermaid
graph TD
    subgraph SoC
        CPU[RISC-V CPU]
        MAC[Mini-MaC Accelerator]
        MEM[Memory Subsystem]
    end

    CPU -- APB --> MAC
    MAC -- Bus Master --> MEM
```

## Getting Started

### Prerequisites
- Verilator (version 5.026 recommended)
- A C++ compiler (g++)
- A SystemVerilog-compatible environment

### Running Tests
To run the standalone MAC testbench:

```bash
cd dv
# Build the simulation environment (ensure Verilator is installed)
verilator --cc --exe --top-module mac_top -Wno-fatal -Wno-lint --build \
  -Wno-UNOPTFLAT --trace -DVCD_TRACE \
  ../rtl/accel/mac_top.v ../rtl/accel/systolic_array.v \
  ../rtl/accel/pe.v ../rtl/accel/mac_regs.v \
  ../dv/tb_mac.cpp

# Run the simulation
./obj_dir/Vmac_top
```

## Repository Structure

- `rtl/accel/`: Core accelerator RTL (FSM, PEs, array, registers).
- `dv/`: Verification environment, testbenches, and waveforms.
- `sw/`: Firmware driver and example C code.
- `rtl/core/`: Integration with RISC-V Ibex core (vendor source).
- `constraints/`: Physical and timing constraints.

## Technical Notes & Known Issues
- **Verilator Port Mapping**: A systematic 1-column left shift in unpacked array port connections exists in Verilator. A pre-shift workaround is implemented in `rtl/accel/mac_top.v` to cancel this effect. If using a different simulator, verify the port-mapping.

## Documentation
- [Architecture](docs/architecture.md)
- [Verification](docs/verification.md)
- [Software/Firmware](docs/software.md)
