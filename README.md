# Mini-MaC: Tiny Tapeout 4×4 Int8 Matrix MAC

Mini-MaC is a Tiny Tapeout SKY130 digital project implementing a signed 8-bit
4×4 matrix multiply accelerator. The submission top level is
`tt_um_jegadiswar_sm_minimac`.

The design uses four physical MACs and reuses them over four K passes for each
of the four output rows. This reduces routing density while retaining a full
16-entry, 32-bit result buffer.

## Tiny Tapeout interface

The wrapper uses the standard `ui_in`, `uo_out`, `uio_in`, `uio_out`, `uio_oe`,
`ena`, `clk`, and `rst_n` ports. `uio_in` is the 8-bit write-data bus;
`uio_out` is held low and `uio_oe` is held low.

`ui_in[7:6]` selects the transaction type and `ui_in[5:0]` is the address:

| Command | Meaning |
| --- | --- |
| `00` | Idle |
| `01` | Write `uio_in` on the rising clock edge |
| `10` | Combinational read on `uo_out` |

Write addresses are:

- `0x00`: start when `uio_in[0]` is 1
- `0x10`–`0x1f`: load the 16 signed 8-bit weights
- `0x20`–`0x2f`: load the 16 signed 8-bit activations
- `0x02`: select a result index, 0–15
- `0x03`: select a result byte, 0–3

Read addresses are:

- `0x01`: status, with bit 0 = busy and bit 1 = done
- `0x04`: selected result byte

After the start pulse is consumed, computation takes exactly 20 rising edges:
four K-pass cycles plus one store cycle for each of four rows. A host should
poll the status register for `done`; it should not assume a fixed delay.

See [docs/info.md](docs/info.md) for the complete protocol description.

## Verification

The cocotb tests in `test/` check reset and enable behavior, signed Int8
matrix multiplication, the exact 20-edge completion latency, and 32-bit result
serialization. Expected results come from the independent `golden_matmul()`
model in `test/test.py`.

Run the RTL tests with:

```bash
cd test
make -B
```

The official Tiny Tapeout GitHub Action also runs hardening, precheck, and
gate-level tests for the configured SKY130 project.

## Repository layout

- `src/`: Tiny Tapeout wrapper and accelerator RTL
- `test/`: cocotb RTL and gate-level tests
- `docs/`: protocol, architecture, software, and verification documentation
- `info.yaml`: Tiny Tapeout project metadata, pinout, source list, and tile size
- `src/config.json`: LibreLane/Tiny Tapeout hardening configuration

## Current submission configuration

- Top module: `tt_um_jegadiswar_sm_minimac`
- Language: Verilog
- Clock: 10 MHz nominal
- Declared area: `3x2` tiles
- Analog pins: none
