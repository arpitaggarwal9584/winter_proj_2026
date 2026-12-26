# finish_wiring.tcl : draws all the remaining wiring of opamp_core and saves it.
# Use in tkcon, with opamp_core open:   source /foss/designs/opamp/layout/finish_wiring.tcl
# Written and tested by Claude. All numbers are in um; the commands are explained in helpers.tcl.

if {![catch {cellname list window} w] && $w ne "" && [lsearch $w opamp_core] < 0} { error "Open opamp_core first: load opamp_core" }
source /foss/designs/opamp/layout/helpers.tcl

# 1. Input pair: vinp joins the four gates of M2 (P, A, X and vinn were drawn by hand)
bar 11.48 0 11.6
gvia 4.795 11.48
gvia 6.085 11.48
gvia 9.955 11.48
gvia 11.245 11.48

# 2. Mirror M3/M4: strips are VDD A VDD X VDD A VDD; the gates join A; metal3 posts bring A and X up from the pair
bar 25.0 4.1 11.8
via 4.36 25.0
via 11.52 25.0
bar 23.99 5.0 11.0
gvia 5.255 23.99
gvia 7.045 23.99
gvia 8.835 23.99
gvia 10.625 23.99
bar 27.0 7.65 10.3
via 7.94 27.0
bar 28.25 2.3 25.6
via 2.57 28.25
via 6.15 28.25
via 9.73 28.25
via 13.31 28.25
post 6.0 17.0 25.0
via2 6.0 17.0
via2 6.0 23.99
via2 6.0 25.0
post 10.0 14.8 27.0
via2 10.0 14.8
via2 10.0 27.0

# 3. M6 and Rz: sources to VDD, drains to vout, gates to X; X also goes to one end of Rz
via 20.57 28.25
via 22.15 28.25
via 23.73 28.25
via 25.31 28.25
bar 26.0 21.1 27.7
via 21.36 26.0
via 22.94 26.0
via 24.52 26.0
bar 23.99 20.7 25.18
gvia6 20.965 23.99
gvia6 21.755 23.99
gvia6 22.545 23.99
gvia6 23.335 23.99
gvia6 24.125 23.99
gvia6 24.915 23.99
bar 21.5 9.75 23.2
via2 10.0 21.5
post 21.755 21.5 23.99
via2 21.755 21.5
via2 21.755 23.99
fill m2 22.66 18.45 23.16 21.7
fill via1 22.78 18.5 23.04 18.8

# 4. M5, M7, M8: gates (and M8 drain) to iref, sources to GND, M7 drains to vout, M5 drain to P
bar 5.29 0 26.8
gvia 3.215 5.29
gvia 8.715 5.29
gvia 18.715 5.29
gvia 20.005 5.29
gvia 21.295 5.29
gvia 22.585 5.29
gvia 23.875 5.29
gvia 25.165 5.29
gvia 26.455 5.29
fill m1 2.455 4.75 3.0 5.375
fill m1 2.455 5.16 3.695 5.375
bar 3.0 3.6 26.05
via 3.86 3.0
via 9.36 3.0
via 18.07 3.0
via 20.65 3.0
via 23.23 3.0
via 25.81 3.0
bar 4.25 19.1 27.7
via 19.36 4.25
via 21.94 4.25
via 24.52 4.25
via 27.1 4.25
fill m2 7.82 4.05 8.32 4.45
via 8.07 4.25
post 8.07 4.25 12.6
via2 8.07 4.25
via2 8.07 12.6

# 5. vout post from M7 up to M6 and to Cc; the other end of Rz goes to the other plate of Cc
post 27.5 4.25 26.0
via2 27.5 4.25
via2 27.5 26.0
fill m3 27.3 19.5 29.2 20.5
bar 11.25 22.65 26.7
via 22.91 11.25
fill m2 26.3 8.8 26.7 11.45
bar 9.0 26.3 33.5
via2 33.0 9.0
fill m3 32.7 8.7 33.3 9.3
fill via3 32.82 8.82 33.18 9.18
fill m4 32.7 8.7 33.3 11.5

# 6. VDD rail on top, tied to the sources and n-wells of the pMOS blocks
fill m2 0 34 52 36
fill m2 0 -3 52 -1
fill m1 2.455 29.7 3.5 30.265
fill m1 2.455 30.035 4.195 35.8
fill viali 2.8 30.575 4.1 30.745
fill via1 2.6 34.2 4.0 35.6
fill m1 12.38 29.7 13.425 30.265
fill m1 11.685 30.035 13.425 35.8
fill viali 11.75 30.575 13.05 30.745
fill via1 11.8 34.2 13.3 35.6
fill m1 21.94 30.475 23.94 35.8
fill viali 22.0 30.575 23.88 30.745
fill via1 22.1 34.2 23.8 35.6
fill m3 16 28.05 17 35.8
fill via2 16.15 28.1 16.85 28.4
fill via2 16.15 34.2 16.85 35.6

# 7. GND rail at the bottom, tied to the guard rings, sources and dummies
fill m1 1.455 10.8 2.0 12.0
fill m1 1.455 10.8 2.695 11.625
fill viali 1.8 10.915 2.6 11.085
fill m1 14.04 10.8 14.585 12.0
fill m1 13.345 10.8 14.585 11.625
fill viali 13.45 10.915 14.25 11.085
fill m1 13.5 -2.8 14.3 11.0
fill via1 13.6 -2.6 14.2 -1.2
fill m1 2.415 -2.8 4.015 1.685
fill viali 2.485 1.415 3.945 1.585
fill via1 2.515 -2.6 3.915 -1.2
fill m1 7.915 -2.8 9.515 1.685
fill viali 7.985 1.415 9.445 1.585
fill via1 8.015 -2.6 9.415 -1.2
fill m1 21.5 -2.8 23.5 1.685
fill viali 21.57 1.415 23.43 1.585
fill via1 21.6 -2.6 23.4 -1.2
fill m2 14.75 -1.5 15.55 3.0
fill m1 22.66 5.585 23.16 10.185
fill viali 22.73 5.685 23.09 5.855
fill viali 22.73 9.915 23.09 10.085

# 8. Pin names, needed for the LVS check
pin vinn m2 0.1 18.0
pin vinp m2 0.1 11.4
pin iref m2 0.1 5.2
pin vout m3 27.45 15
pin VDD m2 0.5 35
pin GND m2 0.5 -2

save opamp_core
select top cell
drc catchup
puts "FINISHED. Saved opamp_core. DRC errors: [drc list count total]"
puts "Now run: bash check_layout.sh"
