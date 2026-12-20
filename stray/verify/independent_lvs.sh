#!/usr/bin/env bash
# Extra diagnostic. The supplied standalone KLayout schematic LVS has a known mismatch on the original GDS.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
export PDK_ROOT="$root/pdk"
run="$(mktemp -d "$root/kcheck.XXXXXX")"
echo "Writing to $run"
input="${1:-$root/verified/MRTMOS_chip_final.gds}"
input="$(realpath "$input")"
cd "$run"
cp "$root/reference/schematic.spice" .
python3 "$root/verify/convert.py" > conversion.log 2>&1
klayout -b -r "$PDK_ROOT/lvs/gf180mcu.lvs" -rd input="$input" -rd topcell=MRTMOS_chip_final \
   -rd report="$run/klayout_fixed.lvsdb" -rd schematic="$run/converted.spice" \
   -rd target_netlist="$run/klayout_fixed.cir" -rd metal_level=5LM -rd metal_top=11K \
   -rd mim_option=B -rd mim_cap=2 -rd poly_res=1k -rd run_mode=flat -rd thr=4 -rd lvs_sub=pin15 \
   -rd spice_net_names=true -rd top_lvl_pins=false -rd schematic_translate=false -rd simplify=true \
   > klayout_fixed.log 2>&1
tail -4 klayout_fixed.log
if grep -Fq "Netlists don't match" klayout_fixed.log; then exit 1; fi
