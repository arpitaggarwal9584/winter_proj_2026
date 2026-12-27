#!/bin/bash
# Tuning curve of the drawn VCO (with its wire capacitances) at 5 corners and 3 temperatures, next to the schematic.
# Run  bash check_layout.sh vco_core  first.   Results: ../postlayout_vco.txt, ../postlayout_vco.png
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
one() {                                  # $1 = version, $2 = corner, $3 = temperature
  mkdir "$1_$2_$3"; cd "$1_$2_$3"
  sed -e "s#sky130.lib.spice tt#sky130.lib.spice $2#" -e "s#^\.ic #.temp $3\n.ic #" -e "s# \.ic # .temp $3\n.ic #" \
      -e "s#$D/tuning.txt#tuning.txt#" -e '/^ *plot /d' -e 's/^\.endc.*/quit\n.endc/' \
      -e 's/tran 20p 300n/tran 20p 900n/' -e 's/tran 5p 80n/tran 5p 150n/' ../$1.spice > run.spice
  ngspice -b run.spice > log 2>&1
  awk -v h="$1 $2 $3" 'NR>1 && NF==3 {print h, $0}' tuning.txt
}
export -f one; mv tb_vco_tune.spice schematic.spice
echo "Running 30 tuning curves, please wait about two minutes ..."
for v in schematic layout; do for c in tt ss ff sf fs; do for t in -40 27 125; do echo "$v $c $t"; done; done; done |
  xargs -P 8 -L 1 bash -c 'one $0 $1 $2 > out_$0_$1_$2'
cat out_* > all.txt
python3 - <<'P' | tee $R/postlayout_vco.txt
import os, collections
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
d = collections.defaultdict(dict)
for l in open("all.txt"):
    v, c, t, x, f, p = l.split(); d[v, c, int(t)][float(x)] = (float(f), float(p))
s, l = d["schematic", "tt", 27], d["layout", "tt", 27]
print("tt, 27 C\nvctrl   MHz schematic   MHz layout   change     uW schematic   uW layout")
for x in sorted(s):
    if x in l: print(f"{x:4.1f} {s[x][0]:14.0f} {l[x][0]:12.0f} {100*(l[x][0]/s[x][0]-1):8.0f} % {s[x][1]:14.0f} {l[x][1]:11.0f}")
print(f"KVCO 0.9 to 1.1 V: schematic {(s[1.1][0]-s[0.9][0])/0.2:.0f}, layout {(l[1.1][0]-l[0.9][0])/0.2:.0f} MHz/V\n")
print("layout    MHz at 0.8 V  at 1.0 V  at 1.8 V   covers 200 to 800 MHz")
for c in "tt ss ff sf fs".split():
    for t in (-40, 27, 125):
        q = d["layout", c, t]; f = [q[x][0] for x in q]; g = lambda x: f"{q[x][0]:9.0f}" if x in q else "     slow"
        print(f"{c:3s}{t:5d}   {g(0.8)} {g(1.0)} {g(1.8)}   {'yes' if min(f) < 200 and max(f) > 800 else 'NO'}")
plt.rcParams.update({"axes.spines.top": False, "axes.spines.right": False, "axes.grid": True, "grid.color": "#e3e3e3", "legend.frameon": False})
fig, ax = plt.subplots(figsize=(7, 4.5)); ax.axhspan(200, 800, color="#fbefee", zorder=0)
for v, k, m in (("schematic", "#b4231f", "o"), ("layout", "#2e9e5b", "s")):
    q = d[v, "tt", 27]; xs = sorted(q); ax.plot(xs, [q[x][0] for x in xs], m + "-", color=k, label=f"{v}, tt 27 °C")
ax.set(xlabel="control voltage vctrl (V)", ylabel="frequency (MHz)", title="Tuning curve before and after layout (shaded: 200 to 800 MHz)", ylim=(0, None)); ax.legend()
fig.tight_layout(); fig.savefig(os.environ["R"] + "/postlayout_vco.png", dpi=200)
P
echo "Table: $R/postlayout_vco.txt   Plot: $R/postlayout_vco.png"
