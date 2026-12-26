#!/bin/bash
# Runs the AC test bench at all 5 process corners.
# First press Netlist in xschem on tb_opamp_ac.sch (its code block loops over -40, 27, 125 C).
# Usage: bash run_corners.sh
NET=${1:-/headless/.xschem/simulations/tb_opamp_ac.spice}
OUT=corners.txt
[ -f "$NET" ] || { echo "Netlist not found: $NET"; exit 1; }
printf '%-7s %6s %9s %9s %7s\n' corner temp gain_dB UGB_MHz PM_deg | tee "$OUT"
for c in tt ss ff sf fs; do
  # copy the netlist, changing only the corner name at the end of the model library line
  sed -E "s|^(\.lib .*sky130\.lib\.spice) +[a-z]+|\1 $c|I" "$NET" > /tmp/corner_$c.spice
  grep -qiE "^\.lib .*sky130\.lib\.spice $c" /tmp/corner_$c.spice || { echo "No .lib line found in $NET"; exit 1; }
  ngspice -b /tmp/corner_$c.spice > /tmp/corner_$c.log 2>&1
  awk -v c=$c '/^Doing analysis at TEMP/ {t=$6}
    $1=="a0"  {a=$3} $1=="ugb" {u=$3/1e6}
    $1=="ph_ugb" {printf "%-7s %6.0f %9.1f %9.1f %7.1f\n", c, t, a, u, 180+$3; n++}
    END {if (n!=3) print c ": expected 3 results, got " n+0 ", see /tmp/corner_" c ".log"}' /tmp/corner_$c.log | tee -a "$OUT"
done
