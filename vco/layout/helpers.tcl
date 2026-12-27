# Drawing helpers for the ring VCO in Magic. Load with: source helpers.tcl    (all numbers in um)
# metal1 = short links, metal2 = horizontal wires (bar), metal3 = vertical wires (post)
proc um {v} { return [expr round($v*200)]i }
# dev type name x y W L extra : places a transistor with its lower left corner at x y
# extra: guard 1 = with guard ring, topc 0 / botc 0 = without the top / bottom gate contact
proc dev {type name x y w l args} {
  box [um $x] [um $y] [um $x] [um $y]
  eval magic::gencell sky130::sky130_fd_pr__${type}_01v8 $name w $w l $l nf 1 m 1 $args
}
# fill layer x1 y1 x2 y2 : fills a rectangle with a layer
proc fill {layer x1 y1 x2 y2} { box [um $x1] [um $y1] [um $x2] [um $y2]; paint $layer }
# bar y x1 x2 : horizontal metal2 wire, 0.4 um wide, centred on height y
proc bar {y x1 x2} { fill m2 $x1 [expr $y-0.2] $x2 [expr $y+0.2] }
# post x y1 y2 : vertical metal3 wire, 0.4 um wide, centred on x
proc post {x y1 y2} { fill m3 [expr $x-0.2] [expr $y1-0.2] [expr $x+0.2] [expr $y2+0.2] }
# via x y : joins a source or drain strip (metal1) to the metal2 above it
proc via {x y} {
  fill m1 [expr $x-0.13] [expr $y-0.16] [expr $x+0.13] [expr $y+0.16]
  fill via1 [expr $x-0.13] [expr $y-0.13] [expr $x+0.13] [expr $y+0.13]
}
# gvia x y : joins a gate contact (metal1) to the metal2 above it
proc gvia {x y} {
  fill m1 [expr $x-0.27] [expr $y-0.13] [expr $x+0.27] [expr $y+0.13]
  fill via1 [expr $x-0.2] [expr $y-0.13] [expr $x+0.2] [expr $y+0.13]
}
# via2 x y : joins a metal2 bar to a metal3 post
proc via2 {x y} { fill via2 [expr $x-0.15] [expr $y-0.15] [expr $x+0.15] [expr $y+0.15] }
# tap x y : joins a source or drain strip straight to a metal3 post (via, metal2 pad, via2)
proc tap {x y} { via $x $y; bar $y [expr $x-0.2] [expr $x+0.2]; via2 $x $y }
# tie xring xstrip y : metal1 link from a source strip to the side of a guard ring (GND or VDD)
proc tie {xr xs y} {
  if {$xr > $xs} {fill m1 [expr $xs-0.1] [expr $y-0.2] [expr $xr+0.15] [expr $y+0.2]} else {
                  fill m1 [expr $xr-0.15] [expr $y-0.2] [expr $xs+0.1] [expr $y+0.2]}
  fill viali [expr $xr-0.085] [expr $y-0.14] [expr $xr+0.085] [expr $y+0.14]
}
# pin name layer x y : puts a pin name on a wire
proc pin {name layer x y} { box [um $x] [um $y] [um [expr $x+0.1]] [um [expr $y+0.1]]; label $name c $layer; port make }
# stage name x : places one copy of vco_stage with its left edge at x
proc stage {name x} { box [um $x] 0 [um $x] 0; getcell vco_stage child 0 0; identify $name }
# link x : metal1 wire from the out of one stage (at x) to the in of the stage on its right
proc link {x} { fill m1 $x 4.68 [expr $x+1.6] 4.86 }
