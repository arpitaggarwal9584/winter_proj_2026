# Op-amp: what went wrong and how it was corrected

Each entry gives the problem, its cause, the correction and the measured effect. All simulated values are at the tt corner and 27 C unless stated.

## 1. How the design changed

| Version | Change | Reason | Gain (dB) | UGB (MHz) | PM (deg) | CMRR (dB) | PSRR (dB) |
|---|---|---|---|---|---|---|---|
| Hand design | Iref 12 uA, Cc 0.7 pF | predicted values | 78 | 20 | 68 | - | - |
| V1 | first simulation | | 75.2 | 18.0 | 64.5 | not run | not run |
| V2 | Iref 12 to 15 uA | UGB below 20 MHz | 74.0 | 20.7 | 64.1 | not run | not run |
| V3 | Cc 0.7 to 0.55 pF, Rz 1.5 kohm added | UGB fails at 125 C | 74.0 | 25.7 | 66.3 | 61.5 | 76.2 |
| V4 | M1, M2 W 4 to 6; M3, M4 W 5 to 6; Cc 0.6 pF; Rz 2 kohm | CMRR below 70 dB | 75.5 | 27.3 | 67.5 | 71.7 | 73.2 |
| V5 | M1, M2 to 24/1; M3, M4 to 11/1.5; Cc 0.8 pF; Rz 2.5 kohm | random offset above 5 mV | 76.2 | 26.7 | 65.6 | 76.0 | 76.8 |
| V6 | fingers for layout; M6 W 39 to 33; M7 W 19.5 to 18.9; real Cc (20 x 20 um) and Rz (0.69 x 5 um); 4 dummies | splitting M1 to M4 into fingers lowered CMRR | 74.5 | 26.0 | 65.8 | 83.2 | 71.4 |

## 2. Design problems

**UGB came out at 18.0 MHz instead of 20 MHz.**
Cause: the hand design aimed at exactly 20 MHz with no margin. gm1 was 85.8 uS instead of 88 uS, the second pole lowered the crossing further, and parasitic capacitance took the rest.
Correction: Iref raised to 15 uA. UGB became 20.7 MHz.
Lesson: design for more than the spec, because every parasitic effect reduces the result.

**The five corners passed, but only at 27 C.**
Cause: the specification asks for -40 to 125 C and the temperature sweep was left out at first. Mobility falls with temperature, so gm1 and UGB fall too. In the check simulation, with models that differ slightly from the project's, UGB was about 17 to 18 MHz at 125 C.
Correction: Cc reduced to raise UGB, and a nulling resistor added to recover the phase margin. At 125 C the UGB became 21.9 MHz with 66.1 deg of phase margin.
Lesson: a passing corner table is incomplete without temperature.

**Output swing misses the target.**
The first reading used a gain of 1000 as the limit and gave 0.226 to 1.557 V. The specification defines the limit as gain within 6 dB of its DC value, which gives about 0.32 to 1.47 V against a target of 0.2 to 1.6 V.
Cause: M6 and M7 need about 0.2 V each to stay in saturation, and their output resistance falls before that point.
Correction: none by sizing. In the check simulation, doubling the widths of M3 to M8 gave only 0.29 to 1.51 V. The target was therefore revised to 0.35 to 1.45 V on 22 December.
Lesson: check the measurement condition in the specification before running the test.

**CMRR was 61.5 dB instead of 70 dB.**
First idea, rejected: raise the input common-mode voltage to 1.05 V. The check simulation showed CMRR staying near 61 dB. A longer tail transistor did not help either.
Correction: wider M1 to M4. CMRR became 71.7 dB.
Limit: part of the improvement comes from two small errors cancelling. In the check simulation CMRR falls to about 62 dB in some corners, and random mismatch will change it further.

**Random offset exceeds the limit (V4 sizes).**
200 Monte Carlo runs gave a 3-sigma offset of 9.0 mV against a limit of 5 mV. CMRR stayed above 70 dB in 138 of the 200 runs.
Cause: two transistors drawn alike never come out identical, and small transistors differ more. M1 to M4 were sized for gain and speed, and mismatch was not considered.
Correction (V5): M1, M2 at 24/1; M3, M4 at 11/1.5; Cc 0.8 pF; Rz 2.5 kohm. The 3-sigma offset is 4.4 mV, with CMRR above 70 dB in 185 of 200 runs. Gain, UGB and PM pass at all 15 corner and temperature points (worst UGB 21.7 MHz, worst PM 64.7 deg).
Cost: more area, and a slew rate of about 16 V/us instead of 21.6 V/us.
Lesson: matching sets a minimum transistor area, so it belongs in the hand design.

**Splitting the transistors into fingers changed the circuit.**
A 24 um wide transistor is drawn as four 6 um fingers. SKY130 narrow fingers do not behave exactly like one wide device, so node X moved from 0.620 V to 0.635 V while A moved to 0.630 V. CMRR fell from 76.0 to 70.7 dB, and to 69.1 dB once M7 was drawn as 7 fingers of 2.7 um.
Correction (V6): M6 reduced from 39 to 33 um, which brings X back to 0.622 V. Cc and Rz were replaced by real SKY130 devices at the same time.
Result: CMRR 83.2 dB; 199 of 200 Monte Carlo runs are above 70 dB; 3-sigma offset 4.4 mV; all 15 corner and temperature points pass (worst gain 71.1 dB, UGB 21.1 MHz, PM 65.1 deg).
Cost: typical gain is 1.6 dB lower, and the worst-case gain has only 1.1 dB of margin.
Lesson: decide the finger widths before the final sizing, not after.

**The input range is narrower than the hand estimate.**
The hand design used VGS1 = 0.68 V, read from a sweep with the source at ground. In the op-amp the source of M1 sits about 0.25 V above its body, so the body effect raises VGS1 to about 0.75 V. The lower input limit moves from about 0.88 V to about 0.96 V.

## 3. Wrong predictions that the simulation corrected

| Prediction | Result | Reason |
|---|---|---|
| UGB would fail in the ss corner | 20.5 MHz, only 1 % lower than tt | Iref fixes the current, so gm changes little |
| M6 would carry about 108 uA (V1) | 95.3 uA | scaling a W = 5 um sweep to W = 39 um is not exact |
| sf means slow nFET and fast pFET | the opposite in SKY130 | SKY130 names the pFET first; the node voltages and the model files both show it |

## 4. Schematic and test bench mistakes

| Mistake | Symptom | Correction |
|---|---|---|
| GND pin placed on the bias wire | bias shorted to ground, sources of M5, M7, M8 open | pin moved, sources labelled GND |
| M8 drain not joined to its gate | no bias current would flow | diode wire added |
| Two names (bias and iref) on one net | "Net shorted", then "unknown subckt" in ngspice | bias label removed |
| Labels off the grid | op-amp output named net1 instead of vout | labels deleted and placed again |
| VDD source upside down | supply of -1.8 V | source rotated |
| V3 missing in the CMRR bench | CMRR read exactly 0 dB | source added under Cf |
| Older schematic saved over the new one | sizes back to V2 | restored; old file kept as a backup |

Lesson: an impossible value, such as a CMRR of exactly 0 dB, points to the test bench and not to the circuit.

## 5. Layout mistakes and corrections

| Mistake | Made by | Correction |
|---|---|---|
| M5 placed on top of M8 | Arpit | block selected and moved |
| M7 first created with 1 finger instead of 7 | Arpit | deleted and created again |
| Resistor type 0p35 chosen instead of 0p69 | Arpit | type corrected before placing |
| Layout saved with only part of the blocks in the file | Arpit | all blocks placed, then saved again |
| vinp bar drawn 0.08 um too high, so its vias would stick out under it (DRC error) | Arpit | a second, lower box painted over it |
| First wiring script gave 520 DRC errors: metal 1 too close, via pads missing | Claude | script corrected to 0 errors on a copy |
| Meaning of the numbers in Magic's top bar explained wrongly | Claude | they give the pointer position and its distance from the box corner |

Lesson: save after every net, and run DRC after every block instead of at the end.

## 6. Who did what

Claude is an AI assistant. It was used throughout this project, and this table records its part.

| Work | Done by |
|---|---|
| Hand sizing of the first design from the gm/ID charts | Arpit, with guidance from Claude |
| Drawing the op-amp schematic and the test benches | Arpit, with checks by Claude |
| Running the simulations and reporting the results | Arpit |
| Finding that nodes A and X must sit at the same voltage for a high CMRR | Claude |
| Choosing the V3 to V6 sizes, by trying many sizes in a separate check simulation | Claude |
| Finding the offset failure with a Monte Carlo test, and its correction | Claude; Arpit's own run confirmed it |
| Entering the V4 to V6 sizes in the schematic, and writing the run_*.sh scripts | Claude |
| Creating and placing the layout blocks | Arpit, from sizes, finger counts and positions given by Claude |
| Common-centroid order, dummies and floorplan | Claude |
| Wiring the final layout | Arpit, by typed commands, with coordinates and checks by Claude. A first version was wired by Claude's script (finish_wiring.tcl); Arpit undid it and drew the wiring again on 26 Dec |
| Running DRC and LVS on the final layout | Arpit, with a script by Claude |
| Simulating the layout and comparing it with the schematic | Claude |
