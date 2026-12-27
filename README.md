# SKY130 analog design: inverter, two-stage op-amp and ring VCO

Three analog circuits designed in the open SkyWater 130 nm process (SKY130), each taken from schematic to a checked layout with free tools. All results come from simulation. No chip was made. The full report is [a PDF of 29 pages](docs/SKY130_Analog_Design.pdf).

## Why I did this project

I am a second-year student with a strong interest in analog circuits and electronics. I wanted to go beyond the textbook, experiment, and see how circuits behave in practice. This was almost my first time simulating circuits in different software tools, and it is my first project at this level.

## Results

![Layouts of the three circuits, not to the same scale](docs/images/layouts.png)

The layout columns include the capacitance of the drawn wires. "Worst case" is the worst of 15 points: five process corners, each at -40, 27 and 125 C, with a 1.8 V supply.

**Two-stage op-amp** (1.8 V supply, 2 pF load)

| Quantity | Target | Layout, typical | Layout, worst case |
|---|---|---|---|
| DC gain | >= 70 dB | 74.6 dB | 70.6 dB |
| Unity-gain bandwidth | >= 20 MHz | 24.9 MHz | 20.2 MHz |
| Phase margin | >= 60 deg | 66.2 deg | 65.3 deg |
| Slew rate, rising / falling | >= 10 V/us | 14.7 / 16.3 V/us | not run |
| CMRR / PSRR | >= 70 / 60 dB | 81.6 / 72.0 dB | not run |
| Output swing | 0.2 to 1.6 V | 0.33 to 1.48 V, missed | not run |
| Offset, 3 sigma (schematic) | <= 5 mV | 4.4 mV | not run |
| Power | <= 500 uW | 244 uW | 246 uW |
| Input range as a buffer | | 0.75 to 1.10 V | not run |
| Settling to 1 % after a 0.4 V step, rising / falling | | 35 / 40 ns | not run |
| Layout size | | 52 x 39 um | |

All targets are met except the output swing. Its target was later revised to 0.35 to 1.45 V.

<img src="docs/images/bode.png" width="620" alt="Gain and phase of the op-amp with bandwidth and phase margin marked">

**Ring VCO** (1.8 V supply, 10 fF load)

| Quantity | Target | Layout, typical | Layout, worst case |
|---|---|---|---|
| Highest frequency | >= 800 MHz | 1044 MHz | 840 MHz |
| Frequency at 1.0 V control | | 480 MHz | 385 to 584 MHz (full spread) |
| Power at 1.0 V control | | 196 uW | |
| Gain K_VCO, 0.9 to 1.1 V | | 1708 MHz/V | |
| RMS period jitter at 1.0 V (schematic) | | 1.59 ps | |
| Layout size | | 12.1 x 15.1 um | |

The full range of 200 to 800 MHz is covered at all 15 points with a 1.8 V supply.

**CMOS inverter** (1.8 V supply, 10 fF load)

| Quantity | Schematic | Layout |
|---|---|---|
| Switching voltage | 0.893 V | not run |
| Average delay | 39.5 ps | 44.3 ps |
| Layout size | | 2.1 x 9.6 um |

**Supply voltage** (layouts, worst of the 15 points at each supply)

| Supply | Op-amp gain | Op-amp bandwidth | VCO points that cover 200 to 800 MHz |
|---|---|---|---|
| 1.62 V | 23.6 dB, fails | 5.5 MHz, fails | 8 of 15 |
| 1.80 V | 70.6 dB | 20.2 MHz | 15 of 15 |
| 1.98 V | 75.8 dB | 20.3 MHz | 15 of 15 |

Both circuits accept a supply 10 % above 1.8 V, but not 10 % below it. The op-amp was tested with an input of 1.0 V. An input of 0.8 V brings its worst gain at 1.62 V up to 68.8 dB, still just below the target.

**Layout checks.** All three layouts have no design rule errors (DRC), and each one matches its schematic (LVS). The reports are in [inverter/lvs](inverter/lvs), [opamp/layout/checks](opamp/layout/checks) and [vco/layout/checks](vco/layout/checks).

## Main design choices

- **Sizes from gm/ID charts.** At the shortest length, the textbook square law predicts about 1.5 times the simulated current. The first op-amp sizes therefore came from simulated charts.
- **Two op-amp stages.** A gain of 70 dB is a factor of about 3200. The first stage gives about 130 by hand calculation, so a second stage is needed.
- **nFET input pair.** At L = 1 um, an nFET carries 3.3 to 3.8 times the current of an equally wide pFET, so it is faster.
- **Large input transistors.** Random differences between transistors shrink as their area grows. Enlarging the input pair and its mirror cut the offset from 9.0 to 4.4 mV.
- **Current-limited ring stages.** Five plain inverters in a ring run at 3.78 GHz. Two extra transistors in each stage limit the current. They slow the ring to the target range and let a control voltage tune it.
- **Stacked ring layout.** The first floorplan had long wires and ran at only 327 MHz. Stacking the transistors shortened the wires and gave 480 MHz.

## What the layouts taught

- **Layout is part of the design.** The first ring layout passed DRC and LVS and was still far too slow. Those checks say that a layout is legal and correctly connected. Only a simulation with the wires included says whether it works.
- **Small, fast circuits suffer most from wires.** A large capacitor sets the op-amp's speed, so the wires hardly matter there. A ring node is so small that its wires become a real part of the load. The ring needs a careful layout far more than the op-amp does.
- **Placement matters more than wiring.** The slow ring was fixed by placing its transistors closer together. Once the blocks are far apart, no neat wiring can make up for it.
- **Drawing a transistor can change the circuit.** Splitting the wide op-amp transistors into fingers upset the balance of the first stage, and one device had to be resized. Finger widths should be chosen before the final sizing.
- **Margin has to be planned before layout.** The op-amp meets its targets after layout, but at the worst corner it only just does. A next version should aim well above the target from the start.

The measured changes are in the results pages of the [inverter](inverter/results.md), the [op-amp](opamp/results.md) and the [VCO](vco/results.md).

## Where to find things

| Folder | Contents | Details |
|---|---|---|
| `inverter/` | Schematic, layout, comparison with hand analysis | [results](inverter/results.md) |
| `gmid/` | Transistor sweeps and design charts | [results](gmid/results.md) |
| `opamp/` | Schematic, test benches, layout, scripts | [results](opamp/results.md), [hand sizing](opamp/hand_sizing.md), [mistakes and fixes](opamp/design_history.md) |
| `vco/` | Schematic, test benches, layout, scripts | [results](vco/results.md), [mistakes and fixes](vco/design_history.md) |
| `setup/` | Container settings that select SKY130 | |

[PROJECT.md](PROJECT.md) is a short version of the report that can be read on GitHub.

## Run it

The tools are xschem (schematics), ngspice (simulation), Magic (layout) and Netgen (LVS). All of them run in the [IIC-OSIC-TOOLS](https://github.com/iic-jku/IIC-OSIC-TOOLS) container.

1. Start the container with this repository mounted as `/foss/designs`.
2. Copy `setup/designinit` to `/foss/designs/.designinit` and restart the container. This selects SKY130.
3. Run a command from its folder:

| Folder | Command | Result |
|---|---|---|
| `inverter/postlayout` | `ngspice tb_compare.spice` | Delays of schematic and layout |
| `gmid` | `python3 gmid_charts.py` | Design charts |
| `opamp` | `bash run_all.sh` | All schematic tests |
| `opamp/layout` | `bash check_layout.sh` | DRC, LVS and wire capacitance |
| `opamp` | `bash run_postlayout.sh` | Schematic against layout |
| `opamp` | `bash run_supply.sh` | Operating point, input range and supply test |
| `vco` | `bash run_corners_vco.sh` | Tuning curves at 15 points |
| `vco` | `bash run_jitter_vco.sh` | Jitter |
| `vco/layout` | `bash check_layout.sh vco_core` | DRC, LVS and wire capacitance |
| `vco/layout` | `bash run_postlayout_vco.sh` | Tuning curve of the layout |
| `vco/layout` | `bash run_supply_vco.sh` | Supply test |

## Limits

- Neither the op-amp nor the VCO meets its targets at all points with a 1.62 V supply.
- Wire resistance is not included.
- The op-amp uses an ideal reference current that does not change with the corner.
- At 1.8 V, its worst-case gain and bandwidth pass by only 0.6 dB and 0.2 MHz.
- Jitter was simulated on the schematic, without flicker or supply noise.

AI tools were used to speed up parts of the design, the scripts and the writing.
