# Drawing helpers for Magic, all numbers in um
proc um {v} { return [expr round($v*200)]i }
proc bar {y x1 x2} { box [um $x1] [um [expr $y-0.2]] [um $x2] [um [expr $y+0.2]]; paint m2 }
proc via {x y} {
  box [um [expr $x-0.13]] [um [expr $y-0.27]] [um [expr $x+0.13]] [um [expr $y+0.27]]; paint m1
  box [um [expr $x-0.13]] [um [expr $y-0.2]] [um [expr $x+0.13]] [um [expr $y+0.2]]; paint via1
}
proc gvia {x y} {
  box [um [expr $x-0.27]] [um [expr $y-0.13]] [um [expr $x+0.27]] [um [expr $y+0.13]]; paint m1
  box [um [expr $x-0.2]] [um [expr $y-0.13]] [um [expr $x+0.2]] [um [expr $y+0.13]]; paint via1
}
proc gvia6 {x y} {
  box [um [expr $x-0.13]] [um [expr $y-0.19]] [um [expr $x+0.13]] [um [expr $y+0.135]]; paint m1
  box [um [expr $x-0.13]] [um [expr $y-0.13]] [um [expr $x+0.13]] [um [expr $y+0.13]]; paint via1
}
proc post {x y1 y2} { box [um [expr $x-0.2]] [um [expr $y1-0.2]] [um [expr $x+0.2]] [um [expr $y2+0.2]]; paint m3 }
proc via2 {x y} { box [um [expr $x-0.15]] [um [expr $y-0.15]] [um [expr $x+0.15]] [um [expr $y+0.15]]; paint via2 }
proc fill {layer x1 y1 x2 y2} { box [um $x1] [um $y1] [um $x2] [um $y2]; paint $layer }
proc pin {name layer x y} { box [um $x] [um $y] [um [expr $x+0.1]] [um [expr $y+0.1]]; label $name c $layer; port make }
