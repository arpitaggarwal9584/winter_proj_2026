v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N -310 -50 -310 20 {lab=vbp}
N -380 -80 -350 -80 {lab=vbp}
N -380 -80 -380 -50 {lab=vbp}
N -380 -50 -380 -40 {lab=vbp}
N -380 -40 -310 -40 {lab=vbp}
N 1970 -50 1970 20 {lab=out}
N 1930 -80 1930 50 {lab=n0}
C {vco_stage.sym} 20 -10 0 0 {name=x1}
C {lab_pin.sym} 170 -30 0 1 {name=p1 lab=VDD}
C {lab_pin.sym} -130 -30 0 0 {name=p2 lab=vbp}
C {lab_pin.sym} -130 -10 0 0 {name=p3 lab=n0}
C {lab_pin.sym} 170 -10 0 1 {name=p4 lab=n1
}
C {lab_pin.sym} -130 10 0 0 {name=p5 lab=vctrl}
C {lab_pin.sym} 170 10 0 1 {name=p6 lab=GND}
C {vco_stage.sym} 430 -10 0 0 {name=x2}
C {vco_stage.sym} 810 -10 0 0 {name=x3}
C {vco_stage.sym} 1210 -10 0 0 {name=x4}
C {vco_stage.sym} 1650 0 0 0 {name=x5}
C {lab_pin.sym} 280 -30 0 0 {name=lv1_vbp sig_type=std_logic lab=vbp}
C {lab_pin.sym} 280 10 0 0 {name=lv1_vctrl sig_type=std_logic lab=vctrl}
C {lab_pin.sym} 580 -30 2 0 {name=lv1_VDD sig_type=std_logic lab=VDD}
C {lab_pin.sym} 580 10 2 0 {name=lv1_GND sig_type=std_logic lab=GND}
C {lab_pin.sym} 280 -10 0 0 {name=lv1_in sig_type=std_logic lab=n1}
C {lab_pin.sym} 580 -10 2 0 {name=lv1_out sig_type=std_logic lab=n2}
C {lab_pin.sym} 660 -30 0 0 {name=lv2_vbp sig_type=std_logic lab=vbp}
C {lab_pin.sym} 660 10 0 0 {name=lv2_vctrl sig_type=std_logic lab=vctrl}
C {lab_pin.sym} 960 -30 2 0 {name=lv2_VDD sig_type=std_logic lab=VDD}
C {lab_pin.sym} 960 10 2 0 {name=lv2_GND sig_type=std_logic lab=GND}
C {lab_pin.sym} 660 -10 0 0 {name=lv2_in sig_type=std_logic lab=n2}
C {lab_pin.sym} 960 -10 2 0 {name=lv2_out sig_type=std_logic lab=n3}
C {lab_pin.sym} 1060 -30 0 0 {name=lv3_vbp sig_type=std_logic lab=vbp}
C {lab_pin.sym} 1060 10 0 0 {name=lv3_vctrl sig_type=std_logic lab=vctrl}
C {lab_pin.sym} 1360 -30 2 0 {name=lv3_VDD sig_type=std_logic lab=VDD}
C {lab_pin.sym} 1360 10 2 0 {name=lv3_GND sig_type=std_logic lab=GND}
C {lab_pin.sym} 1060 -10 0 0 {name=lv3_in sig_type=std_logic lab=n3}
C {lab_pin.sym} 1360 -10 2 0 {name=lv3_out sig_type=std_logic lab=n4}
C {lab_pin.sym} 1500 -20 0 0 {name=lv4_vbp sig_type=std_logic lab=vbp}
C {lab_pin.sym} 1500 20 0 0 {name=lv4_vctrl sig_type=std_logic lab=vctrl}
C {lab_pin.sym} 1800 -20 2 0 {name=lv4_VDD sig_type=std_logic lab=VDD}
C {lab_pin.sym} 1800 20 2 0 {name=lv4_GND sig_type=std_logic lab=GND}
C {lab_pin.sym} 1500 0 0 0 {name=lv4_in sig_type=std_logic lab=n4}
C {lab_pin.sym} 1800 0 2 0 {name=lv4_out sig_type=std_logic lab=n0}
C {sky130_fd_pr/pfet3_01v8.sym} -330 -80 0 0 {name=MB2
W=4.5
L=0.5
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
C {sky130_fd_pr/nfet3_01v8.sym} -330 50 0 0 {name=MB1
W=1.5
L=0.5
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
C {lab_pin.sym} -380 -50 0 0 {name=p7 sig_type=std_logic lab=vbp}
C {lab_pin.sym} -310 -110 1 0 {name=p8 sig_type=std_logic lab=VDD}
C {lab_pin.sym} -310 80 3 0 {name=p9 sig_type=std_logic lab=GND}
C {lab_pin.sym} -350 50 0 0 {name=p10 sig_type=std_logic lab=vctrl}
C {sky130_fd_pr/pfet3_01v8.sym} 1950 -80 0 0 {name=MB4
W=3
L=0.15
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
C {sky130_fd_pr/nfet3_01v8.sym} 1950 50 0 0 {name=MB3
W=1
L=0.15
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
C {lab_pin.sym} 1970 -110 1 0 {name=p12 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 1970 80 3 0 {name=p13 sig_type=std_logic lab=GND}
C {lab_pin.sym} 1930 -30 0 0 {name=p11 sig_type=std_logic lab=n0}
C {opin.sym} 1970 -20 0 0 {name=p14 lab=out}
C {ipin.sym} 2080 -110 2 0 {name=p15 lab=vctrl}
C {iopin.sym} 2080 -70 0 0 {name=p16 lab=VDD}
C {iopin.sym} 2080 -20 0 0 {name=p17 lab=GND}
