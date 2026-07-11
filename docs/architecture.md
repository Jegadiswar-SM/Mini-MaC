# Architecture

The Mini-MaC accelerator is a hardware implementation of a 4x4 systolic array designed for efficient matrix multiplication. The design follows a modular, hierarchical architecture.

## High-Level Overview

The system is controlled via an APB (Advanced Peripheral Bus) slave interface, allowing a host processor (e.g., RISC-V Ibex) to program the accelerator, initiate computation, and read back results. It acts as a bus master to access memory for weights, activations, and result storage.

### Component Hierarchy

```mermaid
graph TD
    mac_top["mac_top (Top FSM)"]
    mac_regs["mac_regs (APB Reg File)"]
    systolic_array["systolic_array (Array of PEs)"]
    pe["pe (Processing Element)"]

    mac_top --> mac_regs
    mac_top --> systolic_array
    systolic_array --> pe
```

## Module Descriptions

### `mac_top`
The top-level controller implements a Finite State Machine (FSM) that sequences the entire computation flow:
1. **WGT_LOAD**: Fetches weights from memory.
2. **ACT_LOAD**: Fetches activations.
3. **FEED**: Streams input data into the systolic array.
4. **DRAIN**: Collects results from the systolic array outputs.
5. **RES_STORE**: Writes results back to system memory.

### `systolic_array`
Manages a 4x4 grid of Processing Elements (`pe`). It handles the interconnection of horizontal data (`h_wire`) and vertical accumulation data (`v_wire`) between elements.

### `pe`
The fundamental unit of computation. Each PE contains:
- **8-bit multiplier** and **32-bit accumulator**.
- A 3-stage pipeline structure (simplified, currently implemented in a single `always` block cycle per input, though logically acting as a multi-stage element).
- Local registers for weights (`w_reg`) and activations (`a_reg`).

## Data Flow

Data flows through the systolic array in a wave-front manner:
- **Horizontal**: Activations are passed from one column to the next.
- **Vertical**: Partial sums (accumulations) are passed from one row to the next.

## Register Map

Accessible via the APB interface:

| Offset | Name | Description |
| :--- | :--- | :--- |
| `0x18` | `PE_ADDR` | Pointer to PE readback address. |
| `0x1C` | `PE_RESULT` | Result data readback. |
| ... | ... | ... |

*(Configuration parameters for `M`, `K`, `N` dimensions are also managed via register interface.)*

## Design Decisions

- **Verilator Port-Mapping Workaround**: Due to specific Verilator behavior regarding unpacked array ports, a column-shift is manually applied in `mac_top.v` to ensure the systolic array receives correct data. This is guarded by `` `ifdef SYNTHESIS `` to distinguish from non-synthesis simulation environments.
