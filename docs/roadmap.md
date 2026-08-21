# Roadmap

The current project scope is the standalone Tiny Tapeout MAC accelerator.

## Completed

- 4×4 signed-Int8 matrix multiply with 32-bit accumulation
- Four physical MAC PEs with a four-pass-per-row sequencer
- Pin-level Tiny Tapeout register protocol and documented pinout
- Independent cocotb golden-model checks at RTL and gate level
- SKY130 hardening, precheck, and detailed-routing validation

## Possible future work

- Add a board-level host example that polls the status register
- Add throughput and power measurements on hardware
- Explore tile-size and placement optimizations for future shuttles
