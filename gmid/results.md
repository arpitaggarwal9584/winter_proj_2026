# gm/ID characterisation of SKY130 transistors (Days 3-4)

## Setup

- Test bench: [schematic/gmid_sweep.sch](schematic/gmid_sweep.sch). SKY130 `nfet_01v8` and `pfet_01v8`, W = 5 um, L = 0.15, 0.5, 1 and 2 um.
- |V_DS| = 0.9 V, V_SB = 0, typical corner, 27 C. |V_GS| swept from 0 to 1.8 V in 5 mV steps.
- Saved at each point: I_D, g_m, g_ds, C_gg and V_th. Raw data in [data/](data/) (columns: v_gs, id, gm, gds, cgg, vth).
- Charts drawn by [gmid_charts.py](gmid_charts.py) from that data.
- Reading: Jespers and Murmann, *Systematic Design of Analog CMOS Circuits*, Chapter 1 (pp. 1-17).

## Design charts

For each device, three charts against g_m/I_D, one curve per channel length:

- I_D/W, the current density (how wide the transistor must be for a given current);
- g_m/g_ds, the intrinsic gain;
- f_T = g_m / (2 pi C_gg), the transit frequency (a measure of speed).

![nFET charts](charts/nfet_gmid_charts.png)
![pFET charts](charts/pfet_gmid_charts.png)

At g_m/I_D = 15 S/A, the nFET intrinsic gain rises from about 22 at L = 0.15 um to about 200 at L = 2 um, while f_T falls from about 27 GHz to about 0.2 GHz. A longer transistor gives more gain but is much slower: this is the main trade-off the op-amp sizing (Days 5-9) has to make.

Caution: the pFET curves have a kink between about 15 and 18 S/A (see nFET against pFET, point 5), and the L = 0.15 um curve doubles back near threshold. The cause has not been checked (it is probably a quirk of the model), so values read from that region should be treated with care.

## Reading the nFET charts

Curves: L = 0.15 um (blue), 0.5 um (orange), 1 um (green), 2 um (red). Values are read at |V_DS| = 0.9 V.

### Current density I_D/W

- **Strong inversion (g_m/I_D about 2 to 10 S/A).** A large overdrive gives 10 to 200 uA/um. Halving g_m/I_D raises the density about 3 to 4 times; the square law predicts 4, and velocity saturation pulls the short device lower.
- **Shorter L carries more current.** At g_m/I_D = 5 S/A, L = 0.15 um carries about 86 uA/um and L = 2 um about 8.6: a factor of 10, less than the factor of 13 in L, because k' falls at short L.
- **Moderate inversion (about 15 to 22 S/A).** The curves bend down faster as the device moves from square-law to exponential behaviour.
- **Weak inversion (the near-vertical walls).** Below threshold the current is exponential in V_GS, so g_m/I_D reaches a ceiling while the current falls by decades. The ceiling is 27.0 to 27.4 S/A for L of 0.5 um or more, and only 24.4 S/A at L = 0.15 um.
- **Why the short device has a lower ceiling.** Below threshold, current flows over an energy barrier at the source, and the gate's job is to lower that barrier. Ideally the gate would control it completely, giving about 38.7 S/A at room temperature. In a long device the body takes part of the control (the gate keeps about 70 %, giving about 27 S/A). In a short device the source and drain take a further share (about 63 %, giving about 24.4 S/A). The same sharing causes the short-channel V_t roll-off and DIBL described below. The nFET's halo implants raise its V_t at short L, but they do not give the gate back its share of control: threshold and turn-on sharpness are separate properties.
- **Not physics:** the curves stop at 1e-4 uA/um and at g_m/I_D = 2 S/A because the script drops points beyond those limits. The crossing of the curves near 23 S/A follows from the different ceilings and should not be used for design.
- **Use:** choose g_m/I_D and L, read I_D/W, then W = I_D / (I_D/W). For example, 10 uA at 15 S/A with L = 1 um: about 1.5 uA/um, so W is about 7 um.

### Intrinsic gain g_m/g_ds

g_m/g_ds is Sedra's intrinsic gain A_0 = g_m r_o: the highest gain one transistor can give as a common-source amplifier with an ideal current-source load.

- **Longer L gives much more gain.** At 15 S/A, about 22 at L = 0.15 um against about 200 at L = 2 um. The Early voltage grows with L (channel-length modulation matters less), and in short devices DIBL makes I_D rise with V_DS, which raises g_ds.
- **Left side.** Sedra's A_0 = 2V_A/V_OV predicts that gain rises as V_OV falls (g_m/I_D rises), which the curves show. Below about 4 S/A, V_Dsat (about 2/(g_m/I_D), J&M p. 15) exceeds the 0.9 V applied, so the device is in triode and the gain collapses: those points are not a working amplifier.
- **Peak near 15 S/A for long devices.** The square law says gain should keep rising as V_OV shrinks. Instead, g_m/I_D approaches its weak-inversion ceiling while g_ds/I_D stops falling, so the gain flattens and turns down. The square law misses this because it does not describe weak inversion.
- **Dip near 23 to 24 S/A.** Probably where the model joins its output-conductance equations between regions; not verified, so not used for design.
- **L = 0.15 um is almost flat at 10 to 25.** Its g_ds is dominated by DIBL, which grows in proportion to the current, so the ratio barely changes.
- **Use:** one op-amp stage gives roughly half the intrinsic gain when the transistor and its load have similar r_o. Two stages with about 60 dB in total need about 30 per stage, so roughly 60 or more intrinsic: L of 0.5 to 1 um at 10 to 15 S/A.

### Transit frequency f_T

f_T = g_m / (2 pi C_gg) is the frequency at which the transistor's current gain falls to 1 (J&M Section 2.3.8, p. 55).

- **Shorter L is much faster.** At 15 S/A, about 27 GHz at L = 0.15 um against 0.21 GHz at L = 2 um, roughly 1/L^2: carriers have a shorter distance to cross, and the gate capacitance is smaller.
- **f_T follows the I_D/W chart.** f_T equals g_m/I_D times I_D/W divided by C_gg/W. C_gg/W hardly changes with bias, and g_m/I_D changes by only about 10 times, while I_D/W changes by decades. Less current through the same capacitance means slower charging.
- **L = 0.15 um flattens at about 90 GHz** on the left: the carriers are velocity-saturated, so more overdrive adds current but not speed.
- **Weak inversion:** the current falls by decades while the capacitance stays, so f_T falls by decades too.
- **Caveat:** this is intrinsic f_T. It excludes wiring capacitance (layout added about 12 % delay to the Day 2 inverter) and drain junction capacitance. A circuit works well only up to about a tenth of f_T or lower.

### The trade-off

Gain wants long L and g_m/I_D of about 10 to 15 S/A; speed wants short L and low g_m/I_D; low power (most g_m per uA) wants high g_m/I_D. Sizing means choosing the compromise. For example, L = 1 um at 15 S/A gives a gain of about 175 and an f_T of about 0.7 GHz, comfortable for an op-amp with a gain-bandwidth of 10 to 50 MHz.

## nFET against pFET

Compared at g_m/I_D = 5 and 10 S/A. The range 15 to 20 S/A is left out because of the pFET kink (point 5).

1. **Current density: the nFET carries about 3.3 to 4.5 times more per um.** At L = 1 um and 5 S/A, 16.8 against 5.1 uA/um. This is the mobility ratio (k'n/k'p about 3.5). For the same current and g_m/I_D, a pFET must be about 3.5 times wider.
2. **f_T: the nFET is about 3.3 times faster.** At L = 1 um and 5 S/A, 2.3 against 0.73 GHz. C_gg per um is almost the same (5.8 against 5.6 fF/um: same oxide, same gate area), so the speed gap is the current gap.
3. **Intrinsic gain: the pFET wins at long L and loses at short L.**

   | L | nFET g_m/g_ds | pFET g_m/g_ds |
   |---|---|---|
   | 2 um | 183 | 514 |
   | 1 um | 158 | 362 |
   | 0.5 um | 108 | 108 |
   | 0.15 um | 19.5 | 8.7 |

   (at 10 S/A). The minimum-length pFET is strongly short-channel limited; its abs(V_t) also rolls off the most (1.04 to 0.70 V). Why the long pFET has such a high r_o depends on doping details that are not public: it is recorded here as a measured property of the process.
4. **Weak inversion: the pFET turns off more sharply and leaks far less.** Its ceiling is 30 to 32 S/A against about 27 for the nFET. At V_GS = 0 and L = 1 um, it leaks about 4e-13 uA/um against 6e-8 for the nFET, about 100,000 times less, consistent with its threshold being about 0.4 V higher.
5. **The pFET kink.** Between abs(V_GS) of about 0.85 and 1.0 V, the pFET's g_m/I_D stops falling and stays near 17 S/A, as if a second, weaker device were turning on. The cause has not been verified. In this range its current density and f_T are 10 to 100 times below the nFET's, so pFETs should not be biased at 15 to 20 S/A.
6. **Headroom.** With abs(V_tp) about 1.0 V on a 1.8 V supply, a pFET needs V_SG of about 1.0 V plus its overdrive, against about 0.6 V for the nFET. This limits how many transistors can be stacked.

**For the op-amp:** use nFETs where speed per uA matters (the input pair), long pFETs as current-mirror loads (high r_o), and budget headroom around the 1 V pFET threshold from the start.

## Comparison with the Sedra and Smith square-law model

To compare with Sedra and Smith, the square law was fitted to the simulated data: sqrt(I_D) against V_GS is a straight line if the square law holds, and its slope and intercept give k' and V_t. The fit used overdrives from 0.2 to 0.5 V.

| Parameter | L = 2 um | L = 1 um | L = 0.5 um | L = 0.15 um |
|---|---|---|---|---|
| k'n (uA/V^2) | 219 | 208 | 193 | 125 |
| k'p (uA/V^2) | 62 | 62 | 58 | 40 |
| V_tn, fit (V) | 0.53 | 0.56 | 0.58 | 0.56 |
| V_tn, model vth (V) | 0.55 | 0.59 | 0.63 | 0.71 |
| abs(V_tp), fit (V) | 1.00 | 0.98 | 0.94 | 0.65 |
| abs(V_tp), model vth (V) | 1.04 | 1.02 | 0.98 | 0.70 |
| Peak g_m/I_D, nFET (S/A) | 26.8 | 27.4 | 27.0 | 24.4 |
| Peak g_m/I_D, pFET (S/A) | 31.7 | 30.1 | 30.5 | 25.1 |

The square law predicts g_m/I_D = 2/V_OV. The simulation follows that curve above about 0.3 V of overdrive, but near threshold, where the square law says g_m/I_D should grow without limit, the real device levels off at about 25 S/A (weak inversion).

![Square-law check](charts/square_law_check.png)

## What the comparison shows

1. **Mobility ratio.** k'n / k'p = 3.5 for long channels. On Day 1, the inverter's rise and fall times implied a ratio of about 3.3. Two independent measurements agree.
2. **k' falls at minimum length.** k'n drops from 219 to 125 uA/V^2 (-43 %) at L = 0.15 um, because of mobility degradation and velocity saturation. The square law with long-channel parameters would overestimate the current of a minimum-length device; Jespers and Murmann (p. 1) quote 20-60 % errors in strong inversion.
3. **V_t is not constant, as Sedra assumes, and it moves in opposite directions for the two devices.**
   - pFET: abs(V_t) falls from 1.04 V to 0.70 V at short L. This is the short-channel effect: the source and drain depletion regions take over part of the channel charge, and the 0.9 V drain bias lowers the barrier further (DIBL).
   - nFET: V_t rises from 0.55 V to 0.71 V at short L. This is the reverse short-channel effect: halo (pocket) implants near the source and drain raise the average channel doping when the channel is short.
   - Which effect wins depends on the foundry's implant recipe for each device, which is not public.
4. **The high threshold is a leakage choice.** Below threshold, the current falls about tenfold for every 80-100 mV. With V_tp near 1 V, the off-state leakage stays tiny; the nFET leaks about 2 pA at V_GS = 0 (L = 0.15 um). SKY130 also offers low-V_t variants (`_lvt`) when headroom matters more than leakage.
5. **Peak g_m/I_D.** About 24-27 S/A for the nFET and 25-32 S/A for the pFET, close to the upper limit of about 30 S/A quoted by Jespers and Murmann (p. 10). The short devices have the lowest ceilings, because the source and drain share control of the channel with the gate. The pFET peaks occur at currents below the cut-off used for the charts, so the chart curves stop before reaching them.

## Reproducing

1. Open `schematic/gmid_sweep.sch` in xschem from `/foss/designs/gmid/`, click **Netlist**, then **Simulate**. The control block writes the eight data files to `/foss/designs/gmid/data/`.
2. Draw the charts: `cd /foss/designs/gmid && python3 gmid_charts.py`. The PNGs and `sedra_parameters.txt` appear in `charts/`.
