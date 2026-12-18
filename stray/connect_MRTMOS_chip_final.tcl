# connect_MRTMOS_chip_final.tcl
# Makes the connections in your chip schematic so that its netlist matches
# chip_final_pin_connections.xlsx (= chip_final.svg).
#
# Run from a terminal (no window opens), in the folder that holds MRTMOS_chip_final.sch:
#   cd /foss/designs/C05-MRTMOS-SSCS-Chipathon/MRTMOS_chip_final && xschem -q -x --script connect_MRTMOS_chip_final.tcl
# (put this script in that folder, or give its full path after --script)
#
# Input : MRTMOS_chip_final.sch            (only read)
# Output: MRTMOS_chip_final_connected.sch  (new file next to it; stops if it already exists)
# Other places:  MRTMOS_IN=<in.sch> MRTMOS_OUT=<out.sch> xschem -q -x --script connect_MRTMOS_chip_final.tcl
#
# What it does
#   - keeps every amplifier, switch, decoder, ESD cell and power clamp exactly where it is
#     (same symbol, position, rotation, flip, properties; this is checked after saving)
#   - removes the old test parts: the three ideal caps C1 C2 C3, their 8 wires and the Vout test port;
#     the old test ports (Vin, ffVin+, ffVin-, ext_bias, P1 ...) become net labels / pad ports
#   - adds RN_buffer (x43) and the three MIM caps (C12, C23, CBUF) in the free space right of Gm3
#   - gives every pin its net: a net label at the pin (your own style); the wires you already had are kept;
#     four wires are added for the S7 -> Gm2 and S9 -> Gmff inputs (crossed, as in the netlist)
#   - puts each ESD cell between its pad port (P1..P20) and the core net, one cell per pad
#   - finds the decoder pins by NAME from your MG_decoder.sym (works with 16 or 36 pins)
#   - checks the net of every pin with xschem itself and stops WITHOUT saving if anything is wrong
#
# Last lines when everything is right:
#   UNCHANGED: 43 of 43 block instances identical to the input
#   PORTS: GND P1 P10 ... P9 Vdd
#   CHECK: <n> pins on 62 nets, 0 problems
#   SAVED: .../MRTMOS_chip_final_connected.sch
# Any line starting with ERROR or STOP means nothing was written (your input is never changed).

#==================== settings ====================
set ROOT /foss/designs/C05-MRTMOS-SSCS-Chipathon
# the schematic is taken from the folder you run this in; if it is not there, from ROOT/MRTMOS_chip_final
set DIR  [pwd]
set IN   [file join $DIR MRTMOS_chip_final.sch]
if {![file exists $IN]} {
  set DIR [file join $ROOT MRTMOS_chip_final]
  set IN  [file join $DIR MRTMOS_chip_final.sch]
}
set OUT  [file join $DIR MRTMOS_chip_final_connected.sch]
if {[info exists ::env(MRTMOS_IN)]}  { set IN  $::env(MRTMOS_IN) }
if {[info exists ::env(MRTMOS_OUT)]} { set OUT $::env(MRTMOS_OUT) }
set TMP "${OUT}.tmp"
set NET_VDD Vdd
set NET_GND GND

# MIM caps: PDK symbol and the size of the layout cell (w=100 l=100, 3 in parallel).
# Pin G is the top plate (left side "L" of the drawing), pin B the bottom plate (right side "R").
set MIM_SYM   symbols/cap_mim_2f0fF.sym
set MIM_PROPS {W=100e-6 L=100e-6 model=cap_mim_2f0fF spiceprefix=X m=3}

#==================== what to connect ====================
# instance in your .sch -> block of chip_final.svg
#   x3=Gm1  x1=Gm2  x2=Gm3  x5=Gmff  x41=decoder  x43=RN_buffer (new)
#   x11=S1  x12=S2  x14=S3  x15=S4  x16=S4 (2nd)  x17=S5  x10=S6
#   x13=S4' x18=S4' (2nd)  x19=S5'  x9=S7  x8=S8  x20=S9
#   instance pin net      (net names = node names of the Excel; Vdd/GND are added automatically)
set CONN {
  x3  Vin+ GM1_P    x3  Vin- GM1_N    x3  Vout GM1_OUT
  x1  Vin+ GM2_P    x1  Vin- GM2_N    x1  Vout GM2_OUT
  x2  Vin+ GM3_P    x2  Vin- GM3_N    x2  Vout GM3_OUT
  x5  Vin+ GMFF_P   x5  Vin- GMFF_N   x5  Vout GMFF_OUT   x5 ext_bias GMFF_AUX
  x43 Vin  BUF_IN   x43 Vout BUF_OUT
  C12  G GM1_OUT    C12  B CAP12_R
  C23  G CAP23_L    C23  B SIG3
  CBUF G BUF_IN     CBUF B CBUF_R
  x11 in CBUF_R     x11 out GM3_OUT   x11 Vin CTRL_S1
  x12 in BUF_OUT    x12 out GM3_OUT   x12 Vin CTRL_S2
  x14 in GM1_OUT    x14 out GM2_OUT   x14 Vin CTRL_S3
  x15 in CAP12_R    x15 out SIG2      x15 Vin CTRL_S4
  x13 in GM1_OUT    x13 out SIG2      x13 Vin CTRL_S4
  x16 in GM2_OUT    x16 out CAP23_L   x16 Vin CTRL_S4
  x18 in SIG3       x18 out COMP_P4   x18 Vin CTRL_S4
  x17 in GM1_OUT    x17 out COMP_P4   x17 Vin CTRL_S5
  x19 in COMP_P4    x19 out GM3_OUT   x19 Vin CTRL_S5
  x10 in GMFF_OUT   x10 out GM3_OUT   x10 Vin CTRL_S6
  x9  Vin_A SIG2    x9  Vin_B S7_B    x9  Vin_C GM2_P    x9  Vin_D GM2_N    x9  Vin CTRL_S7
  x8  Vin_A SIG3    x8  Vin_B S8_B    x8  Vin_C GM3_P    x8  Vin_D GM3_N    x8  Vin CTRL_S8
  x20 Vin_A S9_A    x20 Vin_B S9_B    x20 Vin_C GMFF_P   x20 Vin_D GMFF_N   x20 Vin CTRL_S9
}

# ESD cell -> pad port, core net (one cell per pad; the last two cells sit on the Vdd and GND pads)
set ESD {
  x42 P1  GM1_P     x33 P2  GM1_N     x34 P3  GM1_OUT   x29 P4  COMP_P4   x30 P5  BUF_OUT
  x44 P6  GM1_OUT   x35 P7  GM2_OUT   x36 P8  S7_B      x31 P9  S8_B      x32 P10 GM3_OUT
  x37 P11 S9_A      x38 P12 S9_B      x25 P13 GMFF_AUX  x26 P14 CTRL_S8
  x21 P15 DEC_15    x22 P16 DEC_16    x39 P17 DEC_17    x40 P18 DEC_18    x27 P19 DEC_19   x28 P20 DEC_20
  x23 Vdd Vdd       x24 GND GND
}

# pins that stay connected by a wire (no label added): the wires you already had (kept) and the new ones below
set WIRED {
  x2 Vin+  x2 Vin-  x8 Vin_C  x8 Vin_D  x5 Vout  x10 in  x2 Vout  x10 out
  x9 Vin_C x9 Vin_D x1 Vin+   x1 Vin-   x20 Vin_C x20 Vin_D x5 Vin+ x5 Vin-
}
# new wires (pin to pin).  S7 and S9 outputs cross to the opposite OTA input, as in the netlist.
set NEWWIRES {
  {x9 Vin_C x1 Vin+}  {x9 Vin_D x1 Vin-}
  {x20 Vin_C x5 Vin+} {x20 Vin_D x5 Vin-}
}
# nets that are made by a wire only (no label): their name is automatic (netN)
set UNNAMED {GM3_P GM3_N GMFF_OUT GM2_P GM2_N GMFF_P GMFF_N}

# old testbench parts to remove (name, symbol, x, y): all must be found exactly like this
set DROP_INST {
  {C1  capa.sym 480 100}  {C2  capa.sym -400 50}  {C3  capa.sym -1300 50}
  {p26 lab_pin.sym 480 130}  {p80 ipin.sym 550 200}
}
# old wires to remove (x1 y1 x2 y2): the ideal caps' wires and the old S7/S9 -> OTA wires
set DROP_WIRES {
  {-520 50 -430 50}  {-370 50 -260 50}  {-1420 50 -1330 50}  {-1270 50 -1220 50}
  {-920 50 -820 40}  {-920 110 -820 80}  {-1510 320 -1390 330}  {-1510 380 -1390 350}
}
# label of the output net renamed (name, symbol, x, y, old label, new label)
set RENAME {
  {p7 lab_pin.sym 480 70 Vout GM3_OUT}
}
# new blocks (name, symbol, x, y, properties) -- free space right of Gm3
set NEWINST [list \
  [list x43  [file join $ROOT RN_buffer RN_buffer.sym] 900 450 {}] \
  [list C12  $MIM_SYM 740  250 $MIM_PROPS] \
  [list C23  $MIM_SYM 900  250 $MIM_PROPS] \
  [list CBUF $MIM_SYM 1060 250 $MIM_PROPS] \
]
# power clamps: their pins are wired to the Vdd/GND rails already, only checked
set CLAMPS {x4 x6 x7}
set PORTS_EXPECTED {Vdd GND P1 P2 P3 P4 P5 P6 P7 P8 P9 P10 P11 P12 P13 P14 P15 P16 P17 P18 P19 P20}

#==================== helpers ====================
set ERRORS {}
set LAB 0
proc fail {msg} { global ERRORS; lappend ERRORS $msg; puts "ERROR: $msg" }
proc die {msg} { global TMP; puts "STOP: $msg"; catch {file delete $TMP}; exit 1 }
proc key {x y} { return [format "%.2f,%.2f" $x $y] }
proc is_supply {pin} {
  global NET_VDD NET_GND
  if {[regexp -nocase {^vdd} $pin]} { return $NET_VDD }
  if {[regexp -nocase {^(gnd|vss)$} $pin]} { return $NET_GND }
  return ""
}

# read a .sch into records (a record ends when its braces are balanced)
proc read_records {file} {
  set fd [open $file r]; set txt [read $fd]; close $fd
  set recs {}; set cur ""
  foreach line [split $txt "\n"] {
    if {$cur eq ""} { if {[string trim $line] eq ""} continue; set cur $line } else { append cur "\n" $line }
    set t [string map [list "\\\{" "" "\\\}" ""] $cur]
    if {[regexp -all {\{} $t] == [regexp -all {\}} $t]} { lappend recs $cur; set cur "" }
  }
  if {$cur ne ""} { lappend recs $cur }
  return $recs
}
proc parse_wire {rec} {
  if {[regexp {^N +(-?[0-9.]+) +(-?[0-9.]+) +(-?[0-9.]+) +(-?[0-9.]+)} $rec -> a b c d]} { return [list $a $b $c $d] }
  return {}
}
proc parse_inst {rec} {
  if {![regexp {^C \{([^\}]*)\} +(-?[0-9.]+) +(-?[0-9.]+) +([0-3]) +([01]) +\{(.*)\}$} $rec -> sym x y rot flip props]} { return {} }
  set name ""
  regexp {(?:^|\s)name=([^\s\}]+)} $props -> name
  return [list $sym $x $y $rot $flip $name $props]
}
proc is_label_sym {sym} { return [expr {[lsearch -exact {lab_pin.sym ipin.sym opin.sym iopin.sym} [file tail $sym]] >= 0}] }
# side of the block a pin is on (decides which way the net-name text points):
# the edge of the block's pin box that is nearest to the pin
array set PBOX {}
proc set_pbox {inst} {
  global PBOX PC PINS
  set xs {}; set ys {}
  foreach p $PINS($inst) { lassign $PC($inst,$p) px py; lappend xs $px; lappend ys $py }
  set PBOX($inst) [list [tcl::mathfunc::min {*}$xs] [tcl::mathfunc::max {*}$xs] [tcl::mathfunc::min {*}$ys] [tcl::mathfunc::max {*}$ys]]
}
proc side_of {inst px py} {
  global PBOX
  lassign $PBOX($inst) x0 x1 y0 y1
  if {$x1 == $x0} { return [expr {$py <= ($y0 + $y1) / 2.0 ? "T" : "B"}] }
  if {$y1 == $y0} { return [expr {$px <= ($x0 + $x1) / 2.0 ? "L" : "R"}] }
  set best L; set bd [expr {$px - $x0}]
  if {$x1 - $px < $bd} { set best R; set bd [expr {$x1 - $px}] }
  if {$py - $y0 < $bd} { set best T; set bd [expr {$py - $y0}] }
  if {$y1 - $py < $bd} { set best B; set bd [expr {$y1 - $py}] }
  return $best
}
proc add_label {net x y side} {
  global LAB
  switch $side { L {set rot 0; set flip 0} R {set rot 0; set flip 1} T {set rot 0; set flip 0} B {set rot 2; set flip 1} }
  incr LAB
  xschem instance lab_pin.sym $x $y $rot $flip "name=lc$LAB sig_type=std_logic lab=$net"
}
proc inst_pins {inst} {
  set out {}
  foreach p [xschem instance_pins $inst] { lappend out [string trim $p "{}"] }
  return $out
}
# every pin named in the tables must exist on the symbol
proc check_table_pins {insts} {
  global EXP PINS
  foreach key [array names EXP] {
    set c [string first , $key]
    set inst [string range $key 0 [expr {$c - 1}]]; set pin [string range $key [expr {$c + 1}] end]
    if {[lsearch -exact $insts $inst] < 0} continue
    if {[lsearch -exact $PINS($inst) $pin] < 0} { fail "$inst has no pin '$pin' (its pins: $PINS($inst))" }
  }
}

#==================== read the input ====================
if {![file exists $IN]}  { die "$IN not found" }
if {[file exists $OUT]}  { die "$OUT already exists. Move it to ./stray first; nothing was changed." }
set recs [read_records $IN]
set INSTS {}                       ;# {idx sym x y rot flip name props}
set WIRESL {}                      ;# {idx x1 y1 x2 y2}
set idx 0
foreach rec $recs {
  switch -- [string index $rec 0] {
    C { set p [parse_inst $rec]; if {$p eq {}} { die "cannot read this record: $rec" }; lappend INSTS [linsert $p 0 $idx] }
    N { set p [parse_wire $rec]; if {$p eq {}} { die "cannot read this wire: $rec" }; lappend WIRESL [linsert $p 0 $idx] }
  }
  incr idx
}
array set INST {}
foreach i $INSTS { set INST([lindex $i 6]) $i }
set nblocks 0
foreach i $INSTS { if {![is_label_sym [lindex $i 1]]} { incr nblocks } }
puts "READ : $IN  ([llength $INSTS] instances, [llength $WIRESL] wires)"

# the file must be the one this script was written for
foreach {n sym x y} {x1 RN_gm2_ota.sym -670 60  x2 RN_gm3_ota.sym 300 70  x3 MG_6T_OTA.sym -1570 50  x5 TG_gm_ff.sym -1240 340
                     x8 cmos_cross_switch.sym -110 80  x9 cmos_cross_switch.sym -1070 80  x20 cmos_cross_switch.sym -1660 350
                     x10 cmos_switch.sym -680 340  x41 MG_decoder.sym 1380 -160} {
  if {![info exists INST($n)]} { die "instance $n not found: this is not the schematic I worked on" }
  lassign $INST($n) k s2 x2_ y2_
  if {[file tail $s2] ne $sym || $x2_ != $x || $y2_ != $y} { die "$n is not $sym at $x $y: this is not the schematic I worked on" }
}
foreach n {x43 C12 C23 CBUF} { if {[info exists INST($n)]} { die "$n already exists in the input" } }
# every block of the file must be one this script knows, and every block named in the tables must be there
set EXPECT_SYM {x1 RN_gm2_ota x2 RN_gm3_ota x3 MG_6T_OTA x5 TG_gm_ff x41 MG_decoder
                x8 cmos_cross_switch x9 cmos_cross_switch x20 cmos_cross_switch
                x10 cmos_switch x11 cmos_switch x12 cmos_switch x14 cmos_switch x15 cmos_switch x16 cmos_switch x17 cmos_switch
                x13 cmos_neg_switch x18 cmos_neg_switch x19 cmos_neg_switch
                x4 MG_power_clamp_ESD x6 MG_power_clamp_ESD x7 MG_power_clamp_ESD}
foreach {inst pad core} $ESD { lappend EXPECT_SYM $inst MG_ESD_protection }
array set EXPSYM $EXPECT_SYM
foreach {inst sym} $EXPECT_SYM {
  if {![info exists INST($inst)]} { die "instance $inst not found: this is not the schematic I worked on" }
  set have [file rootname [file tail [lindex $INST($inst) 1]]]
  if {$have ne $sym} { die "$inst is a $have, expected $sym: this is not the schematic I worked on" }
}
foreach i $INSTS {
  set n [lindex $i 6]; set s [file tail [lindex $i 1]]
  if {[is_label_sym $s] || $s eq "capa.sym"} continue
  if {![info exists EXPSYM($n)]} { die "block $n ($s) is not known to this script: this is not the schematic I worked on" }
}
foreach {inst pin net} $CONN {
  if {[lsearch -exact {x43 C12 C23 CBUF} $inst] < 0 && ![info exists EXPSYM($inst)]} { die "table error: $inst is not a block of the schematic" }
}
foreach d $DROP_INST {
  lassign $d n sym x y
  if {![info exists INST($n)]} { die "old part $n not found: this is not the schematic I worked on" }
  lassign $INST($n) k s2 x2_ y2_
  if {[file tail $s2] ne $sym || $x2_ != $x || $y2_ != $y} { die "old part $n is not $sym at $x $y" }
}
foreach w $DROP_WIRES {
  set hit 0
  foreach e $WIRESL { if {[lrange $e 1 4] eq $w} { incr hit } }
  if {$hit != 1} { die "old wire $w found $hit times (expected 1)" }
}

#==================== pin positions of the placed blocks (read from YOUR symbols) ====================
xschem clear force schematic
xschem load $IN
set ALLBLOCKS {}
foreach i $INSTS { if {![is_label_sym [lindex $i 1]] && [lindex $i 1] ne "capa.sym"} { lappend ALLBLOCKS [lindex $i 6] } }
array set PINS {}
array set PC {}
foreach inst $ALLBLOCKS {
  set PINS($inst) [inst_pins $inst]
  if {[llength $PINS($inst)] == 0} { die "$inst: its symbol has no pins or was not found" }
  foreach p $PINS($inst) {
    lassign [xschem instance_pin_coord $inst name $p] n px py
    if {$n eq ""} { die "$inst: pin $p not found" }
    set PC($inst,$p) [list $px $py]
  }
  set_pbox $inst
}

#==================== net of every pin ====================
array set EXP {}                                     ;# EXP(inst,pin) = net
foreach {inst pin net} $CONN { set EXP($inst,$pin) $net }
foreach {inst pad core} $ESD {
  set EXP($inst,external_input_pin) $pad
  set EXP($inst,pin_facing_input)   $core
}
# decoder: by pin name
foreach p $PINS(x41) {
  if {[regexp {^P(1[5-9]|20)$} $p -> num]}   { set EXP(x41,$p) DEC_$num
  } elseif {[regexp {^S([1-7]|9)$} $p -> num]} { set EXP(x41,$p) CTRL_S$num
  } elseif {[is_supply $p] ne ""}              { set EXP(x41,$p) [is_supply $p]
  } else { fail "x41: decoder pin '$p' is not one of P15..P20, S1..S7, S9, Vdd*, GND" }
}
# supplies of every other block (new blocks are added later)
foreach inst $ALLBLOCKS {
  foreach p $PINS($inst) {
    if {![info exists EXP($inst,$p)]} {
      if {[is_supply $p] ne ""} { set EXP($inst,$p) [is_supply $p] } else { fail "$inst: pin $p has no net in this script" }
    }
  }
}
check_table_pins $ALLBLOCKS
if {[llength $ERRORS]} { die "[llength $ERRORS] error(s) above. Nothing was changed." }

# existing labels by position
array set LABAT {}
foreach i $INSTS {
  lassign $i k sym x y rot flip name props
  if {[is_label_sym $sym]} { lappend LABAT([key $x $y]) $k }
}
array set WIREDP {}
foreach {a b} $WIRED { set WIREDP($a,$b) 1 }

#==================== edit the records ====================
array set MODREC {}                                  ;# record index -> new text
array set DROPREC {}                                 ;# record index -> 1
set ADDLAB {}                                        ;# labels to add: {net x y side}
foreach pn $PORTS_EXPECTED { if {$pn ne "Vdd" && $pn ne "GND"} { set PORTNET($pn) 1 } }
set nrelab 0
foreach pinkey [lsort [array names EXP]] {
  set c [string first , $pinkey]
  set inst [string range $pinkey 0 [expr {$c - 1}]]; set pin [string range $pinkey [expr {$c + 1}] end]
  set net $EXP($pinkey)
  if {![info exists PC($inst,$pin)]} continue          ;# new blocks: done later
  if {[lsearch -exact $CLAMPS $inst] >= 0} continue
  lassign $PC($inst,$pin) px py
  set where [key $px $py]
  set have [expr {[info exists LABAT($where)] ? $LABAT($where) : {}}]
  if {[info exists WIREDP($inst,$pin)]} {
    if {[llength $have]} { fail "$inst.$pin should be wired but has a label at the pin" }
    continue
  }
  if {[llength $have] > 1} { fail "$inst.$pin: more than one label at the pin" ; continue }
  if {[llength $have] == 0} {
    lappend ADDLAB [list $net $px $py [side_of $inst $px $py]]
    continue
  }
  set k [lindex $have 0]
  set ie [lsearch -exact -index 0 $INSTS $k]
  lassign [lindex $INSTS $ie] k sym lx ly lrot lflip lname lprops
  regexp {lab=([^\s\}]+)} $lprops -> oldlab
  set isport [info exists PORTNET($net)]
  set wantsym [expr {$isport ? "ipin.sym" : "lab_pin.sym"}]
  if {[file tail $sym] eq $wantsym && $oldlab eq $net} continue            ;# already right: not touched
  if {[file tail $sym] eq $wantsym} {
    regsub {lab=[^\s\}]+} $lprops "lab=$net" newprops
    set MODREC($k) "C \{$sym\} $lx $ly $lrot $lflip \{$newprops\}"
  } elseif {$isport} {
    set MODREC($k) "C \{ipin.sym\} $lx $ly $lrot $lflip \{name=$lname lab=$net\}"
  } else {
    set MODREC($k) "C \{lab_pin.sym\} $lx $ly $lrot $lflip \{name=$lname sig_type=std_logic lab=$net\}"
  }
  incr nrelab
}
# renamed output label
foreach r $RENAME {
  lassign $r n sym x y oldl newl
  if {![info exists INST($n)]} { die "label $n not found" }
  lassign $INST($n) k s2 x2_ y2_ rot flip name props
  regexp {lab=([^\s\}]+)} $props -> curl
  if {[file tail $s2] ne $sym || $x2_ != $x || $y2_ != $y || $curl ne $oldl} { die "label $n is not '$oldl' at $x $y" }
  regsub {lab=[^\s\}]+} $props "lab=$newl" np
  set MODREC($k) "C \{$s2\} $x2_ $y2_ $rot $flip \{$np\}"
  incr nrelab
}
foreach d $DROP_INST { set DROPREC([lindex $INST([lindex $d 0]) 0]) 1 }
foreach w $DROP_WIRES { foreach e $WIRESL { if {[lrange $e 1 4] eq $w} { set DROPREC([lindex $e 0]) 1 } } }
# the kept wires of the output net carried the old name Vout: rename that tag (geometry untouched)
set nwtag 0
foreach e $WIRESL {
  set k [lindex $e 0]
  if {[info exists DROPREC($k)]} continue
  set rec [lindex $recs $k]
  if {[regexp {lab=Vout\}$} $rec]} { regsub {lab=Vout\}$} $rec "lab=GM3_OUT\}" rec; set MODREC($k) $rec; incr nwtag }
}
if {[llength $ERRORS]} { die "[llength $ERRORS] error(s) above. Nothing was changed." }

set fd [open $TMP w]
set k 0
foreach rec $recs {
  if {[info exists DROPREC($k)]} { incr k; continue }
  if {[info exists MODREC($k)]} { set rec $MODREC($k) }
  puts $fd $rec
  incr k
}
close $fd
puts "EDIT : dropped [array size DROPREC] old records (3 ideal caps, [llength $DROP_WIRES] wires, 2 old labels), relabelled $nrelab, retagged $nwtag wires, [llength $ADDLAB] labels to add"

#==================== add the new parts ====================
xschem clear force schematic
xschem load $TMP
foreach n $NEWINST {
  lassign $n name sym x y props
  xschem instance $sym $x $y 0 0 "name=$name $props"
  set PINS($name) [inst_pins $name]
  if {[llength $PINS($name)] == 0} { die "$name: symbol $sym not found" }
  foreach p $PINS($name) {
    lassign [xschem instance_pin_coord $name name $p] nn px py
    set PC($name,$p) [list $px $py]
    if {![info exists EXP($name,$p)]} {
      if {[is_supply $p] ne ""} { set EXP($name,$p) [is_supply $p] } else { fail "$name: pin $p has no net in this script" }
    }
  }
  set_pbox $name
  foreach p $PINS($name) {
    lassign $PC($name,$p) px py
    lappend ADDLAB [list $EXP($name,$p) $px $py [side_of $name $px $py]]
  }
}
check_table_pins {x43 C12 C23 CBUF}
if {[llength $ERRORS]} { die "[llength $ERRORS] error(s) above. Nothing was saved." }
foreach l $ADDLAB { lassign $l net x y side; add_label $net $x $y $side }
foreach w $NEWWIRES {
  lassign $w i1 p1 i2 p2
  lassign $PC($i1,$p1) ax ay; lassign $PC($i2,$p2) bx by
  xschem wire $ax $ay $bx $by
}
if {[llength $ERRORS]} { die "[llength $ERRORS] error(s) above. Nothing was saved." }

#==================== check every pin ====================
xschem rebuild_connectivity
array set NETS {}                                    ;# net -> list of inst.pin
foreach pinkey [array names EXP] { lappend NETS($EXP($pinkey)) $pinkey }
set npins 0
array set GOT {}                                     ;# net -> name xschem gives it
foreach net [lsort [array names NETS]] {
  set names {}
  foreach pinkey $NETS($net) {
    set c [string first , $pinkey]
    set inst [string range $pinkey 0 [expr {$c - 1}]]; set pin [string range $pinkey [expr {$c + 1}] end]
    set got [xschem instance_net $inst $pin]
    lappend names $got; incr npins
    if {[lsearch -exact $UNNAMED $net] < 0 && $got ne $net} { fail "$inst.$pin is on net '$got', expected '$net'" }
  }
  set u [lsort -unique $names]
  if {[llength $u] != 1} { fail "net $net is split: $u" }
  set GOT($net) [lindex $u 0]
  if {[lsearch -exact $UNNAMED $net] >= 0 && ![regexp {^#?net[0-9]+$} $GOT($net)]} { fail "net $net should be wire-only but is named '$GOT($net)'" }
}
set seen {}
foreach net [array names GOT] {
  if {[lsearch -exact $seen $GOT($net)] >= 0} { fail "two different nets share the name $GOT($net)" }
  lappend seen $GOT($net)
}
puts "CHECK: $npins pins on [array size NETS] nets, [llength $ERRORS] problems so far"
if {[llength $ERRORS]} { die "[llength $ERRORS] error(s) above. Nothing was saved." }

#==================== save and compare with the input ====================
xschem saveas $OUT schematic
file delete $TMP
set recs2 [read_records $OUT]
array set INST2 {}
set ports2 {}; set labs2 {}
foreach rec $recs2 {
  if {[string index $rec 0] ne "C"} continue
  set p [parse_inst $rec]
  if {$p eq {}} { fail "cannot read the saved record: $rec"; continue }
  lassign $p sym x y rot flip name props
  if {[is_label_sym $sym]} {
    regexp {lab=([^\s\}]+)} $props -> l
    lappend labs2 $l
    if {[file tail $sym] ne "lab_pin.sym"} { lappend ports2 $l }
  } else { set INST2($name) $p }
}
# 1. no instance lost, none unexpected
set want {}
foreach n $ALLBLOCKS { lappend want $n }
foreach n $NEWINST { lappend want [lindex $n 0] }
foreach n $want { if {![info exists INST2($n)]} { fail "$n is missing in the saved file" } }
foreach n [array names INST2] { if {[lsearch -exact $want $n] < 0} { fail "unexpected instance $n in the saved file" } }
# 2. every block of your file is identical (symbol, position, rotation, flip, properties)
set same 0
foreach n $ALLBLOCKS {
  lassign $INST($n) k sym x y rot flip name props
  if {![info exists INST2($n)]} continue
  lassign $INST2($n) sym2 x2 y2 rot2 flip2 name2 props2
  if {$sym2 eq $sym && $x2 == $x && $y2 == $y && $rot2 == $rot && $flip2 == $flip && [string trim $props2] eq [string trim $props]} { incr same } else { fail "$n changed: $sym $x $y $rot $flip -> $sym2 $x2 $y2 $rot2 $flip2" }
}
# 3. ports: exactly Vdd, GND and P1..P20
if {[lsort $ports2] ne [lsort $PORTS_EXPECTED]} { fail "ports are [lsort $ports2], expected [lsort $PORTS_EXPECTED]" }
# 4. no testbench name left
foreach l $labs2 {
  if {[lsearch -exact {Vin Vin+ Vin- in out Vout ffVin- ffVin+ ext_bias} $l] >= 0} { fail "old label '$l' is still in the file" }
}
puts "UNCHANGED: $same of [llength $ALLBLOCKS] block instances identical to the input"
puts "PORTS: [lsort $ports2]"
if {[llength $ERRORS]} { catch {file delete $OUT}; puts "STOP: [llength $ERRORS] error(s) above. The new file was deleted again; your input is untouched."; exit 1 }
puts "CHECK: $npins pins on [array size NETS] nets, 0 problems"
puts "SAVED: $OUT"
