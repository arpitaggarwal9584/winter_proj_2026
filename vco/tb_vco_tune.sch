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
C {code_shown.sym} 570 -380 0 0 {name=s1 only_toplevel=false value=" .ic v(x1.n0)=0
.control
save v(x1.n0) v(vout) i(vdd)
compose vc values 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8
let freq_MHz = 0*vc
let power_uW = 0*vc
set res = $curplot
echo vctrl_V freq_MHz power_uW > /foss/designs/vco/tuning.txt
let k = 0
foreach v 0.7 0.8 0.9 1.0 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8
  alter Vc $v
  if $v < 0.75
    tran 20p 300n
  else
    tran 5p 80n
  end
  meas tran t1 when v(vout)=0.9 rise=3
  meas tran t2 when v(vout)=0.9 rise=6
  meas tran iavg avg i(vdd) from=t1 to=t2
  let f = 3e-6/(t2-t1)
  let p = -1.8e6*iavg
  set f = $&f
  set p = $&p
  setplot $res
  let freq_MHz[k] = $f
  let power_uW[k] = $p
  let k = k+1
  echo $v $f $p >> /foss/designs/vco/tuning.txt
end
setplot $res
print vc freq_MHz power_uW
plot freq_MHz vs vc xlabel vctrl_V ylabel MHz
plot power_uW vs vc xlabel vctrl_V ylabel uW
.endc "}
