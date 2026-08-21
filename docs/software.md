# Host-side control

Mini-MaC exposes a pin-level register protocol intended for a Tiny Tapeout
host or demo board. It is not connected to the repository's legacy APB/SoC
firmware path.

## Transaction format

Drive `ena=1` and select a command in `ui_in[7:6]`:

- `01`: write the byte on `uio_in` at the address in `ui_in[5:0]`; the write is
  sampled on the next rising edge.
- `10`: read the selected address from `uo_out`.
- `00`: idle.

Load all 16 weights at `0x10`–`0x1f`, all 16 activations at `0x20`–`0x2f`, and
write `1` to `0x00` to start. While running, poll read address `0x01` until
status bit 1 (`done`) is set. Do not replace polling with a fixed 20-cycle
delay; the cycle count is a verified implementation detail, not a host API
contract.

To read a result, write the result index to `0x02`, write the byte number to
`0x03`, and read address `0x04`. Repeat for bytes 0–3 to reconstruct the
32-bit result. Results are stored in row-major order.

## Example host algorithm

```text
reset
for i = 0..15: write(0x10 + i, weight[i])
for i = 0..15: write(0x20 + i, activation[i])
write(0x00, 1)
repeat:
    status = read(0x01)
until status.done == 1
for index = 0..15:
    write(0x02, index)
    result[index] = read_bytes(0x03, 0x04, 4)
```

The cocotb driver in `test/test.py` uses the same polling behavior while also
asserting the current 20-edge latency as a regression check.
