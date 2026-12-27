# Winter Analog Sprint 2026: SKY130 analog IC design

A 20-day winter project (12 to 31 December 2026) in analog IC design, using only open-source tools and the SkyWater 130 nm process (SKY130). The sprint builds up from a CMOS inverter to a two-stage op-amp and a current-starved ring VCO, each taken from schematic to clean layout.

Each result is compared with the hand analysis from Sedra and Smith, *Microelectronic Circuits* (7th edition), to show where the textbook model holds and where a real short-channel process differs.

**The whole project in one document: [PROJECT.md](PROJECT.md).** It covers the theory, the designs, the results and the lessons.

AI tools were used to speed up parts of the design, the scripts and the writing.

## Tools

| Tool | Use |
|---|---|
| [IIC-OSIC-TOOLS](https://github.com/iic-jku/IIC-OSIC-TOOLS) (Docker) | All tools in one container |
| xschem | Schematic entry |
| ngspice | Simulation |
| Magic | Layout and DRC |
| Netgen | LVS (layout versus schematic) |
| SKY130A PDK | Process models, symbols and design rules |

## Plan

| Days | Work | Status |
|---|---|---|
| 1-2 | Toolchain; CMOS inverter schematic, simulation and layout | Done: DRC clean, LVS match, post-layout simulated |
| 3-4 | gm/ID characterisation of SKY130 transistors | Done: sweeps, design charts, square-law comparison |
| 5-9 | Two-stage Miller-compensated op-amp design | Done: gain, bandwidth and phase margin meet their targets at all 15 corner and temperature points; output swing target revised |
| 10-13 | Op-amp layout, DRC, LVS, post-layout simulation | Done: DRC clean, LVS match, post-layout simulated |
| 14-18 | Current-starved ring VCO, schematic to layout | Done: covers 200 to 800 MHz in the layout at all 15 corner and temperature points; DRC clean, LVS match |
| 19-20 | Write-up | In progress |

## Repository layout

```
inverter/
  schematic/   inverter.sch (test bench with simulation commands),
               inverter_core.sch (transistors and pins only, for LVS)
  layout/      Magic layout (inverter.mag), LVS netlist (inverter.spice)
               and parasitic netlist (inverter_pex.spice)
  lvs/         Schematic netlist and Netgen report
  postlayout/  Test bench comparing schematic and layout (tb_compare.spice)
  results/     Plots and ngspice measurements
  results.md   Results table and analysis
gmid/
  schematic/   gmid_sweep.sch (V_GS sweeps of both devices at four lengths)
  data/        ngspice sweep data (v_gs, id, gm, gds, cgg, vth)
  charts/      Design charts and fitted Sedra parameters
  gmid_charts.py  Draws the charts from the data
  results.md   Results and comparison with the square-law model
opamp/
  opamp_core.sch, .sym   The op-amp
  tb_opamp_*.sch         Test benches: AC, CMRR and PSRR, output swing, step response
  run_*.sh               Scripts that run the tests, corners, noise, Monte Carlo
                         and the schematic-layout comparison
  layout/                Magic layout, DRC and LVS script, extracted netlist
  results/               Numbers and pictures
  results.md             Results table and analysis
  hand_sizing.md         First design from the gm/ID charts
  design_history.md      Changes, mistakes and corrections
vco/
  vco_stage.sch, .sym    One stage: an inverter between two current limiters
  vco_core.sch, .sym     Five stages, bias pair and output buffer
  tb_vco*.sch            Test benches: oscillation, tuning curve
  run_*.sh               Scripts for the corners and the jitter
  layout/                Magic layout, DRC and LVS script, extracted netlist,
                         post-layout tuning curve
  results/               Numbers and pictures
  results.md             Results table and analysis
  design_history.md      Mistakes and corrections
setup/
  designinit   Container settings that select the SKY130A PDK
PROJECT.md     The whole project in one document (pictures in docs/images/)
log.md         Daily log: what was done, what broke, next task
```

## Inverter: key results so far

SKY130 1.8 V devices, L = 0.15 um, W_n = 1 um, 10 fF load, typical corner, 27 C.

| Quantity | W_p = 2 um | W_p = 3 um |
|---|---|---|
| Switching threshold V_M | 0.872 V | 0.893 V |
| Noise margins NM_L / NM_H | 0.741 / 0.811 V | 0.765 / 0.781 V |
| Average propagation delay t_P | 46.0 ps | 41.3 ps |
| Rise time / fall time | 78.5 / 47.8 ps | 55.8 / 49.3 ps |

Widening the pFET from 2 um to 3 um balances its strength against the nFET: V_M moves to within 7 mV of VDD/2, and the rise time comes close to the fall time. The W_p = 3 um inverter was then laid out in Magic. It is DRC clean and passes LVS ("Circuits match uniquely"). With the extracted wiring capacitance, it is about 12 % slower than the schematic: t_P rises from 39.5 ps to 44.3 ps.

Full analysis in [inverter/results.md](inverter/results.md).

## gm/ID characterisation: key results

Sweeps of SKY130 nFET and pFET (W = 5 um, L = 0.15 to 2 um, |V_DS| = 0.9 V) give design charts of current density, intrinsic gain and f_T against g_m/I_D. Fitting the square law to the same data gives the Sedra parameters:

| Parameter | L = 2 um | L = 0.15 um |
|---|---|---|
| k'n / k'p (uA/V^2) | 219 / 62 | 125 / 40 |
| V_tn / abs(V_tp), model (V) | 0.55 / 1.04 | 0.71 / 0.70 |

The ratio k'n/k'p is 3.5 at L = 2 um and 3.1 at L = 0.15 um. The Day 1 inverter, also at 0.15 um, gave about 3.3. At minimum length, k' falls by about 40 % and V_t shifts (up for the nFET, down for the pFET), so the textbook model with one fixed k' and V_t does not hold across lengths.

Full analysis in [gmid/results.md](gmid/results.md).

## Two-stage op-amp: key results

![Op-amp layout](opamp/results/layout_view.png)

Typical corner, 27 C, 1.8 V supply, 2 pF load.

| Quantity | Target | Schematic | Layout |
|---|---|---|---|
| DC gain | >= 70 dB | 74.5 dB | 74.6 dB |
| Unity-gain bandwidth | >= 20 MHz | 26.0 MHz | 24.9 MHz |
| Phase margin | >= 60 deg | 65.8 deg | 66.2 deg |
| Slew rate, rising / falling | >= 10 V/us | 15.4 / 17.1 V/us | 14.7 / 16.3 V/us |
| CMRR / PSRR | >= 70 / 60 dB | 83.2 / 71.4 dB | 81.6 / 72.0 dB |
| Offset, 3 sigma | <= 5 mV | 4.4 mV | not run |

Gain, bandwidth and phase margin also meet the targets in the layout at five process corners and three temperatures (worst case 70.6 dB, 20.2 MHz, 65.3 deg). The output swing is 0.33 to 1.48 V; the original target of 0.2 to 1.6 V was missed and then revised.

The hand design needed six versions to get here. The changes and the mistakes are recorded in [opamp/design_history.md](opamp/design_history.md). Full analysis in [opamp/results.md](opamp/results.md).

## Ring VCO: key results

![Ring VCO layout](vco/results/layout_view.png)

Five current-starved stages, 1.8 V supply, 10 fF load, typical corner, 27 C.

| Quantity | Schematic | Layout |
|---|---|---|
| Frequency at vctrl = 0.8 / 1.0 / 1.8 V | 174 / 614 / 1354 MHz | 138 / 480 / 1044 MHz |
| KVCO, 0.9 to 1.1 V | 2233 MHz/V | 1708 MHz/V |
| Power at 0.8 / 1.0 / 1.8 V | 60 / 197 / 464 uW | 61 / 196 / 458 uW |
| Frequency at 1.0 V over 15 corner points | 477 to 753 MHz | 385 to 584 MHz |
| Lowest maximum over 15 corner points (target 800 MHz) | 1078 MHz | 840 MHz |
| RMS period jitter at 1.0 V, white noise of limiters and bias | 1.59 ps (0.10 % of the period) | not run |

The wires make the ring 20 to 23 % slower and leave its power almost unchanged. They add about 2 fF to nodes of only 8 fF. The first floorplan had longer wires and halved the frequency, so it was replaced.

The mistakes and their corrections are recorded in [vco/design_history.md](vco/design_history.md). Full analysis in [vco/results.md](vco/results.md).

## Reproducing the simulation

1. Start IIC-OSIC-TOOLS with this repository's working folder mounted as `/foss/designs`.
2. Copy `setup/designinit` to `/foss/designs/.designinit`, so the container selects SKY130A at start-up.
3. Open the schematic: `cd /foss/designs/inverter/schematic && xschem inverter.sch`.
4. Click **Netlist**, then **Simulate**. The plots and measurements appear in ngspice.
5. LVS: `cd /foss/designs/inverter && netgen -batch lvs "layout/inverter.spice inverter" "lvs/inverter_core.spice inverter_core" $PDKPATH/libs.tech/netgen/sky130A_setup.tcl lvs_report.out`
6. Post-layout comparison: `cd /foss/designs/inverter/postlayout && ngspice tb_compare.spice`
7. Op-amp, all schematic tests: `cd /foss/designs/opamp && bash run_all.sh`
8. Op-amp layout: `cd /foss/designs/opamp/layout && bash check_layout.sh`, then `cd .. && bash run_postlayout.sh`
9. Ring VCO: open `vco/tb_vco.sch` in xschem for the first oscillation, or `vco/tb_vco_tune.sch` for the tuning curve. Corners and jitter: `cd /foss/designs/vco && bash run_corners_vco.sh && bash run_jitter_vco.sh`
10. Ring VCO layout: `cd /foss/designs/vco/layout && bash check_layout.sh vco_core && bash run_postlayout_vco.sh`
