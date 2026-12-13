v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 20 -50 20 -0 {lab=out}
N -50 -80 -20 -80 {lab=in}
N -50 -80 -50 30 {lab=in}
N -50 30 -20 30 {lab=in}
N 20 -20 60 -20 {lab=out}
N -100 -50 -50 -50 {lab=in}
N 20 -140 20 -110 {lab=vdd}
N 20 60 20 90 {lab=gnd}
N 20 30 30 30 {lab=gnd}
N 30 30 30 70 {lab=gnd}
N 20 70 30 70 {lab=gnd}
N 20 -80 30 -80 {lab=vdd}
N 30 -120 30 -80 {lab=vdd}
N 20 -120 30 -120 {lab=vdd}
C {sky130_fd_pr/pfet_01v8.sym} 0 -80 0 0 {name=M1
W=3
L=0.15
nf=1
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 0 30 0 0 {name=M2
W=1
L=0.15
nf=1 
mult=1
ad="expr('int((@nf + 1)/2) * @W / @nf * 0.29')"
pd="expr('2*int((@nf + 1)/2) * (@W / @nf + 0.29)')"
as="expr('int((@nf + 2)/2) * @W / @nf * 0.29')"
ps="expr('2*int((@nf + 2)/2) * (@W / @nf + 0.29)')"
nrd="expr('0.29 / @W ')" nrs="expr('0.29 / @W ')"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/corner.sym} 230 -210 0 0 {name=CORNER only_toplevel=false corner=tt}
C {lab_pin.sym} -100 -50 0 0 {name=p1 sig_type=std_logic lab=in}
C {lab_pin.sym} 20 90 2 0 {name=p2 sig_type=std_logic lab=gnd}
C {lab_pin.sym} 60 -20 2 0 {name=p3 sig_type=std_logic lab=out}
C {lab_pin.sym} 20 -140 2 0 {name=p4 sig_type=std_logic lab=vdd
}
C {vsource.sym} 140 -20 0 0 {name=Vdd value=1.8 savecurrent=false}
C {lab_pin.sym} 140 -50 0 0 {name=p5 sig_type=std_logic lab=vdd
}
C {lab_pin.sym} 140 10 2 0 {name=p6 sig_type=std_logic lab=gnd}
C {vsource.sym} 240 -20 0 0 {name=Vin value=" dc 0 pulse(0 1.8 0 50p 50p 1n 2n) " savecurrent=false}
C {lab_pin.sym} 240 -50 0 0 {name=p7 sig_type=std_logic lab=in}
C {lab_pin.sym} 240 10 2 0 {name=p8 sig_type=std_logic lab=gnd}
C {capa.sym} 230 110 0 0 {name=C1
m=1
value=10f
footprint=1206
device="ceramic capacitor"}
C {lab_pin.sym} 230 80 2 0 {name=p9 sig_type=std_logic lab=out}
C {lab_pin.sym} 230 140 2 0 {name=p10 sig_type=std_logic lab=gnd}
C {code_shown.sym} -770 -500 0 0 {name=s1 only_toplevel=false value=" .control
save all
dc Vin 0 1.8 0.001
let gain = deriv(v(out))
meas dc vm when v(out)=v(in)
meas dc vil when gain=-1 cross=1
meas dc vih when gain=-1 cross=2
plot v(out) v(in)
plot -vdd#branch
tran 1p 4n
meas tran tphl trig v(in) val=0.9 rise=1 targ v(out) val=0.9 fall=1
meas tran tplh trig v(in) val=0.9 fall=1 targ v(out) val=0.9 rise=1
meas tran tf trig v(out) val=1.62 fall=1 targ v(out) val=0.18 fall=1
meas tran tr trig v(out) val=0.18 rise=1 targ v(out) val=1.62 rise=1
plot v(in) v(out)
.endc " }
