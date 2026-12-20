#!/usr/bin/env bash
# Run from this project with Magic and Netgen on PATH. The default also runs KLayout DRC.
set -euo pipefail
root="$(cd "$(dirname "$0")" && pwd)"
export PDK_ROOT="$root/pdk"
top=MRTMOS_chip_final
run="$(mktemp -d "$root/recheck.XXXXXX")"
printf 'New results in %s\n' "$run"
cp "$root"/*.mag "$root"/C05_ProcessMasks.gds "$root"/reference/*.spice "$run/"
cd "$run"
magic -dnull -noconsole -rcfile "$PDK_ROOT/gf180mcuD/libs.tech/magic/gf180mcuD.magicrc" < "$root/verify/strict.tcl" > magic.log 2>&1
grep -E 'Total DRC errors found|Recursive DRC|Total of .* warnings|problems occurred|Copying output' magic.log
grep -q 'Total DRC errors found: 0$' magic.log
grep -q '^Recursive DRC 0$' magic.log
test -s "$top.gds"
test -s "${top}_layout.spice"
test -f gds.txt && test ! -s gds.txt
for cell in C05_ClampHres C05_BufferSlot C05_SupplySlots; do
    grep -q "Copying output for cell $cell from C05_ProcessMasks.gds" magic.log
done
if ! cmp "${top}_layout.spice" uploaded_layout.spice; then
    echo "SPICE bytes differ. Check the Magic version and startup file."
    exit 1
fi
echo "Layout SPICE matches the uploaded bytes."
for ref in schematic uploaded_layout; do
    netgen -batch lvs "${top}_layout.spice $top" "$ref.spice $top" "$PDK_ROOT/gf180mcuD/libs.tech/netgen/gf180mcuD_setup.tcl" "$ref.out" > "$ref.log" 2>&1
    grep -F 'Final result: Circuits match uniquely.' "$ref.out"
done
if [[ "${1:-all}" == magic ]]; then exit 0; fi
klayout -b -r "$PDK_ROOT/drc/gf180mcu.drc" -rd input="$run/$top.gds" -rd topcell="$top" \
    -rd report="$run/main.lyrdb" -rd metal_level=5LM -rd metal_top=11K -rd mim_option=B \
    -rd feol=true -rd beol=true -rd conn_drc=true -rd table_name=main -rd run_mode=flat -rd thr=4 \
    -rd offgrid=true -rd slow_via=true > main.log 2>&1
python3 - <<'PY'
from xml.etree import ElementTree as ET
t=ET.parse('main.lyrdb')
items=len(t.find('items'))
categories=len(t.find('categories'))
print('KLayout main DRC, %d markers and %d categories'%(items,categories))
if items or not categories: raise SystemExit(1)
PY
