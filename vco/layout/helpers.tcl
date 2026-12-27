# Drawing helpers for Magic, all numbers in um
proc um {v} { return [expr round($v*200)]i }
proc dev {type name x y w l args} {
  box [um $x] [um $y] [um $x] [um $y]
  eval magic::gencell sky130::sky130_fd_pr__${type}_01v8 $name w $w l $l nf 1 m 1 $args
}
proc fill {layer x1 y1 x2 y2} { box [um $x1] [um $y1] [um $x2] [um $y2]; paint $layer }
proc bar {y x1 x2} { fill m2 $x1 [expr $y-0.2] $x2 [expr $y+0.2] }
proc post {x y1 y2} { fill m3 [expr $x-0.2] [expr $y1-0.2] [expr $x+0.2] [expr $y2+0.2] }
proc via {x y} {
  fill m1 [expr $x-0.13] [expr $y-0.16] [expr $x+0.13] [expr $y+0.16]
  fill via1 [expr $x-0.13] [expr $y-0.13] [expr $x+0.13] [expr $y+0.13]
}
proc gvia {x y} {
  fill m1 [expr $x-0.27] [expr $y-0.13] [expr $x+0.27] [expr $y+0.13]
  fill via1 [expr $x-0.2] [expr $y-0.13] [expr $x+0.2] [expr $y+0.13]
}
proc via2 {x y} { fill via2 [expr $x-0.15] [expr $y-0.15] [expr $x+0.15] [expr $y+0.15] }
proc tap {x y} { via $x $y; bar $y [expr $x-0.2] [expr $x+0.2]; via2 $x $y }
proc tie {xr xs y} {
  if {$xr > $xs} {fill m1 [expr $xs-0.1] [expr $y-0.2] [expr $xr+0.15] [expr $y+0.2]} else {
                  fill m1 [expr $xr-0.15] [expr $y-0.2] [expr $xs+0.1] [expr $y+0.2]}
  fill viali [expr $xr-0.085] [expr $y-0.14] [expr $xr+0.085] [expr $y+0.14]
}
proc pin {name layer x y} { box [um $x] [um $y] [um [expr $x+0.1]] [um [expr $y+0.1]]; label $name c $layer; port make }
proc stage {name x} { box [um $x] 0 [um $x] 0; getcell vco_stage child 0 0; identify $name }
proc link {x} { fill m1 $x 4.68 [expr $x+1.6] 4.86 }
