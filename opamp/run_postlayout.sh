#!/bin/bash
# Compares the op-amp schematic with the layout, including the layout's wire capacitances.
# Run layout/check_layout.sh first: it makes layout/checks/opamp_core_pex.spice.
# Usage: bash run_postlayout.sh     (results go to postlayout.txt)
cd "$(dirname "$0")" || exit 1
PEX=$PWD/layout/checks/opamp_core_pex.spice
OUT=$PWD/postlayout.txt
W=/tmp/postlayout
[ -f "$PEX" ] || { echo "Run layout/check_layout.sh first"; exit 1; }
rm -rf $W; mkdir -p $W/sch $W/lay

# 1. Netlist every test bench, then make a second copy that uses the layout instead of the schematic.
for t in ac rej tran swing; do
  xschem -n -s -q -x -o $W/sch tb_opamp_$t.sch > $W/xschem_$t.log 2>&1
  f=$W/sch/tb_opamp_$t.spice
  [ -f $f ] || { echo "Netlist failed for $t, see $W/xschem_$t.log"; exit 1; }
  sed -i '/^ *plot /d' $f
  # Keep the pin order of the schematic, put the extracted layout between .subckt and .ends.
  head=$(grep -im1 '^\.subckt opamp_core ' $f)
  awk -v h="$head" 'tolower($1)==".subckt" && $2=="opamp_core" {print h; next} {print}' "$PEX" > $W/pex.spice
  awk -v p=$W/pex.spice 'tolower($1)==".subckt" && $2=="opamp_core" {while ((getline l < p) > 0) print l; skip=1}
    !skip {print}  tolower($1)==".ends" {skip=0}' $f > $W/lay/tb_opamp_$t.spice
  grep -q nfet_01v8_9LYA6Q $W/lay/tb_opamp_$t.spice || { echo "Could not insert the layout for $t"; exit 1; }
done

# 2. Run every bench for both versions.
get() { awk -v k="$2" 'tolower($1)==k && $2=="=" {print $3; exit}' $1; }
for v in sch lay; do
  for t in rej tran swing; do ngspice -b $W/$v/tb_opamp_$t.spice > $W/$v/$t.log 2>&1; done
  for c in tt ss ff sf fs; do
    sed -E "s|^(\.lib .*sky130\.lib\.spice) +[a-z]+|\1 $c|I" $W/$v/tb_opamp_ac.spice > $W/$v/ac_$c.spice
    ngspice -b $W/$v/ac_$c.spice > $W/$v/ac_$c.log 2>&1
    awk -v c=$c '/^Doing analysis at TEMP/ {t=$6} $1=="a0" {a=$3} $1=="ugb" {u=$3/1e6}
      $1=="ph_ugb" {print c, t, a, u, 180+$3}' $W/$v/ac_$c.log
  done > $W/$v/corners.txt
done

# 3. Print the tables.
row() { printf '%-34s %10.2f %10.2f\n' "$1" "$2" "$3"; }
both() { row "$1" "$(get $W/sch/$2.log $3)" "$(get $W/lay/$2.log $3)"; }
slew() { get $W/$1/tran.log $2 | awk '{print 0.2/$1/1e6}'; }
{
  printf '%-34s %10s %10s\n' "tt, 27 C" schematic layout
  n=3; for q in "DC gain (dB)" "Unity-gain bandwidth (MHz)" "Phase margin (deg)"; do
    row "$q" "$(awk -v n=$n '$1=="tt" && $2+0==27 {print $n}' $W/sch/corners.txt)" "$(awk -v n=$n '$1=="tt" && $2+0==27 {print $n}' $W/lay/corners.txt)"; n=$((n+1)); done
  row "Slew rate, rising (V/us)" "$(slew sch trise)" "$(slew lay trise)"
  row "Slew rate, falling (V/us)" "$(slew sch tfall)" "$(slew lay tfall)"
  both "CMRR (dB)" rej cmrr_dc
  both "PSRR (dB)" rej psrr_dc
  both "Swing, lowest output (V)" swing vlow6
  both "Swing, highest output (V)" swing vhigh6
  both "Peak of 50 mV step (V)" tran vpeak
  echo
  printf '%-7s %5s  %8s %8s  %8s %8s  %8s %8s\n' corner temp gain_sch gain_lay UGB_sch UGB_lay PM_sch PM_lay
  paste $W/sch/corners.txt $W/lay/corners.txt | awk '{printf "%-7s %5.0f  %8.1f %8.1f  %8.1f %8.1f  %8.1f %8.1f\n",$1,$2,$3,$8,$4,$9,$5,$10}'
} | tee "$OUT"
