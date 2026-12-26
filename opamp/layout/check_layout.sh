#!/bin/bash
# Checks the saved layout: DRC, then LVS against ../opamp_core.sch, then extracts the wire capacitances.
# Usage: bash check_layout.sh     (save the layout in Magic first)
cd "$(dirname "$0")" || exit 1
HERE=$PWD
OUT=$HERE/checks
WORK=/tmp/layout_check
export PDK=sky130A
export PDK_ROOT=${PDK_ROOT:-/foss/pdks}
rm -rf "$WORK"; mkdir -p "$WORK/sch" "$OUT"
cp ./*.mag "$WORK"/
cd "$WORK" || exit 1

cat > check.tcl <<'EOF'
load opamp_core
select top cell
drc catchup
puts "DRC_ERRORS [drc list count total]"
puts "DRC_WHY [drc listall why]"
extract do local
extract all
ext2spice lvs
ext2spice -o layout_lvs.spice
ext2spice default
ext2spice format ngspice
ext2spice subcircuit top on
ext2spice cthresh 0
ext2spice -o opamp_core_pex.spice
quit -noprompt
EOF
magic -dnull -noconsole -rcfile "$PDK_ROOT/$PDK/libs.tech/magic/sky130A.magicrc" check.tcl > magic.log 2>&1
grep '^DRC_' magic.log > "$OUT/drc.txt"

(cd "$HERE/.." && xschem -n -s -q -x -o "$WORK/sch" --tcl "set lvs_netlist 1" opamp_core.sch) > xschem.log 2>&1
netgen -batch lvs "layout_lvs.spice opamp_core" "sch/opamp_core.spice opamp_core" \
  "$PDK_ROOT/$PDK/libs.tech/netgen/sky130A_setup.tcl" "$OUT/lvs_report.txt" > netgen.log 2>&1
cp layout_lvs.spice opamp_core_pex.spice "$OUT"/ 2>/dev/null

echo "DRC errors: $(awk '/^DRC_ERRORS/{print $2}' "$OUT/drc.txt")"
echo "LVS: $(grep '^Final result' netgen.log -A1 | tr '\n' ' ')"
grep -iE 'property errors|mismatch|do not match' netgen.log | sort -u | head -5
echo "Reports are in layout/checks"
