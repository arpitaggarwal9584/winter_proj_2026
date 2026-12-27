# gm/ID characterisation of SKY130 transistors

An amplifier design starts with one question for every transistor: how wide and how long should it be? The textbook square law gives a rough answer for a real process. The gm/ID method replaces it with charts drawn from simulation. This page contains those charts for the SKY130 nFET and pFET, explains how to read them, and compares both devices with the square law.

## Main results

- **Length sets the balance between gain and speed.** At g_m/I_D = 15 S/A, stretching the nFET from 0.15 to 2 um raises its gain from 22 to 202. Its transit frequency falls from 28 GHz to 0.21 GHz.
- **The nFET carries more current.** At L = 1 um it carries 3.3 to 3.8 times the current of a pFET of the same width.
- **The long pFET gives more gain.** At L = 1 um and 10 S/A, its intrinsic gain is 365, against 158 for the nFET.
- **The square law works only for long devices well above threshold.** At L = 0.15 um, k' is 35 to 43 % below its long-channel value.

## How the transistors were measured

The test bench is [schematic/gmid_sweep.sch](schematic/gmid_sweep.sch). It holds one `nfet_01v8` and one `pfet_01v8`, both 5 um wide.

| Setting | Value |
|---|---|
| Channel length L | 0.15, 0.5, 1 and 2 um |
| Drain-source voltage, abs(V_DS) | 0.9 V |
| Source-body voltage, V_SB | 0 V |
| Gate-source voltage, abs(V_GS) | 0 to 1.8 V in 5 mV steps |
| Corner and temperature | typical, 27 C |

Each sweep saves I_D, g_m, g_ds, C_gg and V_th to a file in [data/](data/). The script [gmid_charts.py](gmid_charts.py) draws the charts from these files. The method and the page references come from Jespers and Murmann, *Systematic Design of Analog CMOS Circuits* (J&M below).

## The design charts

The horizontal axis of every chart is g_m/I_D, the transconductance obtained per unit of current. A low value (about 5 S/A) means strong inversion, with a large overdrive. A high value (above about 20 S/A) means weak inversion, below threshold. Moderate inversion lies between the two.

Each chart answers one design question:

- I_D/W, the current density, gives the width needed for a chosen current.
- g_m/g_ds, the intrinsic gain, is the highest gain one transistor can give.
- f_T = g_m / (2 pi C_gg), the transit frequency, measures speed.

![Design charts of the nFET and the pFET](../docs/images/gmid.png)

The top row is the nFET and the bottom row is the pFET. The script draws the same data with a linear gain axis, which shows the gain peaks more clearly ([nFET](charts/nfet_gmid_charts.png), [pFET](charts/pfet_gmid_charts.png)). It drops the points below 1e-4 uA/um and below 2 S/A.

## Reading the nFET charts

### Current density sets the width

A designer picks g_m/I_D and L, reads I_D/W from the chart, and divides the current by it. For example, a 10 uA transistor at 15 S/A with L = 1 um has a density of 1.5 uA/um. Its width is therefore about 6.5 um.

In strong inversion, halving g_m/I_D from 10 to 5 S/A raises the density 3.0 to 3.8 times. The square law predicts 4 times. The shortest device is furthest from that value, as expected from velocity saturation.

A shorter channel carries more current. At 5 S/A the density is 86 uA/um at L = 0.15 um and 8.6 uA/um at L = 2 um. The lengths differ by a factor of 13, but the currents differ by only 10, because k' is lower in the short device.

At the right of the chart the curves drop almost vertically. The current there depends exponentially on V_GS, so g_m/I_D reaches a ceiling while the current falls by decades. The ceiling is about 27 S/A for L of 0.5 um or more, and 24.4 S/A at L = 0.15 um.

The ceiling shows how well the gate controls the channel. A gate with full control would give 38.7 S/A at 27 C. In a long device the body shares the control, and the gate keeps about 70 %. In the shortest device the source and drain also take a share, which leaves the gate about 63 %.

### Intrinsic gain rises with length

The intrinsic gain is Sedra's A_0 = g_m r_o. It is the gain of a common-source stage with an ideal current-source load.

At 15 S/A the gain is 22 at L = 0.15 um and 202 at L = 2 um. In a long channel the drain voltage has little effect on the current, so r_o is high. In a short channel the drain also lowers the source barrier. This effect is called drain-induced barrier lowering (DIBL), and it reduces r_o.

Each long-channel curve rises, peaks and then falls. The square law, A_0 = 2V_A/V_OV, explains only the rise. It predicts that gain keeps growing as the overdrive shrinks. In the simulation g_m/I_D approaches its ceiling, so the gain stops growing. The peak is near 15 S/A for L = 1 and 2 um, and near 18 S/A for L = 0.5 um.

The gain is lowest at the left end of the chart. Near 2 S/A the saturation voltage, about 2/(g_m/I_D) (J&M p. 15), reaches the 0.9 V applied to the drain. The transistor then leaves saturation and is no longer a useful amplifier.

At L = 0.15 um the gain stays between 20 and 24 from 10 S/A upwards. J&M (p. 55) show the same flat curve for a 60 nm transistor and attribute it to DIBL.

The small dip near 23 S/A has not been explained. It may come from the way the model joins its equations between regions, so that part of the chart was not used for design.

### Transit frequency falls with length

At 15 S/A, f_T is 28 GHz at L = 0.15 um and 0.21 GHz at L = 2 um. A shorter channel has less gate capacitance and gives more current. Both effects raise the speed, so f_T changes almost as fast as 1/L^2.

Along one curve, f_T follows the current density. The density falls by several decades from left to right, while C_gg per um falls only 2 to 2.5 times. Less current into a similar capacitance means a slower transistor.

At L = 0.15 um the curve flattens near 90 GHz. The carriers are close to their maximum velocity there, so extra overdrive adds little speed.

These values exclude wiring and drain junction capacitance. Wiring alone made the [inverter](../inverter/results.md) 12 % slower. A common rule is to keep the circuit's working frequency below about a tenth of f_T.

### Choosing a compromise

The three charts pull in different directions. Gain needs a long channel, speed needs a short channel and a low g_m/I_D, and low power needs a high g_m/I_D.

The first design of the op-amp input pair shows one compromise. With L = 1 um at 15 S/A, the nFET gives a gain of 175 and an f_T of 0.70 GHz. The op-amp needs a bandwidth of only 20 MHz, so this speed is sufficient.

The gain target sets the length. The op-amp needs 70 dB, or about 3200, from two stages. Each stage must then give about 56. A load with a similar r_o halves the gain of a stage. Each transistor therefore needs an intrinsic gain of about 110. The nFET reaches this at L of 0.5 to 1 um and 10 to 15 S/A.

## nFET against pFET

The two devices are compared at 5 and 10 S/A. Higher values are avoided because the pFET curves have a kink there, described below.

### The nFET carries more current and is faster

At L = 1 um and 5 S/A, the nFET carries 16.8 uA/um and the pFET 5.1 uA/um. The ratio is 3.3, close to the ratio of their k' values. For the same current, the pFET must be 3.3 to 3.8 times wider at this length.

The gate capacitance per um is nearly the same, 5.8 fF for the nFET and 5.6 fF for the pFET. The current difference therefore becomes a speed difference. At the same point f_T is 2.3 GHz for the nFET and 0.73 GHz for the pFET.

The gap is wider at L = 0.15 um and 10 S/A, where the nFET carries 5.5 times the current.

### The pFET gives more gain at long L only

Intrinsic gain at 10 S/A:

| L | nFET | pFET |
|---|---|---|
| 2 um | 183 | 510 |
| 1 um | 158 | 365 |
| 0.5 um | 108 | 108 |
| 0.15 um | 19.5 | 8.7 |

The pFET has more than twice the gain at 1 and 2 um, the same gain at 0.5 um, and less than half at 0.15 um. The high gain at long L is a measured property of the SKY130 models. Its cause was not investigated.

### Leakage depends strongly on length

At abs(V_GS) = 0 and L = 1 um, the pFET leaks about 4e-13 uA/um and the nFET about 6e-8 uA/um. The pFET leaks over 100,000 times less, mainly because its threshold is 0.43 V higher.

The order reverses at L = 0.15 um. The pFET threshold drops by about 0.34 V, and its leakage rises to 8e-6 uA/um. That is about 20 times the nFET value of 4e-7 uA/um.

### The pFET has a kink near threshold

For L of 0.5 um or more, g_m/I_D stays between 16 and 18 S/A while abs(V_GS) moves from 0.85 to 1.0 V. The current changes by more than a decade in that range. At L = 0.15 um the curve bends back between 14 and 15 S/A.

The cause has not been verified and may be a feature of the model. The pFET is also a poor choice in this region. At 15 S/A the nFET carries about 6 times its current, and at 20 S/A more than 100 times. The hand design of the op-amp therefore sized its pFETs at 10 S/A.

### The pFET needs more voltage

The long pFET has a threshold of about 1.0 V on a 1.8 V supply. Its V_SG is this threshold plus the overdrive. The nFET threshold is only about 0.6 V. The pFET threshold therefore limits how many transistors fit between the supply and ground.

### What this means for the op-amp

The input pair uses nFETs because they give more speed for the same current. The current-mirror load uses long pFETs because their r_o is high. The voltage budget must include the 1 V pFET threshold from the start.

## Comparison with the Sedra and Smith square law

The square law says that sqrt(I_D) is a straight line against V_GS. The slope of that line gives k', and the point where it meets the axis gives V_t. A line was fitted to each sweep between 0.2 and 0.5 V of overdrive. The table also lists the threshold reported by the model.

| Parameter | L = 2 um | L = 1 um | L = 0.5 um | L = 0.15 um |
|---|---|---|---|---|
| k'n (uA/V^2) | 219 | 208 | 193 | 125 |
| k'p (uA/V^2) | 62 | 62 | 58 | 40 |
| V_tn, fit (V) | 0.53 | 0.56 | 0.58 | 0.56 |
| V_tn, model (V) | 0.55 | 0.59 | 0.63 | 0.71 |
| abs(V_tp), fit (V) | 1.00 | 0.98 | 0.94 | 0.65 |
| abs(V_tp), model (V) | 1.04 | 1.02 | 0.98 | 0.70 |
| Peak g_m/I_D, nFET (S/A) | 26.8 | 27.4 | 27.0 | 24.4 |
| Peak g_m/I_D, pFET (S/A) | 31.7 | 30.1 | 30.5 | 25.1 |

![Square-law check of the nFET](../docs/images/square.png)

The figure shows the longest and the shortest nFET. All four lengths and the pFET are in [charts/square_law_check.png](charts/square_law_check.png).

### Where the square law holds

The square law predicts g_m/I_D = 2/V_OV, the dashed line in the figure. For L of 0.5 um or more, the simulation is within about 13 % of that line from 0.3 to 0.5 V of overdrive. The 0.15 um nFET is 25 to 30 % below it.

Near threshold the prediction fails for every length. The square law lets g_m/I_D grow without limit, but the simulated values level off. The peaks are 24 to 27 S/A for the nFET and 25 to 32 S/A for the pFET. J&M (p. 10) give about 30 S/A as the usual upper limit. The pFET peaks lie outside the design charts, because they occur at currents below the cut-off.

### The current factor k' falls at short length

From 2 um to 0.15 um, k'n falls by 43 % and k'p by 35 %. Mobility degradation and velocity saturation are the likely causes. A design that used the long-channel k' at minimum length would expect too much current. J&M (p. 1) quote errors of 20 to 60 % in transconductance for square-law models in strong inversion.

### The mobility ratio agrees with the inverter

The ratio k'n/k'p is 3.5 at L = 2 um and 3.1 at L = 0.15 um. The [inverter](../inverter/results.md), also at 0.15 um, gave about 3.3 from its rise and fall times. The two estimates agree within about 10 %. Both use the same SKY130 models, so this checks the method and not the silicon.

### The threshold changes with length

Sedra's basic model treats V_t as a constant. In SKY130 it moves with length, and the two devices move in opposite directions.

The pFET threshold falls by about 0.34 V from 2 um to 0.15 um, and the fit and the model agree on this. The usual explanation is the short-channel effect. The source and drain take over part of the gate's work, and the drain voltage lowers the barrier further.

The nFET threshold rises, but the size of the rise depends on the definition. The model reports 0.16 V and the fit only about 0.02 V. A third definition, the V_GS at which I_D = 0.1 uA x W/L, gives 0.08 V. A rise at short length is called the reverse short-channel effect. It usually comes from extra doping near the source and drain.

### A high threshold keeps leakage low

Below threshold the nFET current falls tenfold for every 84 to 95 mV of V_GS. A higher threshold therefore cuts the leakage sharply. The 5 um wide nFET with L = 0.15 um leaks about 2 pA at V_GS = 0. SKY130 also offers low-threshold devices (`_lvt`) for circuits that need voltage headroom more than low leakage.

## Limits of this data

- All sweeps use one drain voltage, one corner and one temperature.
- V_SB is zero. The op-amp input pair has its source above ground, and its V_GS came out about 0.07 V higher than these charts predict.
- The dip in the nFET gain and the pFET kink are unexplained.

## Reproducing the charts

1. Open `schematic/gmid_sweep.sch` in xschem from `/foss/designs/gmid/`. Click **Netlist**, then **Simulate**. The eight data files appear in `/foss/designs/gmid/data/`.
2. Run `cd /foss/designs/gmid && python3 gmid_charts.py`. The charts and `sedra_parameters.txt` appear in `charts/`.
