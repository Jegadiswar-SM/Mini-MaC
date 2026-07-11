# ============================================================
# SDC Constraints — Mini-MaC Multi-Core MAC Subsystem
# Target: 1.122 GHz (0.891 ns period) — ASAP7 7nm PDK
# ============================================================
set PERIOD 0.891

create_clock -name clk -period $PERIOD [get_ports clk]
set_clock_uncertainty 0.030 [get_clocks clk]
set_clock_transition  0.020 [get_clocks clk]
set_clock_latency     0.050 [get_clocks clk]

set_input_delay  -clock clk 0.150 [all_inputs]
set_output_delay -clock clk 0.150 [all_outputs]

set_false_path -from [get_ports rst_n]

set_max_fanout 16 [current_design]
set_max_transition 0.050 [current_design]

set_multicycle_path 1 -setup -from [get_pins -hierarchical -filter "NAME=~*u_array*pe*mul_reg*"] -to [get_pins -hierarchical -filter "NAME=~*u_array*pe*mul_reg*"]
