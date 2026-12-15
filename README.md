# Winter Analog Sprint 2026: SKY130 analog IC design

A 20-day winter project (12 to 31 December 2026) in analog IC design, using only open-source tools and the SkyWater 130 nm process (SKY130). The sprint builds up from a CMOS inverter to a two-stage op-amp and a current-starved ring VCO, each taken from schematic to clean layout.

Each result is compared with the hand analysis from Sedra and Smith, *Microelectronic Circuits* (7th edition), to show where the textbook model holds and where a real short-channel process differs.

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
| 5-9 | Two-stage Miller-compensated op-amp design | Not started |
| 10-13 | Op-amp layout, DRC, LVS, post-layout simulation | Not started |
| 14-18 | Current-starved ring VCO | Not started |
| 19-20 | Write-up | Not started |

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
setup/
  designinit   Container settings that select the SKY130A PDK
log.md         Daily log: what was done, what broke, next task
```

Folders for the later designs (`opamp/`, `vco/`) are added as the sprint reaches them.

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

The long-channel ratio k'n/k'p = 3.5 agrees with the 3.3 inferred from the Day 1 inverter. At minimum length, k' falls by about 40 % and V_t shifts (up for the nFET, down for the pFET), so the textbook model with one fixed k' and V_t does not hold across lengths.

Full analysis in [gmid/results.md](gmid/results.md).

## Reproducing the simulation

1. Start IIC-OSIC-TOOLS with this repository's working folder mounted as `/foss/designs`.
2. Copy `setup/designinit` to `/foss/designs/.designinit`, so the container selects SKY130A at start-up.
3. Open the schematic: `cd /foss/designs/inverter/schematic && xschem inverter.sch`.
4. Click **Netlist**, then **Simulate**. The plots and measurements appear in ngspice.
5. LVS: `cd /foss/designs/inverter && netgen -batch lvs "layout/inverter.spice inverter" "lvs/inverter_core.spice inverter_core" $PDKPATH/libs.tech/netgen/sky130A_setup.tcl lvs_report.out`
6. Post-layout comparison: `cd /foss/designs/inverter/postlayout && ngspice tb_compare.spice`
