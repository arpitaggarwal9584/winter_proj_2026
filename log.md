# Daily log

Three lines per day: what was done, what broke, and the first task for tomorrow.

## Day 1 (12 to 13 December)

- **Done:** set up IIC-OSIC-TOOLS in Docker; studied the CMOS inverter (Sedra 7e, Sections 14.1 to 14.5); drew the inverter in xschem with SKY130 devices; simulated the VTC and transient; resized W_p from 2 to 3 um, which balanced V_M (0.893 V) and t_r / t_f (1.13). Placed the pFET in Magic.
- **Broke:** the Mac disk filled up (the image downloaded twice); the container defaulted to the IHP PDK and `sak-pdk` was missing, fixed with exports in `.designinit`; the xschem symbol dialog lost the library list (fix: the Home button).
- **Next:** place the nFET, wire the inverter layout in Magic, run DRC.

## Day 2 (14 December)

- **Done:** placed the nFET under the pFET in Magic; wired input and output in metal1, and each source to its guard ring in li; added the in, out, vdd and gnd ports; cleared DRC; LVS matches the schematic; the post-layout simulation shows the layout about 12 % slower (t_P 39.5 ps to 44.3 ps).
- **Broke:** labels placed on the guard rings attached to nothing, because the rings live inside the transistor cells (fix: label the top-cell li strips); vdd and gnd were shorted in the LVS schematic by a shared label name; ext2spice lost its settings when Magic restarted; copy-paste into noVNC is slow.
- **Next:** set up XQuartz for normal copy-paste; start the gm/ID characterisation (Day 3).

## Day 3 (15 December)

- **Done:** moved to XQuartz (X11 mode) for normal copy-paste; read Jespers and Murmann, Chapter 1 (why gm/ID); drew the sweep test bench and swept both devices at four lengths; drew the gm/ID design charts in Python (Day 4 work, started early); fitted the square law to get k' and V_t for the Sedra comparison.
- **Broke:** the ngspice loop variable must be lowercase (`foreach L` failed, `foreach len` works); `$len.txt` is read as one variable name; `reset` clears the save list, so the device values came out constant until `save` moved inside the loop; the chart legend covered the gain curves (moved below the charts).
- **Next:** write the op-amp specification and size it by hand from the charts (Day 5).

## Days 5 to 9 (16 to 22 December)

- **Done:** studied feedback, poles, phase margin and two-stage compensation; sized the op-amp by hand from the gm/ID charts; drew it in xschem with four test benches; simulated gain, bandwidth, step response, swing, CMRR, PSRR, noise, corners, temperature and Monte Carlo; reached the final sizes in six versions.
- **Broke:** bandwidth came out at 18 MHz against a 20 MHz target, then failed again at 125 C; CMRR was 61.5 dB against 70 dB; the 3-sigma offset was 9 mV against 5 mV, because matching was left out of the hand design; splitting transistors into fingers for the layout lowered CMRR again; the output swing target was missed and revised. Details in `opamp/design_history.md`.
- **Next:** op-amp layout.

## Days 10 to 13 (22 to 26 December)

- **Done:** placed the eight blocks in Magic and wired them; DRC clean, LVS matches; the post-layout simulation shows the layout about 4 % slower (24.9 MHz against 26.0 MHz) and still within the targets at all corners. A script by Claude drew the first version of the wiring. That wiring was removed and drawn again by hand with typed commands, to learn how it works.
- **Broke:** M5 was placed on top of M8; M7 was first created with one finger instead of seven; a metal 2 bar was 0.08 um too high to cover its vias; pressing the space bar in Magic switched tools and stopped the zoom keys.
- **Next:** current-starved ring VCO (Day 14).

## Days 14 to 18 (26 to 27 December)

- **Done:** studied ring oscillators and current starving; drew the stage, the five-stage ring and the test bench; first oscillation at 387 MHz; swept the tuning curve at 15 corner and temperature points; widened the current limiters; simulated jitter (1.59 ps RMS); drew the layout with typed commands. DRC clean, LVS matches. The layout runs at 480 MHz against 614 MHz in the schematic and still covers 200 to 800 MHz at all 15 points.
- **Broke:** the labels of stage 5 were off its pins, so the ring did not oscillate; the first sizes reached only 778 MHz at the slowest corner; the first floorplan halved the frequency, although it passed DRC and LVS. Details in `vco/design_history.md`.
- **Next:** final documentation.
