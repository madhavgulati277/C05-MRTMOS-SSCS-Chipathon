# =============================================================================
#  decoder_relabel.tcl  (version 3)  -  put the schematic's pin names on MG_decoder_Layout
#
#  Start Magic in the MG_decoder folder, then in the Magic console:
#        source decoder_relabel.tcl
#  (or paste the whole file into the console).
#  To only check and print the plan, without changing anything:
#        set drl_dry 1
#        source decoder_relabel.tcl
#  (then  unset drl_dry  before the real run)
#
#  Only labels change.  The gates and the wires are not touched.
#   1. The 6 input port labels get the schematic names, in this order so that
#      no two labels ever share a name:
#          P19->P20   P17->P19   P16->P18   P15->P17   P14->P16   P13->P15
#      (port number, class and use are kept)
#   2. The output labels S1 S2 S3 S6 S9 sit on "space": attached to nothing, so
#      they are not pins today.  Each is moved onto the output of its gate:
#          S1 -> MG_and_gate_10/Vout   S2 -> MG_and_gate_11/Vout
#          S3 -> MG_and_gate_12/Vout   S6 -> MG_or_gate_4/Vout
#          S9 -> MG_and_gate_9/Vout
#      Magic attaches a label only to paint in the same cell, so a patch of metal
#      is painted under the label.  The patch is cut to lie INSIDE metal the gate
#      already has at its Vout label, so the flattened layout does not change.
#      Same port number, class output, use signal.
#   3. A copy of MG_decoder_Layout.mag is saved first; then the cell is saved,
#      extracted to MG_decoder_layout.spice and checked.
#  Everything is checked BEFORE the first change; if anything is unexpected the
#  script stops with the reason and nothing is changed.
#  Running it again is safe: what is already done is skipped.
#  The "units" setting of your Magic session is switched to internal while it runs
#  and put back at the end.
# =============================================================================

namespace eval ::drl {
    variable top MG_decoder_Layout
    variable renames {P19 P20 P17 P19 P16 P18 P15 P17 P14 P16 P13 P15}
    variable outputs {
        S1  7 MG_and_gate_10 MG_and_gate
        S2  8 MG_and_gate_11 MG_and_gate
        S3  9 MG_and_gate_12 MG_and_gate
        S6 10 MG_or_gate_4   MG_or_gate
        S9 11 MG_and_gate_9  MG_and_gate
    }
    variable dry 0
    if {[info exists ::drl_dry]} {set dry $::drl_dry}
    variable saved_units {}
    variable scale {1 1}
    variable pcache
    array set pcache {}
}

# ---- small helpers -----------------------------------------------------------------

proc ::drl::fail {msg} {
    return -code error -errorcode DRLSTOP $msg
}

# {a b c d e f}: x' = a x + b y + c ,  y' = d x + e y + f   (as in a .mag "transform" line)
proc ::drl::xf_rect {tr r} {
    lassign $tr a b c d e f
    lassign $r x1 y1 x2 y2
    set xs {}
    set ys {}
    foreach {x y} [list $x1 $y1 $x2 $y1 $x1 $y2 $x2 $y2] {
        lappend xs [expr {$a * $x + $b * $y + $c}]
        lappend ys [expr {$d * $x + $e * $y + $f}]
    }
    set xs [lsort -integer $xs]
    set ys [lsort -integer $ys]
    return [list [lindex $xs 0] [lindex $ys 0] [lindex $xs end] [lindex $ys end]]
}

proc ::drl::inter {r s} {
    lassign $r a1 b1 a2 b2
    lassign $s c1 d1 c2 d2
    set x1 [expr {max($a1, $c1)}]
    set y1 [expr {max($b1, $d1)}]
    set x2 [expr {min($a2, $c2)}]
    set y2 [expr {min($b2, $d2)}]
    if {$x2 <= $x1 || $y2 <= $y1} {return {}}
    return [list $x1 $y1 $x2 $y2]
}

# findlabel gives a point label a one-unit box; do the same to the numbers from a file
proc ::drl::labbox {r} {
    lassign $r x1 y1 x2 y2
    if {$x1 == $x2} {incr x2}
    if {$y1 == $y2} {incr y2}
    return [list $x1 $y1 $x2 $y2]
}

# ---- reading a .mag file -------------------------------------------------------------
# returns a dict:  magscale {a b}   rects {layer {rect rect ...} ...}
#                  labels {{layer x1 y1 x2 y2 text} ...}   uses {inst {cell transform array} ...}
proc ::drl::parse_mag {file} {
    set fh [open $file r]
    set data [read $fh]
    close $fh
    set magscale {1 1}
    set rects [dict create]
    set labels {}
    set uses [dict create]
    set sect ""
    set cur ""
    foreach line [split $data "\n"] {
        set t [regexp -all -inline {\S+} $line]
        if {![llength $t]} continue
        set k [lindex $t 0]
        if {$k eq "<<"} {
            set sect [lindex $t 1]
            set cur ""
            continue
        }
        switch -- $k {
            magscale {set magscale [lrange $t 1 2]}
            rect {
                if {$sect ne "" && $sect ni {labels properties end checkpaint}} {
                    dict lappend rects $sect [lrange $t 1 4]
                }
            }
            rlabel - flabel {
                lappend labels [list [lindex $t 1] {*}[lrange $t 2 5] [lindex $t end]]
            }
            use {
                set cur [lindex $t 2]
                dict set uses $cur [list [lindex $t 1] {1 0 0 0 1 0} 0]
            }
            transform {
                if {$cur ne ""} {
                    set u [dict get $uses $cur]
                    dict set uses $cur [list [lindex $u 0] [lrange $t 1 6] [lindex $u 2]]
                }
            }
            array {
                if {$cur ne ""} {
                    set u [dict get $uses $cur]
                    dict set uses $cur [list [lindex $u 0] [lindex $u 1] 1]
                }
            }
        }
    }
    return [dict create magscale $magscale rects $rects labels $labels uses $uses]
}

# all rectangles of one layer of a cell, in the coordinates of that cell, sub-cells included
# (their transform lines applied).  Arrays and cells with another magscale are skipped.
proc ::drl::flat_rects {here cell layer {depth 0}} {
    variable pcache
    variable scale
    if {![info exists pcache($cell)]} {
        set f $here/$cell.mag
        if {![file exists $f]} {return {}}
        set pcache($cell) [parse_mag $f]
    }
    set pi $pcache($cell)
    if {[dict get $pi magscale] ne $scale} {return {}}
    set res {}
    if {[dict exists [dict get $pi rects] $layer]} {
        set res [dict get [dict get $pi rects] $layer]
    }
    if {$depth < 4} {
        dict for {inst u} [dict get $pi uses] {
            lassign $u child tr arr
            if {$arr} continue
            foreach r [flat_rects $here $child $layer [expr {$depth + 1}]] {
                lappend res [xf_rect $tr $r]
            }
        }
    }
    return $res
}

# ---- talking to Magic -----------------------------------------------------------------

# Magic reads un-suffixed numbers according to "snap" (lambda by default) but prints
# box values in internal units, so every number given to Magic here carries an "i"
# (= internal units), and the display units are set to internal while the script runs.
proc ::drl::modes_set {} {
    variable saved_units
    set saved_units {}
    catch {set saved_units [units]}
    catch {units internal}
}

proc ::drl::modes_restore {} {
    variable saved_units
    if {[llength $saved_units]} {
        set type [lindex $saved_units 0]
        if {$type eq "default"} {
            catch {units default}
        } elseif {[llength $saved_units] > 1} {
            catch {units $type [lindex $saved_units 1]}
        } else {
            catch {units $type}
        }
    }
}

# Move the box onto a label (hierarchical names like MG_and_gate_10/Vout work) and return
# the box; "" if the label does not exist.  The box is parked far away first and READ BACK,
# and findlabel leaves the box alone when the label is missing, so "unchanged" = missing.
proc ::drl::find {name} {
    box values -500000i -500000i -500000i -500000i
    set parked [box values]
    findlabel $name
    set b [box values]
    if {$b eq $parked} {return ""}
    return $b
}

# decoder-level labels under the box, as {name layer cell} entries.  Only names like
# P13 or S1 are kept: the decoder cell has no other labels, so anything else that
# 'what' reports (Vout, Vin_A ...) belongs to a gate inside and is ignored.
proc ::drl::labels_here {} {
    select clear
    select area label
    set l {}
    foreach e [lindex [what -list] 1] {
        if {[regexp {^[PS][0-9]+$} [lindex $e 0]]} {lappend l $e}
    }
    return $l
}

# is the label called $name sitting alone under the box?   -> its layer, or ""
proc ::drl::layer_of {name} {
    set l [labels_here]
    if {[llength $l] != 1} {return ""}
    set e [lindex $l 0]
    if {[lindex $e 0] ne $name} {return ""}
    return [lindex $e 1]
}

# ---- the whole job ----------------------------------------------------------------------

proc ::drl::run {} {
    variable top
    variable renames
    variable outputs
    variable dry
    variable scale
    variable pcache
    array unset pcache
    set here [pwd]
    puts "\n==== decoder_relabel v3: folder $here"
    foreach f [list $top.mag MG_and_gate.mag MG_or_gate.mag] {
        if {![file exists $here/$f]} {
            fail "$f is not in this folder.  cd to MG_decoder (cd /path/to/MG_decoder) and source again."
        }
    }
    if {![file writable $here/$top.mag]} {
        fail "$top.mag is read-only (check its permissions: ls -l $top.mag).  Nothing can be saved."
    }
    load $top
    set pf [parse_mag $here/$top.mag]
    set scale [dict get $pf magscale]
    set flabels [dict get $pf labels]

    # ---- 0. does Magic's box agree with the file?  (units, and unsaved changes) ----
    set cal ""
    foreach n {P13 P15 P20 P19} {
        foreach fl $flabels {
            if {[lindex $fl 5] eq $n && $cal eq ""} {set cal [list $n [lrange $fl 1 4]]}
        }
    }
    if {$cal eq ""} {fail "none of the labels P13 P15 P19 P20 is in $top.mag"}
    lassign $cal calname calrect
    set b [find $calname]
    if {$b eq ""} {
        fail "label $calname is in $top.mag but Magic cannot find it in the window.  Save first:  save $top  and source again."
    }
    if {$b ne [labbox $calrect]} {
        fail "Magic reports label $calname at {$b} but the file has {[labbox $calrect]}.\nEither the layout in the window has unsaved changes (run:  save $top  and source again) or the units differ."
    }
    puts "box check ok: label $calname is at {$b}, same as in the file"

    # ---- 1. which input labels exist? ------------------------------------------------
    set have {}
    foreach n {P13 P14 P15 P16 P17 P18 P19 P20} {
        if {[find $n] ne ""} {lappend have $n}
    }
    puts "input labels found: $have"
    if {$have eq {P13 P14 P15 P16 P17 P19}} {
        set do_inputs 1
    } elseif {$have eq {P15 P16 P17 P18 P19 P20}} {
        set do_inputs 0
        puts "inputs already renamed - skipped"
    } else {
        fail "unexpected set of input labels: expected P13 P14 P15 P16 P17 P19 (before) or P15 P16 P17 P18 P19 P20 (after)."
    }
    foreach n {P13 P14 P15 P16 P17 P19 P20 S1 S2 S3 S6 S9} {
        set c 0
        foreach fl $flabels {if {[lindex $fl 5] eq $n} {incr c}}
        if {$c > 1} {fail "$top.mag has $c labels named $n.  Remove the extra ones first."}
    }
    if {$do_inputs} {
        foreach {old new} $renames {
            set b [find $old]
            if {$b eq ""} {fail "label $old not found"}
            if {[layer_of $old] eq ""} {fail "the box on label $old holds other decoder labels too; cannot rename safely"}
        }
        select clear
    }

    # ---- 2. outputs: read-only check of everything that will be done -------------------
    set plan {}
    foreach {s port inst cell} $outputs {
        set b [find $s]
        if {$b eq ""} {fail "label $s not found in $top"}
        set lay [layer_of $s]
        select clear
        if {$lay eq ""} {fail "the box on label $s holds other decoder labels too; cannot move it safely"}
        if {$lay ne "space"} {
            puts "$s is already on $lay - left alone"
            continue
        }
        # the gate: its Vout label, its metal, and where the instance sits
        set gf $here/$cell.mag
        set gi [parse_mag $gf]
        if {[dict get $gi magscale] ne [dict get $pf magscale]} {
            fail "$cell.mag has magscale {[dict get $gi magscale]} but $top.mag has {[dict get $pf magscale]}"
        }
        set vl {}
        foreach gl [dict get $gi labels] {if {[lindex $gl 5] eq "Vout"} {lappend vl $gl}}
        if {![llength $vl]} {fail "$cell.mag has no label named Vout"}
        if {![dict exists [dict get $pf uses] $inst]} {fail "instance $inst is not in $top.mag"}
        lassign [dict get [dict get $pf uses] $inst] ucell utr uarr
        if {$ucell ne $cell || $uarr} {fail "instance $inst is not a plain instance of $cell"}
        # does Magic see the gate's Vout label where the file and the instance transform say?
        set fb [find $inst/Vout]
        if {$fb eq ""} {fail "Magic cannot find $inst/Vout"}
        set match {}
        set expects {}
        foreach gl $vl {
            set e [labbox [xf_rect $utr [lrange $gl 1 4]]]
            lappend expects "{$e}"
            if {$e eq $fb && $match eq ""} {set match $gl}
        }
        if {$match eq ""} {
            fail "$inst/Vout is at {$fb} in Magic but the files say [join $expects { or }].\nThe layout in the window may have unsaved changes (run:  save $top  and source again)."
        }
        set vlayer [lindex $match 0]
        set vrect [lrange $match 1 4]
        set expect $fb
        set metal [flat_rects $here $cell $vlayer]
        if {$vlayer eq "space" || ![llength $metal]} {
            fail "the Vout label of $cell is on '$vlayer' and $cell.mag (with its sub-cells) has no such metal"
        }
        # patch: the part of the label that lies inside ONE existing metal rectangle of the gate
        set lb [labbox $vrect]
        lassign $lb lx1 ly1 lx2 ly2
        set cx2 [expr {$lx1 + $lx2}]
        set cy2 [expr {$ly1 + $ly2}]
        set patch {}
        foreach r $metal {
            lassign $r rx1 ry1 rx2 ry2
            if {2*$rx1 <= $cx2 && $cx2 <= 2*$rx2 && 2*$ry1 <= $cy2 && $cy2 <= 2*$ry2} {
                set patch [inter $lb $r]
                if {$patch ne ""} break
            }
        }
        if {$patch eq ""} {
            fail "the Vout label of $cell ({$vrect}) is not over any $vlayer metal of $cell.mag or its sub-cells; place $s by hand"
        }
        set patchT [xf_rect $utr $patch]
        lappend plan [list $s $port $inst $vlayer $patchT $lb]
        puts "plan: $s -> $inst/Vout on $vlayer, patch {$patchT} (label {$expect})"
    }
    if {$do_inputs} {
        foreach {old new} $renames {puts "plan: rename $old -> $new"}
    }

    if {!$do_inputs && ![llength $plan]} {
        puts "nothing to change - only extracting and checking"
        if {!$dry} {
            extract all
            ext2spice lvs
            ext2spice -o MG_decoder_layout.spice
            check $here/MG_decoder_layout.spice $here/MG_decoder.spice
        }
        return
    }
    if {$dry} {
        puts "\nDRY RUN: all checks passed, nothing was changed.  To apply:  unset drl_dry  and source again."
        return
    }

    # ---- backup, outside the repository ---------------------------------------------
    if {[catch {set stamp [clock format [clock seconds] -format %Y%m%d_%H%M%S]}]} {
        set stamp [exec date +%Y%m%d_%H%M%S]
    }
    set bk [file join [file dirname [file dirname $here]] _relabel_backup_$stamp]
    file mkdir $bk
    file copy -force $here/$top.mag $bk/$top.mag
    puts "backup of $top.mag: $bk"
    set restore "If anything looks wrong: close Magic, copy $bk/$top.mag back over $here/$top.mag."

    # ---- 1. rename inputs --------------------------------------------------------------
    if {$do_inputs} {
        foreach {old new} $renames {
            set b0 [find $old]
            if {$b0 eq "" || [layer_of $old] eq ""} {fail "at $old: label not found / not alone.  $restore"}
            setlabel text $new
            select clear
            set b1 [find $new]
            if {$b1 ne $b0} {fail "renaming $old to $new did not take effect.  $restore"}
            puts "renamed $old -> $new"
        }
    }

    # ---- 2. outputs onto their gate outputs -------------------------------------------
    foreach p $plan {
        lassign $p s port inst vlayer patchT lb
        set b [find $s]
        if {$b eq "" || [layer_of $s] ne "space"} {fail "at $s: label not found / not alone.  $restore"}
        delete
        select clear
        lassign $patchT px1 py1 px2 py2
        box values ${px1}i ${py1}i ${px2}i ${py2}i
        if {[box values] ne $patchT} {fail "at $s: could not place the box at {$patchT} (got {[box values]}).  $restore"}
        paint $vlayer
        label $s c $vlayer
        if {[layer_of $s] ne $vlayer} {fail "at $s: the label did not attach to $vlayer.  $restore"}
        port make $port
        port class output
        port use signal
        select clear
        puts "$s -> $inst/Vout on $vlayer (port $port)"
    }

    # ---- 3. save, extract, check ---------------------------------------------------------
    save $top
    extract all
    ext2spice lvs
    ext2spice -o MG_decoder_layout.spice
    check $here/MG_decoder_layout.spice $here/MG_decoder.spice
}

proc ::drl::main {} {
    modes_set
    set rc [catch {run} err opts]
    modes_restore
    if {$rc} {
        if {[dict get $opts -errorcode] eq "DRLSTOP"} {
            puts "\nSTOP: $err"
        } else {
            puts "\nSCRIPT ERROR: $err"
            puts [dict get $opts -errorinfo]
        }
        puts "Nothing after this point was done."
    }
}

# ---- netlist helpers ---------------------------------------------------------------
proc ::drl::readnet {file} {
    set fh [open $file r]
    set data [read $fh]
    close $fh
    # join continuation lines
    regsub -all {\n\+} $data " " data
    return [split $data "\n"]
}

# pins of .subckt NAME (also accepts the commented **.subckt of xschem)
proc ::drl::subckt_pins {lines name} {
    foreach line $lines {
        set t [regexp -all -inline {\S+} $line]
        if {[llength $t] >= 2 && [string tolower [string trimleft [lindex $t 0] *]] eq ".subckt" && [lindex $t 1] eq $name} {
            set p {}
            foreach w [lrange $t 2 end] {if {![string match *=* $w]} {lappend p $w}}
            return $p
        }
    }
    return {}
}

# instance lines {name nets cell} inside subckt NAME
proc ::drl::instances {lines name} {
    set in 0
    set res {}
    foreach line $lines {
        set t [regexp -all -inline {\S+} $line]
        if {![llength $t]} continue
        set k [string tolower [string trimleft [lindex $t 0] *]]
        if {$k eq ".subckt"} {set in [expr {[lindex $t 1] eq $name}]; continue}
        if {$k eq ".ends"} {set in 0; continue}
        if {$in && [string match -nocase x* [lindex $t 0]]} {
            set nets {}
            foreach w [lrange $t 1 end-1] {if {![string match *=* $w]} {lappend nets $w}}
            set cell [lindex $t end]
            if {[string match *=* $cell]} {
                # parameters after the cell name: cell is the last token without '='
                set cell ""
                foreach w [lrange $t 1 end] {if {![string match *=* $w]} {set cell $w}}
                set nets [lrange $nets 0 end-1]
            }
            lappend res [list [lindex $t 0] $nets $cell]
        }
    }
    return $res
}

proc ::drl::check {lay sch} {
    variable top
    variable outputs
    puts "\n==== check of [file tail $lay]"
    set L [readnet $lay]
    set ports [subckt_pins $L $top]
    puts "pins of $top: $ports"
    set want {P15 P16 P17 P18 P19 P20 S1 S2 S3 S4 S5 S6 S7 S9}
    set missing {}
    foreach w $want {if {[lsearch -exact $ports $w] < 0} {lappend missing $w}}
    if {[llength $missing]} {puts "  MISSING pins: $missing"} else {puts "  all 14 signal pins present"}

    set inst [instances $L $top]
    set pin_and [subckt_pins $L MG_and_gate]
    set pin_or [subckt_pins $L MG_or_gate]
    foreach {s port iname cell} $outputs {
        set p [expr {$cell eq "MG_and_gate" ? $pin_and : $pin_or}]
        set vi [lsearch -exact $p Vout]
        set nets {}
        foreach i $inst {if {[lindex $i 0] eq "X$iname"} {set nets [lindex $i 1]}}
        set pos [lsearch -exact $nets $s]
        if {$pos < 0} {
            puts [format "  %-3s on %s/Vout : NOT CONNECTED (nets of that gate: %s)" $s $iname $nets]
        } elseif {$vi < 0} {
            puts [format "  %-3s is on pin %d of %s  (this netlist has no .subckt %s, so the pin name cannot be checked)" $s [expr {$pos + 1}] $iname $cell]
        } elseif {$pos == $vi} {
            puts [format "  %-3s on %s/Vout : OK" $s $iname]
        } else {
            puts [format "  %-3s is on the WRONG pin of %s (pin %d; Vout is pin %d)" $s $iname [expr {$pos + 1}] [expr {$vi + 1}]]
        }
    }

    # how many gate pins each pin net drives, layout vs schematic (schematic only read)
    if {[file exists $sch]} {
        set S [readnet $sch]
        set sinst [instances $S MG_decoder]
        puts "\n  gate pins on each pin net (layout / schematic):"
        set bad 0
        foreach w $want {
            set a 0; set b 0
            foreach i $inst {foreach n [lindex $i 1] {if {$n eq $w} {incr a}}}
            foreach i $sinst {foreach n [lindex $i 1] {if {$n eq $w} {incr b}}}
            if {$a != $b} {incr bad}
            puts [format "    %-4s %2d / %2d  %s" $w $a $b [expr {$a == $b ? "" : "<-- differs"}]]
        }
        if {!$bad} {puts "  all pin nets reach the same number of gate pins as in the schematic"}
    }

    # power: one Vdd net and one GND net expected
    set vdd {}
    set gnd {}
    foreach i $inst {
        set cell [lindex $i 2]
        set p [subckt_pins $L $cell]
        set vi [lsearch -exact $p Vdd]
        set gi [lsearch -exact $p GND]
        if {$vi >= 0} {set n [lindex [lindex $i 1] $vi]; if {[lsearch -exact $vdd $n] < 0} {lappend vdd $n}}
        if {$gi >= 0} {set n [lindex [lindex $i 1] $gi]; if {[lsearch -exact $gnd $n] < 0} {lappend gnd $n}}
    }
    if {[llength $vdd] || [llength $gnd]} {
        puts "\n  gate Vdd pins sit on [llength $vdd] separate net(s); gate GND pins on [llength $gnd] net(s) ($gnd)"
    }
    if {[llength $vdd] > 1} {
        puts "  -> Vdd is NOT routed between the gates. Labels cannot fix this: draw the Vdd rail"
        puts "     to every gate, then label it Vdd (port, use power)."
    }
    if {[lsearch -exact $ports Vdd] < 0 || [lsearch -exact $ports GND] < 0} {
        puts "  -> no Vdd/GND pins yet: label the rails Vdd and GND after routing them."
    }
    puts "\nDone. Next: route Vdd/GND, fix the 7 swapped gate inputs, run DRC, then netgen."
}


::drl::main
