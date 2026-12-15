"""gm/ID design charts for SKY130 nfet_01v8 and pfet_01v8.

Reads the ngspice sweep data in data/ (made by gmid_sweep.sch) and draws,
for each device, three charts against gm/ID, one curve per channel length:
  1. current density ID/W        (turns a bias current into a width)
  2. intrinsic gain gm/gds       (the most gain one transistor can give)
  3. transit frequency fT        (how fast the transistor can be)
It also fits the square law to each curve to get Sedra-style k' and Vt.

Run inside the container:  cd /foss/designs/gmid && python3 gmid_charts.py
"""
import os
import numpy as np
import matplotlib
matplotlib.use("Agg")            # draw to files only, no window needed
import matplotlib.pyplot as plt

W = 5.0                          # width used in the sweep, in um
LENGTHS = ["0.15", "0.5", "1", "2"]
DEVICES = ["nfet", "pfet"]
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "charts")
os.makedirs(OUT, exist_ok=True)


def load(dev, L):
    """Return one sweep as a dictionary of numpy arrays.

    File columns: |VGS|, ID, gm, gds, Cgg, Vth (first line is a header).
    """
    d = np.loadtxt(os.path.join(HERE, "data", f"{dev}_L{L}"), skiprows=1)
    vgs, idd, gm, gds, cgg, vth = d.T
    return {"vgs": vgs, "id": np.abs(idd), "gm": gm, "gds": gds,
            "cgg": cgg, "vth": np.abs(vth)}


def fit_square_law(s, L):
    """Fit sqrt(ID) = sqrt(k'/2 * W/L) * (VGS - Vt) in strong inversion.

    Uses the points with overdrive 0.2 to 0.5 V, where the square law
    is most reasonable. Returns (k' in A/V^2, Vt in V).
    """
    vt_model = s["vth"][np.argmin(np.abs(s["vgs"] - 0.9))]
    pick = (s["vgs"] > vt_model + 0.2) & (s["vgs"] < vt_model + 0.5)
    slope, intercept = np.polyfit(s["vgs"][pick], np.sqrt(s["id"][pick]), 1)
    vt = -intercept / slope
    k_prime = 2 * slope**2 / (W / float(L))
    return k_prime, vt


lines = ["device  L(um)  k'(uA/V^2)  Vt_fit(V)  Vth_model(V)  max gm/ID(S/A)"]
for dev in DEVICES:
    fig, ax = plt.subplots(1, 3, figsize=(15, 4.5))
    for L in LENGTHS:
        s = load(dev, L)
        gm_id = s["gm"] / s["id"]
        # keep only points above leakage level, where the data is meaningful
        ok = (s["id"] / W > 1e-10) & (gm_id > 2)
        x = gm_id[ok]
        ax[0].semilogy(x, s["id"][ok] / W * 1e6, label=f"L = {L} um")
        ax[1].plot(x, s["gm"][ok] / s["gds"][ok], label=f"L = {L} um")
        ax[2].semilogy(x, s["gm"][ok] / (2 * np.pi * s["cgg"][ok]) / 1e9,
                       label=f"L = {L} um")
        k_prime, vt = fit_square_law(s, L)
        vt_model = s["vth"][np.argmin(np.abs(s["vgs"] - 0.9))]
        lines.append(f"{dev}    {L:5}  {k_prime*1e6:10.0f}  {vt:9.3f}  "
                     f"{vt_model:12.3f}  {gm_id[ok].max():14.1f}")

    titles = ["Current density ID/W", "Intrinsic gain gm/gds",
              "Transit frequency fT"]
    ylabels = ["ID/W (uA/um)", "gm/gds (V/V)", "fT (GHz)"]
    for a, t, yl in zip(ax, titles, ylabels):
        a.set_title(f"{dev}_01v8: {t}")
        a.set_xlabel("gm/ID (S/A)")
        a.set_ylabel(yl)
        a.grid(True, which="both", alpha=0.3)
    # one shared legend below the charts, so it never covers a curve
    handles, labels = ax[0].get_legend_handles_labels()
    fig.legend(handles, labels, loc="lower center", ncol=len(LENGTHS))
    fig.suptitle(f"SKY130 {dev}_01v8, W = {W:g} um, |VDS| = 0.9 V, tt, 27 C")
    fig.tight_layout(rect=(0, 0.07, 1, 1))  # leave room for the legend
    path = os.path.join(OUT, f"{dev}_gmid_charts.png")
    fig.savefig(path, dpi=150)
    print("saved", path)

# Square-law check: gm/ID versus overdrive, simulation vs Sedra's 2/VOV
fig, ax = plt.subplots(1, 2, figsize=(11, 4.5))
for a, dev in zip(ax, DEVICES):
    for L in LENGTHS:
        s = load(dev, L)
        vt_model = s["vth"][np.argmin(np.abs(s["vgs"] - 0.9))]
        vov = s["vgs"] - vt_model
        a.plot(vov, s["gm"] / s["id"], label=f"simulated, L = {L} um")
    v = np.linspace(0.05, 1.0, 200)
    a.plot(v, 2 / v, "k--", label="square law: 2/VOV")
    a.set_xlim(-0.3, 1.0)
    a.set_ylim(0, 40)
    a.set_title(f"{dev}_01v8: gm/ID vs overdrive")
    a.set_xlabel("VOV = |VGS| - |Vt| (V)")
    a.set_ylabel("gm/ID (S/A)")
    a.grid(True, alpha=0.3)
    a.legend(fontsize=8)
fig.tight_layout()
path = os.path.join(OUT, "square_law_check.png")
fig.savefig(path, dpi=150)
print("saved", path)

table = "\n".join(lines)
with open(os.path.join(OUT, "sedra_parameters.txt"), "w") as f:
    f.write(table + "\n")
print(table)
