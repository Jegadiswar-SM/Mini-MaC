# Verification

The Tiny Tapeout submission is verified with cocotb at both RTL and SKY130
gate level.

## Tests

`test/test.py` contains three regression tests:

- `test_reset_ena_and_mac`: reset, enable, matrix loading, and a normal MAC
  operation.
- `test_zero_and_max_int8`: zero operands and the maximum signed-Int8 values.
- `test_accumulator_32bit_boundary`: 32-bit result serialization and the
  positive four-term accumulation boundary.

Each test compares all 16 results with the independent Python
`golden_matmul()` model. The test also asserts that the current four-PE
sequencer reaches done after exactly 20 datapath rising edges. That exact-cycle
assertion is only a regression check; host control should poll status.

## Running locally

```bash
cd test
make -B                 # RTL simulation
make -B GATES=yes       # gate-level simulation when gate_level_netlist.v exists
```

The gate-level make target includes the SKY130 standard-cell primitives and
drives the netlist's `VPWR` and `VGND` pins. The official GitHub workflow runs
the same validation through Tiny Tapeout's GDS, precheck, and gate-level test
actions.
