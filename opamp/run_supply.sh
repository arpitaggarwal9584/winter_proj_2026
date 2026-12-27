#!/bin/bash
# Operating point, input range, settling time and supply-voltage test of the op-amp.
# Run layout/check_layout.sh first: it makes layout/checks/opamp_core_pex.spice.
# Usage: bash run_supply.sh     (results go to operating_point.txt and supply.txt)
cd "$(dirname "$0")" || exit 1
PEX=${PEX:-$PWD/layout/checks/opamp_core_pex.spice}; R=${RESDIR:-$PWD}; W=$(mktemp -d); export W
[ -f "$PEX" ] || { echo "Run layout/check_layout.sh first"; exit 1; }
mkdir -p "$W/sch" "$W/lay"
cat "$SPICE_USERINIT_DIR/spinit" ~/.spiceinit 2>/dev/null | sed "s/num_threads=[0-9]*/num_threads=1/" > "$W/.spiceinit"
export SPICE_USERINIT_DIR="$W" OMP_NUM_THREADS=1

# 1. Netlist the AC and step benches, without their control blocks. Then make copies that use the layout.
for t in ac tran; do
  xschem -n -s -q -x -o "$W" tb_opamp_$t.sch > "$W/xschem_$t.log" 2>&1
  [ -f "$W/tb_opamp_$t.spice" ] || { echo "Netlist failed, see $W/xschem_$t.log"; exit 1; }
  awk 'tolower($1)==".control"{s=1} !s && tolower($1)!=".end"{print} tolower($1)==".endc"{s=0}' "$W/tb_opamp_$t.spice" > "$W/sch/$t.spice"
  head=$(grep -im1 '^\.subckt opamp_core ' "$W/sch/$t.spice")
  awk -v h="$head" 'tolower($1)==".subckt" && $2=="opamp_core" {print h; next} {print}' "$PEX" > "$W/pex.spice"
  awk -v p="$W/pex.spice" 'tolower($1)==".subckt" && $2=="opamp_core" {while ((getline l < p) > 0) print l; skip=1}
    !skip {print}  tolower($1)==".ends" {skip=0}' "$W/sch/$t.spice" > "$W/lay/$t.spice"
  grep -q nfet_01v8_9LYA6Q "$W/lay/$t.spice" || { echo "Could not insert the layout for $t"; exit 1; }
done

# 2. Operating point of every transistor in the schematic.
{ cat "$W/sch/ac.spice"; printf '.control\nop\nshow m : id gm gds vgs vds vth vdsat\nprint v(vout) i(vdd)\nquit\n.endc\n.end\n'; } > "$W/op.spice"
ngspice -b "$W/op.spice" > "$W/op.log" 2>&1
python3 - > "$R/operating_point.txt" <<'P'
import os, re
rows, dev = {}, []
for l in open(os.environ["W"] + "/op.log"):
    w = l.split()
    if w and w[0] == "device": dev = [re.search(r"xm(\d+)", d).group(1) for d in w[1:]]
    elif dev and w and w[0] in ("id", "gm", "gds", "vgs", "vds", "vth", "vdsat"):
        for d, v in zip(dev, w[1:]): rows.setdefault(int(d), {})[w[0]] = abs(float(v))
print("tt, 27 C, 1.8 V, input and output at 1.0 V. M9 to M12 are dummies and carry no current.")
print("device   ID_uA   gm_uS  gds_uS  gm/ID    VGS    VDS    VTH  VDSAT  VDS-VDSAT")
for d in sorted(rows):
    if d > 8: continue
    r = rows[d]
    print(f"M{d:<5d} {r['id']*1e6:7.2f} {r['gm']*1e6:7.1f} {r['gds']*1e6:7.3f} {r['gm']/r['id']:6.1f} " + " ".join(f"{r[k]:6.3f}" for k in ("vgs", "vds", "vth", "vdsat")) + f" {r['vds']-r['vdsat']:9.3f}")
P
cat "$R/operating_point.txt"

# 3. AC test at 3 supplies, 5 corners and 3 temperatures; input range and settling at tt, 27 C.
run() {            # $1 = version, $2 = supply, $3 = corner, $4 = input voltage
  f=$W/$1/$4_$2_$3; sed -E -e "s|^(\.lib .*sky130\.lib\.spice) +[a-z]+|\1 $3|I" -e "s|^(Vdd VDD GND) 1.8|\1 $2|" -e "s|^(V2 .*DC) 1.0|\1 $4|" "$W/$1/ac.spice" > $f.spice
  grep -q "^Vdd VDD GND $2" $f.spice || { echo "No supply line"; exit 1; }
  grep -q "^V2 .*DC $4 " $f.spice || { echo "No input line"; exit 1; }
  cat >> $f.spice <<'E'
.control
foreach t -40 27 125
  option temp=$t
  op
  let p = -v(vdd)*i(vdd)*1e6
  echo POWER $t $&p
  ac dec 50 1 1G
  let ph = 180/pi*cph(vout)
  meas ac a0 find vdb(vout) at=10
  meas ac ugb when vdb(vout)=0
  meas ac ph_ugb find ph when vdb(vout)=0
end
quit
.endc
.end
E
  ngspice -b $f.spice > $f.log 2>&1
  awk -v h="$1 $4 $2 $3" '$1=="POWER"{t=$2;p=$3} $1=="a0"{a=$3} $1=="ugb"{u=$3/1e6} $1=="ph_ugb"{print h,t,a,u,180+$3,p}' $f.log > $f.txt
}
export -f run
for v in sch lay; do for s in 1.62 1.8 1.98; do for c in tt ss ff sf fs; do for i in 1.0 0.8; do echo $v $s $c $i; done; done; done; done | xargs -P 6 -L 1 bash -c 'run $0 $1 $2 $3'
for v in sch lay; do
  { cat "$W/$v/ac.spice"; cat <<'E'
.control
foreach s 1.62 1.8 1.98
  alter Vdd dc = $s
  foreach c 0.3 0.4 0.5 0.6 0.7 0.75 0.8 0.85 0.9 0.95 1.0 1.05 1.1 1.15 1.2 1.25 1.3
    alter V2 dc = $c
    ac dec 50 10 1G
    meas ac a0 find vdb(vout) at=10
    meas ac ugb when vdb(vout)=0
    echo ICMR $s $c $&a0 $&ugb
  end
end
quit
.endc
.end
E
  } > "$W/$v/icmr.spice"; ngspice -b "$W/$v/icmr.spice" > "$W/$v/icmr.log" 2>&1 &
  { cat "$W/$v/tran.spice"; cat <<'E'
.control
alter @V2[pulse] = [ 0.9 1.3 100n 1n 1n 500n 1.2u ]
tran 0.1n 1.2u
wrdata step.txt v(vout)
quit
.endc
.end
E
  } > "$W/$v/step.spice"; (cd "$W/$v" && ngspice -b step.spice > step.log 2>&1) &
done; wait
cat "$W"/{sch,lay}/*_*_??.txt > "$W/all.txt"
python3 - <<'P' | tee "$R/supply.txt"
import os
W = os.environ["W"]; d = {}
for l in open(W + "/all.txt"):
    v, i, s, c, t, *x = l.split(); d[v, i, s, c, int(float(t))] = [float(q) for q in x]
print("Supply test, 2 pF load. Worst = worst of 5 corners and 3 temperatures.")
print("version input supply  points | tt 27 C: gain_dB UGB_MHz PM_deg power_uW | worst: gain_dB       UGB_MHz       PM_deg       highest power_uW")
for v in ("sch", "lay"):
    for i in ("1.0", "0.8"):
        for s in ("1.62", "1.8", "1.98"):
            k = [q for q in d if q[:3] == (v, i, s)]; n = d[v, i, s, "tt", 27]; w = []
            for j, f in ((0, min), (1, min), (2, min), (3, max)):
                b = f(k, key=lambda q: d[q][j]); w.append(f"{d[b][j]:6.1f} ({b[3]} {b[4]})")
            print(f"{v:7s} {i} V {s:6s} {len(k):6d}   |         {n[0]:7.1f} {n[1]:7.1f} {n[2]:6.1f} {n[3]:8.0f} | " + "  ".join(w))
for v in ("sch", "lay"):
    print(f"\n{v}: unity-gain buffer against input voltage, tt, 27 C")
    r = [l.split()[1:] for l in open(f"{W}/{v}/icmr.log") if l.startswith("ICMR")]
    print("Vin          " + " ".join(f"{float(x[1]):5.2f}" for x in r if x[0] == "1.8"))
    for s in ("1.62", "1.8", "1.98"):
        print(f"{s:4s} V  dB   " + " ".join(f"{float(x[2]):5.1f}" for x in r if x[0] == s)); print(f"        MHz  " + " ".join(f"{float(x[3])/1e6:5.1f}" for x in r if x[0] == s))
print()
for v in ("sch", "lay"):
    q = [tuple(map(float, l.split()[:2])) for l in open(f"{W}/{v}/step.txt")]
    o = []
    for a, b in ((100e-9, 600e-9), (601e-9, 1190e-9)):
        z = [p for p in q if a <= p[0] <= b]; e = z[-1][1]; o.append((max(p[0] for p in z if abs(p[1] - e) > 0.004) - a) * 1e9)
    print(f"{v}: settling to 1 % of a 0.4 V step: rising {o[0]:.0f} ns, falling {o[1]:.0f} ns")
P
rm -rf "$W"
