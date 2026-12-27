# name_labels.tcl: names the pin labels of the five VCO stages in vco_core.sch
# Use: type   source /foss/designs/vco/name_labels.tcl   at the red xschem prompt.
# It joins the stages in a loop: n0 -> n1 -> n2 -> n3 -> n4 -> n0.
# A pin that already has a label gets it renamed. A pin without one gets a new label.
proc vco_name_labels {} {
  set stages {}
  set labels {}
  set n [xschem get instances]
  for {set i 0} {$i < $n} {incr i} {
    set sym [file tail [xschem getprop instance $i cell::name]]
    if {$sym eq "vco_stage.sym"} {
      lappend stages [xschem getprop instance $i name]
    } elseif {$sym eq "lab_pin.sym"} {
      lappend labels [xschem getprop instance $i name]
    }
  }
  set stages [lsort -dictionary $stages]
  set count [llength $stages]
  if {$count != 5} {
    puts "Found $count stage(s): $stages. Place exactly 5 copies of vco_stage, then run this again."
    return
  }
  if {[llength [lsort -unique $stages]] != 5} {
    puts "Two stages have the same name: $stages. Give each its own name, then run this again."
    return
  }
  # where each existing label sits
  foreach l $labels {
    set p [lrange [xschem instance_pin_coord $l name p] end-1 end]
    lappend at([expr {round([lindex $p 0])}],[expr {round([lindex $p 1])}]) $l
  }
  set k 0
  set new 0
  foreach s $stages {
    set nets [list vbp vbp vctrl vctrl VDD VDD GND GND in n$k out n[expr {($k + 1) % 5}]]
    foreach {pin net} $nets {
      set p [lrange [xschem instance_pin_coord $s name $pin] end-1 end]
      set x [expr {round([lindex $p 0])}]
      set y [expr {round([lindex $p 1])}]
      if {[info exists at($x,$y)]} {
        foreach l $at($x,$y) { xschem setprop instance $l lab $net }
      } else {
        set rot [expr {$pin in {VDD out GND} ? 2 : 0}]
        xschem instance devices/lab_pin.sym $x $y $rot 0 "name=lv${k}_$pin sig_type=std_logic lab=$net"
        incr new
      }
    }
    puts "$s: in = n$k, out = n[expr {($k + 1) % 5}]"
    incr k
  }
  xschem redraw
  puts "Done. Labels added: $new. Look at the drawing, then save with Ctrl+S."
}
vco_name_labels
