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
C {sky130_fd_pr/corner.sym} -580 -70 0 0 {name=CORNER only_toplevel=false corner=tt}
C {code_shown.sym} 320 -90 0 0 {name=s1 only_toplevel=false value=".control
save all
option reltol=1e-6
dc V2 0.999 1.001 1u
let gain = deriv(v(vout))
meas dc gmax max gain
meas dc vlow find v(vout) when gain=1000 rise=1
meas dc vhigh find v(vout) when gain=1000 fall=last
meas dc gdc find gain when v(vout)=1
let glim = gdc/2
meas dc vlow6 find v(vout) when gain=$&glim rise=1
meas dc vhigh6 find v(vout) when gain=$&glim fall=last
plot v(vout)
plot gain vs v(vout)
.endc"}
C {lab_pin.sym} -80 100 2 0 {name=p6 sig_type=std_logic lab=vout}
C {lab_pin.sym} 160 10 2 0 {name=p10 sig_type=std_logic lab=vout}
C {vsource.sym} 90 140 0 0 {name=V1 value=1 savecurrent=false}
C {lab_pin.sym} 90 110 0 0 {name=p7 sig_type=std_logic lab=vinn}
C {lab_pin.sym} 90 170 2 0 {name=p11 sig_type=std_logic lab=GND}
