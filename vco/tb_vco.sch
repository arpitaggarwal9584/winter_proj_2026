v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {vsource.sym} -30 -10 0 0 {name=Vdd value=1.8 savecurrent=false}
C {lab_pin.sym} -30 -40 0 0 {name=p1 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 50 20 0 0 {name=p2 sig_type=std_logic lab=GND}
C {vsource.sym} 50 -10 0 0 {name=Vc value=1 savecurrent=false}
C {lab_pin.sym} -30 20 0 0 {name=p3 sig_type=std_logic lab=GND}
C {lab_pin.sym} 50 -40 0 0 {name=p4 sig_type=std_logic lab=vctrl}
C {capa.sym} -120 -10 0 0 {name=Cl
m=1
value=10f
footprint=1206
device="ceramic capacitor"}
C {lab_pin.sym} -120 -40 0 0 {name=p5 sig_type=std_logic lab=vout}
C {lab_pin.sym} -120 20 0 0 {name=p6 sig_type=std_logic lab=GND}
C {vco_core.sym} 320 -10 0 0 {name=x1}
C {lab_pin.sym} 170 -30 0 0 {name=p7 sig_type=std_logic lab=vctrl}
C {lab_pin.sym} 470 -10 2 0 {name=p8 sig_type=std_logic lab=GND}
C {lab_pin.sym} 470 -30 2 0 {name=p9 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 470 10 2 0 {name=p10 sig_type=std_logic lab=vout}
C {sky130_fd_pr/corner.sym} -210 -200 0 0 {name=CORNER only_toplevel=false corner=tt}
C {code_shown.sym} 10 -300 0 0 {name=s1 only_toplevel=false value=" .ic v(x1.n0)=0
.control
save all
tran 5p 30n
meas tran t1 when v(vout)=0.9 rise=5
meas tran t2 when v(vout)=0.9 rise=10
meas tran iavg avg i(vdd) from=t1 to=t2
let freq_MHz = 5e-6/(t2-t1)
let power_uW = -1.8e6*iavg
print freq_MHz power_uW
plot v(x1.n0) v(vout) xlimit 0 10n
.endc "}
