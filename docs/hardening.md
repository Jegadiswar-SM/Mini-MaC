# SKY130 hardening measurement

The original `tiles: "1x1"` declaration was a placeholder and was not based
on physical implementation. The declaration is now `tiles: "6x2"`. This has
the same twelve-tile area as the earlier `3x4` estimate, while `6x2` is an
explicitly supported SKY130 shape in the current Tiny Tapeout support-tools
tile map.

Using the current four RTL files, SKY130A `sky130_fd_sc_hd` liberty/LEF data,
Yosys technology mapping, and OpenROAD global placement at the declared
10 MHz clock period (100 ns):

| Measurement | Result |
|---|---:|
| Mapped standard-cell instances | 12,450 |
| Mapped cell area | 118,389 µm² |
| 1x1 core area | 12,772 µm² |
| 1x1 utilization | 995.1% |
| 3x3 utilization | 87.6% |
| 3x4 utilization (same-area estimate) | 64.4% |

The 3x4 result is the measured same-area estimate used to select twelve
tiles. 3x3 only fits geometrically at very high utilization and is not a safe
hardening target once routing, clock tree, power grid, and IO margins are
included. The declared 6x2 shape has the same nominal tile area; it has not
been through a completed routed hardening run in this checkout.

The official OpenLane flow was also attempted locally. Docker is unavailable,
and the local OpenLane 2.3.10 environment did not include a compatible
`libyosys`/`pyosys` runtime; installing the current `pyosys` release exposed an
API-version mismatch and the flow still stopped before synthesis. Therefore
there is not yet an official completed OpenLane GDS/DRC/LVS result; the table
above is a real mapped-and-placed SKY130 measurement, not a claim of completed
TinyTapeout hardening.
