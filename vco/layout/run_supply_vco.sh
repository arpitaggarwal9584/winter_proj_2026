#!/bin/bash
# Tuning curve of the drawn VCO at supplies of 1.62, 1.8 and 1.98 V, 5 corners and 3 temperatures.
# Run  bash check_layout.sh vco_core  first.   Results: ../supply_vco.txt
export PDK_ROOT=/foss/pdks; source /foss/designs/.designinit
HERE=${LAYDIR:-$(cd "$(dirname "$0")" && pwd)}; D=/foss/designs/vco; R=${RESDIR:-$D}; export PEX=$HERE/checks/vco_core_pex.spice D R; W=$(mktemp -d)
[ -f "$PEX" ] || { echo "Run check_layout.sh vco_core first"; exit 1; }
cd $D; xschem -n -s -q -x -o "$W" $D/tb_vco_tune.sch > "$W/netlist.log" 2>&1; cd "$W"
cat "$SPICE_USERINIT_DIR/spinit" ~/.spiceinit 2>/dev/null | sed "s/num_threads=[0-9]*/num_threads=1/" > .spiceinit; export SPICE_USERINIT_DIR="$W" OMP_NUM_THREADS=1
# Put the extracted layout in place of the schematic of vco_core. The source and drain resistance
# (nrd, nrs = 0.29/W) is added back, because the extraction leaves it out.
python3 - <<'P' || exit 1
import os, re
t = open("tb_vco_tune.spice").read(); p = re.sub(r"\n\+", " ", open(os.environ["PEX"]).read())
body = re.search(r"(?ims)^\.subckt vco_core .*?\n(.*?)^\.ends", p).group(1).split("\n")
# Magic calls the ring node n0 "x1/in". It gets its schematic name back, so the start-up line ".ic v(x1.n0)=0" finds it.
body = [re.sub(r"(?<=\s)x1/in(?=\s|$)", "n0", l) for l in body]
for i, l in enumerate(body):
    m = re.search(r"(?i)\bw=([\d.]+)", l)
    if l.startswith("X") and m: body[i] += " nrd={0:.4g} nrs={0:.4g}".format(0.29 / float(m.group(1)))
m = re.search(r"(?ims)^\.subckt vco_core (.*?)$(.*?)^\.ends", t)
open("layout.spice", "w").write(t[:m.start()] + f".subckt vco_core {m.group(1)}\n" + "\n".join(body) + "\n.ends" + t[m.end():])
P
one() {                                  # $1 = version, $2 = corner, $3 = temperature, $4 = supply
  mkdir "$1_$2_$3_$4"; cd "$1_$2_$3_$4"
  # vctrl stops at the supply; the crossing level is half the supply
  case $4 in 1.62) L="1.62";; 1.8) L="1.7 1.8";; *) L="1.7 1.8 1.9 1.98";; esac
  sed -e "s#sky130.lib.spice tt#sky130.lib.spice $2#" -e "s#^\.ic #.temp $3\n.ic #" -e "s# \.ic # .temp $3\n.ic #" \
      -e "s#$D/tuning.txt#tuning.txt#" -e '/^ *plot /d' -e 's/^\.endc.*/quit\n.endc/' \
      -e 's/tran 20p 300n/tran 20p 900n/' -e 's/tran 5p 80n/tran 5p 150n/' \
      -e "s/^Vdd VDD GND 1.8/Vdd VDD GND $4/" -e "s/1\.7 1\.8$/$L/" -e "s/-1\.8e6/-$4*1e6/" \
      -e 's/\(values\|foreach v\) 0\.7 0\.8/\1 0.7 0.72 0.75 0.8/' -e 's/< 0\.75/< 0.78/' \
      -e "s/v(vout)=0\.9 /v(vout)=$(awk "BEGIN{print $4/2}") /" ../$1.spice > run.spice
  grep -q "^Vdd VDD GND $4" run.spice || { echo "No supply line"; exit 1; }
  ngspice -b run.spice > log 2>&1
  awk -v h="$1 $4 $2 $3" 'NR>1 && NF==3 {print h, $0}' tuning.txt
}
export -f one; mv tb_vco_tune.spice schematic.spice
echo "Running 48 tuning curves, please wait about three minutes ..."
{ for s in 1.62 1.8 1.98; do echo "schematic tt 27 $s"; for c in tt ss ff sf fs; do for t in -40 27 125; do echo "layout $c $t $s"; done; done; done; } |
  xargs -P 8 -L 1 bash -c 'one $0 $1 $2 $3 > out_$0_$1_$2_$3'
cat out_* > all.txt
python3 - <<'P' | tee $R/supply_vco.txt
import collections
d = collections.defaultdict(dict)
for l in open("all.txt"):
    v, s, c, t, x, f, p = l.split(); d[v, s, c, int(t)][float(x)] = (float(f), float(p))
S = ("1.62", "1.8", "1.98")
print("tt, 27 C, MHz (and uW)\nvctrl " + " ".join(f"{v[:3]+' '+s:>14s}" for v in ("schematic", "layout") for s in S))
for x in sorted({x for q in d.values() for x in q}):
    print(f"{x:5.2f} " + " ".join(f"{d[v,s,'tt',27][x][0]:7.0f} ({d[v,s,'tt',27][x][1]:4.0f})" if x in d[v,s,'tt',27] else " "*14 for v in ("schematic", "layout") for s in S))
print("\nlayout    lowest and highest MHz at each supply, vctrl from 0.7 V to the supply")
print("            " + " ".join(f"{s+' V':>16s}" for s in S) + "   covers 200 to 800 MHz")
for c in "tt ss ff sf fs".split():
    for t in (-40, 27, 125):
        o = []; ok = []
        for s in S:
            f = [q[0] for q in d["layout", s, c, t].values()]; o.append(f"{min(f):7.0f} {max(f):8.0f}"); ok.append("yes" if min(f) < 200 and max(f) > 800 else "NO")
        print(f"{c:3s}{t:5d}     " + " ".join(o) + "   " + " ".join(ok))
P
echo "Table: $R/supply_vco.txt"
