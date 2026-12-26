v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 141980 -37380 141980 -37310 {lab=A}
N 142100 -37380 142100 -37310 {lab=X}
N 141910 -37410 141940 -37410 {lab=A}
N 141910 -37470 141910 -37410 {lab=A}
N 142050 -37470 142050 -37410 {lab=A}
N 142050 -37410 142060 -37410 {lab=A}
N 141920 -37410 141920 -37360 {lab=A}
N 141920 -37360 141980 -37360 {lab=A}
N 142180 -37420 142230 -37420 {lab=X}
N 142180 -37420 142180 -37360 {lab=X}
N 142100 -37350 142140 -37350 {lab=X}
N 142140 -37350 142150 -37350 {lab=X}
N 142150 -37350 142220 -37350 {lab=X}
N 142180 -37360 142180 -37350 {lab=X}
N 142280 -37390 142280 -37350 {lab=vout}
N 142270 -37390 142280 -37390 {lab=vout}
N 142280 -37350 142280 -37270 {lab=vout}
N 141720 -37180 142020 -37180 {lab=iref}
N 142020 -37180 142020 -37120 {lab=iref}
N 142020 -37120 142240 -37120 {lab=iref}
N 142240 -37240 142240 -37120 {lab=iref}
N 141980 -37250 141980 -37240 {lab=P}
N 141980 -37240 142100 -37240 {lab=P}
N 142100 -37250 142100 -37240 {lab=P}
N 142060 -37240 142060 -37210 {lab=P}
N 141790 -37310 141790 -37300 {lab=iref}
N 141740 -37310 141790 -37310 {lab=iref}
N 141740 -37310 141740 -37270 {lab=iref}
N 141910 -37500 141910 -37470 {lab=A}
N 141910 -37500 142050 -37500 {lab=A}
N 142050 -37500 142050 -37470 {lab=A}
N 141980 -37480 141980 -37440 {lab=VDD}
N 141980 -37480 142270 -37480 {lab=VDD}
N 142270 -37480 142270 -37450 {lab=VDD}
N 142100 -37480 142100 -37440 {lab=VDD}
N 142140 -37500 142140 -37480 {lab=VDD}
N 141740 -37270 141750 -37270 {lab=iref}
N 141720 -37270 141720 -37180 {lab=iref}
N 141720 -37270 141750 -37270 {lab=iref}
C {sky130_fd_pr/nfet3_01v8.sym} 141960 -37280 0 0 {name=M1
W=24
L=1
body=GND
nf=4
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
C {sky130_fd_pr/nfet3_01v8.sym} 142080 -37280 0 0 {name=M2
W=24
L=1
body=GND
nf=4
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
C {sky130_fd_pr/pfet3_01v8.sym} 141960 -37410 0 0 {name=M3
W=11
L=1.5
body=VDD
nf=2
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
C {sky130_fd_pr/pfet3_01v8.sym} 142080 -37410 0 0 {name=M4
W=11
L=1.5
body=VDD
nf=2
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
C {sky130_fd_pr/pfet3_01v8.sym} 142250 -37420 0 0 {name=M6
W=33
L=0.5
body=VDD
nf=6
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
C {sky130_fd_pr/res_high_po_0p69.sym} 142410 -37400 0 0 {name=R1
L=5
model=res_high_po_0p69
spiceprefix=X
mult=1}
C {lab_pin.sym} 142390 -37400 0 0 {name=p16 sig_type=std_logic lab=GND}
C {sky130_fd_pr/cap_mim_m3_1.sym} 142410 -37340 0 0 {name=C1 model=cap_mim_m3_1 W=20 L=20 MF=1 spiceprefix=X}
C {lab_pin.sym} 142410 -37430 1 0 {name=p4 sig_type=std_logic lab=X}
C {lab_pin.sym} 142410 -37310 0 0 {name=p15 sig_type=std_logic lab=vout}
C {sky130_fd_pr/nfet3_01v8.sym} 142260 -37240 0 0 {name=M7
W=18.9
L=1
body=GND
nf=7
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
C {sky130_fd_pr/nfet3_01v8.sym} 141770 -37270 0 0 {name=M8
W=2.7
L=1
body=GND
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
C {sky130_fd_pr/nfet3_01v8.sym} 142040 -37180 0 0 {name=M5
W=2.7
L=1
body=GND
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
C {lab_pin.sym} 141920 -37360 0 0 {name=p1 sig_type=std_logic lab=A}
C {lab_pin.sym} 142100 -37350 0 0 {name=p2 sig_type=std_logic lab=X}
C {lab_pin.sym} 142060 -37230 0 0 {name=p3 sig_type=std_logic lab=P}
C {ipin.sym} 141940 -37280 0 0 {name=p5 lab=vinn}
C {ipin.sym} 142060 -37280 0 0 {name=p6 lab=vinp}
C {ipin.sym} 141740 -37300 0 0 {name=p7 lab=iref}
C {opin.sym} 142280 -37310 0 0 {name=p8 lab=vout}
C {iopin.sym} 142140 -37500 3 0 {name=p9 lab=VDD}
C {lab_pin.sym} 141790 -37240 3 0 {name=p10 sig_type=std_logic lab=GND}
C {lab_pin.sym} 142060 -37150 2 0 {name=p11 sig_type=std_logic lab=GND}
C {lab_pin.sym} 142280 -37210 2 0 {name=p12 sig_type=std_logic lab=GND}
C {iopin.sym} 142280 -37210 1 0 {name=p13 lab=GND}
C {sky130_fd_pr/nfet3_01v8.sym} 141960 -37040 0 0 {name=M9
W=6
L=1
body=GND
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
C {lab_pin.sym} 141940 -37040 0 0 {name=p17 sig_type=std_logic lab=GND}
C {lab_pin.sym} 141980 -37070 0 0 {name=p18 sig_type=std_logic lab=A}
C {lab_pin.sym} 141980 -37010 0 0 {name=p19 sig_type=std_logic lab=GND}
C {sky130_fd_pr/nfet3_01v8.sym} 142080 -37040 0 0 {name=M10
W=6
L=1
body=GND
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
C {lab_pin.sym} 142060 -37040 0 0 {name=p20 sig_type=std_logic lab=GND}
C {lab_pin.sym} 142100 -37070 0 0 {name=p21 sig_type=std_logic lab=A}
C {lab_pin.sym} 142100 -37010 0 0 {name=p22 sig_type=std_logic lab=GND}
C {sky130_fd_pr/pfet3_01v8.sym} 142200 -37040 0 0 {name=M11
W=5.5
L=1.5
body=VDD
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
C {lab_pin.sym} 142180 -37040 0 0 {name=p23 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 142220 -37010 0 0 {name=p24 sig_type=std_logic lab=A}
C {lab_pin.sym} 142220 -37070 0 0 {name=p25 sig_type=std_logic lab=VDD}
C {sky130_fd_pr/pfet3_01v8.sym} 142320 -37040 0 0 {name=M12
W=5.5
L=1.5
body=VDD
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
C {lab_pin.sym} 142300 -37040 0 0 {name=p26 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 142340 -37010 0 0 {name=p27 sig_type=std_logic lab=A}
C {lab_pin.sym} 142340 -37070 0 0 {name=p28 sig_type=std_logic lab=VDD}
