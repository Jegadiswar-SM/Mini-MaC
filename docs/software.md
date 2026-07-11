# Software & Firmware

The Mini-MaC accelerator is intended to be controlled by firmware running on an embedded RISC-V processor (such as Ibex).

## Driver Overview

The driver is responsible for:
1. **Programming**: Setting up weight/activation/result memory addresses.
2. **Triggering**: Writing to the `start` register to initiate the FSM.
3. **Synchronization**: Polling for completion or responding to interrupts (if implemented).
4. **Data Access**: Using the APB interface to read back specific PE results.

## Driver Structure (`sw/main.c`)

The firmware driver interacts with the accelerator memory-mapped I/O (MMIO) region.

```c
// Example snippet
#define MAC_BASE 0x40011000
// Programs registers via pointer arithmetic
```

## Compilation

The software directory (`sw/`) includes a `Makefile` to compile firmware for the RISC-V target. It requires a RISC-V cross-compiler toolchain.

- **`sw/crt0.S`**: Minimal assembly startup code to initialize the stack and jump to `main`.
- **`sw/link.ld`**: Linker script defining the memory layout for the firmware.

To compile the firmware:
```bash
cd sw
make
```

Ensure the RISC-V toolchain is configured in your environment before building.
