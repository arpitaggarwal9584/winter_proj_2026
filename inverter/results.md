# CMOS inverter: simulation results and analysis

## Setup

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

## Comparison with Sedra and Smith (to be completed)

The trends above match Sedra's square-law analysis. A numeric comparison (hand predictions of V_M, t_PHL and t_PLH against simulation) will be added once k'_n, k'_p and V_t for SKY130 are extracted in the gm/ID characterisation (Days 3 and 4).
