#!/usr/bin/env bash
set -euo pipefail

# Early Tiny Tapeout utilization/congestion screen.
# This intentionally stops at OpenROAD global routing; it does not run TritonRoute.

repo_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
out_dir=${1:-"$repo_dir/build/tt-utilization-sweep"}
mkdir -p "$out_dir"

pdk_root=${PDK_ROOT:-"/home/bolter/.local/share/pdk/ciel/sky130/versions/8afc8346a57fe1ab7934ba5a6056ea8b43078e71"}
pdk_dir="$pdk_root/sky130A"
orfs_root=${ORFS_ROOT:-/home/bolter/OpenROAD-flow-scripts}
platform_dir="$orfs_root/flow/platforms/sky130hd"
techlef="$pdk_dir/libs.ref/sky130_fd_sc_hd/techlef/sky130_fd_sc_hd__nom.tlef"
cell_lef="$platform_dir/lef/sky130_fd_sc_hd_merged.lef"
liberty="$pdk_dir/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"

for required in "$techlef" "$cell_lef" "$liberty" "$platform_dir/make_tracks.tcl" "$platform_dir/setRC.tcl"; do
    test -f "$required" || { echo "missing required technology file: $required" >&2; exit 2; }
done

top=tt_um_jegadiswar_sm_minimac
mapped="$out_dir/mapped.v"
map_rpt="$out_dir/yosys.rpt"
sdc="$out_dir/constraints.sdc"

cat > "$sdc" <<'EOF'
create_clock -name clk -period 20 [get_ports clk]
set_input_delay -clock clk 1 [all_inputs]
set_output_delay -clock clk 1 [all_outputs]
set_false_path -from [get_ports rst_n]
set_max_fanout 32 [current_design]
EOF

yosys -q -l "$map_rpt" -p "read_verilog -sv $repo_dir/src/mac_top.v $repo_dir/src/mac_regs.v $repo_dir/src/systolic_array.v $repo_dir/src/pe.v; hierarchy -top $top; proc; opt; memory_dff; memory_map; opt; techmap; opt; dfflibmap -liberty $liberty; abc -liberty $liberty; clean; flatten; opt; dfflibmap -liberty $liberty; abc -liberty $liberty; clean; write_verilog -noattr -noexpr $mapped; stat -liberty $liberty" 

cat > "$out_dir/run.tcl" <<'EOF'
set tile $::env(TT_TILE)
set die_w $::env(TT_DIE_W)
set die_h $::env(TT_DIE_H)
set out $::env(TT_OUT)
set repo_dir $::env(TT_REPO)
set techlef $::env(TT_TECHLEF)
set cell_lef $::env(TT_CELL_LEF)
set liberty $::env(TT_LIBERTY)
set platform_dir $::env(TT_PLATFORM)
set mapped $::env(TT_MAPPED)
set sdc $::env(TT_SDC)

read_lef $techlef
read_lef $cell_lef
read_liberty $liberty
read_verilog $mapped
link_design tt_um_jegadiswar_sm_minimac
read_sdc $sdc
initialize_floorplan -die_area "0 0 $die_w $die_h" -core_area "10 10 [expr {$die_w - 10}] [expr {$die_h - 10}]" -site unithd
source "$platform_dir/make_tracks.tcl"
place_pins -hor_layers met3 -ver_layers met2
global_placement -density 0.60 -pad_left 0 -pad_right 0
report_design_area
write_db "$out/placement.odb"

source "$platform_dir/pdn.tcl"
pdngen
source "$platform_dir/setRC.tcl"
set_routing_layers -signal met1-met4 -clock met3-met4
global_route -guide_file "$out/route.guide" -congestion_report_file "$out/congestion.rpt" -congestion_iterations 10 -allow_congestion -verbose
report_design_area
write_db "$out/global_route.odb"
EOF

printf 'tile,die_um,cell_area_um2,utilization_percent,route_log\n' > "$out_dir/summary.csv"

declare -A dims=(
    [2x2]="334.88 225.76"
    [3x2]="508.76 225.76"
    [4x2]="682.64 225.76"
    [6x2]="1030.40 225.76"
)

for tile in 6x2 4x2 3x2 2x2; do
    read -r die_w die_h <<< "${dims[$tile]}"
    tile_out="$out_dir/$tile"
    mkdir -p "$tile_out"
    echo "=== $tile (${die_w}x${die_h}um) ==="
    TT_TILE="$tile" TT_DIE_W="$die_w" TT_DIE_H="$die_h" TT_OUT="$tile_out" TT_REPO="$repo_dir" TT_TECHLEF="$techlef" TT_CELL_LEF="$cell_lef" TT_LIBERTY="$liberty" TT_PLATFORM="$platform_dir" TT_MAPPED="$mapped" TT_SDC="$sdc" openroad -exit "$out_dir/run.tcl" > "$tile_out/openroad.log" 2>&1
    cell_area=$(awk '/Design area/ {print $3; exit}' "$tile_out/openroad.log")
    util=$(awk -v area="$cell_area" -v w="$die_w" -v h="$die_h" 'BEGIN {printf "%.2f", 100*area/((w-20)*(h-20))}')
    printf '%s,%sx%s,%.4f,%s,%s\n' "$tile" "$die_w" "$die_h" "$cell_area" "$util" "$tile_out/openroad.log" >> "$out_dir/summary.csv"
    awk '/Total overflow|Max H|Max V|Total Congestion|overflowed tile/ {print}' "$tile_out/openroad.log" || true
    echo "cell area: $cell_area um2; estimated core utilization: $util%"
done

echo "Summary: $out_dir/summary.csv"
