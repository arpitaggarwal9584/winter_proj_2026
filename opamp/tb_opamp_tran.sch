v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N -290 10 -190 10 {lab=vout}
N 110 10 160 10 {lab=vout}
N -100 100 -100 130 {lab=vout}
N -100 100 -80 100 {lab=vout}
C {opamp_core.sym} -40 10 0 0 {name=x1}
C {vsource.sym} 140 -10 3 0 {name=Vdd value=1.8 savecurrent=false}
C {lab_pin.sym} 170 -10 2 0 {name=p1 sig_type=std_logic lab=GND}
C {vsource.sym} -220 30 1 0 {name=V2 value="PULSE(1.0 1.05 100n 1n 1n 500n 1.2u)" savecurrent=false}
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
C {lab_pin.sym} -290 10 0 0 {name=p9 sig_type=std_logic lab=vout}
C {sky130_fd_pr/corner.sym} -580 -70 0 0 {name=CORNER only_toplevel=false corner=tt}
C {code_shown.sym} 320 -90 0 0 {name=s1 only_toplevel=false value=".control
save all
tran 0.1n 1.2u
meas tran vpeak max v(vout) from=100n to=600n
plot v(vinp) v(vout)
alter @V2[pulse] = [ 0.9 1.3 100n 1n 1n 500n 1.2u ]
tran 0.1n 1.2u
meas tran trise trig v(vout) val=1.0 rise=1 targ v(vout) val=1.2 rise=1
meas tran tfall trig v(vout) val=1.2 fall=1 targ v(vout) val=1.0 fall=1
plot v(vinp) v(vout)
.endc "}
C {lab_pin.sym} -80 100 2 0 {name=p6 sig_type=std_logic lab=vout}
C {lab_pin.sym} 160 10 2 0 {name=p10 sig_type=std_logic lab=vout}
C {lab_pin.sym} -190 30 3 0 {name=p7 sig_type=std_logic lab=vinp}
