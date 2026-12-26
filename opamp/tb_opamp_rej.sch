v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N -290 10 -190 10 {lab=vinn}
N 110 10 160 10 {lab=vout}
N -100 100 -100 130 {lab=vout}
N -100 100 -80 100 {lab=vout}
N 20 100 20 130 {lab=vout}
N 20 100 40 100 {lab=vout}
C {opamp_core.sym} -40 10 0 0 {name=x1}
C {vsource.sym} 140 -10 3 0 {name=Vdd value=1.8 savecurrent=false}
C {lab_pin.sym} 170 -10 2 0 {name=p1 sig_type=std_logic lab=GND}
C {vsource.sym} -220 30 1 0 {name=V2 value="DC 1.0 AC 1" savecurrent=false}
C {lab_pin.sym} -250 30 0 0 {name=p2 sig_type=std_logic lab=GND}
C {lab_pin.sym} 110 30 2 0 {name=p3 sig_type=std_logic lab=GND}
C {isource.sym} -220 -10 3 0 {name=I0 value=15u}
C {lab_pin.sym} 110 -10 1 0 {name=p4 sig_type=std_logic lab=VDD}
C {lab_pin.sym} -250 -10 1 0 {name=p5 sig_type=std_logic lab=VDD}
C {capa.sym} -100 160 0 0 {name=C1
m=1
value=2p
footprint=1206
device="ceramic capacitor"}
C {lab_pin.sym} -100 190 0 0 {name=p8 sig_type=std_logic lab=GND}
C {lab_pin.sym} -290 10 0 0 {name=p9 sig_type=std_logic lab=vinn}
C {res.sym} 20 160 0 0 {name=R1
value=1G
footprint=1206
device=resistor
m=1}
C {lab_pin.sym} 20 190 0 0 {name=p11 sig_type=std_logic lab=vinn}
C {capa.sym} 130 160 0 0 {name=C2
m=1
value=1
footprint=1206
device="ceramic capacitor"}
C {lab_pin.sym} 130 130 0 0 {name=p12 sig_type=std_logic lab=vinn}
C {sky130_fd_pr/corner.sym} -580 -70 0 0 {name=CORNER only_toplevel=false corner=tt}
C {code_shown.sym} 320 -90 0 0 {name=s1 only_toplevel=false value=".control
save all
ac dec 50 1 1G
meas ac adm find vdb(vout) at=10
alter @V3[acmag] = 1
ac dec 50 1 1G
meas ac acm find vdb(vout) at=10
alter @V3[acmag] = 0
alter @V2[acmag] = 0
alter @Vdd[acmag] = 1
ac dec 50 1 1G
meas ac add find vdb(vout) at=10
let cmrr = db(ac1.vout/ac2.vout)
let psrr = db(ac1.vout/ac3.vout)
meas ac cmrr_dc find cmrr at=10
meas ac psrr_dc find psrr at=10
plot cmrr psrr
.endc "}
C {lab_pin.sym} -80 100 2 0 {name=p6 sig_type=std_logic lab=vout}
C {lab_pin.sym} 40 100 2 0 {name=p7 sig_type=std_logic lab=vout}
C {lab_pin.sym} 160 10 2 0 {name=p10 sig_type=std_logic lab=vout}
C {vsource.sym} 130 220 0 0 {name=V3 value="DC 0 AC 0" savecurrent=false}
C {lab_pin.sym} 130 250 0 0 {name=p13 sig_type=std_logic lab=GND}
