#!/bin/bash
# Checks the saved VCO layout: DRC, then LVS against the schematic, then extracts the wire capacitances.
# Use:  bash check_layout.sh vco_stage     or     bash check_layout.sh vco_core      (save in Magic first)
C=${1:-vco_stage}; HERE=${LAYDIR:-$(cd "$(dirname "$0")" && pwd)}; SCH=/foss/designs/vco; OUT=$HERE/checks; W=$(mktemp -d)
export PDK=sky130A PDK_ROOT=${PDK_ROOT:-/foss/pdks}
[ -f "$HERE/$C.mag" ] || { echo "$C.mag not found. Save it in Magic with: writeall force"; exit 1; }
mkdir -p "$OUT" "$W/sch"; cp "$HERE"/*.mag "$W"/; cd "$W" || exit 1
cat > check.tcl <<EOF
load $C
select top cell
drc catchup
set n 0
foreach {why where} [drc listall why] { incr n [llength \$where]; puts "DRC_WHY \$why: \$where" }
puts "DRC_ERRORS \$n"
extract do local
extract all
ext2spice lvs
ext2spice -o $C.lvs.spice
ext2spice default
ext2spice format ngspice
ext2spice subcircuit top on
ext2spice hierarchy off
ext2spice cthresh 0
ext2spice -o ${C}_pex.spice
quit -noprompt
EOF
magic -dnull -noconsole -rcfile "$PDK_ROOT/$PDK/libs.tech/magic/sky130A.magicrc" check.tcl > magic.log 2>&1
grep '^DRC_' magic.log > "$OUT/drc_$C.txt"
(cd $SCH && xschem -n -s -q -x -o "$W/sch" --tcl "set lvs_netlist 1" $C.sch) > xschem.log 2>&1
netgen -batch lvs "$C.lvs.spice $C" "sch/$C.spice $C" "$PDK_ROOT/$PDK/libs.tech/netgen/sky130A_setup.tcl" "$OUT/lvs_$C.txt" > netgen.log 2>&1
cp "$C.lvs.spice" "${C}_pex.spice" "$OUT"/ 2>/dev/null
echo "DRC errors: $(awk '/^DRC_ERRORS/{print $2}' "$OUT/drc_$C.txt")"
grep '^DRC_WHY' "$OUT/drc_$C.txt" | cut -c9-160
echo "LVS: $(grep -A1 '^Final result' netgen.log | tr '\n' ' ')"
grep -iE 'property errors|mismatch|do not match' netgen.log | sort -u | head -5
echo "Reports are in $OUT"
