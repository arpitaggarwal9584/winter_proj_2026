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
C {ipin.sym} -100 -50 0 0 {name=p1 lab=in}
C {opin.sym} 60 -20 0 0 {name=p3 lab=out}
C {iopin.sym} 20 -140 0 0 {name=p4 lab=vdd}
C {iopin.sym} 20 90 0 0 {name=p2 lab=gnd}
