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
