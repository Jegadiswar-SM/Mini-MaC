# Architecture

Mini-MaC is a standalone Tiny Tapeout digital wrapper. It is not an APB
peripheral and does not include the previously planned CPU, DMA, or SoC
integration in the submitted design.

## Datapath

The accelerator computes a 4×4 signed-Int8 matrix product:

```text
result[row][col] = sum(activations[row][k] * weights[k][col])
                    for k = 0..3
```

There are four physical `pe` instances, one for each output column. For each
output row, the controller presents the four activation/weight pairs over four
successive K-pass cycles. Each PE retains its 32-bit partial sum. A store cycle
writes the four completed columns into the corresponding row of the 16-entry
result buffer. The four rows require 4 × (4 compute cycles + 1 store cycle) =
20 rising edges after the start bridge.

## RTL hierarchy

```text
tt_um_jegadiswar_sm_minimac (src/mac_top.v)
├── mac_regs.v       transaction decoder and readback mux
└── systolic_array.v four reusable MAC datapaths
    └── pe.v         signed-Int8 multiply and 32-bit accumulator
```

`mac_top` stores the 16 weights, 16 activations, and 16 32-bit results. It
controls the `IDLE → RUN → STORE → DONE` sequence and exposes the busy/done
status. `mac_regs` decodes the Tiny Tapeout command/address bus.

## Protocol

The pin-level register map and transaction encoding are documented in
[`docs/info.md`](info.md). Writes are accepted while idle; writes are ignored
while the accelerator is busy. A host reads status until `done=1`, then selects
each result and byte to read the 32-bit result buffer.

## Implementation note

The four-PE multi-pass organization is intentional: it lowers local routing
density compared with placing sixteen multiply-accumulate datapaths in the
small declared tile area.
