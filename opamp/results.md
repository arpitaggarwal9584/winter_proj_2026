# Two-stage op-amp: results

A Miller-compensated two-stage op-amp in SKY130, 1.8 V supply, 2 pF load. It has an nFET input pair (M1, M2), a pFET mirror load (M3, M4) and a pFET common-source output stage (M6).

![xschem schematic of the op-amp](results/schematic.png)

R1 and C1 at the right are Rz and Cc, in series between node X and the output. The four transistors at the bottom are the dummies.

## Final sizes

| Device | Size (um) | Fingers |
|---|---|---|
| M1, M2 (input pair) | 24 / 1 | 4 x 6 |
| M3, M4 (mirror) | 11 / 1.5 | 2 x 5.5 |
| M5 (tail), M8 (bias) | 2.7 / 1 | 1 |
| M6 (output pFET) | 33 / 0.5 | 6 x 5.5 |
| M7 (output nFET) | 18.9 / 1 | 7 x 2.7 |
| Cc | MIM capacitor, 20 x 20, about 0.8 pF | |
| Rz | high-resistance poly, 0.69 x 5 | |

Iref is 15 uA. The input pair and the mirror each have a dummy finger at both ends.

## Schematic and layout (tt, 27 C)

The layout column includes the capacitance of every wire.

| Quantity | Target | Schematic | Layout |
|---|---|---|---|
| DC gain | >= 70 dB | 74.5 dB | 74.6 dB |
| Unity-gain bandwidth | >= 20 MHz | 26.0 MHz | 24.9 MHz |
| Phase margin | >= 60 deg | 65.8 deg | 66.2 deg |
| Slew rate, rising / falling | >= 10 V/us | 15.4 / 17.1 V/us | 14.7 / 16.3 V/us |
| CMRR at 10 Hz | >= 70 dB | 83.2 dB | 81.6 dB |
| PSRR at 10 Hz | >= 60 dB | 71.4 dB | 72.0 dB |
| Output swing (gain within 6 dB) | 0.35 to 1.45 V, revised | 0.33 to 1.48 V | 0.33 to 1.48 V |
| Offset, 3 sigma, 200 Monte Carlo runs | <= 5 mV | 4.4 mV | not run |
| Input noise at 1 MHz | | 26 nV/rtHz | not run |

The original swing target was 0.2 to 1.6 V, and the design does not meet it. M6 and M7 need about 0.2 V each to stay in saturation, and doubling the widths of M3 to M8 widened the swing by only about 0.06 V. The target was therefore revised.

![Gain and phase with bandwidth and phase margin marked](../docs/images/bode.png)

## Worst of 15 corner and temperature points

Corners tt, ss, ff, sf and fs at -40, 27 and 125 C. SKY130 names the pFET first, so sf means slow pFET and fast nFET.

| Quantity | Target | Schematic | Layout |
|---|---|---|---|
| DC gain | >= 70 dB | 71.1 dB (sf, -40 C) | 70.6 dB (sf, -40 C) |
| Unity-gain bandwidth | >= 20 MHz | 21.1 MHz (ss, 125 C) | 20.2 MHz (ss and fs, 125 C) |
| Phase margin | >= 60 deg | 65.1 deg (ss, 125 C) | 65.3 deg (ss, 125 C) |

All points pass, but with small margins on gain and bandwidth.

## Why the layout is slower

The extraction finds 39 fF of extra capacitance between the plates of Cc, about 5 % of Cc. Bandwidth and slew rate are both inversely proportional to Cc, and both fall by 4 to 5 %.

## Layout

![Layout](results/layout_view.png)

DRC: 0 errors. LVS: circuits match uniquely. The input pair is common-centroid, the mirror is symmetric about its centre, and a guard ring surrounds every transistor block and Rz. The net map below gives each net its own colour.

![Net map](results/net_map.png)

## Test benches

Each bench drives the same op-amp symbol with a 1.8 V supply, a 15 uA reference current and a 2 pF load.

| Gain and phase | CMRR and PSRR |
|---|---|
| ![AC test bench](results/testbench_ac.png) | ![Rejection test bench](results/testbench_rej.png) |
| **Output swing** | **Step response and slew rate** |
| ![Swing test bench](results/testbench_swing.png) | ![Step test bench](results/testbench_tran.png) |

In the first two benches, R1 (1 Gohm) and C2 (1 F) set the DC operating point and leave the loop open for signals. V3 adds the common-mode signal for the CMRR test.

## Not covered

- Wire resistance.
- Process corners of Cc and Rz.
- Monte Carlo on the extracted layout.
- CMRR, PSRR, slew rate and swing at the corners. In an earlier version, CMRR fell to about 58 dB in the worst corner (sf, -40 C), because part of the typical value comes from two small errors cancelling.

## More

- [hand_sizing.md](hand_sizing.md): the first design, by hand from the gm/ID charts.
- [design_history.md](design_history.md): every change, with the mistakes and their corrections.
- `results/results.txt` and `results/postlayout.txt`: the raw numbers.
