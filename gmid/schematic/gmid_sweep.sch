v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 1340 -50 1340 -40 {lab=gnd}
N 1340 -40 1350 -40 {lab=gnd}
N 1350 -80 1350 -40 {lab=gnd}
N 1340 -80 1350 -80 {lab=gnd}
N 1340 60 1350 60 {lab=vdd}
N 1350 30 1350 60 {lab=vdd}
N 1350 20 1350 30 {lab=vdd}
N 1340 20 1350 20 {lab=vdd}
N 1340 20 1340 30 {lab=vdd}
N 1330 60 1340 60 {lab=vdd}
N 1330 60 1340 60 {lab=vdd}
C {sky130_fd_pr/nfet_01v8.sym} 1320 -80 0 0 {name=M1
W=5
L=\{Lval\}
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
C {lab_pin.sym} 1340 -40 0 0 {name=p1 sig_type=std_logic lab=gnd}
C {lab_pin.sym} 1300 -80 0 0 {name=p2 sig_type=std_logic lab=gn
}
C {lab_pin.sym} 1340 -110 1 0 {name=p3 sig_type=std_logic lab=dn
}
C {vsource.sym} 1510 -80 0 0 {name=Vgsn value=0 savecurrent=false}
C {lab_pin.sym} 1510 -110 0 0 {name=p4 sig_type=std_logic lab=gn}
C {lab_pin.sym} 1510 -50 0 0 {name=p5 sig_type=std_logic lab=gnd
}
C {vsource.sym} 1600 -80 0 0 {name=Vdsn value=0.9 savecurrent=false}
C {lab_pin.sym} 1600 -110 0 0 {name=p6 sig_type=std_logic lab=dn}
C {lab_pin.sym} 1600 -50 0 0 {name=p7 sig_type=std_logic lab=gnd
}
C {sky130_fd_pr/pfet_01v8.sym} 1320 60 0 0 {name=M2
W=5
L=\{lval\}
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
C {lab_pin.sym} 1300 60 0 0 {name=p8 sig_type=std_logic lab=gp
}
C {lab_pin.sym} 1340 90 3 0 {name=p9 sig_type=std_logic lab=dp
}
C {lab_pin.sym} 1350 20 1 0 {name=p10 sig_type=std_logic lab=vdd
}
C {vsource.sym} 1470 50 0 0 {name=Vsgp value=0 savecurrent=false}
C {lab_pin.sym} 1470 20 1 0 {name=p11 sig_type=std_logic lab=vdd
}
C {lab_pin.sym} 1470 80 0 0 {name=p12 sig_type=std_logic lab=gp
}
C {vsource.sym} 1550 50 0 0 {name=Vsdp value=0.9 savecurrent=false}
C {lab_pin.sym} 1550 20 1 0 {name=p13 sig_type=std_logic lab=vdd
}
C {lab_pin.sym} 1550 80 0 0 {name=p14 sig_type=std_logic lab=dp
}
C {vsource.sym} 1650 60 0 0 {name=Vdd value=1.8 savecurrent=false}
C {lab_pin.sym} 1650 30 1 0 {name=p15 sig_type=std_logic lab=vdd
}
C {lab_pin.sym} 1650 90 0 0 {name=p16 sig_type=std_logic lab=gnd
}
C {sky130_fd_pr/corner.sym} 1860 -100 0 0 {name=CORNER only_toplevel=false corner=tt}
C {code_shown.sym} 1150 180 0 0 {name=s1 only_toplevel=false value= ".param Lval=0.15
.control
set wr_singlescale
set wr_vecnames
foreach len 0.15 0.5 1 2
  alterparam Lval=$len
  reset
  save all @m.xm1.msky130_fd_pr__nfet_01v8[id] @m.xm1.msky130_fd_pr__nfet_01v8[gm] @m.xm1.msky130_fd_pr__nfet_01v8[gds] @m.xm1.msky130_fd_pr__nfet_01v8[cgg] @m.xm1.msky130_fd_pr__nfet_01v8[vth] @m.xm2.msky130_fd_pr__pfet_01v8[id] @m.xm2.msky130_fd_pr__pfet_01v8[gm] @m.xm2.msky130_fd_pr__pfet_01v8[gds] @m.xm2.msky130_fd_pr__pfet_01v8[cgg] @m.xm2.msky130_fd_pr__pfet_01v8[vth]
  dc Vgsn 0 1.8 0.005
  wrdata /foss/designs/gmid/data/nfet_L$len @m.xm1.msky130_fd_pr__nfet_01v8[id] @m.xm1.msky130_fd_pr__nfet_01v8[gm] @m.xm1.msky130_fd_pr__nfet_01v8[gds] @m.xm1.msky130_fd_pr__nfet_01v8[cgg] @m.xm1.msky130_fd_pr__nfet_01v8[vth]
  dc Vsgp 0 1.8 0.005
  wrdata /foss/designs/gmid/data/pfet_L$len @m.xm2.msky130_fd_pr__pfet_01v8[id] @m.xm2.msky130_fd_pr__pfet_01v8[gm] @m.xm2.msky130_fd_pr__pfet_01v8[gds] @m.xm2.msky130_fd_pr__pfet_01v8[cgg] @m.xm2.msky130_fd_pr__pfet_01v8[vth]
end
.endc "}
