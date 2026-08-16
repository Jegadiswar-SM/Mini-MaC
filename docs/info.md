# Mini-MaC

Mini-MaC is a 4x4 signed-int8 matrix multiply accelerator. Each result is a
signed 32-bit two's-complement value, stored and transferred as four bytes.
The matrix operation is:

```text
result[r,c] = sum(k=0..3) activation[r,k] * weight[k,c]
```

## Pins

- `clk`: project clock.
- `rst_n`: active-low asynchronous reset.
- `ena`: operation enable. When low, no state changes occur and all outputs are zero.
- `ui_in[7:6]`: transaction type: `00` idle, `01` write, `10` read.
- `ui_in[5:0]`: register address.
- `uio_in[7:0]`: write data.
- `uo_out[7:0]`: read data.
- `uio_out[7:0]`: zero.
- `uio_oe[7:0]`: zero; the bidirectional pins are input-only for this protocol.

For a write, hold the command/address and data through the rising clock edge.
For a read, hold the command/address while sampling `uo_out`.

## Register map

| Address | Access | Meaning |
|---:|:---:|---|
| `0x00` | W | Bit 0 starts a computation. A start while busy is ignored. |
| `0x01` | R | Bit 0 is busy; bit 1 is done. |
| `0x02` | W | Select result index, 0 through 15. |
| `0x03` | W | Latch result byte, 0 through 3, least significant first. |
| `0x04` | R | Read the selected result byte. During this read, `uio_in[1:0]` is also used directly as the byte selector so the host can change byte selection and sample without an extra transaction. |
| `0x10..0x1f` | W | Sixteen signed-int8 weights, row-major. |
| `0x20..0x2f` | W | Sixteen signed-int8 activations, row-major. |

After a start command, the controller loads the array weights, then processes
one activation row per systolic wave. Each wave injects the four activation
bytes into the four array rows one clock apart. This is the timing bridge
between the byte-serial pin protocol and the registered vertical accumulator:
the stagger makes each row's product meet the partial sum from the row above.
The four result columns emerge at sequencer phases 6, 8, 10, and 12; the
sequencer captures them at those registered boundaries and asserts done only
after phase 13. Four waves are processed, one for each result row. Results are
32-bit two's-complement values and wrap modulo 2^32. A 4-term int8 dot product
does not overflow 32 bits; the tests nevertheless verify the full 32-bit
serialization at the maximum positive bound. Reset clears input and result
registers and returns the engine to idle.

## How to test

Run `make -C test SIM=icarus`. The cocotb suite drives the exact pin protocol,
computes a Python golden model, checks all sixteen results, and exercises reset,
`ena=0`, zero operands, maximum signed int8 operands, and accumulator overflow.

For hardware, run `demo/minimac_demo.py` on the RP2040 TinyTapeout demo board
after selecting this project and enabling its project clock. The script loads a
sample matrix, starts the operation, polls status, reads all results, and
prints expected versus actual values.
