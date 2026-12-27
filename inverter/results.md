# CMOS inverter: simulation results and analysis

## Setup

<img src="results/schematic.png" width="300" alt="xschem schematic of the inverter">

- Process: SKY130A, 1.8 V devices (`nfet_01v8`, `pfet_01v8`), typical corner (tt), 27 C
- Supply: VDD = 1.8 V
- Sizes: L = 0.15 um for both; W_n = 1 um; W_p = 2 um, then 3 um
- Load: 10 fF, roughly two similar inverters plus wiring
- DC sweep: Vin from 0 to 1.8 V in 1 mV steps
- Transient: input pulse 0 to 1.8 V, 50 ps edges, 1 ns width, 2 ns period
- Delays measured at 50 % (0.9 V); rise and fall times between 10 % and 90 % (0.18 V and 1.62 V)

## Results

| Quantity | W_p = 2 um | W_p = 3 um | Change |
|---|---|---|---|
| V_M | 0.872 V | 0.893 V | closer to VDD/2 |
| V_IL | 0.741 V | 0.765 V | |
| V_IH | 0.989 V | 1.019 V | |
| NM_L = V_IL - V_OL | 0.741 V | 0.765 V | |
| NM_H = V_OH - V_IH | 0.811 V | 0.781 V | margins nearly equal (gap 70 mV to 16 mV) |
| t_PHL | 40.8 ps | 42.9 ps | slightly slower |
| t_PLH | 51.1 ps | 39.8 ps | much faster |
| t_P (average) | 46.0 ps | 41.3 ps | about 10 % faster |
| t_f (90 % to 10 %) | 47.8 ps | 49.3 ps | slightly slower |
| t_r (10 % to 90 %) | 78.5 ps | 55.8 ps | much faster |
| t_r / t_f | 1.64 | 1.13 | nearly balanced |
| Peak supply current (DC sweep) | about 28 uA | about 34 uA | higher |
| Supply current at rest | about 2 pA | about 2 pA | unchanged |

Plots: `results/01` to `05` for W_p = 2 um, `results/06` to `10` for W_p = 3 um.

## Analysis

1. **With W_p = 2 um the pFET is still weaker than the nFET.** The rise is 1.64 times slower than the fall, V_M sits below VDD/2, and NM_L is smaller than NM_H. All three follow from one cause: holes move more slowly than electrons (Sedra 14.3 and 14.5.1). The measured ratio suggests an effective mobility ratio of about 3.3 in SKY130 (2 x 1.64), larger than the factor of 2 assumed in the first sizing.
2. **W_p = 3 um balances the inverter.** V_M lands within 7 mV of 0.9 V, the noise margins are nearly equal, and t_r / t_f drops to 1.13.
3. **The fall got slightly slower.** The wider pFET adds drain capacitance at the output, which the nFET must also discharge.
4. **The peak short-circuit current rose.** A stronger pFET conducts more while both devices are on near V_M.
5. **The cost this test does not show:** the pFET is 50 % larger, and the inverter's input is harder to drive for the stage before it. The ideal input source hides this.
6. **Quiescent current is effectively zero (about 2 pA)**, as Sedra's static analysis predicts: in either steady state one transistor is off.
7. **The brief spikes beyond the rails at each input edge** come from gate-to-drain capacitance coupling the fast input edge to the output before the transistors respond.

## Layout, DRC, LVS and post-layout simulation (W_p = 3 um)

**Layout** (`layout/inverter.mag`, drawn in Magic): the pFET sits above the nFET with the gates in line. Each device has a full guard ring (body contact): n+ in the n-well for the pFET, p+ in the substrate for the nFET.

- Input: a vertical metal1 strip joins the two inner gate contacts.
- Output: a metal1 path joins the two drains, routed to the left of the input strip.
- Supplies: short local-interconnect (li) strips join each source to its own guard ring. The rings carry the `vdd` and `gnd` ports.
- The two unused outer gate contacts are enlarged into metal1 pads, to meet the minimum-area rule.

**DRC:** clean (`drc why` on the top cell reports no errors). The errors fixed on the way were a 0.02 um metal1 gap (minimum 0.14 um), a metal1 notch, and gate-contact squares below the minimum metal1 area.

**LVS:** Netgen reports "Circuits match uniquely". It compared the extracted layout (`layout/inverter.spice`) with the schematic cell `schematic/inverter_core.sch` (netlist in `lvs/inverter_core.spice`): 2 devices and 4 nets on each side, with matching sizes. Full report: `lvs/lvs_report.out`.

**Parasitic capacitance extracted from the layout** (`layout/inverter_pex.spice`):

| Between | Capacitance |
|---|---|
| out and vdd | 0.81 fF |
| out and gnd | 0.61 fF |
| out and in | 0.43 fF |
| in and gnd | 0.59 fF |
| in and vdd | 0.37 fF |
| vdd and gnd | 1.83 fF |

**Post-layout simulation** (`postlayout/tb_compare.spice`): the schematic inverter and the extracted layout run side by side, with the same input and the same 10 fF load. Both use the same junction areas, so the only difference is the layout's wiring capacitance.

| Quantity | Schematic | Layout | Change |
|---|---|---|---|
| t_PHL | 41.2 ps | 46.3 ps | +12.5 % |
| t_PLH | 37.8 ps | 42.2 ps | +11.8 % |
| t_P (average) | 39.5 ps | 44.3 ps | +12.1 % |
| t_f | 45.9 ps | 52.3 ps | +14.0 % |
| t_r | 51.5 ps | 58.1 ps | +12.8 % |

Plots: `results/11` (LVS), `results/12` (measurements), `results/13` (waveforms).

**Analysis**

1. **The layout is about 12 % slower.** The wiring adds about 1.4 fF from the output to the two rails, which the transistors must also charge and discharge.
2. **The rise is smaller than a naive estimate.** Dividing 1.9 fF by the 10 fF load predicts about 19 %. The output already carried more than 10 fF before the wiring was added, because the transistors' own drain junctions and gate overlaps load it too. So the same extra capacitance is a smaller fraction of the total.
3. **The out-to-in capacitance counts almost double** (the Miller effect). Input and output swing in opposite directions, so this capacitor sees close to twice the voltage change. It also makes the overshoot past the rails at each input edge slightly larger.
4. **The schematic delays here are 1 to 2 ps below the values in the first table.** That xschem netlist also included a small source and drain series resistance (`nrd`, `nrs`), which Magic's extraction does not produce. Both versions in this comparison leave it out, so the comparison stays like for like.

## Comparison with Sedra and Smith

The hand values use the square law with the parameters fitted in the [gm/ID characterisation](../gmid/results.md) at L = 0.15 um: k'n = 125 and k'p = 40 uA/V^2, V_tn = 0.56 V and abs(V_tp) = 0.65 V. The delays here use an input edge with no rise time, as the textbook formula assumes, so they differ from the delays in the tables above.

| Quantity | By hand | Simulated | Hand error |
|---|---|---|---|
| V_M, W_p = 2 um | 0.823 V | 0.872 V | -6 % |
| V_M, W_p = 3 um | 0.853 V | 0.893 V | -4 % |
| NM_L / NM_H, W_p = 3 um | 0.825 / 0.825 V | 0.765 / 0.781 V | +8 / +6 % |
| t_PHL, W_p = 3 um | 22.4 ps | 33.1 ps | -32 % |
| t_PLH, W_p = 3 um | 24.7 ps | 29.0 ps | -15 % |

The voltages agree well. The delays do not, because the square law promises too much current. At V_GS = 1.8 V it gives 643 uA per um of nFET width, and the simulation gives 431 uA. Velocity saturation is the likely cause.

The charge balance behind the delay formula still holds. Moving 15.4 fF through 0.9 V with the simulated 431 uA takes 32.2 ps, close to the simulated 33.1 ps. The 15.4 fF is the 10 fF load plus 5.4 fF of the transistors' own capacitance.
