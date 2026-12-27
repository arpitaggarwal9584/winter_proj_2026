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
| Output swing (gain within 6 dB) | 0.2 to 1.6 V, missed | 0.33 to 1.48 V | 0.33 to 1.48 V |
| Offset, 3 sigma, 200 Monte Carlo runs | <= 5 mV | 4.4 mV | not run |
| Power | <= 500 uW | 244 uW | 244 uW |
| Input noise at 1 MHz | | 26 nV/rtHz | not run |

The output swing is the one target that the design does not meet. M6 and M7 need about 0.2 V each to stay in saturation, and doubling the widths of M3 to M8 widened the swing by only about 0.06 V. The target was therefore revised to 0.35 to 1.45 V.

![Gain and phase with bandwidth and phase margin marked](../docs/images/bode.png)

![Step response, and gain against output voltage](../docs/images/step_swing.png)

*Left: response to a 0.4 V step. Right: gain against output voltage. The swing ends where the gain has halved.*

## Operating point

Schematic, tt, 27 C, 1.8 V, with the input and output at 1.0 V. VDSAT is the drain-source voltage a transistor needs to stay in saturation. The dummies M9 to M12 carry no current.

| Device | I_D (uA) | gm (uS) | gds (uS) | gm/I_D (S/A) | V_GS (V) | V_DS (V) | V_DSAT (V) |
|---|---|---|---|---|---|---|---|
| M1 | 7.05 | 150.9 | 1.34 | 21.4 | 0.666 | 0.296 | 0.067 |
| M2 | 7.05 | 150.9 | 1.36 | 21.4 | 0.666 | 0.288 | 0.067 |
| M3 | 7.05 | 75.8 | 0.12 | 10.7 | 1.170 | 1.170 | 0.158 |
| M4 | 7.05 | 75.8 | 0.12 | 10.7 | 1.170 | 1.177 | 0.158 |
| M5 | 14.10 | 126.7 | 3.84 | 9.0 | 0.793 | 0.332 | 0.186 |
| M6 | 106.63 | 917.7 | 10.01 | 8.6 | 1.176 | 0.797 | 0.206 |
| M7 | 106.63 | 965.8 | 7.34 | 9.1 | 0.793 | 0.998 | 0.186 |
| M8 | 15.00 | 136.1 | 1.25 | 9.1 | 0.793 | 0.792 | 0.186 |

Voltages of the pFETs (M3, M4, M6) are given without sign. Every transistor is in saturation. M5 has the smallest reserve, 0.15 V. M1 and M2 work at 21 S/A instead of the 15 S/A of the hand design, because they were widened to reduce the offset while their current hardly changed.

## Power, input range and settling

| Quantity (tt, 27 C, 1.8 V) | Schematic | Layout |
|---|---|---|
| Power | 244 uW | 244 uW |
| Input range as a buffer | 0.75 to 1.10 V | 0.75 to 1.10 V |
| Settling to 1 % after a 0.4 V step, rising / falling | 33 / 39 ns | 35 / 40 ns |
| Layout size | | 52 x 39 um |

The input range is where the gain is at least 70 dB and the bandwidth at least 20 MHz. It was read in steps of 0.05 V, at the typical corner only.

## Worst of 15 corner and temperature points

The supply is 1.8 V and the input is 1.0 V.

Corners tt, ss, ff, sf and fs at -40, 27 and 125 C. SKY130 names the pFET first, so sf means slow pFET and fast nFET.

| Quantity | Target | Schematic | Layout |
|---|---|---|---|
| DC gain | >= 70 dB | 71.1 dB (sf, -40 C) | 70.6 dB (sf, -40 C) |
| Unity-gain bandwidth | >= 20 MHz | 21.1 MHz (ss, 125 C) | 20.2 MHz (ss and fs, 125 C) |
| Phase margin | >= 60 deg | 65.1 deg (ss, 125 C) | 65.3 deg (ss, 125 C) |

All points pass, but with small margins on gain and bandwidth.

## Supply voltage

Layout, worst of the 15 points, input at 1.0 V:

| Supply | Gain | Bandwidth | Phase margin |
|---|---|---|---|
| 1.62 V | 23.6 dB (sf, -40 C) | 5.5 MHz (sf, -40 C) | 65.1 deg |
| 1.80 V | 70.6 dB (sf, -40 C) | 20.2 MHz (ss, 125 C) | 65.3 deg |
| 1.98 V | 75.8 dB (sf, 125 C) | 20.3 MHz (ss, 125 C) | 65.4 deg |

The op-amp meets its targets at 1.8 and 1.98 V but fails at 1.62 V. The likely cause is lack of voltage at the input pair. The pFET mirror needs 1.17 V between source and gate, which leaves node A at only 0.45 V with a 1.62 V supply. With the input at 1.0 V, M1 and M2 then have too little voltage from drain to source.

A lower input voltage helps. At 0.8 V, the worst gain with a 1.62 V supply is 68.8 dB. The worst bandwidth is then 18.1 MHz, and it stays near 18 MHz at the other supplies too. The full tables are in [results/supply.txt](results/supply.txt).

## Why the layout is slower

The extraction finds 39 fF of extra capacitance between the plates of Cc, about 5 % of Cc. Bandwidth and slew rate are both inversely proportional to Cc, and both fall by 4 to 5 %.

## Layout

![Layout with the blocks numbered](../docs/images/oplay.png)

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
- `results/results.txt`, `results/postlayout.txt`, `results/operating_point.txt` and `results/supply.txt`: the raw numbers.
