#!/bin/bash
# Jitter of the ring VCO at vctrl = 1.0 V (tt, 27 C). Uses the netlist of tb_vco.sch.
# Use:  bash /foss/designs/vco/run_jitter_vco.sh      Results: jitter_vco.txt, jitter_vco.png
export PDK_ROOT=/foss/pdks; source /foss/designs/.designinit
D=/foss/designs/vco; W=$(mktemp -d); cd $D
xschem -n -s -q -x -o "$W" $D/tb_vco.sch > "$W/netlist.log" 2>&1
cd "$W"
cat "$SPICE_USERINIT_DIR/spinit" ~/.spiceinit 2>/dev/null | sed "s/num_threads=[0-9]*/num_threads=1/" > .spiceinit
export SPICE_USERINIT_DIR="$W" OMP_NUM_THREADS=1
grep -q "^x1 .*vco_core$" tb_vco.spice && ! grep -q "IS MISSING" tb_vco.spice || { echo "Netlist failed, see $W/netlist.log"; exit 1; }
python3 $D/jitter_vco.py make || exit 1
echo "Running 3 simulations of about 2450 periods each, please wait about a minute ..."
for r in off limiters all; do ngspice -b jit_$r.spice > $r.log 2>&1 & done; wait
for r in off limiters all; do [ -s $r.txt ] || { echo "Run $r failed, see $W/$r.log"; exit 1; }; done
python3 $D/jitter_vco.py report $D/jitter_vco.png | tee $D/jitter_vco.txt
echo "Plot: $D/jitter_vco.png"
