# The project in one document

This document follows three SKY130 circuits from the first calculation to the final layout. It gives the design steps, the main results and the mistakes. The [README](README.md) has the final numbers at a glance, and each folder has a results page with the details.

- [1. CMOS inverter](#1-cmos-inverter)
- [2. Transistor charts](#2-transistor-charts)
- [3. Two-stage op-amp](#3-two-stage-op-amp)
- [4. Ring VCO](#4-ring-vco)
- [5. What went wrong](#5-what-went-wrong)
- [6. Limits and next steps](#6-limits-and-next-steps)
- [References](#references)

Every circuit passed through the same steps. The schematic is drawn in xschem and simulated in ngspice. The layout is drawn in Magic. A design rule check (DRC) tests its shapes, and a layout-versus-schematic check (LVS) tests its connections. The capacitance of the wires is then extracted, and the circuit is simulated again. All results are simulations, because no chip was made.

Sizes are written as width / length in micrometres. The supply $`V_{DD}`$ is 1.8 V. "Corners" are models of fast and slow transistors at the edge of what the factory may deliver. The 15 test points are five corners at −40, 27 and 125 °C.

## 1. CMOS inverter

The inverter has two transistors, so problems with the tools are easy to find. It also tests the textbook formulas on a short transistor.

### Sizing

An nFET pulls the output down and a pFET pulls it up. Electrons move faster than holes, so the pFET must be wider \[Sedra, p. 1118\]. With a pFET width of 2 µm, the output rose 1.64 times more slowly than it fell. A width of 3 µm brought this ratio to 1.13. The switching voltage moved from 0.872 to 0.893 V, close to half the supply.

<img src="docs/images/vtc.png" width="60%" alt="Inverter output against input for two pFET widths">

*Output against input for the two pFET widths*

### Hand calculation against simulation

The textbook describes a transistor with the square law:

$$I_D=\tfrac12 k'\frac WL (V_{GS}-V_t)^2$$

The factor $`k'`$ describes how much current the process gives, and $`V_t`$ is the threshold voltage. Both were fitted to simulated data at a length of 0.15 µm.

| Quantity (3 µm pFET) | By hand | Simulated |
|---|---|---|
| Switching voltage | 0.853 V | 0.893 V |
| Noise margins, low / high | 0.825 / 0.825 V | 0.765 / 0.781 V |
| Delay of the falling output | 22.4 ps | 33.1 ps |
| Delay of the rising output | 24.7 ps | 29.0 ps |

The voltages agree within about 8 %, but the falling delay comes out a third too short. The cause is the current. At full gate voltage the square law gives 643 µA per micrometre of nFET width, and the simulation gives 431 µA. In a short transistor the carriers reach a maximum speed, called velocity saturation \[Sedra, p. 1172\].

### Layout

The layout is 12 % slower than the schematic. The average delay rises from 39.5 to 44.3 ps, because the wires add about 1.4 fF between the output and the supplies.

Details: [inverter/results.md](inverter/results.md)

## 2. Transistor charts

The inverter showed that one $`k'`$ and one $`V_t`$ cannot describe a short transistor. Charts from simulation replace them.

### The gm/ID method

The transconductance $`g_m`$ is the change in drain current per volt at the gate. The ratio $`g_m/I_D`$ states how much transconductance a transistor gives for its current. This ratio is the main design choice of the method \[Jespers\]. A low value (about 5 S/A) gives a small, fast transistor that uses more current. A high value (above 20 S/A) saves current but gives a wide, slow transistor.

Both transistor types were swept at four lengths. For each value of $`g_m/I_D`$ the charts give three quantities:

- the current per micrometre of width, which sets the width
- the intrinsic gain $`g_m/g_{ds}`$, the highest gain one transistor can give
- the transit frequency $`f_T`$, which measures speed

<img src="docs/images/gmid.png" width="85%" alt="gm/ID design charts">

*Design charts of the SKY130 transistors, typical models, 27 °C*

### What the charts show

- **Length trades speed for gain.** At 15 S/A, stretching the nFET from 0.15 to 2 µm raises its gain from 22 to 202. Its transit frequency falls from 28 to 0.21 GHz.
- **The nFET is stronger.** At a length of 1 µm it carries 3.3 to 3.8 times the current of an equally wide pFET.
- **The long pFET has more gain.** At 1 µm and 10 S/A its gain is 365, against 158 for the nFET.
- **The square law fails at short length.** From 2 to 0.15 µm, the fitted $`k'`$ of the nFET falls from 219 to 125 µA/V².

Details: [gmid/results.md](gmid/results.md)

## 3. Two-stage op-amp

The charts now give the first sizes of an amplifier. The op-amp needs a gain of 70 dB, a factor of about 3200. One stage gives only about 130, so the design uses two.

<img src="docs/images/opamp.png" width="80%" alt="Op-amp schematic">

*The op-amp. M9 to M12 are dummies for the layout*

M1 and M2 compare the two inputs. The mirror M3, M4 combines their currents at node X. M6 amplifies the voltage at X and drives the output. M5, M7 and M8 set the currents. The capacitor $`C_c`$ and the resistor $`R_z`$ keep the op-amp stable when its output is fed back to its input.

### First design by hand

1. $`C_c=0.7`$ pF. A common rule asks for at least 0.22 times the 2 pF load, which is 0.44 pF.
2. The bandwidth is $`g_{m1}/(2\pi C_c)`$ \[Sedra, p. 1003\]. A bandwidth of 20 MHz needs $`g_{m1}=88`$ µS.
3. At 15 S/A and a length of 1 µm, M1 carries 6 µA and is 4 µm wide.
4. M6 gets ten times the transconductance of M1, so that its own delay does not spoil the stability. At 10 S/A it carries 88 µA.

The hand design predicted a gain of 78 dB, a bandwidth of 20 MHz and a phase margin of 68°. The first simulation gave 75.2 dB, 18.0 MHz and 64.5°. The formulas were close, but the design had no margin for the parasitic capacitance it ignored.

### Six versions

Each version corrected a failure that the one before it had exposed.

| Version | Change | Reason |
|---|---|---|
| V1 | First simulation of the hand design | Bandwidth was 18.0 MHz |
| V2 | Reference current raised from 12 to 15 µA | Bandwidth too low |
| V3 | $`C_c`$ reduced, $`R_z`$ added | Bandwidth failed at 125 °C |
| V4 | M1 to M4 made wider | CMRR was 61.5 dB, below 70 dB |
| V5 | M1 to M4 made much larger | Random offset was 9.0 mV, above 5 mV |
| V6 | Transistors divided into fingers, M6 reduced, real $`C_c`$ and $`R_z`$ used | Needed for the layout |

**Temperature** slows the carriers, so the bandwidth falls in heat. A smaller $`C_c`$ recovers the bandwidth, and $`R_z`$ recovers the phase margin.

**CMRR** states how well the op-amp ignores a voltage that is equal at both inputs. It is high only when the two sides of the mirror see the same voltage. The sizes were changed until they did.

**Random offset** exists because two transistors drawn alike never come out identical. The difference shrinks as their area grows \[Pelgrom\]. The larger transistors of V5 cut the offset to 4.4 mV in 200 random runs.

**Output swing** missed its first target of 0.2 to 1.6 V. M6 and M7 need about 0.2 V each to work, and wider transistors helped by only about 0.06 V. The target was therefore changed to 0.35 to 1.45 V. The circuit itself was not improved here.

<img src="docs/images/step_swing.png" width="85%" alt="Step response, and gain against output voltage">

*Response to a 0.4 V step, and gain against output voltage. The swing ends where the gain has halved*

### Final sizes

| Device | First design | Final design |
|---|---|---|
| M1, M2, input pair | 4 / 1 | 24 / 1 |
| M3, M4, mirror | 5 / 1 | 11 / 1.5 |
| M5, M8, tail and bias | 2.7 / 1 | 2.7 / 1 |
| M6, second stage | 39 / 0.5 | 33 / 0.5 |
| M7, second-stage current | 19.5 / 1 | 18.9 / 1 |
| $`C_c`$ | 0.7 pF | 0.8 pF |
| $`R_z`$ | none | 0.69 × 5 µm strip |

### Layout and results

Matching decides the floorplan. The fingers of M1 and M2 alternate around a common centre, so a gradual change across the chip affects both equally. Dummy fingers at the ends give every working finger the same surroundings.

<img src="docs/images/oplay.png" width="80%" alt="Op-amp layout">

*Layout of the op-amp. The capacitor takes up the most area*

The layout passes DRC and LVS. It keeps the gain at 74.6 dB and loses 4 % of the bandwidth, which falls from 26.0 to 24.9 MHz. The wires add 39 fF across $`C_c`$, about 5 % of its value. The op-amp uses 244 µW. With a 1.8 V supply, the gain, bandwidth and phase margin meet their targets at all 15 points. The tightest margins are 0.6 dB of gain and 0.2 MHz of bandwidth.

<img src="docs/images/bode.png" width="70%" alt="Gain and phase of the op-amp">

*Gain and phase of the op-amp. The bandwidth is where the gain crosses 0 dB, and the phase margin is the distance to −180° there*

Details: [opamp/results.md](opamp/results.md)

## 4. Ring VCO

A large capacitor sets the speed of the op-amp, so its wires matter little. A ring oscillator has no such capacitor. The target for this voltage-controlled oscillator (VCO) is a range of 200 to 800 MHz.

### How it works

An odd number of inverters in a loop has no stable state, so it oscillates. Five plain SKY130 inverters run at 3.78 GHz, which is too fast and cannot be tuned. Two extra transistors in each stage therefore limit its current.

<img src="docs/images/stage.png" width="25%" alt="One stage of the VCO">

*One stage. M1 and M4 limit the current of the inverter M2, M3*

The control voltage sets the limited current $`I`$. This current must charge the capacitance $`C`$ of each node. For $`N`$ stages the frequency is

$$f=\frac{I}{N C V_{DD}}$$

This form follows from the ring formula \[Sedra, p. 1274\] with a constant charging current. One simulation at 1.0 V gives $`C`$ of about 8 fF. With this value, the formula stays within about 6 % of the simulation at 0.8 and 1.8 V.

### Tuning range

The first limiters were too narrow. At the slowest point the ring reached only 778 MHz. Limiters 1.5 times wider raised this to 1078 MHz. The price is a steeper tuning curve, so noise on the control voltage moves the frequency more.

<img src="docs/images/tuning.png" width="70%" alt="Tuning curves at 15 points">

*Tuning curves of the schematic at the 15 corner and temperature points*

### Jitter

Jitter is the random variation of the period. The simulator adds no transistor noise by itself, so random current sources of the right strength were added. With the noise of the limiters and the bias, the period varies by 1.59 ps rms, or 0.10 %. An upper limit with the noise of all transistors is 3.11 ps. Flicker noise and supply noise are not included.

<img src="docs/images/jitter.png" width="85%" alt="Spread of the period, error over many periods, and spectrum">

*Spread of the period, error over many periods, and spectrum. This is a repeat run with new random noise, so its values (1.60 and 3.09 ps) differ slightly from the text*

### Layout and results

The first floorplan needed long wires between the stages. It passed DRC and LVS, but the frequency fell from 614 to 327 MHz. The second floorplan stacks the four transistors of each stage, so the wires are only 1 to 2 µm long.

<img src="docs/images/vcolay.png" width="60%" alt="VCO layout">

*Layout of the VCO*

The final layout runs at 480 MHz at a control voltage of 1.0 V. That is 22 % slower than the schematic, while the power hardly changes (197 to 196 µW). The formula explains both facts. The wires add about 2 fF to each node but do not change the current. The slowest point still reaches 840 MHz, so the target range is covered at all 15 points with a 1.8 V supply.

<img src="docs/images/post.png" width="65%" alt="Tuning curve before and after layout">

*Tuning curve before and after layout, with the slowest layout corner*

Details: [vco/results.md](vco/results.md)

## 5. What went wrong

| Mistake | Effect | Correction |
|---|---|---|
| Op-amp designed for 20 MHz with no margin | Bandwidth of 18.0 MHz | Reference current raised |
| Corners first run only at 27 °C | Failure at 125 °C found late | $`C_c`$ reduced, $`R_z`$ added |
| Matching left out of the hand design | Offset of 9.0 mV | Input pair and mirror enlarged |
| Voltage source missing in the CMRR test | CMRR read exactly 0 dB | Source added |
| Labels of VCO stage 5 placed beside its pins | Open loop, no oscillation | Labels placed again |
| VCO sized without resistance or wire margin | 778 MHz at the slowest point | Limiters widened |
| First VCO floorplan with long wires | Frequency fell to 327 MHz | New floorplan |

An impossible value, such as a CMRR of 0 dB, usually points to the test and not to the circuit. DRC and LVS do not measure speed, so a layout can pass both and still be too slow.

More: [op-amp mistakes](opamp/design_history.md) and [VCO mistakes](vco/design_history.md)

## 6. Limits and next steps

- Both main circuits also work at 1.98 V, but not at 1.62 V. There the op-amp's worst gain falls to 23.6 dB, and the VCO covers its range at only 8 of 15 points.
- Wire resistance was not extracted.
- The op-amp uses an ideal reference current. A real bias circuit would vary with the corner.
- The op-amp's CMRR, PSRR, slew rate and swing were not checked at the corners of the final version.
- Jitter was simulated on the schematic only.

A second op-amp would aim for 25 MHz at the worst corner, to leave room for the layout. A second VCO would include about 2 fF of wire per node from the first sizing. A phase-locked loop around the VCO is the natural next circuit, because a free ring cannot correct its own timing errors.

## References

- **Jespers:** P. G. A. Jespers and B. Murmann, *Systematic Design of Analog CMOS Circuits Using Pre-Computed Lookup Tables*, Cambridge University Press, 2017.
- **Pelgrom:** M. J. M. Pelgrom, A. C. J. Duinmaijer and A. P. G. Welbers, "Matching Properties of MOS Transistors," *IEEE Journal of Solid-State Circuits*, vol. 24, no. 5, pp. 1433 to 1439, 1989.
- **Sedra:** A. S. Sedra and K. C. Smith, *Microelectronic Circuits*, 7th edition, Oxford University Press, 2014.
- **SKY130:** SkyWater Technology and Google, [SKY130 Process Design Kit](https://skywater-pdk.readthedocs.io).
