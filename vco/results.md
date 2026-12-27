# Current-starved ring VCO: results

A five-stage ring oscillator in SKY130 with a 1.8 V supply. The control voltage vctrl sets the current in every stage, and so sets the frequency. The target is a tuning range of 200 to 800 MHz.

| One stage | Test bench |
|---|---|
| <img src="results/schematic_stage.png" width="220" alt="xschem schematic of one stage"> | ![Test bench](results/testbench.png) |

The complete VCO, with the bias pair, five stages and buffer, is in [results/schematic_core.png](results/schematic_core.png).

## Circuit and final sizes

Each stage is an inverter (M2, M3) between two current limiters (M1, M4). The output of the fifth stage drives the first. A bias pair copies the current set by vctrl to the pFET limiters. An output buffer separates the ring from the load.

| Device | Type | W / L (um) | Gate |
|---|---|---|---|
| M1 (limiter, in each stage) | nFET | 1.5 / 0.5 | vctrl |
| M2 (inverter) | nFET | 1 / 0.15 | in |
| M3 (inverter) | pFET | 3 / 0.15 | in |
| M4 (limiter) | pFET | 4.5 / 0.5 | vbp |
| MB1 (bias) | nFET | 1.5 / 0.5 | vctrl |
| MB2 (bias, diode-connected) | pFET | 4.5 / 0.5 | vbp |
| MB3, MB4 (buffer) | nFET, pFET | 1 / 0.15 and 3 / 0.15 | n0 |

The load is 10 fF. All power figures include the buffer.

## Summary

Typical corner (tt), 27 C, unless stated.

| Quantity | Schematic | Layout |
|---|---|---|
| Frequency at vctrl = 1.0 V | 614 MHz | 480 MHz |
| Power at vctrl = 1.0 V | 197 uW | 196 uW |
| Highest frequency (vctrl = 1.8 V) | 1354 MHz | 1044 MHz |
| KVCO, 0.9 to 1.1 V | 2233 MHz/V | 1708 MHz/V |
| Frequency at 1.0 V over 15 corner points | 477 to 753 MHz | 385 to 584 MHz |
| Lowest maximum over 15 corner points | 1078 MHz (ss, 125 C) | 840 MHz (ss, 125 C) |
| Covers 200 to 800 MHz at all 15 points | yes | yes |
| RMS period jitter at 1.0 V, white noise of limiters and bias | 1.59 ps (0.10 % of the period) | not run |
| Layout size | | 12.1 x 15.1 um |
| DRC errors / LVS | | 0 / circuits match uniquely |

The layout column includes the capacitance of the wires. It does not include their resistance.

## First oscillation

![First oscillation](results/first_oscillation.png)

This run used the first sizes (limiters 1/0.5 and 3/0.5) at vctrl = 1.0 V. It gave 387 MHz and 127.5 uW.

The graph shows n0, a node inside the ring, and vout, after the buffer. It has four uses:

- **It proves that the ring oscillates** with a steady swing, and its period gives the frequency.
- **It shows the limited current.** The straight parts of n0 are a nearly constant current charging a capacitor. Their slope is I/C.
- **It shows the job of the buffer.** The slow edges of n0 become steep edges at vout.
- **It shows coupling.** The peaks of n0 pass 1.8 V and 0 V slightly, because the gate-to-drain capacitance couples other edges onto it.

### Why one internal node starts at 0.986 V

Before the oscillation starts, the simulator holds n0 at 0 V. The node between M4 and M3 (`net1`) is then at 1.8 V in four stages but at 0.986 V in stage 5.

In four stages no current flows, so M4 pulls `net1` up to the supply. Stage 5 drives n0. Its M3 is on and tries to pull n0 up while n0 is held at 0 V. About 27 uA then flows from the supply through M4 and M3. `net1` settles at the voltage where M3 carries that current, which is 0.986 V.

This current starts the ring when n0 is released. It is not a leakage current, and the path exists only because the simulator holds n0. In a real chip, noise starts the ring.

## Tuning curve

![Tuning curves of the schematic at 15 points](../docs/images/tuning.png)

| vctrl (V) | Frequency, schematic (MHz) | Frequency, layout (MHz) | Power, layout (uW) |
|---|---|---|---|
| 0.8 | 174 | 138 | 61 |
| 0.9 | 383 | 301 | 122 |
| 1.0 | 614 | 480 | 196 |
| 1.1 | 829 | 643 | 269 |
| 1.2 | 992 | 767 | 327 |
| 1.3 | 1103 | 852 | 366 |
| 1.4 | 1182 | 913 | 395 |
| 1.6 | 1288 | 994 | 434 |
| 1.8 | 1354 | 1044 | 458 |

The figure shows the schematic. In the layout at tt and 27 C, 200 to 800 MHz needs vctrl from about 0.84 to 1.24 V.

The curve flattens above 1.2 V. There vbp is low, MB1 has little voltage from drain to source, and it leaves saturation. Its current then rises slowly with vctrl.

### Comparison with the hand formula

The time to charge a node of capacitance C with a current I through the full supply gives

    f = I / (N C VDD)

With the first sizes at 1.0 V, 27.4 uA and 387 MHz give C of about 8 fF per node. This value was fitted, not predicted. It was then tested at other voltages. The formula gives 96 MHz at 0.8 V (simulated 102 MHz) and 1039 MHz at 1.8 V (simulated 988 MHz). The error is about 6 %.

A ring of plain inverters follows f = 1/(2 N tP), as in Sedra and Smith. Without limiters, this ring ran at 3.78 GHz, or 26.5 ps per stage. The limiters make each stage slower and make its delay depend on vctrl.

## Corners and temperature

Schematic: `results/vco_corners.txt`. Layout: `results/postlayout_vco.txt`. SKY130 names the pFET first, so sf means slow pFET and fast nFET.

- The nFET has the larger effect, because MB1 sets the current. The sf corner is therefore close to ff.
- At 0.8 V a hot ring is faster, because the threshold voltage falls. At 1.8 V it is slower, because mobility falls.
- The tightest point is ss at 125 C. Its maximum in the layout is 840 MHz, which is 5 % above the target.

## Supply voltage

Layout, with vctrl from 0.7 V up to the supply. The first two columns are at tt and 27 C.

| Supply | Frequency at 1.0 V | Highest frequency | Lowest maximum over 15 points | Points that cover 200 to 800 MHz |
|---|---|---|---|---|
| 1.62 V | 456 MHz | 802 MHz | 673 MHz (ss, 125 C) | 8 of 15 |
| 1.80 V | 480 MHz | 1044 MHz | 840 MHz (ss, 125 C) | 15 of 15 |
| 1.98 V | 475 MHz | 1271 MHz | 996 MHz (ss, 125 C) | 15 of 15 |

A lower supply also lowers the highest control voltage, so the ring cannot reach its full current. At a fixed vctrl of 1.0 V the supply matters much less, because vctrl sets the current. The full table is in [results/supply_vco.txt](results/supply_vco.txt).

## Jitter

![Jitter](../docs/images/jitter.png)

The figure comes from a repeat run with new random noise. Its RMS values are 1.60 and 3.09 ps, close to the table. After 100 periods it gave 18.0 and 34.3 ps, against 13.1 and 36.0 ps in the table. That error differs more between runs, because only about 24 independent groups go into it.

Schematic, vctrl = 1.0 V, tt, 27 C, 2444 periods.

| Noise included | RMS period jitter | Share of the period | RMS error after 100 periods | Noise 10 MHz from the tone |
|---|---|---|---|---|
| None (check) | 0.005 ps | 0.0003 % | 0.01 ps | |
| Limiters and bias | 1.59 ps | 0.10 % | 13.1 ps | -112 dBc/Hz |
| All transistors (upper limit) | 3.11 ps | 0.19 % | 36.0 ps | -106 dBc/Hz |

The ngspice transient analysis adds no transistor noise by itself. A separate noise analysis gave the white noise current of each transistor. Random current sources of those sizes were then added to the ring.

The third row is an upper limit. Its noise sources in M2 and M3 are always on, while the real transistors conduct for only part of each period.

The timing error grows with the number of periods, because nothing in a free-running ring corrects it. A phase-locked loop would correct it. The error after 100 periods rests on only about 24 independent groups, so it carries an uncertainty of 15 to 20 %.

**Not included:** flicker noise, supply noise, noise on vctrl, and the wires of the layout.

## Layout

<img src="../docs/images/vcolay.png" width="420" alt="Layout of the VCO">

The four transistors of a stage are stacked, M1 at the bottom and M4 at the top. The input and output wires are only 1 to 2 um long. Neighbouring stages share their guard rings. The layout measures 12.1 x 15.1 um.

<img src="../docs/images/post.png" width="520" alt="Tuning curve before and after layout">

The layout is 20 to 23 % slower than the schematic at every vctrl, and its power differs by less than 2 %. The current is set by vctrl and does not depend on the wires. The frequency depends on I/C, and the wires add about 2 fF to the 8 fF of each node. The ratio of the two frequencies (614/480) gives a node capacitance of about 10.2 fF, which agrees with the extracted wires.

The op-amp lost only 4 % of its bandwidth in layout. Its bandwidth depends on a 0.8 pF capacitor, so a few femtofarads of wiring matter little. In the ring, the wires are a large part of the total.

## Limits of these results

- KVCO is high (1708 MHz/V in the layout). A 1 mV disturbance on vctrl moves the frequency by about 1.7 MHz.
- The range of 200 to 800 MHz is not covered at every point with a 1.62 V supply.
- Wire resistance is not extracted.
- Jitter was simulated on the schematic only.
- All results come from simulation. No chip was made.

Mistakes and corrections are in [design_history.md](design_history.md).
