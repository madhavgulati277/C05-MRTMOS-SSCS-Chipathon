# relabel_pins.tcl
# Renames the chip schematic pins P1..P20 / VDD / GND to the YAML names pin1..pin22
# (pin14 = power, pin15 = ground). Names only - no wire, symbol or position is touched.
# Run:  tclsh /path/to/relabel_pins.tcl     (or:  source /path/to/relabel_pins.tcl  in the xschem console)

namespace eval relabel_pins {

# ---- 1. SETTINGS -------------------------------------------------------------
set proj /foss/designs/C05-MRTMOS-SSCS-Chipathon
set sch  $proj/MRTMOS_chip_final/MRTMOS_chip_final.sch
set bak  $proj/stray/pin_relabel_backup

# ---- 2. OLD NAME -> YAML NAME (the only table you may ever need to edit) -----
array set map {
  P1  pin16  P2  pin17  P3  pin18  P4  pin19  P5  pin20  P6  pin21  P7  pin22
  P8  pin1   P9  pin2   P10 pin3   P11 pin4   P12 pin5   P13 pin6   P14 pin7
  P15 pin8   P16 pin9   P17 pin10  P18 pin11  P19 pin12  P20 pin13
  P21 pin14  P22 pin15  VDD pin14  GND pin15
}

# ---- 3. READ THE SCHEMATIC (bytes are kept exactly as they are) --------------
set fh [open $sch r]
fconfigure $fh -translation binary
set data [read $fh]
close $fh

# ---- 4. GO THROUGH THE FILE LINE BY LINE -------------------------------------
array set n {pins 0 rails 0 wires 0}
set out {}
foreach line [split $data "\n"] {
  # 4a. the 22 pin symbols (iopin = pads, ipin = supplies): name, lab, pinnumber, sim_pinnumber, pad
  if {[regexp {^(C \{(?:iopin|ipin)\.sym\} [^\{]*\{)name=\S+ lab=(\S+) pinnumber=\d+ sim_pinnumber=\d+ pad=[^ \}]+(\}.*)$} $line -> head lab tail]} {
    if {![info exists map($lab)]} {error "pin '$lab' is not in the table - already relabelled?"}
    set new $map($lab)
    set num [string range $new 3 end]
    set line "${head}name=$new lab=$new pinnumber=$num sim_pinnumber=$num pad=$new$tail"
    incr n(pins)
  # 4b. every VDD / GND net label on the sheet
  } elseif {[regexp {^(C \{lab_(?:pin|wire)\.sym\} .*lab=)(VDD|GND)(\}.*)$} $line -> head lab tail]} {
    set line $head$map($lab)$tail
    incr n(rails)
  # 4c. the net name cached on each wire (N lines): P1..P20, VDD, GND
  } elseif {[regexp {^(N .*\{lab=)([^ \}]+)(\}.*)$} $line -> head lab tail] && [info exists map($lab)]} {
    set line $head$map($lab)$tail
    incr n(wires)
  }
  lappend out $line
}
set new [join $out "\n"]

# ---- 5. SELF-CHECK (nothing is written if this fails) ------------------------
if {[regexp {lab=(VDD|GND|P[0-9]+)[ \}]|name=P[0-9]+[ \}]} $new]} {error "an old name is still in the file"}
set pins {}
foreach {all p} [regexp -all -inline {C \{(?:iopin|ipin)\.sym\} [^\{]*\{name=(pin[0-9]+) } $new] {lappend pins $p}
set want {}
for {set i 1} {$i <= 22} {incr i} {lappend want pin$i}
if {[lsort -dictionary $pins] ne $want} {error "pins are not exactly pin1..pin22: $pins"}

# ---- 6. BACKUP, THEN WRITE ---------------------------------------------------
file mkdir $bak
file copy -force $sch $bak/
set fh [open $sch.tmp w]
fconfigure $fh -translation binary
puts -nonewline $fh $new
close $fh
file rename -force $sch.tmp $sch

puts "pins renamed          : $n(pins)"
puts "VDD/GND net labels    : $n(rails)"
puts "cached wire names     : $n(wires)"
puts "backup of the original: $bak/[file tail $sch]"
puts "Reload the schematic in xschem (File > Reload) before editing or saving it."

}
