# Mini-MaC TinyTapeout submission

Mini-MaC is a 4x4 signed-int8 matrix multiply accelerator for the TTSKY26c
SKY130 shuttle. Its TinyTapeout top module is
`tt_um_jegadiswar_sm_minimac`.

The host writes sixteen row-major weight bytes and sixteen row-major activation
bytes through the pin protocol, writes the start command, polls completion,
and reads sixteen 32-bit results one byte at a time. The exact register map,
pin behavior, matrix convention, and timing are specified in
[docs/info.md](docs/info.md).

## Test

Install cocotb and Icarus Verilog, then run:

```sh
make -C test SIM=icarus
```

The cocotb tests cover reset, disabled operation, a known matrix, zero values,
maximum signed 8-bit values, and 32-bit result serialization at the maximum
4-term int8 bound. A 4-term int8 dot product cannot numerically overflow
32 bits.

## Submission

The only RTL files are the four files in `src/`, listed individually in
[info.yaml](info.yaml). This repository is licensed under Apache-2.0.

TinyTapeout submissions make their RTL public. This repository is prepared
with that publication expectation; the author should confirm that permission
before submitting the shuttle project.
