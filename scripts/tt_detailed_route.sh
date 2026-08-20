#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
input_db=${1:?usage: tt_detailed_route.sh <global_route.odb> [output_dir]}
out_dir=${2:-"$(dirname "$input_db")/detailed-route"}
mkdir -p "$out_dir"
orfs_root=${ORFS_ROOT:-/home/bolter/OpenROAD-flow-scripts}
platform_dir="$orfs_root/flow/platforms/sky130hd"
timeout_minutes=${TT_DETAILED_ROUTE_TIMEOUT_MINUTES:-90}

cat > "$out_dir/run.tcl" <<EOF
read_db {$input_db}
source {$platform_dir/setRC.tcl}
detailed_route -output_drc {$out_dir/drc.rpt} -output_maze {$out_dir/maze.log} -verbose 1
write_db {$out_dir/detailed_route.odb}
write_def {$out_dir/detailed_route.def}
EOF

set +e
timeout --signal=TERM --kill-after=60s "${timeout_minutes}m" openroad -no_init -exit "$out_dir/run.tcl" > "$out_dir/openroad.log" 2>&1
status=$?
set -e

case "$status" in
    0) result=completed ;;
    124|137|143) result=timeout ;;
    *) result=failed-$status ;;
esac

echo "result=$result"
echo "log=$out_dir/openroad.log"
if test -f "$out_dir/drc.rpt"; then
    echo "drc_errors=$(rg -c 'violation|error' "$out_dir/drc.rpt" || true)"
fi
exit "$status"
