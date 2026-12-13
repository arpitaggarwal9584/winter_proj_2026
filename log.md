# Daily log

Three lines per day: what was done, what broke, and the first task for tomorrow.

## Day 1 (12 to 13 December)

- **Done:** set up IIC-OSIC-TOOLS in Docker; studied the CMOS inverter (Sedra 7e, Sections 14.1 to 14.5); drew the inverter in xschem with SKY130 devices; simulated the VTC and transient; resized W_p from 2 to 3 um, which balanced V_M (0.893 V) and t_r / t_f (1.13). Placed the pFET in Magic.
- **Broke:** the Mac disk filled up (the image downloaded twice); the container defaulted to the IHP PDK and `sak-pdk` was missing, fixed with exports in `.designinit`; the xschem symbol dialog lost the library list (fix: the Home button).
- **Next:** place the nFET, wire the inverter layout in Magic, run DRC.
