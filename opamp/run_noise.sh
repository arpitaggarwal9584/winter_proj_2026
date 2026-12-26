#!/bin/bash
# Noise test: input-referred noise at tt, 27 C.
# First press Netlist in xschem on tb_opamp_rej.sch.
# Usage: bash run_noise.sh
NET=${1:-/headless/.xschem/simulations/tb_opamp_rej.spice}
DECK=/tmp/noise.spice
LOG=/tmp/noise.log
[ -f "$NET" ] || { echo "Netlist not found: $NET"; exit 1; }

# Copy the netlist without its control block, then add the noise commands.
awk 'tolower($1)==".control"{skip=1} !skip && tolower($1)!=".end"{print} tolower($1)==".endc"{skip=0}' "$NET" > "$DECK"
cat >> "$DECK" <<'EOF'
.option sparse
.control
foreach f 10 1k 100k 1meg 10meg
  noise v(vout) V2 lin 1 $f $f
  echo SPOT $f $&inoise_spectrum
  destroy all
end
noise v(vout) V2 dec 50 10 20meg
echo TOTAL $&inoise_total
quit
.endc
.end
EOF
ngspice -b "$DECK" > "$LOG" 2>&1
awk '$1=="SPOT" && NF==3 {if(!n++) print "frequency_Hz  noise_nV_per_rtHz"; printf "%-12s %10.1f\n",$2,$3*1e9}
  $1=="TOTAL" && NF==2 {printf "Total input noise, 10 Hz to 20 MHz: %.1f uV rms\n",$2*1e6; n++}
  END {if(n<6) print "Some results are missing, see /tmp/noise.log"}' "$LOG" | tee noise.txt
