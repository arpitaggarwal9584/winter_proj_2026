# Drawing helpers for Magic. Load with: source helpers.tcl   (all numbers in um)
proc um {v} { return [expr round($v*200)]i }
# bar y x1 x2 : horizontal metal2 wire, 0.4 um wide, centred on height y
proc bar {y x1 x2} { box [um $x1] [um [expr $y-0.2]] [um $x2] [um [expr $y+0.2]]; paint m2 }
# via x y : joins the metal2 wire to the vertical metal1 strip (source or drain) below it
proc via {x y} {
  box [um [expr $x-0.13]] [um [expr $y-0.27]] [um [expr $x+0.13]] [um [expr $y+0.27]]; paint m1
  box [um [expr $x-0.13]] [um [expr $y-0.2]] [um [expr $x+0.13]] [um [expr $y+0.2]]; paint via1
}
# gvia x y : joins the metal2 wire to a gate contact
proc gvia {x y} {
  box [um [expr $x-0.27]] [um [expr $y-0.13]] [um [expr $x+0.27]] [um [expr $y+0.13]]; paint m1
  box [um [expr $x-0.2]] [um [expr $y-0.13]] [um [expr $x+0.2]] [um [expr $y+0.13]]; paint via1
}
# gvia6 x y : narrow gate connection, for M6 whose gates are only 0.5 um long
proc gvia6 {x y} {
  box [um [expr $x-0.13]] [um [expr $y-0.19]] [um [expr $x+0.13]] [um [expr $y+0.135]]; paint m1
  box [um [expr $x-0.13]] [um [expr $y-0.13]] [um [expr $x+0.13]] [um [expr $y+0.13]]; paint via1
}
# post x y1 y2 : vertical metal3 wire, 0.4 um wide, centred on x
proc post {x y1 y2} { box [um [expr $x-0.2]] [um [expr $y1-0.2]] [um [expr $x+0.2]] [um [expr $y2+0.2]]; paint m3 }
# via2 x y : joins a metal3 post to a metal2 bar
proc via2 {x y} { box [um [expr $x-0.15]] [um [expr $y-0.15]] [um [expr $x+0.15]] [um [expr $y+0.15]]; paint via2 }
# fill layer x1 y1 x2 y2 : fills any rectangle with a layer
proc fill {layer x1 y1 x2 y2} { box [um $x1] [um $y1] [um $x2] [um $y2]; paint $layer }
# pin name layer x y : puts a pin name on a wire
proc pin {name layer x y} { box [um $x] [um $y] [um [expr $x+0.1]] [um [expr $y+0.1]]; label $name c $layer; port make }
