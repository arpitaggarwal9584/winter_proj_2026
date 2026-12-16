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

Caution: the pFET curves have a kink between about 15 and 18 S/A, and the L = 0.15 um curve doubles back near threshold. The cause has not been checked (it is probably a quirk of the model), so values read from that region should be treated with care.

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
