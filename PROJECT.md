# SKY130 analog design: the whole project

From a CMOS inverter to a two-stage op-amp and a ring VCO, each taken from schematic to layout with open-source tools.

## Contents

- [Overview](#overview)
- [1. The CMOS inverter](#1-the-cmos-inverter)
- [2. Transistor characterisation](#2-transistor-characterisation)
- [3. The two-stage op-amp](#3-the-two-stage-op-amp)
- [4. The ring oscillator](#4-the-ring-oscillator)
- [5. Results and lessons](#5-results-and-lessons)
- [Conclusion](#conclusion)
- [References](#references)
- [Appendix: files and commands](#appendix-files-and-commands)

## Overview

This document covers three circuits designed in the SkyWater 130 nm process (SKY130) with open-source tools. They are a CMOS inverter, a two-stage operational amplifier and a ring voltage-controlled oscillator. Each circuit went from schematic to layout. Each one was then simulated again with the capacitance of its drawn wires. No chip was manufactured, so every result is a simulation.

- **The inverter** takes the simplest circuit through every design step and tests the textbook formulas for its switching voltage and delay.
- **Transistor characterisation** measures the SKY130 transistors in simulation and turns the data into design charts.
- **The two-stage op-amp** uses those charts for a first design, then corrects it until it meets the targets in simulation.
- **The ring oscillator** reaches 200 to 800 MHz and shows how strongly wires can slow a small circuit.
- **Results and lessons** collects the final numbers, the comparison with the textbook and the mistakes.

Both main designs meet their simulated targets at five process corners and three temperatures, except for one op-amp target that was revised. The op-amp reaches a gain of 74.6 dB and a bandwidth of 24.9 MHz in the layout. The oscillator runs at 480 MHz with 196 µW at mid-range control voltage. In the textbook comparison, the simple square-law model gives the right trends but overestimates the current of short transistors.

## 1. The CMOS inverter

An inverter has only two transistors, so any problem with the tools is easy to find. This section designs one, compares it with hand calculations and follows it through layout.

### 1.1 Design flow and tools

Every circuit in this document passed through the same steps. The schematic is drawn in `xschem` and simulated in `ngspice`. The layout, which is the set of shapes that a factory would print, is drawn in `Magic`. Two checks follow.

- **Design rule check (DRC)** tests that the shapes obey the factory’s limits on width and spacing.
- **Layout versus schematic (LVS)** tests that the layout holds the same transistors and connections as the schematic. The tool is `Netgen`.

The capacitance of the wires is then extracted from the layout, and the circuit is simulated again. This last run is called post-layout simulation. The transistor models come from the open SKY130 design kit \[SkyWater\]. AI tools were used to speed up parts of the design, the scripts and the writing.

The figures with a dark background are screenshots of the original simulation runs. The other graphs are redrawn from simulation data.

### 1.2 Circuit and sizing

The inverter has an nFET that pulls the output down and a pFET that pulls it up (Figure 1.1). Sizes in this document are written as width over length, both in micrometres. The supply $`V_{DD}`$ is 1.8 V and the load is 10 fF.

<img src="docs/images/inv.png" width="45%" alt="Figure 1.1">

*Figure 1.1:* The inverter with its final sizes

Electrons move faster than holes, so a pFET must be wider than an nFET to carry the same current \[Sedra, p. 1118; Razavi, p. 298\]. The first version used a pFET width $`W_p`$ of 2 µm. Its output rose 1.64 times more slowly than it fell. Widening the pFET to 3 µm brought this ratio down to 1.13. Figure 1.2 shows the simulation of the wider version.

<img src="docs/images/sim_inv_vtc.png" width="49%" alt="Figure 1.2">
<img src="docs/images/sim_inv_tran.png" width="49%" alt="Figure 1.2">

*Figure 1.2:* Simulation of the inverter with $`W_p=3`$ µm. Left: output against input. Right: input pulse and output against time

The width also moves the switching voltage $`V_M`$, the input at which input and output are equal (Figure 1.3). It rose from 0.872 V to 0.893 V, which is 7 mV below half the supply.

<img src="docs/images/vtc.png" width="65%" alt="Figure 1.3">

*Figure 1.3:* Output against input for the two pFET widths

### 1.3 Hand calculation against simulation

The textbook formulas use the square law. In this model the current of a transistor in saturation is

$$I_D=\tfrac12 k'\frac WL (V_{GS}-V_t)^2 . \qquad (1.1)$$

Here $`V_{GS}`$ is the gate-to-source voltage, and $`V_t`$ is the threshold, the gate voltage at which the transistor begins to conduct strongly. The factor $`k'`$ describes how much current the process gives. The subscripts $`n`$ and $`p`$ mark the two transistor types. For a length of 0.15 µm, a fit to simulated data gives $`k'_n=125`$ and $`k'_p=40`$ µA/V², with $`V_{tn}=0.56`$ V and $`|V_{tp}|=0.65`$ V.

**Switching voltage.** Equating the two currents at $`V_{in}=V_{out}=V_M`$ gives \[Sedra, p. 1120\]

$$V_M=\frac{r (V_{DD}-|V_{tp}|)+V_{tn}}{1+r},\qquad r=\sqrt{\frac{k'_pW_p}{k'_nW_n}} . \qquad (1.2)$$

With $`W_n=1`$ µm, the ratio $`r`$ is 0.80 for the first pFET and 0.98 for the second.

**Noise margins.** A noise margin is the disturbance that a logic level tolerates. For a balanced inverter, both margins equal $`(3V_{DD}+2V_t)/8`$ \[Sedra, p. 1119\]. The average threshold of 0.60 V gives 0.825 V.

**Delay.** The propagation delay is the time from the input crossing half the supply to the output crossing it. $`t_{PHL}`$ is the delay of a falling output and $`t_{PLH}`$ of a rising one. The capacitance $`C`$ at the output must lose half of its charge, so \[Sedra, pp. 1130 to 1131\]

$$t_{PHL}=\frac{\alpha_n C}{k'_n(W/L)_nV_{DD}},\qquad \alpha_n=\frac{2}{\frac74-\frac{3V_{tn}}{V_{DD}}+\left(\frac{V_{tn}}{V_{DD}}\right)^2} . \qquad (1.3)$$

The simulated delay grows by 2.1 ps for each extra femtofarad of load. Its value at zero load shows that the transistors add 5.4 fF of their own, so $`C=15.4`$ fF for the falling edge. For the rising edge $`C`$ is 14.3 fF. Table 1.1 compares the results.

| Quantity | By hand | Simulated | Hand error |
|---|---|---|---|
| $`V_M`$, $`W_p=2`$ µm | 0.823 V | 0.872 V | −6 % |
| $`V_M`$, $`W_p=3`$ µm | 0.853 V | 0.893 V | −4 % |
| Noise margins, low / high | 0.825 / 0.825 V | 0.765 / 0.781 V | +8 / +6 % |
| $`t_{PHL}`$, instant input edge | 22.4 ps | 33.1 ps | −32 % |
| $`t_{PLH}`$, instant input edge | 24.7 ps | 29.0 ps | −15 % |

*Table 1.1:* Textbook predictions and simulation. Margins and delays are for $`W_p=3`$ µm

The voltages agree well. The delays do not, and the cause is the current. At the full gate voltage of 1.8 V, the square law predicts 643 µA for each micrometre of nFET width. The simulated current is 431 µA. In a short transistor the electric field is so strong that the carriers reach a maximum speed. This effect is called velocity saturation \[Sedra, p. 1172; Razavi, p. 292\].

The basic charge balance is still correct. Moving 15.4 fF through 0.9 V with the simulated 431 µA takes 32.2 ps, close to 33.1 ps. The same calculation for the pFET gives 30.9 ps against 29.0 ps.

A real input edge also takes time to rise. With an edge of 50 ps, the simulated delays grow to 42.9 ps and 39.8 ps.

### 1.4 Layout and post-layout result

The pFET sits above the nFET, and a ring of contacts surrounds each one to hold its body at the right voltage. The layout has no DRC errors, and LVS reports that the circuits match uniquely.

<img src="docs/images/invtran.png" width="85%" alt="Figure 1.4">

*Figure 1.4:* Inverter switching, from the schematic and from the layout

The layout is 12 % slower than the schematic (Figure 1.4). The average delay rises from 39.5 ps to 44.3 ps. Figure 1.5 shows the measurements of that run, with `sch` for the schematic and `lay` for the layout. Both runs leave out the source and drain resistance, so these delays are slightly shorter than those above. The wires add about 1.4 fF between the output and the supplies, and 0.4 fF between output and input. The second one counts almost twice, because its two ends move in opposite directions. This is the Miller effect \[Sedra, p. 1137\].

<img src="docs/images/sim_inv_post_num.png" width="85%" alt="Figure 1.5">

*Figure 1.5:* Delays measured in the post-layout run, in seconds

> **Key idea.** The textbook formulas predict the voltages of a 0.15 µm inverter within about 8 %, but its falling delay comes out a third too short. The charge balance is sound. The error enters through the square law, which promises more current than a short transistor can carry.

## 2. Transistor characterisation

One value of $`k'`$ and one threshold cannot describe a short transistor. This section replaces them with charts made from simulation, which later set the first sizes of the op-amp.

### 2.1 The gm/ID method

The transconductance $`g_m`$ is the change in drain current for each volt of change at the gate. The ratio $`g_m/I_D`$ states how much transconductance a transistor gives for its current. Its unit is siemens per ampere (S/A). The method takes this ratio as the main design choice \[Jespers\].

- A **low** ratio, about 5 S/A, means a gate voltage far above the threshold. The transistor is small and fast but uses more current.
- A **high** ratio, above about 20 S/A, means a gate voltage below the threshold. The transistor saves current but is wide and slow.

Both transistor types, each 5 µm wide, were swept at four lengths with 0.9 V from drain to source. Figure 2.1 shows three quantities for each.

- The current density $`I_D/W`$ gives the width needed for a chosen current.
- The intrinsic gain $`g_m/g_{ds}`$ is the highest gain that one transistor can give. The output conductance $`g_{ds}`$ measures how much the drain voltage disturbs the current.
- The transit frequency $`f_T`$ measures speed. It is $`g_m`$ divided by $`2\pi`$ times the gate capacitance.

<img src="docs/images/gmid.png" width="85%" alt="Figure 2.1">

*Figure 2.1:* Design charts of the SKY130 transistors, typical models, 27 °C

### 2.2 What the charts show

**Length trades speed for gain.** At 15 S/A, stretching the nFET from 0.15 to 2 µm raises its gain from 22 to 202. Its transit frequency falls from 28 GHz to 0.21 GHz.

**The nFET is stronger.** At a length of 1 µm it carries 3.3 to 3.8 times the current of a pFET of equal width.

**The long pFET has more gain.** At 1 µm and 10 S/A its intrinsic gain is 365, against 158 for the nFET. At 0.15 µm the order reverses.

**The pFET has a kink.** For lengths of 0.5 µm or more, its curves turn sharply near 17 S/A. The cause was not found and may lie in the model. The op-amp uses its pFETs at 10 S/A, away from this region.

### 2.3 Where the square law fails

The square law predicts $`g_m/I_D=2/V_{OV}`$, where the overdrive $`V_{OV}`$ is $`V_{GS}-V_t`$. Figure 2.2 tests this. The long transistor stays within 13 % of the prediction from 0.3 to 0.5 V. The short one is 25 to 31 % below it. Near the threshold the formula grows without limit, but the simulated ratio levels off at 24 to 32 S/A. A usual upper limit is about 30 S/A \[Jespers, p. 10\].

<img src="docs/images/square.png" width="70%" alt="Figure 2.2">

*Figure 2.2:* Square-law prediction and simulation for the nFET

The fitted parameters in Table 2.1 show the same failure. A textbook treats $`k'`$ and $`V_t`$ as constants of the process, but here both change with length.

| Parameter | $`L=2`$ µm | 1 µm | 0.5 µm | 0.15 µm |
|---|---|---|---|---|
| $`k'_n`$ (µA/V²) | 219 | 208 | 193 | 125 |
| $`k'_p`$ (µA/V²) | 62 | 62 | 58 | 40 |
| $`V_{tn}`$, fitted (V) | 0.53 | 0.56 | 0.58 | 0.56 |
| $`\vert V_{tp}\vert`$, fitted (V) | 1.00 | 0.98 | 0.94 | 0.65 |

*Table 2.1:* Square-law parameters fitted at overdrives of 0.2 to 0.5 V

The ratio $`k'_n/k'_p`$ is 3.1 at 0.15 µm. The rise and fall times of the first inverter gave about 3.3 for the same ratio. The two estimates agree, although both rest on the same models.

> **Key idea.** The charts replace the square law as the source of transistor sizes. The threshold of the long pFET also matters for design. It takes about 1 V of a 1.8 V supply and limits how many transistors can be stacked.

## 3. The two-stage op-amp

An operational amplifier multiplies the small difference between its two inputs. The charts give its first sizes here. The section then follows the design through six versions, its layout and its final checks.

### 3.1 Circuit and targets

The circuit is the standard two-stage CMOS op-amp \[Sedra, p. 997\], shown in Figure 3.1. It is drawn with an nFET input pair because nFETs give more speed for the same current.

<img src="docs/images/opamp.png" width="85%" alt="Figure 3.1">

*Figure 3.1:* The op-amp. Red transistors carry the signal and green ones set the currents

- **First stage.** M1 and M2 compare the inputs. The mirror M3, M4 copies the current of one side to the other, so node X carries the full difference \[Razavi, p. 481\].
- **Second stage.** M6 amplifies the voltage at X and drives the output.
- **Bias.** M8 receives a reference current $`I_{ref}`$. M5 and M7 copy it.
- **Compensation.** The capacitor $`C_c`$ and the resistor $`R_z`$ keep the op-amp stable in feedback.

The main targets concern gain, speed and stability. The **unity-gain bandwidth** is the frequency at which the gain has fallen to 1. The **phase margin** measures the distance from oscillation when the output is fed back to the input. A value of 60° or more gives a calm response \[Razavi, p. 622\]. The **slew rate** is the fastest slope the output can reach.

### 3.2 First design by hand

The load of 2 pF and the targets fix the sizes in a short chain of steps.

1.  $`C_c=0.7`$ pF. A common rule asks for at least 0.22 times the load, which is 0.44 pF.

2.  The bandwidth is $`f_t=g_{m1}/(2\pi C_c)`$, which follows from the Miller effect of $`C_c`$ \[Sedra, p. 1003; Razavi, p. 627\]. A target of 20 MHz needs $`g_{m1}=88`$ µS.

3.  The chart value of 15 S/A at a length of 1 µm gives M1 a current of 6 µA and a width of 4 µm.

4.  M6 needs $`g_{m6}=880`$ µS, ten times $`g_{m1}`$, so that its own delay does not spoil the phase margin. At 10 S/A it carries 88 µA.

5.  The predicted gain is the product of the two stage gains, $`g_{m1}(r_{o2} \parallel r_{o4}) g_{m6}(r_{o6} \parallel r_{o7})`$ \[Sedra, pp. 999 to 1000\]. Here $`r_o=1/g_{ds}`$ is the output resistance of a transistor. The charts give about 8400, or 78 dB.

Table 3.1 compares this design with its first simulations. The formulas were close, but every error pointed the same way. The hand design aimed at 20 MHz with no margin, and the parasitic capacitance it ignored took the rest. Raising $`I_{ref}`$ to 15 µA brought the bandwidth to 20.7 MHz (Figure 3.2).

| Quantity | Formula | By hand | Simulated |
|---|---|---|---|
| DC gain | two stage gains, multiplied | 78 dB | 75.2 dB |
| Bandwidth $`f_t`$ | $`g_{m1}/(2\pi C_c)`$ | 20 MHz | 18.0 MHz |
| Phase margin | $`90^\circ-\tan^{-1}\frac{f_t}{f_{P2}}-\tan^{-1}\frac{f_t}{f_Z}`$ | 68° | 64.5° |
| Slew rate, $`I_{ref}=15`$ µA | $`I_5/C_c`$ | 21.4 V/µs | 18.6 V/µs |

*Table 3.1:* Hand analysis \[Sedra, pp. 1000 to 1007\] and simulation of the early versions. $`f_{P2}=70`$ MHz is the second pole, set by $`g_{m6}`$ and the load, and $`f_Z=200`$ MHz is the zero, set by $`g_{m6}`$ and $`C_c`$

<img src="docs/images/sim_ac_gain.png" width="49%" alt="Figure 3.2">
<img src="docs/images/sim_ac_phase.png" width="49%" alt="Figure 3.2">

*Figure 3.2:* Simulated gain (left) and phase (right) of version 2, with $`I_{ref}=15`$ µA

### 3.3 From version 1 to version 6

Each version corrected a failure that the one before it had exposed (Table 3.2). The bandwidth is written UGB and the phase margin PM. The common-mode rejection ratio (CMRR) states how well the op-amp ignores a voltage that is equal at both inputs \[Razavi, p. 479\]. The power-supply rejection ratio (PSRR) does the same for disturbances on the supply \[Sedra, p. 1008\].

|   | Change and reason | Gain | UGB | PM | CMRR | PSRR |
|---|---|---|---|---|---|---|
| V1 | First simulation of the hand design | 75.2 | 18.0 | 64.5 | – | – |
| V2 | $`I_{ref}`$ from 12 to 15 µA: bandwidth too low | 74.0 | 20.7 | 64.1 | – | – |
| V3 | $`C_c`$ to 0.55 pF, $`R_z`$ added: bandwidth fails at 125 °C | 74.0 | 25.7 | 66.3 | 61.5 | 76.2 |
| V4 | Wider M1 to M4: CMRR too low | 75.5 | 27.3 | 67.5 | 71.7 | 73.2 |
| V5 | Much larger M1 to M4: random offset too high | 76.2 | 26.7 | 65.6 | 76.0 | 76.8 |
| V6 | Fingers, dummies and real $`C_c`$, $`R_z`$ for the layout | 74.5 | 26.0 | 65.8 | 83.2 | 71.4 |

*Table 3.2:* The six versions of the op-amp, typical corner. Gain, CMRR and PSRR are in dB, UGB in MHz and PM in degrees. A dash marks a test that was not run

**Temperature.** The first corner runs passed, but only at 27 °C. Carriers slow down in heat, so $`g_{m1}`$ and the bandwidth fall. A smaller $`C_c`$ recovers the bandwidth. The resistor $`R_z`$ then recovers the phase margin, because it moves the zero away from the harmful side \[Sedra, p. 1006\].

**CMRR.** The mirror copies accurately only when its two sides see the same voltage. Nodes A and X must therefore be equal. The widths of M1 to M4 were changed until they were. Part of this improvement comes from two small errors that cancel, so CMRR is weaker at the corners. In an earlier version it fell to about 58 dB. Figure 3.3 shows the first version that passed.

<img src="docs/images/sim_rej.png" width="49%" alt="Figure 3.3">
<img src="docs/images/sim_step.png" width="49%" alt="Figure 3.3">

*Figure 3.3:* Left: CMRR and PSRR of version 4 against frequency. Right: response of version 2 to a 0.4 V step

**Random offset.** The offset is the input difference needed to bring the output to its middle value. Two transistors drawn alike never come out identical, and the thresholds of the input pair contribute directly to the offset \[Sedra, p. 640\]. This variation shrinks as the transistor area grows \[Pelgrom\]. A Monte Carlo run repeats the simulation with random variations. In V4, 200 such runs gave an offset of 9.0 mV at three standard deviations, against a limit of 5 mV. The larger transistors of V5 brought it to 4.4 mV. Figure 3.4 shows that run and the corner table of V5.

<img src="docs/images/sim_mc.png" width="49%" alt="Figure 3.4">
<img src="docs/images/sim_corners.png" width="49%" alt="Figure 3.4">

*Figure 3.4:* Version 5. Left: noise and 200 Monte Carlo runs. Right: output swing, then gain, bandwidth and phase margin at 15 corner and temperature points

**Output swing.** The original target was 0.2 to 1.6 V, and the design missed it. The usable range ends where the gain has halved (Figure 3.7), and it runs from 0.33 to 1.48 V. M6 and M7 need about 0.2 V each to work. Doubling the widths of M3 to M8 widened the range by only about 0.06 V. The target was therefore revised to 0.35 to 1.45 V. This was a change of target and not a correction of the circuit.

### 3.4 Layout

Matching decides the floorplan of an op-amp. M1 and M2 are divided into fingers of 6 µm, and the fingers alternate around a common centre. A gradual change across the chip then affects both transistors equally. The mirror is symmetric for the same reason. Unused dummy fingers at both ends give every working finger the same surroundings.

<img src="docs/images/oplay.png" width="85%" alt="Figure 3.5">

*Figure 3.5:* Layout of the op-amp. Red is the gate layer, blue, purple and orange are metals 1 to 3, and tan is the guard rings

Figure 3.5 shows the result. The capacitor $`C_c`$ takes up the most area, as is usual in a compensated op-amp. The layout has no DRC errors and LVS reports a unique match.

Dividing the transistors into fingers had an unexpected cost. A narrow finger does not behave quite like a slice of a wide transistor, so node X moved by 15 mV and CMRR fell by 5 dB. Reducing M6 from 39 to 33 µm brought X back. Finger widths should be chosen before the final sizing.

### 3.5 Final results

Table 3.3 compares the final sizes with the first ones. The input pair and the mirror grew most, because of the offset.

| Device | First design | Final design (fingers) |
|---|---|---|
| M1, M2, input pair (nFET) | 4 / 1 | 24 / 1 (4 × 6) |
| M3, M4, mirror (pFET) | 5 / 1 | 11 / 1.5 (2 × 5.5) |
| M5 and M8, tail and bias (nFET) | 2.7 / 1 | 2.7 / 1 (1) |
| M6, second stage (pFET) | 39 / 0.5 | 33 / 0.5 (6 × 5.5) |
| M7, second-stage current (nFET) | 19.5 / 1 | 18.9 / 1 (7 × 2.7) |
| $`C_c`$ and $`R_z`$ | 0.7 pF, no resistor | 0.8 pF (20 × 20 µm), 0.69 × 5 µm strip |
| $`I_{ref}`$ | 12 µA | 15 µA |

*Table 3.3:* Op-amp sizes, width over length in micrometres

Table 3.4 gives the final numbers. The layout is 4 % slower than the schematic. The wires add 39 fF across $`C_c`$, about 5 % of its value, and the bandwidth is inversely proportional to $`C_c`$. Figure 3.6 shows that the two frequency responses almost coincide.

| Quantity, typical corner, 27 °C | Target | Schematic | Layout |
|---|---|---|---|
| DC gain | $`\geq 70`$ dB | 74.5 dB | 74.6 dB |
| Unity-gain bandwidth, 2 pF load | $`\geq 20`$ MHz | 26.0 MHz | 24.9 MHz |
| Phase margin | $`\geq 60^\circ`$ | 65.8° | 66.2° |
| Slew rate, rising / falling | $`\geq 10`$ V/µs | 15.4 / 17.1 | 14.7 / 16.3 |
| CMRR / PSRR | $`\geq 70`$ / 60 dB | 83.2 / 71.4 dB | 81.6 / 72.0 dB |
| Output swing | 0.35 to 1.45 V (revised) | 0.33 to 1.48 V | 0.33 to 1.48 V |
| Offset, three standard deviations | $`\leq 5`$ mV | 4.4 mV | not run |
| **Worst of 15 points:** gain | $`\geq 70`$ dB | 71.1 dB | 70.6 dB |
| bandwidth | $`\geq 20`$ MHz | 21.1 MHz | 20.2 MHz |
| phase margin | $`\geq 60^\circ`$ | 65.1° | 65.3° |

*Table 3.4:* Op-amp results. The 15 points are five process corners at −40, 27 and 125 °C

A process corner is a set of models at the edge of what the factory may deliver, with transistors faster or slower than typical. The worst gain and bandwidth pass by only 0.6 dB and 0.2 MHz. These margins are thin.

<img src="docs/images/bode.png" width="75%" alt="Figure 3.6">

*Figure 3.6:* Gain and phase of the op-amp against frequency

<img src="docs/images/step_swing.png" width="85%" alt="Figure 3.7">

*Figure 3.7:* Response to a 0.4 V step (left) and gain against output voltage (right)

> **Key idea.** Hand analysis brought the op-amp within 10 % of its bandwidth target in one step. The later versions dealt with effects outside the hand analysis: temperature, random mismatch and the division into fingers. In layout, a 0.8 pF capacitor sets the speed, so a few femtofarads of wire change little.

## 4. The ring oscillator

A voltage-controlled oscillator (VCO) produces a clock whose frequency follows a control voltage. No large capacitor sets its speed, so this section meets the opposite case from the op-amp: a circuit whose wires matter.

### 4.1 How the ring works

An odd number of inverters in a loop has no stable state, so it oscillates. A change travels around the ring twice in each period. For $`N`$ stages with a delay $`t_P`$ each \[Sedra, p. 1274; Razavi, p. 647\],

$$f=\frac{1}{2Nt_P} . \qquad (4.1)$$

Five plain SKY130 inverters run at 3.78 GHz, or 26.5 ps per stage. The target is 200 to 800 MHz, so each stage must be slower and its delay must be adjustable.

Current starving does both. Each inverter gets two extra transistors that limit its current $`I`$ (Figure 4.1). The stage then needs the time $`t_P=C(V_{DD}/2)/I`$ to move its output by half the supply. This is the charge balance of the inverter delay \[Sedra, p. 1130\] with a constant current. Equation 4.1 becomes

$$f=\frac{I}{N C V_{DD}} . \qquad (4.2)$$

<img src="docs/images/stage.png" width="45%" alt="Figure 4.1">

*Figure 4.1:* One current-starved stage with its final sizes

The control voltage $`v_{ctrl}`$ sets the current of M1 in each stage. A bias pair, MB1 and MB2, turns the same current into the gate voltage $`v_{bp}`$ for the pFET limiters. An output buffer, MB3 and MB4, separates the ring from its load (Figure 4.2). Each bias and buffer transistor has the size of its counterpart in the stage.

<img src="docs/images/ring.png" width="85%" alt="Figure 4.2">

*Figure 4.2:* The complete VCO. The ring nodes are named $`n_0`$ to $`n_4`$

### 4.2 First oscillation

Figures 4.3 and 4.4 show the first working run at $`v_{ctrl}=1.0`$ V. It used the first sizes, with limiters of 1/0.5 and 3/0.5. The ring ran at 387 MHz and used 127.5 µW, buffer included.

<img src="docs/images/sim_osc.png" width="49%" alt="Figure 4.3">
<img src="docs/images/sim_start.png" width="49%" alt="Figure 4.3">

*Figure 4.3:* First oscillation (left) and the starting voltages of the same run (right)

<img src="docs/images/firstosc.png" width="70%" alt="Figure 4.4">

*Figure 4.4:* The same run, redrawn with the names used in this document

This graph is useful for five reasons.

- **It proves that the ring oscillates** and keeps a steady swing from the first cycle.
- **It gives the frequency.** The period is 2.58 ns.
- **It shows the current limit.** The straight parts of $`n_0`$ are a nearly constant current charging a capacitor, with a slope of $`I/C`$. The control voltage changes this slope.
- **It shows the job of the buffer.** The slow edges of $`n_0`$ become steep edges at $`v_{out}`$.
- **It shows coupling.** The peaks of $`n_0`$ pass 0 and 1.8 V slightly, because the capacitance between gate and drain passes on the edges of neighbouring nodes.

### 4.3 Why one internal node starts at 0.986 V

A simulator needs a starting point. A perfectly balanced ring would never start in simulation, because the run contains no noise \[Razavi, p. 646\]. The test bench therefore holds $`n_0`$ at 0 V and releases it at time zero.

The list of starting voltages has one odd entry. The node between M4 and M3, called `net1`, is at 1.8 V in four stages. In stage 5 (`x1.x5.net1`) it is at 0.986 V. Both appear in the list on the right of Figure 4.3.

In the four normal stages no current flows. M4 is on, so it pulls `net1` up to the supply. Stage 5 is different because its output is $`n_0`$. Its input is low, so M3 is on and tries to raise $`n_0`$, which is held at 0 V. A complete path then exists from the supply through M4 and M3 into the held node.

M4 limits the current in this path to about 27 µA, and M3 must carry the same current. The gate of M3 is near 0 V, so the voltage of `net1` is also the source-to-gate voltage of M3. It settles where M3 carries 27 µA, at 0.986 V. M4 takes up the remaining 0.81 V. That this is close to half the supply is a coincidence.

The supply current confirms the explanation. It is 54.8 µA at the starting point, twice 27.4 µA. One share flows in the bias pair and the other in stage 5. When $`n_0`$ is released, this current charges it and the ring starts. The path exists only in simulation. In a real chip, noise starts the ring \[Razavi, p. 643\].

### 4.4 Testing the frequency formula

The capacitance in Equation 4.2 was not known in advance. The run at 1.0 V gives $`C=I/(NV_{DD}f)`$, about 8 fF per node. This value is fitted, so the formula must be tested at other voltages. At 0.8 V it predicts 96 MHz, and the simulation gives 102 MHz. At 1.8 V it predicts 1039 MHz against 988 MHz. The error is about 6 % over a tenfold range of frequency.

The power can be estimated in the same way. A node that is charged and discharged $`f`$ times per second uses $`fCV_{DD}^2`$ \[Sedra, p. 1151\]. Five nodes need 50 µW at 387 MHz. The bias pair adds 49 µW. The buffer drives 10 fF plus about 5 fF of its own, which adds 19 µW. The total of about 119 µW is 7 % below the simulated 127.5 µW. The estimate leaves out the current that flows straight through an inverter while it switches.

### 4.5 Tuning range and corners

The first sizes missed the target at one point. With slow transistors at 125 °C, the ring reached only 778 MHz. The sizing search had left out the source and drain resistance and had allowed no margin for wires. Making all limiters 1.5 times wider raised this maximum to 1078 MHz. Figure 4.5 shows the run with the wider limiters.

<img src="docs/images/sim_vcoc.png" width="85%" alt="Figure 4.5">

*Figure 4.5:* Simulated frequency in MHz and power at 15 corner and temperature points, final sizes, schematic

<img src="docs/images/tuning.png" width="75%" alt="Figure 4.6">

*Figure 4.6:* Tuning curves of the schematic at 15 corner and temperature points. The names ss, tt and ff mean slow, typical and fast transistors

Every curve in Figure 4.6 has the same shape. The frequency rises steeply in the middle and flattens above about 1.2 V. There $`v_{bp}`$ is low, MB1 has little voltage left between drain and source, and its current grows slowly.

The slope of the curve is the VCO gain $`K_{VCO}`$. Between 0.9 and 1.1 V it is 2233 MHz/V, 45 % more than with the first sizes. The wider range has this price, because each millivolt of noise on $`v_{ctrl}`$ now moves the frequency by 2.2 MHz.

### 4.6 Jitter

Jitter is the random variation of the period. The transient simulation contains no transistor noise, so it must be added. A separate noise analysis gave the noise current of each transistor, and random current sources of the same strength were placed across the transistors. Three runs of 2444 periods followed (Table 4.1). Figure 4.7 shows the output of the script.

<img src="docs/images/sim_jit.png" width="85%" alt="Figure 4.7">

*Figure 4.7:* Output of the jitter simulation

| Noise included | RMS period jitter | RMS error after 100 periods | Noise 10 MHz from the tone |
|---|---|---|---|
| None (check) | 0.005 ps | 0.01 ps | below −150 dBc/Hz |
| Limiters and bias | 1.59 ps | 13.1 ps | −112 dBc/Hz |
| All transistors (upper limit) | 3.11 ps | 36.0 ps | −106 dBc/Hz |

*Table 4.1:* Jitter of the schematic at $`v_{ctrl}=1.0`$ V, period 1628 ps. RMS is the root mean square, the typical size of the error. The unit dBc/Hz gives the noise in 1 Hz relative to the tone

The first row shows that the simulator’s own error is about 300 times smaller than the jitter. The third row is an upper limit, because its sources in M2 and M3 are always on. The real transistors conduct for only part of each period. The white-noise jitter therefore lies between 1.6 and 3.1 ps, or 0.10 to 0.19 % of the period.

<img src="docs/images/jitter.png" width="85%" alt="Figure 4.8">

*Figure 4.8:* Distribution of the periods, growth of the timing error and output spectrum

A free ring cannot correct its timing, so each edge inherits the errors of all earlier ones. The errors are random and partly cancel, and the total after $`m`$ periods grows as $`\sqrt m`$ \[Hajimiri, p. 793; McNeill\]. The middle graph of Figure 4.8 follows this law. The points near 100 periods rest on only about 24 independent groups and carry an uncertainty of 15 to 20 %.

The right graph shows the output power near the tone, estimated with Welch’s method. This method cuts a long signal into pieces and averages their spectra \[Welch\]. The value of −112 dBc/Hz agrees with the one calculated from the jitter. Slow (flicker) noise, supply noise and noise on $`v_{ctrl}`$ are not included.

### 4.7 Layout and post-layout result

The four transistors of a stage are stacked, so the wires at its input and output are only 1 to 2 µm long. Neighbouring stages share their guard rings. The bias pair and the buffer fill the sixth column (Figure 4.9).

<img src="docs/images/vcolay.png" width="65%" alt="Figure 4.9">

*Figure 4.9:* Layout of the VCO. The colours are those of Figure 3.5

This was the second floorplan. The first one placed M1 and M2 side by side and needed long wires. It passed DRC and LVS, yet the frequency at 1.0 V fell from 614 to 327 MHz. Neither check measures speed, so only the post-layout simulation revealed the fault.

The final layout has no DRC errors and matches the schematic. It is 20 to 23 % slower than the schematic at every control voltage, and its power changes by less than 2 % (Table 4.2). Equation 4.2 explains both facts. The wires do not change the current, but they add about 2 fF to each 8 fF node.

| Quantity | Schematic | Layout |
|---|---|---|
| Frequency at $`v_{ctrl}=0.8`$ / 1.0 / 1.8 V | 174 / 614 / 1354 MHz | 138 / 480 / 1044 MHz |
| Power at $`v_{ctrl}=0.8`$ / 1.0 / 1.8 V | 60 / 197 / 464 µW | 61 / 196 / 458 µW |
| $`K_{VCO}`$, 0.9 to 1.1 V | 2233 MHz/V | 1708 MHz/V |
| Spread at 1.0 V over 15 points | 477 to 753 MHz | 385 to 584 MHz |
| Lowest maximum over 15 points | 1078 MHz | 840 MHz |
| RMS period jitter at 1.0 V, limiters and bias | 1.59 ps | not run |

*Table 4.2:* VCO results. Typical corner and 27 °C unless stated. All 15 points cover 200 to 800 MHz

<img src="docs/images/post.png" width="70%" alt="Figure 4.10">

*Figure 4.10:* Tuning curve before and after layout, with the slowest layout corner

The slowest corner reaches 840 MHz, 5 % above the target. The first limiter sizes would have failed here (Figure 4.10). Figure 4.11 shows the full run.

<img src="docs/images/sim_post_a.png" width="49%" alt="Figure 4.11">
<img src="docs/images/sim_post_b.png" width="49%" alt="Figure 4.11">

*Figure 4.11:* Post-layout run of the VCO. Left: DRC, LVS and the typical tuning curve. Right: the layout at 15 corner and temperature points

> **Key idea.** The current of a starved ring is set by the control voltage, and its frequency by the ratio of that current to a few femtofarads. Wires therefore cost speed and almost no power. A layout can pass DRC and LVS and still be too slow.

## 5. Results and lessons

The three circuits share the same models, tools and textbook. This section places their results side by side and records what went wrong.

### 5.1 The textbook against simulation

Table 5.1 collects the comparisons with the analysis of Sedra and Smith. The formulas that rest on charge balance or voltages hold well. The largest errors come from the square-law current at short length.

| Quantity | Hand | Simulated | Reason for the difference |
|---|---|---|---|
| Inverter $`V_M`$ | 0.853 V | 0.893 V | Parameters fitted on a 5 µm device, used for 1 and 3 µm |
| Inverter $`t_{PHL}`$ | 22.4 ps | 33.1 ps | Square law gives 1.5 times the real current |
| Op-amp gain | 78 dB | 75.2 dB | Chart values read at a different drain voltage |
| Op-amp bandwidth | 20 MHz | 18.0 MHz | Second pole and parasitic capacitance |
| VCO frequency at 1.8 V | 1039 MHz | 988 MHz | Limiters leave saturation near the supplies |
| VCO power at 1.0 V | 119 µW | 127.5 µW | Current during switching left out |

*Table 5.1:* Hand analysis and simulation. The reasons for $`V_M`$, the op-amp gain and the VCO frequency are likely causes that were not tested separately

Two textbook assumptions did not carry over. The threshold is not constant, because the pFET threshold falls by 0.34 V between the longest and the shortest device. The rule that removes systematic offset by width ratios \[Sedra, p. 998\] assumes that all transistors behave alike. In this op-amp M4 and M6 have different lengths, so their thresholds differ and the width of M6 was set by simulation.

### 5.2 Mistakes and corrections

Table 5.2 lists the mistakes that changed a result or cost the most time.

| Mistake | Effect and correction |
|---|---|
| Op-amp designed for 20 MHz with no margin | Bandwidth of 18.0 MHz; reference current raised |
| Corners run only at 27 °C | Failure at 125 °C found late; $`C_c`$ reduced and $`R_z`$ added |
| Matching left out of the hand design | Offset of 9.0 mV; input pair and mirror made larger |
| Wrong condition used for the output swing | Target seemed almost met; measured again at half gain, then the target was revised |
| Voltage source missing in the CMRR test | CMRR read exactly 0 dB; source added |
| Older op-amp schematic saved over the new one | Sizes went back to V2; restored |
| M5 placed on top of M8; M7 made with 1 finger instead of 7 | Blocks moved or created again |
| First wiring script for the op-amp | 520 DRC errors; script corrected on a copy |
| Labels of VCO stage 5 beside its pins | Open loop and no oscillation; labels placed again |
| VCO sizes chosen without resistance or wire margin | 778 MHz at the slowest point; limiters widened |
| First VCO floorplan with long wires | Frequency fell to 327 MHz; new floorplan with stacked transistors |

*Table 5.2:* Main mistakes and their corrections

An impossible value usually points to the test and not to the circuit. The CMRR of 0 dB and the ring that did not move at all were both connection errors.

### 5.3 Limits and a second version

The results have clear limits. Wire resistance was not extracted. The jitter was not simulated with the layout, and it leaves out flicker and supply noise. The op-amp uses an ideal reference current that does not change with the corner. Its CMRR, PSRR, slew rate and swing were not checked at the corners of the final version.

A second version would change four things.

- **Op-amp margins.** The worst-case bandwidth passes by 1 %. A design target of 25 MHz at the worst corner would allow for the layout.
- **Bias.** A real bias circuit would replace the ideal reference current and show its variation.
- **VCO gain.** A fixed current plus a smaller controlled one would lower $`K_{VCO}`$. Switched steps could then cover the full range.
- **Wire estimate.** About 2 fF per ring node would be included from the first sizing.

## Conclusion

The effect of layout can be estimated before anything is drawn. The question is how large the wire capacitance is next to the capacitance that sets the speed. The wires cost the inverter 12 % of its delay, the op-amp 4 % of its bandwidth and the ring over 20 % of its frequency. The next natural step is a phase-locked loop around this VCO, which would correct the growing timing error of the free ring. Whether the models describe real silicon remains open until one of these circuits is manufactured and measured.

## References

- **Hajimiri:** A. Hajimiri, S. Limotyrakis and T. H. Lee, “Jitter and Phase Noise in Ring Oscillators,” *IEEE Journal of Solid-State Circuits*, vol. 34, no. 6, pp. 790 to 804, 1999.
- **Jespers:** P. G. A. Jespers and B. Murmann, *Systematic Design of Analog CMOS Circuits Using Pre-Computed Lookup Tables*, Cambridge University Press, 2017. Chapters 1 to 3.
- **McNeill:** J. A. McNeill, *Jitter in Ring Oscillators*, Ph.D. thesis, Boston University, 1994.
- **Pelgrom:** M. J. M. Pelgrom, A. C. J. Duinmaijer and A. P. G. Welbers, “Matching Properties of MOS Transistors,” *IEEE Journal of Solid-State Circuits*, vol. 24, no. 5, pp. 1433 to 1439, 1989.
- **Razavi:** B. Razavi, *Fundamentals of Microelectronics*. Chapter 6, MOS transistors (pp. 292 and 298); Chapter 10, differential pairs (pp. 479 to 486); Chapter 12, stability (pp. 621 to 627); Chapter 13, oscillators (pp. 641 to 648).
- **Sedra:** A. S. Sedra and K. C. Smith, *Microelectronic Circuits*, 7th edition, Oxford University Press, 2014. Section 9.4, offset (p. 640); Section 13.1, two-stage op-amp (pp. 996 to 1015); Sections 14.3 and 14.4, inverter (pp. 1117 to 1138); Section 14.6, power (p. 1151); Section 15.1, velocity saturation (p. 1172); Section 16.4.4, ring oscillator (p. 1274).
- **SkyWater:** SkyWater Technology and Google, *SkyWater SKY130 Process Design Kit*, [skywater-pdk.readthedocs.io](https://skywater-pdk.readthedocs.io).
- **Welch:** P. D. Welch, “The Use of Fast Fourier Transform for the Estimation of Power Spectra,” *IEEE Transactions on Audio and Electroacoustics*, vol. 15, no. 2, pp. 70 to 73, 1967.

## Appendix: files and commands

The public repository [github.com/arpitaggarwal9584/winter_proj_2026](https://github.com/arpitaggarwal9584/winter_proj_2026) holds all schematics, layouts, scripts and results. The tools run in the IIC-OSIC-TOOLS container, with the project folder at `/foss/designs`. Table 5.3 lists the commands that repeat the main results.

| Folder | Command | Result |
|---|---|---|
| `inverter/postlayout` | `ngspice tb_compare.spice` | Delays, schematic and layout |
| `gmid` | `python3 gmid_charts.py` | Design charts and fits |
| `opamp` | `bash run_all.sh` | All schematic tests |
| `opamp/layout` | `bash check_layout.sh` | DRC, LVS and extraction |
| `opamp` | `bash run_postlayout.sh` | Schematic against layout |
| `vco` | `bash run_corners_vco.sh` | Tuning curves at 15 points |
| `vco` | `bash run_jitter_vco.sh` | Jitter and spectrum |
| `vco/layout` | `bash check_layout.sh vco_core` | DRC, LVS and extraction |
| `vco/layout` | `bash run_postlayout_vco.sh` | Tuning curve of the layout |

*Table 5.3:* Commands that repeat the results
