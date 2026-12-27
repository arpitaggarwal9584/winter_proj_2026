#!/bin/bash
# Runs all op-amp tests, output in results.txt
cd "$(dirname "$0")" || exit 1
SIM=/headless/.xschem/simulations
OUT=results.txt

# netlists
for t in ac rej tran swing; do
  f=$SIM/tb_opamp_$t.spice
  touch /tmp/before_netlist
  xschem -n -s -q -x -o "$SIM" tb_opamp_$t.sch > /tmp/netlist_$t.log 2>&1
  [ "$f" -nt /tmp/before_netlist ] || { echo "Netlist failed for $t, see /tmp/netlist_$t.log"; exit 1; }
done

measure() {
  sed '/^ *plot /d' "$SIM/tb_opamp_$1.spice" > /tmp/all_$1.spice
  ngspice -b /tmp/all_$1.spice > /tmp/all_$1.log 2>&1
  for k in $2; do
    grep -iE "^$k +=" /tmp/all_$1.log || echo "$k  MISSING, see /tmp/all_$1.log"
  done
}

{
  echo "== Sizes =="
  grep -E '^(XM[0-9]+|R1|C1) ' "$SIM/tb_opamp_rej.spice" | grep -v GND.*2p | sed -E 's/ nf=.*//'
  echo; echo "== CMRR and PSRR =="
  measure rej "adm cmrr_dc psrr_dc"
  echo; echo "== Step response =="
  measure tran "vpeak trise tfall"
  echo; echo "== Output swing =="
  measure swing "gmax gdc vlow6 vhigh6"
  echo; echo "== Corners and temperature =="
  bash run_corners.sh
  echo; echo "== Noise =="
  bash run_noise.sh
  echo; echo "== Monte Carlo =="
  bash run_mc.sh
} 2>&1 | tee "$OUT"
