#!/bin/bash
# Runs the tuning curve of tb_vco_tune.sch at 5 process corners and 3 temperatures.
# Use:  bash /foss/designs/vco/run_corners_vco.sh      Result: vco_corners.txt
export PDK_ROOT=/foss/pdks; source /foss/designs/.designinit
D=/foss/designs/vco; W=$(mktemp -d); cd $D      # xschem finds vco_core.sym only from this folder
xschem -n -s -q -x -o "$W" $D/tb_vco_tune.sch > "$W/netlist.log" 2>&1
cd "$W"
# one thread per run, 8 runs side by side: much faster than 8 threads each
cat "$SPICE_USERINIT_DIR/spinit" ~/.spiceinit 2>/dev/null | sed "s/num_threads=[0-9]*/num_threads=1/" > .spiceinit; export SPICE_USERINIT_DIR="$W" OMP_NUM_THREADS=1
grep -q "x1 .*vco_core$" tb_vco_tune.spice && ! grep -q "IS MISSING" tb_vco_tune.spice || { echo "Netlist failed, see $W/netlist.log"; exit 1; }
one() {                                  # $1 = corner, $2 = temperature
  mkdir "$1_$2"; cd "$1_$2"
  sed -e "s#sky130.lib.spice tt#sky130.lib.spice $1#" -e "s#^\.ic #.temp $2\n.ic #" -e "s# \.ic # .temp $2\n.ic #" \
      -e "s#$D/tuning.txt#tuning.txt#" -e '/^ *plot /d' -e 's/^\.endc.*/quit\n.endc/' \
      -e 's/tran 20p 300n/tran 20p 900n/' -e 's/tran 5p 80n/tran 5p 150n/' ../tb_vco_tune.spice > run.spice
  ngspice -b run.spice > log 2>&1
  sed -n 2,99p tuning.txt | sed "s/^/$1 $2 /"
}
export -f one; export D
for c in tt ss ff sf fs; do for t in -40 27 125; do echo "$c $t"; done; done |
  xargs -P 8 -L 1 bash -c 'one $0 $1 > out_$0_$1'
{ echo "corner temp vctrl_V freq_MHz power_uW"
  for c in tt ss ff sf fs; do for t in -40 27 125; do cat out_${c}_$t; done; done; } > $D/vco_corners.txt
awk 'NR>1{k=$1" "$2; if(!(k in s)){o[++n]=k; s[k]=1}
      if($3=="1.0"){a[k]=$4; p[k]=$5} if($3=="0.8")l[k]=$4; if($3=="1.8"){h[k]=$4; q[k]=$5}}
     END{printf "%-8s %10s %10s %10s %12s %12s\n","corner","f@0.8V","f@1.0V","f@1.8V","P@1.0V(uW)","P@1.8V(uW)"
         for(i=1;i<=n;i++){k=o[i]; printf "%-8s %10.0f %10.0f %10.0f %12.0f %12.0f\n",k,l[k],a[k],h[k],p[k],q[k]}}' $D/vco_corners.txt
echo "Full table: $D/vco_corners.txt"
