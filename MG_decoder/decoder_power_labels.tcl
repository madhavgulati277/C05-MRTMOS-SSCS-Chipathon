# =============================================================================
#  decoder_power_labels.tcl  -  one Vdd port per gate and one GND port on MG_decoder_Layout
#
#  Start Magic in the MG_decoder folder (the one with MG_decoder_Layout.mag and the gate
#  .mag files), then in the Magic console:
#        source decoder_power_labels.tcl
#  Look first, change nothing:
#        set dpl_dry 1
#        source decoder_power_labels.tcl
#        unset dpl_dry
#  Skip the DRC count (if it is slow here):   set dpl_nodrc 1   before sourcing.
#
#  What it adds.  Only labels, ports and a few small metal patches under them.
#  The gates and the signal wires are not touched.
#   1. 21 ports named  Vdd_<gate>  (Vdd_INV13 ... Vdd_AND_S9): one on the Vdd rail of every
#      gate, named after the schematic gate that layout gate is wired as (table below).
#      These are the pin names of the new MG_decoder.sch.
#   2. 1 port named GND, on the ground rail of MG_not_gate_0.  The ground rails of all gates
#      are tied together through the substrate (your extracted netlist shows one net, VSUBS),
#      so one GND port names that net for every gate.
#   Magic attaches a label only to paint of the same cell, so a patch of metal is painted
#   under each label.  Each patch is cut to lie INSIDE metal that the gate already has at
#   its Vdd (or GND) label, so the flattened layout does not change.
#   If you move a gate later, move its patch and label with it.
#
#  Order of work:
#   - everything is checked BEFORE the first change; if anything is unexpected the script
#     stops with the reason and nothing is changed
#   - a copy of MG_decoder_Layout.mag (and of your old MG_decoder_layout.spice) is saved in a
#     new folder _power_labels_backup_<time> two levels above the MG_decoder folder (outside
#     your git repository; if that cannot be written: one level above, else inside MG_decoder)
#   - the layout is extracted, and DRC is counted on a flattened scratch copy, before and
#     after (the scratch cell exists only in memory and is removed again)
#   - Magic's DRC bookkeeping sections (checkpaint, error_s) are left out of the saved file,
#     so the file differs from the original only by the new patches, labels and ports
#   - every gate is checked in the new netlist: its Vdd pin on its own Vdd_<gate> net, its GND
#     pin on GND, every other pin on the same net as before; the pin names are compared with
#     MG_decoder.spice (read only)
#  Running it again is safe: what is already done is skipped.
#  The "units" setting of your Magic session is switched to internal while it runs and put
#  back at the end.
# =============================================================================

namespace eval ::dpl {
    variable top MG_decoder_Layout
    # layout instance, its cell, and the schematic gate it is wired as (Vdd pin = Vdd_<name>)
    variable gates {
        MG_not_gate_0   MG_not_gate  INV13
        MG_not_gate_1   MG_not_gate  INV14
        MG_not_gate_2   MG_not_gate  INV15
        MG_not_gate_3   MG_not_gate  INV16
        MG_or_gate_0    MG_or_gate   OR_S4
        MG_or_gate_1    MG_or_gate   OR1
        MG_or_gate_2    MG_or_gate   OR2
        MG_or_gate_4    MG_or_gate   OR_S6
        MG_and_gate_0   MG_and_gate  AND1
        MG_and_gate_1   MG_and_gate  AND2
        MG_and_gate_2   MG_and_gate  AND3
        MG_and_gate_3   MG_and_gate  AND6
        MG_and_gate_4   MG_and_gate  AND_S5
        MG_and_gate_5   MG_and_gate  AND4
        MG_and_gate_6   MG_and_gate  AND5
        MG_and_gate_7   MG_and_gate  AND7
        MG_and_gate_8   MG_and_gate  AND_S7
        MG_and_gate_9   MG_and_gate  AND_S9
        MG_and_gate_10  MG_and_gate  AND_S1
        MG_and_gate_11  MG_and_gate  AND_S2
        MG_and_gate_12  MG_and_gate  AND_S3
    }
    # the gate that carries the one GND label
    variable gndinst MG_not_gate_0
    variable gndcell MG_not_gate
    variable signals {P15 P16 P17 P18 P19 P20 S1 S2 S3 S4 S5 S6 S7 S9}
    variable scratch dpl_flat_scratch
    variable dry 0
    if {[info exists ::dpl_dry]} {set dry $::dpl_dry}
    variable nodrc 0
    if {[info exists ::dpl_nodrc]} {set nodrc $::dpl_nodrc}
    variable saved_units {}
    variable saved 0
    variable scale {1 1}
    variable pcache
    array set pcache {}
}

# ---- small helpers -----------------------------------------------------------------

proc ::dpl::fail {msg} {
    return -code error -errorcode DPLSTOP $msg
}

# {a b c d e f}: x' = a x + b y + c ,  y' = d x + e y + f   (as in a .mag "transform" line)
proc ::dpl::xf_rect {tr r} {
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

proc ::dpl::inter {r s} {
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
proc ::dpl::labbox {r} {
    lassign $r x1 y1 x2 y2
    if {$x1 == $x2} {incr x2}
    if {$y1 == $y2} {incr y2}
    return [list $x1 $y1 $x2 $y2]
}

# how many labels called $n a parsed .mag has
proc ::dpl::count_label {flabels n} {
    set c 0
    foreach fl $flabels {if {[lindex $fl 5] eq $n} {incr c}}
    return $c
}

# ---- reading a .mag file -------------------------------------------------------------
# returns a dict:  magscale {a b}   rects {layer {rect rect ...} ...}   ports {n n ...}
#                  labels {{layer x1 y1 x2 y2 text port} ...}   (port = {} or {n dirs use class})
#                  uses {inst {cell transform array} ...}
proc ::dpl::parse_mag {file} {
    set fh [open $file r]
    set data [read $fh]
    close $fh
    set magscale {1 1}
    set rects [dict create]
    set labels {}
    set ports {}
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
                if {$sect ne "" && $sect ni {labels properties end checkpaint error_s error_p error_ps}} {
                    dict lappend rects $sect [lrange $t 1 4]
                }
            }
            rlabel - flabel {
                lappend labels [list [lindex $t 1] {*}[lrange $t 2 5] [lindex $t end] {}]
            }
            port {
                lappend ports [lindex $t 1]
                if {[llength $labels]} {
                    lset labels end 6 [lrange $t 1 4]
                }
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
    return [dict create magscale $magscale rects $rects labels $labels ports $ports uses $uses]
}

proc ::dpl::cell_info {here cell} {
    variable pcache
    if {![info exists pcache($cell)]} {
        set f $here/$cell.mag
        if {![file exists $f]} {return ""}
        set pcache($cell) [parse_mag $f]
    }
    return $pcache($cell)
}

# all rectangles of one layer of a cell, in the coordinates of that cell, sub-cells included
# (their transform lines applied).  Arrays and cells with another magscale are skipped.
proc ::dpl::flat_rects {here cell layer {depth 0}} {
    variable scale
    set pi [cell_info $here $cell]
    if {$pi eq ""} {return {}}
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
proc ::dpl::modes_set {} {
    variable saved_units
    set saved_units {}
    catch {set saved_units [units]}
    catch {units internal}
}

proc ::dpl::modes_restore {} {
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

# Move the box onto a label (hierarchical names like MG_and_gate_10/Vdd work) and return
# the box; "" if the label does not exist.  The box is parked far away first and READ BACK,
# and findlabel leaves the box alone when the label is missing, so "unchanged" = missing.
proc ::dpl::find {name} {
    box values -500000i -500000i -500000i -500000i
    set parked [box values]
    findlabel $name
    set b [box values]
    if {$b eq $parked} {return ""}
    return $b
}

# ---- planning one label ---------------------------------------------------------------
# Returns {layer patch-in-decoder-coordinates label-box}.  Nothing is changed.
proc ::dpl::plan_label {here pf inst cell lname} {
    variable top
    set gi [cell_info $here $cell]
    if {$gi eq ""} {fail "$cell.mag is not in this folder"}
    if {[dict get $gi magscale] ne [dict get $pf magscale]} {
        fail "$cell.mag has magscale {[dict get $gi magscale]} but $top.mag has {[dict get $pf magscale]}"
    }
    set vl {}
    foreach gl [dict get $gi labels] {if {[lindex $gl 5] eq $lname} {lappend vl $gl}}
    if {![llength $vl]} {fail "$cell.mag has no label named $lname"}
    if {![dict exists [dict get $pf uses] $inst]} {fail "instance $inst is not in $top.mag"}
    lassign [dict get [dict get $pf uses] $inst] ucell utr uarr
    if {$ucell ne $cell || $uarr} {fail "instance $inst is not a plain instance of $cell"}
    # does Magic see the gate's label where the file and the instance transform say?
    set fb [find $inst/$lname]
    if {$fb eq ""} {
        fail "Magic cannot find $inst/$lname.  If the gates are drawn as boxes, run  select top cell; expand  and source again."
    }
    set match {}
    set expects {}
    foreach gl $vl {
        set e [labbox [xf_rect $utr [lrange $gl 1 4]]]
        lappend expects "{$e}"
        if {$e eq $fb && $match eq ""} {set match $gl}
    }
    if {$match eq ""} {
        fail "$inst/$lname is at {$fb} in Magic but the files say [join $expects { or }].\nThe layout in the window may have unsaved changes (run:  save $top  and source again)."
    }
    set vlayer [lindex $match 0]
    set vrect [lrange $match 1 4]
    set metal [flat_rects $here $cell $vlayer]
    if {$vlayer eq "space" || ![llength $metal]} {
        fail "the $lname label of $cell is on '$vlayer' and $cell.mag (with its sub-cells) has no such metal"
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
            set p [inter $lb $r]
            if {$p ne ""} {set patch $p; break}
        }
    }
    if {$patch eq ""} {
        # the label centre is not over metal: take the rectangle sharing the most area with the label
        set best 0
        foreach r $metal {
            set p [inter $lb $r]
            if {$p ne ""} {
                set a [expr {([lindex $p 2] - [lindex $p 0]) * ([lindex $p 3] - [lindex $p 1])}]
                if {$a > $best} {set best $a; set patch $p}
            }
        }
    }
    if {$patch eq ""} {
        fail "the $lname label of $cell ({$vrect}) is not over any $vlayer metal of $cell.mag or its sub-cells; place the label for $inst by hand"
    }
    set patchT [xf_rect $utr $patch]
    # the decoder cell must have no label of its own on the patch (port make acts on the selected labels);
    # read from the file, labels that merely touch the patch count too
    lassign $patchT px1 py1 px2 py2
    set others {}
    foreach fl [dict get $pf labels] {
        lassign [labbox [lrange $fl 1 4]] a1 b1 a2 b2
        if {$a1 <= $px2 && $px1 <= $a2 && $b1 <= $py2 && $py1 <= $b2} {lappend others [lindex $fl 5]}
    }
    if {[llength $others]} {
        fail "the place for the $inst $lname label ({$patchT}) already has label(s) of $top: $others"
    }
    return [list $vlayer $patchT $fb]
}

# ---- netlist helpers ---------------------------------------------------------------

proc ::dpl::readnet {file} {
    set fh [open $file r]
    set data [read $fh]
    close $fh
    # join continuation lines
    regsub -all {\n\+} $data " " data
    return [split $data "\n"]
}

# pins of .subckt NAME (also accepts the commented **.subckt of xschem)
proc ::dpl::subckt_pins {lines name} {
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
proc ::dpl::instances {lines name} {
    set in 0
    set res {}
    foreach line $lines {
        set t [regexp -all -inline {\S+} $line]
        if {![llength $t]} continue
        set k [string tolower [string trimleft [lindex $t 0] *]]
        if {$k eq ".subckt"} {set in [expr {[lindex $t 1] eq $name}]; continue}
        if {$k eq ".ends"} {set in 0; continue}
        if {$in && [string match -nocase x* [lindex $t 0]]} {
            # nets = every word between the name and the cell name; the cell name is the last
            # word without '=' (parameters like W=.. L=.. may follow it)
            set words [lrange $t 1 end]
            set cellpos -1
            for {set i [expr {[llength $words] - 1}]} {$i >= 0} {incr i -1} {
                if {![string match *=* [lindex $words $i]]} {set cellpos $i; break}
            }
            if {$cellpos < 0} continue
            lappend res [list [lindex $t 0] [lrange $words 0 [expr {$cellpos - 1}]] [lindex $words $cellpos]]
        }
    }
    return $res
}

# position of pin $name in .subckt $cell of that netlist (default if the netlist has no such .subckt)
proc ::dpl::pin_index {lines cell name default} {
    set p [subckt_pins $lines $cell]
    set i [lsearch -exact $p $name]
    if {$i < 0} {return $default}
    return $i
}

# Magic writes its DRC bookkeeping (<< checkpaint >> = areas still to be rechecked, << error_s >> =
# error markers) into a .mag when it saves a cell right after DRC ran.  It is only a cache that
# Magic rebuilds, but it would make the saved file differ from the original in 200+ lines that have
# nothing to do with the labels.  Remove it, and prove with a second reading of the file that the
# paint, labels, ports and instances are exactly the same as before the removal.
# Returns the number of sections removed.
proc ::dpl::strip_drc_cache {file} {
    set fh [open $file r]
    set data [read $fh]
    close $fh
    set out {}
    set skip 0
    set removed 0
    foreach line [split $data "\n"] {
        if {[regexp {^<< (\S+) >>} $line -> sect]} {
            set skip [expr {$sect in {checkpaint error_s error_p error_ps}}]
            if {$skip} {incr removed}
        }
        if {!$skip} {lappend out $line}
    }
    if {!$removed} {return 0}
    set before [parse_mag $file]
    set fh [open $file w]
    puts -nonewline $fh [join $out "\n"]
    close $fh
    set after [parse_mag $file]
    foreach k {magscale rects labels ports uses} {
        if {[dict get $before $k] ne [dict get $after $k]} {
            # should never happen: put the file back exactly as Magic wrote it
            set fh [open $file w]
            puts -nonewline $fh $data
            close $fh
            puts "  (note: the DRC bookkeeping could not be removed cleanly; the file was left as Magic wrote it)"
            return 0
        }
    }
    return $removed
}

# ---- extraction and DRC --------------------------------------------------------------

proc ::dpl::extract_to {file} {
    variable top
    load $top
    extract all
    ext2spice lvs
    ext2spice -o $file
}

# is the scratch cell in memory?  (if Magic cannot tell, say yes: removing it is then tried anyway)
proc ::dpl::scratch_exists {} {
    variable scratch
    if {[catch {set all [cellname list allcells]}]} {return 1}
    return [expr {[lsearch -exact $all $scratch] >= 0}]
}

# remove the scratch cell from memory without any question (it has never been on disk)
proc ::dpl::scratch_remove {} {
    variable top
    variable scratch
    if {![scratch_exists]} return
    catch {load $top}
    catch {cellname delete $scratch -noprompt}
    if {[scratch_exists]} {
        # an older Magic does not know -noprompt: throw its content away first, then delete
        catch {flush $scratch}
        catch {load $top}
        catch {cellname delete $scratch}
    }
    if {[scratch_exists]} {
        puts "  (note: the scratch cell $scratch is still in memory; it is not on disk.  Do not save it.)"
    }
}

# DRC errors of the decoder as "why | box" strings, counted on a FLATTENED scratch copy: the
# hierarchical DRC of Magic reports one and the same error differently from run to run, the
# flat one does not.  The scratch cell exists only in memory and is removed again.
# Returns {ERR text} if DRC cannot be read, {SKIP} if switched off with dpl_nodrc.
proc ::dpl::drc_list {} {
    variable top
    variable scratch
    variable nodrc
    if {$nodrc} {return {SKIP}}
    set res {}
    catch {load $top}
    scratch_remove
    if {[catch {
        select clear
        flatten $scratch
        load $scratch
        select top cell
        drc check
        drc catchup
        foreach {why boxes} [drc listall why] {
            foreach b $boxes {lappend res "$why | $b"}
        }
        select clear
    } err]} {
        set res [list "ERR $err"]
    }
    catch {load $top}
    scratch_remove
    # 'flatten' marks the decoder as modified although nothing changed (Magic would ask to save it on
    # exit): read it again from disk.  At this point the file is either untouched or just saved.
    catch {flush $top}
    return $res
}

proc ::dpl::drc_report {d0 d1} {
    puts "\n==== DRC before / after   (flattened decoder)"
    if {[lindex $d0 0] eq "SKIP"} {
        puts "  skipped (dpl_nodrc is set)"
        return
    }
    if {[string match "ERR*" [lindex $d0 0]] || [string match "ERR*" [lindex $d1 0]]} {
        puts "  DRC could not be read here ([lindex $d0 0] / [lindex $d1 0]); run it yourself:"
        puts "  select top cell; drc check; drc catchup; drc count total"
        return
    }
    puts "  errors before: [llength $d0]   after: [llength $d1]"
    array unset seen
    foreach e $d0 {set seen($e) 1}
    set new {}
    foreach e $d1 {if {![info exists seen($e)]} {lappend new $e}}
    if {![llength $new]} {
        puts "  no new DRC error"
    } else {
        puts "  [llength $new] NEW DRC error(s):"
        set n 0
        foreach e $new {
            puts "    $e"
            if {[incr n] >= 15} {puts "    ..."; break}
        }
    }
}

# ---- the whole job ----------------------------------------------------------------------

proc ::dpl::run {} {
    variable top
    variable gates
    variable gndinst
    variable gndcell
    variable dry
    variable saved
    variable scale
    variable pcache
    set saved 0
    array unset pcache
    set here [pwd]
    puts "\n==== decoder_power_labels: folder $here"
    set need [list $top]
    foreach {inst cell name} $gates {if {$cell ni $need} {lappend need $cell}}
    foreach c $need {
        if {![file exists $here/$c.mag]} {
            fail "$c.mag is not in this folder.  cd to MG_decoder (cd /path/to/MG_decoder) and source again."
        }
    }
    if {!$dry} {
        # 'file writable' says yes to a root user whatever the permissions; Magic itself refuses to edit
        # a file without the owner's write bit, so look at the bits as well
        set ro [expr {![file writable $here/$top.mag]}]
        if {![catch {file attributes $here/$top.mag -permissions} perm] && [string is integer -strict $perm]} {
            if {!($perm & 0200)} {set ro 1}
        }
        if {$ro} {
            fail "$top.mag is read-only (check its permissions: ls -l $top.mag; fix: chmod u+w $top.mag).  Nothing was changed."
        }
    }
    load $top
    set mod {}
    catch {set mod [cellname list modified]}
    set dirty {}
    foreach c $need {if {$c in $mod} {lappend dirty $c}}
    if {[llength $dirty]} {
        fail "Magic has unsaved changes in: $dirty.  Save them (save <cell>) or throw them away (flush <cell>), then source again.  Nothing was changed."
    }
    set pf [parse_mag $here/$top.mag]
    set scale [dict get $pf magscale]
    set flabels [dict get $pf labels]

    # ---- 0. does Magic's box agree with the file?  (units, and unsaved changes) ----
    set cal ""
    foreach n {P15 P16 P17 P18 P19 P20} {
        foreach fl $flabels {
            if {[lindex $fl 5] eq $n && $cal eq ""} {set cal [list $n [lrange $fl 1 4]]}
        }
    }
    if {$cal eq ""} {fail "none of the labels P15 ... P20 is in $top.mag"}
    lassign $cal calname calrect
    set b [find $calname]
    if {$b eq ""} {
        fail "label $calname is in $top.mag but Magic cannot find it in the window.  Save first:  save $top  and source again."
    }
    if {$b ne [labbox $calrect]} {
        fail "Magic reports label $calname at {$b} but the file has {[labbox $calrect]}.\nEither the layout in the window has unsaved changes (run:  save $top  and source again) or the units differ."
    }
    puts "box check ok: label $calname is at {$b}, same as in the file"
    select clear

    # ---- 1. what exists already? ---------------------------------------------------
    set nextport 1
    foreach n [dict get $pf ports] {if {$n >= $nextport} {set nextport [expr {$n + 1}]}}
    if {[count_label $flabels GND] > 1} {
        fail "$top.mag has [count_label $flabels GND] labels named GND.  Remove the extra ones first."
    }

    # ---- 2. read-only check of everything that will be done ----------------------------
    set plan {}
    foreach {inst cell name} $gates {
        set lname Vdd_$name
        set c [count_label $flabels $lname]
        if {$c > 1} {fail "$top.mag has $c labels named $lname.  Remove the extra ones first."}
        if {$c == 1} {
            puts "$lname is already in $top.mag - left alone"
            continue
        }
        lassign [plan_label $here $pf $inst $cell Vdd] layer patchT fb
        lappend plan [list $lname $nextport $inst $layer $patchT power]
        incr nextport
        if {$dry} {puts "plan: $lname on $inst/Vdd ($layer), patch {$patchT}"}
    }
    if {[count_label $flabels GND] == 1} {
        puts "GND is already in $top.mag - left alone"
    } else {
        lassign [plan_label $here $pf $gndinst $gndcell GND] layer patchT fb
        lappend plan [list GND $nextport $gndinst $layer $patchT ground]
        incr nextport
        if {$dry} {puts "plan: GND on $gndinst/GND ($layer), patch {$patchT}"}
    }
    set schfile $here/MG_decoder.spice

    if {![llength $plan]} {
        puts "nothing to change - only extracting and checking"
        if {!$dry} {
            extract_to $here/MG_decoder_layout.spice
            check $here/MG_decoder_layout.spice "" $schfile
        }
        return
    }
    if {$dry} {
        puts "\nDRY RUN: all checks passed, [llength $plan] labels would be added, nothing was changed."
        puts "To apply:  unset dpl_dry  and source again."
        return
    }
    puts "all checks passed: [llength $plan] labels to add"

    # ---- backup, outside the repository ---------------------------------------------
    if {[catch {set stamp [clock format [clock seconds] -format %Y%m%d_%H%M%S]}]} {
        set stamp [exec date +%Y%m%d_%H%M%S]
    }
    set bkroot ""
    foreach cand [list [file dirname [file dirname $here]] [file dirname $here] $here] {
        if {[file isdirectory $cand] && [file writable $cand]} {set bkroot $cand; break}
    }
    if {$bkroot eq ""} {fail "no writable folder found for the backup copy.  Nothing was changed."}
    set bk [file join $bkroot _power_labels_backup_$stamp]
    set k 1
    while {[file exists $bk]} {incr k; set bk [file join $bkroot _power_labels_backup_${stamp}_$k]}
    if {[catch {file mkdir $bk; file copy -force $here/$top.mag $bk/$top.mag} err]} {
        fail "cannot write the backup copy into $bk ($err).  Nothing was changed."
    }
    if {$bkroot eq $here} {puts "  (the backup folder is inside MG_decoder - do not commit it)"}
    if {[file exists $here/MG_decoder_layout.spice]} {
        file copy -force $here/MG_decoder_layout.spice $bk/MG_decoder_layout_old.spice
    }
    puts "backup of $top.mag: $bk"
    set undo_mem "Nothing was saved yet.  Run  flush $top  in Magic (or close Magic without saving)."
    set undo_disk "Go back with:  copy $bk/$top.mag over $here/$top.mag  (Magic closed)."

    # ---- before: netlist and DRC of the layout as it is --------------------------------
    puts "extracting the layout as it is now ..."
    extract_to $bk/before.spice
    puts "counting DRC errors before ..."
    set drc0 [drc_list]

    # ---- 3. the patches and ports ---------------------------------------------------
    foreach p $plan {
        lassign $p lname port inst layer patchT use
        select clear
        lassign $patchT px1 py1 px2 py2
        box values ${px1}i ${py1}i ${px2}i ${py2}i
        if {[box values] ne $patchT} {fail "at $lname: could not place the box at {$patchT} (got {[box values]}).  $undo_mem"}
        paint $layer
        label $lname c $layer
        # is the label there, where the patch is?  (it is not if Magic refused to edit, e.g. a read-only file)
        set lb [find $lname]
        if {$lb ne [labbox $patchT]} {
            fail "at $lname: the new label is not at {$patchT} (found: {$lb}).  Is $top.mag read-only (ls -l $top.mag)?  $undo_mem"
        }
        select clear
        select area label
        port make $port
        port class input
        port use $use
        select clear
        puts "  added $lname on $inst ($layer, port $port, $use)"
    }

    # ---- 4. save, then read the saved file back ---------------------------------------
    save $top
    set saved 1
    set nstrip [strip_drc_cache $here/$top.mag]
    set pn [parse_mag $here/$top.mag]
    set nbad 0
    foreach p $plan {
        lassign $p lname port inst layer patchT use
        set found {}
        foreach fl [dict get $pn labels] {if {[lindex $fl 5] eq $lname} {lappend found $fl}}
        if {[llength $found] != 1} {
            puts "  FILE CHECK: $lname appears [llength $found] times in the saved file"
            incr nbad
            continue
        }
        set fl [lindex $found 0]
        set pi [lindex $fl 6]
        if {[lindex $fl 0] ne $layer || [lrange $fl 1 4] ne $patchT || ![llength $pi] || [lindex $pi 2] ne $use} {
            puts "  FILE CHECK: $lname is saved as {$fl}, expected layer $layer rect {$patchT} port use $use"
            incr nbad
        }
    }
    if {$nbad} {
        fail "$nbad label(s) were not saved as planned.  $undo_disk"
    }
    puts "saved: [llength $plan] labels with ports, all found in $top.mag as planned"
    if {$nstrip} {puts "  (Magic's DRC bookkeeping, $nstrip sections, was left out of the saved file; paint, labels and instances read back identical)"}

    # ---- 5. extract, DRC, check -----------------------------------------------------------
    # (the labels are saved by now; a problem below does not undo them)
    if {[catch {extract_to $here/MG_decoder_layout.spice} err]} {
        puts "\nThe labels are saved, but the extraction after saving failed: $err"
        puts "Run  extract all; ext2spice lvs; ext2spice -o MG_decoder_layout.spice  yourself."
        return
    }
    puts "counting DRC errors after ..."
    set drc1 [drc_list]
    drc_report $drc0 $drc1
    if {[catch {check $here/MG_decoder_layout.spice $bk/before.spice $schfile} err]} {
        puts "\nThe labels are saved and the layout is extracted, but the netlist check itself failed: $err"
        puts "Run Netgen as usual."
    }
    puts "\nbackup folder: $bk   ($undo_disk)"
}

proc ::dpl::main {} {
    variable saved
    set saved 0
    modes_set
    set rc [catch {run} err opts]
    modes_restore
    if {$rc} {
        if {[dict get $opts -errorcode] eq "DPLSTOP"} {
            puts "\nSTOP: $err"
        } else {
            puts "\nSCRIPT ERROR: $err"
            puts [dict get $opts -errorinfo]
        }
        if {$saved} {
            puts "The layout file on disk WAS written (see above for how to go back); the steps after that did not finish."
        } else {
            puts "Nothing was written to disk.  If the layout window shows changes, run:  flush MG_decoder_Layout"
        }
    }
}

# ---- the check of the new netlist ---------------------------------------------------
proc ::dpl::check {lay before sch} {
    variable top
    variable gates
    variable signals
    puts "\n==== check of [file tail $lay]"
    set L [readnet $lay]
    set ports [subckt_pins $L $top]
    set inst [instances $L $top]
    # instance names: Magic writes X<use name>; compare without the X and without case
    array unset I
    foreach i $inst {set I([string tolower [string trimleft [lindex $i 0] xX]]) $i}
    array unset BI
    if {$before ne "" && [file exists $before]} {
        foreach i [instances [readnet $before] $top] {
            set BI([string tolower [string trimleft [lindex $i 0] xX]]) $i
        }
    }
    set bad 0

    # pins of the decoder
    set want $signals
    foreach {gi gc gn} $gates {lappend want Vdd_$gn}
    lappend want GND
    set missing {}
    foreach w $want {if {[lsearch -exact $ports $w] < 0} {lappend missing $w}}
    set extra {}
    foreach p $ports {if {[lsearch -exact $want $p] < 0} {lappend extra $p}}
    puts "pins of $top: [llength $ports]   (expected [llength $want]: 14 signals, 21 Vdd_<gate>, GND)"
    if {[llength $missing]} {puts "  MISSING pins: $missing"; incr bad}
    if {[llength $extra]} {puts "  UNEXPECTED pins: $extra"; incr bad}

    # how often does each net name occur on gate pins
    set netuse [dict create]
    foreach i $inst {foreach n [lindex $i 1] {dict incr netuse $n}}

    puts ""
    puts [format "  %-15s %-12s %s" gate "Vdd port" result]
    foreach {gi gc gn} $gates {
        set want_v Vdd_$gn
        set key [string tolower $gi]
        if {![info exists I($key)]} {
            puts [format "  %-15s %-12s NOT IN THE NETLIST" $gi $want_v]
            incr bad
            continue
        }
        lassign $I($key) iname nets icell
        set vi [pin_index $L $icell Vdd 0]
        set gp [pin_index $L $icell GND 1]
        set v [lindex $nets $vi]
        set g [lindex $nets $gp]
        set msg {}
        if {$v ne $want_v} {lappend msg "Vdd pin is on '$v', expected $want_v"}
        if {$g ne "GND"} {lappend msg "GND pin is on '$g', expected GND (the ground metal of this gate is not tied to the GND net)"}
        if {[dict exists $netuse $want_v] && [dict get $netuse $want_v] != 1} {
            lappend msg "$want_v is on [dict get $netuse $want_v] gate pins, expected 1"
        }
        if {[info exists BI($key)]} {
            set bnets [lindex $BI($key) 1]
            for {set k 0} {$k < [llength $nets]} {incr k} {
                if {$k == $vi || $k == $gp} continue
                if {[lindex $nets $k] ne [lindex $bnets $k]} {
                    lappend msg "pin [expr {$k + 1}] changed: [lindex $bnets $k] -> [lindex $nets $k]"
                }
            }
        }
        if {[llength $msg]} {
            puts [format "  %-15s %-12s PROBLEM: %s" $gi $want_v [join $msg {; }]]
            incr bad
        } else {
            puts [format "  %-15s %-12s OK" $gi $want_v]
        }
    }

    # against the schematic netlist, read only
    if {[file exists $sch]} {
        puts "\n  against [file tail $sch]:"
        set S [readnet $sch]
        set sports [subckt_pins $S MG_decoder]
        set sm {}
        foreach p $ports {if {[lsearch -exact $sports $p] < 0} {lappend sm $p}}
        set lm {}
        foreach p $sports {if {[lsearch -exact $ports $p] < 0} {lappend lm $p}}
        if {![llength $sports]} {
            puts "    no .subckt MG_decoder found in it - pin names not compared"
        } elseif {![llength $sm] && ![llength $lm]} {
            puts "    pin names: the same [llength $ports] pins in layout and schematic"
        } else {
            puts "    pin names differ.  only in the layout: $sm   only in the schematic: $lm"
            incr bad
        }
        array unset SI
        foreach i [instances $S MG_decoder] {set SI([string tolower [string trimleft [lindex $i 0] xX]]) $i}
        set sbad 0
        foreach {gi gc gn} $gates {
            set key [string tolower $gn]
            if {![info exists SI($key)]} {
                puts "    schematic has no instance x$gn  ($gi)"
                incr sbad
                continue
            }
            lassign $SI($key) sname snets scell
            set sv [lindex $snets [pin_index $S $scell Vdd 0]]
            if {$sv ne "Vdd_$gn"} {
                puts "    x$gn: Vdd pin is on '$sv' in the schematic, expected Vdd_$gn"
                incr sbad
            }
        }
        if {$sbad} {incr bad} else {puts "    every schematic gate has its Vdd pin on its own Vdd_<gate> net"}
        # transistor lines: Netgen needs XM... when the layout calls the transistors as sub-circuits
        set mlines 0
        foreach line $S {
            if {[regexp {^[Mm][^ ]* } $line]} {incr mlines}
        }
        if {$mlines} {
            puts "    NOTE: [file tail $sch] has $mlines transistor lines that start with M (xschem writes them again each time)."
            puts "          Before Netgen run:   sed -i 's/^M\\(\[^ \]*\\) /XM\\1 /' [file tail $sch]"
        }
    } else {
        puts "\n  [file tail $sch] is not in this folder - not compared"
    }

    puts ""
    if {$bad} {
        puts "RESULT: $bad problem(s) above.  Send this output."
    } else {
        puts "RESULT: all 21 gates have their own Vdd port, every GND pin is on GND, nothing else changed."
        puts "Next (terminal, in this folder), after the sed above if it was printed:"
        puts "  netgen -batch lvs \"MG_decoder_layout.spice MG_decoder_Layout\" \"MG_decoder.spice MG_decoder\" \$PDK_ROOT/gf180mcuD/libs.tech/netgen/gf180mcuD_setup.tcl lvs_result.out | tee lvs_run.log"
        puts "  grep -c -i mismatch lvs_result.out     (must print 0)"
    }
}

::dpl::main
