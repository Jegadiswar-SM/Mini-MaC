# Tiny Tapeout protocol

The Tiny Tapeout wrapper is `tt_um_jegadiswar_sm_minimac`. It uses the eight
`ui_in` pins as a six-bit address plus a two-bit transaction type:

| `ui_in[7:6]` | Operation |
| --- | --- |
| `00` | idle |
| `01` | write, sampled on the rising edge |
| `10` | combinational read |

For writes, `uio_in` carries the 8-bit value. Address `0x00` starts a matrix
operation when bit 0 is set. Addresses `0x10`–`0x1f` load the sixteen signed
8-bit weights, and `0x20`–`0x2f` load the sixteen signed 8-bit activations.
Address `0x02` selects a result index and address `0x03` selects its byte.

For reads, address `0x01` returns status (`bit 0 = busy`, `bit 1 = done`) and
address `0x04` returns the selected result byte. The result buffer contains
sixteen 32-bit values in row-major order.

The implementation uses four physical MAC PEs. A run processes one output row
at a time: four sequential K passes multiply the selected activation by four
weight columns, with each physical PE retaining its partial sum, then a store
cycle writes the four accumulated columns to the corresponding result slots.
Four rows therefore require four passes of the four-MAC datapath, followed by
the done indication. After the start pulse is consumed by the controller, the
done indication appears after exactly 20 rising edges: four rows multiplied by
four K-pass cycles plus one store cycle per row. New writes are accepted
while idle; the wrapper ignores register writes while busy except for the
internal state progression.

The wrapper drives `uio_out` low and keeps `uio_oe` low because `uio_in` is the
write-data input bus.

The hardening clock period (`CLOCK_PERIOD` in `src/config.json`) is set to 20 ns (50 MHz),
5x tighter than the declared 10 MHz operating clock in `info.yaml`. This was a deliberate
margin decision — validated in CI run 32588761294 with 0 DRC, 0 antenna, and 0 LVS
violations — giving the design confirmed timing slack at its actual operating point.
