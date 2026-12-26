#!/bin/bash
# Monte Carlo test: random mismatch between transistors (tt_mm corner, 27 C).
# First press Netlist in xschem on tb_opamp_rej.sch.
# Usage: bash run_mc.sh        (200 runs)
#        bash run_mc.sh 20     (quick trial)
N=${1:-200}
NET=${2:-/headless/.xschem/simulations/tb_opamp_rej.spice}
OUT=mc.txt
DECK=/tmp/mc.spice
LOG=/tmp/mc.log
[ -f "$NET" ] || { echo "Netlist not found: $NET"; exit 1; }

# Copy the netlist: change the corner to tt_mm and leave out the old control block.
sed -E "s|^(\.lib .*sky130\.lib\.spice) +[a-z_]+|\1 tt_mm|I" "$NET" \
  | awk 'tolower($1)==".control"{skip=1} !skip && tolower($1)!=".end"{print} tolower($1)==".endc"{skip=0}' > "$DECK"
grep -qiE "^\.lib .*sky130\.lib\.spice tt_mm" "$DECK" || { echo "No .lib line found in $NET"; exit 1; }

# Each run draws new random transistors, then measures the offset, gain, CMRR and PSRR at 10 Hz.
cat >> "$DECK" <<EOF
.control
setseed 1
save v(vout)
let runs = 0
dowhile runs < $N
  reset
  op
  let off = (v(vout)-@V2[dc])*1000
  ac lin 1 10 10
  let adm = vdb(vout)
  alter @V3[acmag] = 1
  ac lin 1 10 10
  let acm = vdb(vout)
  alter @V3[acmag] = 0
  alter @V2[acmag] = 0
  alter @Vdd[acmag] = 1
  ac lin 1 10 10
  let avd = vdb(vout)
  echo MC \$&op1.off \$&ac1.adm \$&ac2.acm \$&ac3.avd
  destroy all
  setplot const
  let runs = runs + 1
end
quit
.endc
.end
EOF
echo "Running $N Monte Carlo runs ..."
ngspice -b "$DECK" > "$LOG" 2>&1

echo "offset_mV gain_dB CMRR_dB PSRR_dB" > "$OUT"
awk '$1=="MC" && NF==5 {printf "%.4f %.2f %.2f %.2f\n", $2, $3, $3-$4, $3-$5}' "$LOG" >> "$OUT"
awk -v want="$N" 'NR==1 {for(i=1;i<=4;i++) name[i]=$i; next}
  {n++; for(i=1;i<=4;i++){s[i]+=$i; q[i]+=$i*$i; if(n==1||$i<lo[i])lo[i]=$i; if(n==1||$i>hi[i])hi[i]=$i}
   if($3>=70)c++; if($4>=60)p++}
  END {if(n<2){print "No results, see /tmp/mc.log"; exit}
    if(n!=want) print "Warning: only " n " of " want " runs finished"
    printf "%-10s %9s %9s %9s %9s\n","","mean","sigma","min","max"
    for(i=1;i<=4;i++){m=s[i]/n; sd[i]=sqrt((q[i]-n*m*m)/(n-1)); printf "%-10s %9.2f %9.2f %9.2f %9.2f\n",name[i],m,sd[i],lo[i],hi[i]}
    printf "\nruns %d   offset 3-sigma %.2f mV (target 5)\n", n, 3*sd[1]
    printf "CMRR >= 70 dB in %d runs, PSRR >= 60 dB in %d runs\n", c, p}' "$OUT" | tee mc_summary.txt
