"""Jitter of the ring VCO. Called by run_jitter_vco.sh (written with Claude).
make  : adds noise sources to the netlist of tb_vco.sch and writes three decks
report: measures the periods, prints the table, draws jitter_vco.png"""
import sys
import numpy as np

NT = 20e-12     # a new random noise value every 20 ps (one period is about 1630 ps)
# White noise current of each transistor in A/sqrt(Hz), from an ngspice .noise run
# near 1 GHz at vctrl = 1.0 V, tt, 27 C
M1, M4, M2, M3 = 2.77e-12, 2.00e-12, 4.17e-12, 3.70e-12
RUNS = ["off", "limiters", "all"]
NAMES = {"off": "no noise (check)", "limiters": "limiters + bias", "all": "all transistors (upper limit)"}

def source(name, a, b, s):
    na = s / np.sqrt(2 * NT)            # size of the random steps that gives noise density s
    return f"I{name} {a} {b} DC 0 TRNOISE({na:.4g} {NT:.3g} 0 0)\n"

def make():
    text = open("tb_vco.spice").read()
    i = text.rindex("\n", 0, text.index(".ic v(x1.n0)")); j = text.index(".endc") + 5
    lim = source("nMB1", "x1.vbp", "GND", M1) + source("nMB2", "VDD", "x1.vbp", M4)
    inv = ""
    for k in range(1, 6):
        s, out = f"x1.x{k}", f"x1.n{k % 5}"
        lim += source(f"nM1_{k}", f"{s}.net2", "GND", M1) + source(f"nM4_{k}", "VDD", f"{s}.net1", M4)
        inv += source(f"nM2_{k}", out, f"{s}.net2", M2) + source(f"nM3_{k}", f"{s}.net1", out, M3)
    for run, noise in zip(RUNS, ("", lim, lim + inv)):
        ctrl = (f"\n{noise}.ic v(x1.n0)=0\n.control\nset wr_singlescale\noption numdgt=9\nsetseed 11\n"
                f"save v(vout)\ntran 5p 4u 0 5p\nwrdata {run}.txt v(vout)\nquit\n.endc")
        open(f"jit_{run}.spice", "w").write(text[:i] + ctrl + text[j:])

def load(run):
    t, v = np.loadtxt(run + ".txt").T
    k = np.where((v[:-1] < 0.9) & (v[1:] >= 0.9))[0]                # rising crossings of 0.9 V
    tc = t[k] + (0.9 - v[k]) / (v[k + 1] - v[k]) * (t[k + 1] - t[k])
    return t, v, tc[tc > 20e-9]                                     # skip the start-up

def report(out):
    from scipy.signal import welch
    import matplotlib; matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    plt.rcParams.update({"axes.spines.top": False, "axes.spines.right": False, "axes.grid": True,
                         "grid.color": "#e3e3e3", "font.size": 10, "legend.frameon": False})
    col = {"off": "#4a5568", "limiters": "#b4231f", "all": "#2e9e5b"}
    fig, ax = plt.subplots(1, 3, figsize=(14, 4.2))
    print(f"{'run':<32}{'periods':>8}{'mean (ps)':>11}{'jitter rms (ps)':>17}{'% of T':>9}{'after 100 T (ps)':>18}")
    for run in RUNS:
        t, v, c = load(run)
        T = np.diff(c) * 1e12; rms = T.std()
        acc = lambda m: np.std(c[m:] - c[:-m]) * 1e12
        print(f"{NAMES[run]:<32}{len(T):>8}{T.mean():>11.1f}{rms:>17.3f}{100*rms/T.mean():>9.4f}{acc(100):>18.2f}")
        if run != "off":
            ax[0].hist(T - T.mean(), 30, histtype="step", lw=1.8, color=col[run], label=f"{NAMES[run]}: {rms:.2f} ps rms")
            m = np.unique(np.logspace(0, 2, 12).astype(int))
            ax[1].loglog(m, [acc(k) for k in m], "o-", color=col[run], label=NAMES[run])
            ax[1].loglog(m, rms * np.sqrt(m), "--", color="#8a8a8a", lw=1)
        fs = 1 / 5e-12; tu = np.arange(20e-9, t[-1], 1 / fs); x = np.interp(tu, t, v)
        f, P = welch(x - x.mean(), fs, window="blackmanharris", nperseg=2**18)
        f0 = 1e12 / T.mean(); near = abs(f - f0) < 5e6
        level = 10 * np.log10(P / (P[near].sum() * (f[1] - f[0])))      # dB relative to the tone, per Hz
        ax[2].plot((f - f0) / 1e6, level, color=col[run], lw=1.1, label=NAMES[run])
        if run != "off":
            s = (abs(abs(f - f0) - 10e6) < 2.5e6)
            print(f"{'':<32}spectrum 10 MHz away from the tone: {10*np.log10(10**(level[s]/10).mean()) :.0f} dB below it, per Hz".replace(": -", ": "))
    ax[0].set(xlabel="period minus mean period (ps)", ylabel="number of periods", title="Every period is slightly different")
    ax[1].set(xlabel="number of periods m", ylabel="rms error after m periods (ps)", title="The errors add up (dashed: √m)")
    ax[2].set(xlabel="distance from the output frequency (MHz)", ylabel="power (dB relative to tone, per Hz)", xlim=(-60, 60), ylim=(-190, -50), title="Welch spectrum of vout")
    ax[0].set_ylim(top=ax[0].get_ylim()[1] * 1.3); ax[2].set_ylim(top=-30)
    for a in ax: a.legend(fontsize=8, loc="upper left")
    fig.tight_layout(); fig.savefig(out, dpi=200)

make() if sys.argv[1] == "make" else report(sys.argv[2])
