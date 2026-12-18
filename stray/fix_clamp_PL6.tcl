# fix_clamp_PL6_v2.tcl  |  GF180MCU-D  |  MG_power_clamp_ESD
#
# Revision 2 uses the freshly written backup's file time for .mag timestamps.
# Prior pl6_run_001, pl6_run_002, etc. are left intact.
#
# HOW TO RUN
#  1. Save edits. Put this file beside your ORIGINAL MG_power_clamp_ESD.mag.
#     The trial .mag is not needed. Use the saved revision with the eight errors.
#  2. Start a fresh Tcl-enabled Magic session with one layout window using the
#     same gf180mcuD startup file and DRC style that found PL.6. Use Tcl 8.6+.
#     Typical shell command if PDK_ROOT is set (run from the clamp folder)
#       magic -rcfile "$PDK_ROOT/gf180mcuD/libs.tech/magic/gf180mcuD.magicrc"
#  3. Type this ONCE in the Magic Tcl console, without a percent sign
#       source ./fix_clamp_PL6_v2.tcl
#     A full quoted path to the script also works. No separate run command.
#
# WHAT TO CHECK
#  4. See the new pl6_run_NNN/PL6_report.txt and the console. Expect eight
#     matching PL.6 boxes BEFORE, then zero TOTAL Magic errors AFTER.
#     STOP, any new rule, or a different count means keep the original.
#     When using drc(fast), follow the report's full-check commands before
#     installation if drc(full) is offered by your technology.
#  5. After zero DRC, the script extracts the candidate, writes layout.spice
#     and schematic.spice and tries local Netgen LVS if the tools are present.
#     Review lvs.log and the console for device, pin and property mismatches.
#     A completed program is not proof of a match. If Netgen is absent, the
#     report has a shell command to run from inside the new run folder.
#     The reference is the unmodified clamp subcircuit from the supplied
#     MRTMOS_chip_final.spice. Use your current schematic if it has changed.
#     Verify XC1 (net1 to GND, cap_nmos_06v0, 50 x 50 um in the schematic).
#     Check both extracted halves, the effective capacitance and RC timing.
#  6. Check the exported layout with the project's approved DRC deck. Only
#     after all checks pass, close Magic and keep original.mag.bak. Copy the
#     candidate named in the report to MG_power_clamp_ESD.mag in the project
#     clamp folder, preserving that exact original master name. Reopen the
#     chip in a new session. Check the three instances and their supply paths,
#     select the entire chip, run DRC again and repeat extraction and LVS.
#
# No command in this script installs the candidate, writes the source layout,
# changes the rule deck, disables a rule, edits the top chip or exits Magic.
# It opens disposable cells, leaves the last one visible and sets ext2spice
# to LVS mode on extraction. Use a fresh session for subsequent project work.
# Layout changes use the stored .mag coordinates, independent of mouse and snap.
#
# Magic references: https://opencircuitdesign.com/magic/commandref/
# Netgen references: https://opencircuitdesign.com/netgen/tutorial/tutorial.html

package require Tcl 8.6
namespace eval ::mg_pl6 {
    variable here [file dirname [file normalize [info script]]]
    variable logfd ""
    variable markers {
        {1799 15999 1800 16000}     {1800 16000 1801 16001}
        {1800 10999 1801 11000}     {1799 11000 1800 11001}
        {22100 15999 22101 16000}   {22099 16000 22100 16001}
        {22100 11000 22101 11001}   {22099 10999 22100 11000}
    }
}

proc ::mg_pl6::note {message} {
    variable logfd
    puts $message
    if {$logfd ne ""} {
        puts $logfd $message
    }
}

proc ::mg_pl6::getbytes {path} {
    set f [open $path rb]
    try {return [read $f]} finally {close $f}
}

proc ::mg_pl6::newfile {path data} {
    set f [open $path {WRONLY CREAT EXCL}]
    try {
        fconfigure $f -translation binary
        puts -nonewline $f $data
    } finally {close $f}
}

# Ignore timestamp, whitespace and any cached Magic error rectangles when
# checking the exact design revision. Recalculate DRC on both scratch cells.
# Never evaluate layout or label text as Tcl.
proc ::mg_pl6::records {data} {
    set lines {}
    set cached 0
    foreach line [split [string map [list "\r\n" "\n" "\r" "\n"] $data] "\n"] {
        set line [join [regexp -all -inline {\S+} $line] " "]
        if {$line eq "" || [regexp {^timestamp [0-9]+$} $line]} {continue}
        if {[regexp {^<< (\S+) >>$} $line -> section]} {
            set cached [string match error_* $section]
            if {$cached} {continue}
        }
        if {$cached} {
            if {![regexp {^rect -?[0-9]+ -?[0-9]+ -?[0-9]+ -?[0-9]+$} $line]} {
                error "Unexpected record in saved error section."
            }
            continue
        }
        lappend lines $line
    }
    return $lines
}

proc ::mg_pl6::fingerprint {lines} {
    set s [join $lines "\n"]
    return [format "%d-%08x-%08x" [string length $s] [zlib crc32 $s] [zlib adler32 $s]]
}

proc ::mg_pl6::asMag {lines timestamp} {
    return "[join [linsert $lines 3 "timestamp $timestamp"] "\n"]\n"
}

# The two existing mvnmoscap gates, the common poly strap and the middle
# contact are preserved. This reproduces the reviewed PL6 trial geometry.
proc ::mg_pl6::repair {old} {
    set sig [fingerprint $old]
    if {$sig eq "22044-796db097-58aed3c1"} {
        error "This is already the PL6 trial geometry. No second patch was applied."
    }
    if {$sig ne "21596-399cd406-f5a374b2"} {
        error "The saved clamp differs from the reviewed revision ($sig). Check the filename and geometry. No patch was applied."
    }
    # One stored unit = 5 nm. Trim the two 0.60 um returns only above
    # the common poly strap. The cap windows remain 50 x 25 um each.
    set edits [dict create \
        {rect 1680 16000 11800 16120}  {rect 1800 16000 11800 16120} \
        {rect 12100 16000 22220 16120} {rect 12100 16000 22100 16120} \
        {rect 1680 11000 1800 16000}   {} \
        {rect 22100 11000 22220 16000} {} \
        {rect 1680 10800 11800 11000}  {rect 1800 10800 11800 11000} \
        {rect 12100 10800 22220 11000} {rect 12100 10800 22100 11000}]
    set added [dict create]
    # Contact replaces both metal1 and mvndiff inside its rectangle.
    # Outer N diffusion goes from 55 to 80 um. Metal1 goes up to the
    # existing GND rail at Y=82 um. Contact inset is 0.25 um each side.
    foreach {lo hi} {1500 1800  22100 22400} {
        set left [expr {$lo+50}]
        set right [expr {$hi-50}]
        dict lappend added mvndiffc [list rect $left 11050 $right 15950]
        foreach {layer ymax} {mvndiff 16000  metal1 16400} {
            dict lappend added $layer [list rect $lo 15950 $hi $ymax]
            dict lappend added $layer [list rect $lo 11050 $left 15950]
            dict lappend added $layer [list rect $right 11050 $hi 15950]
            dict lappend added $layer [list rect $lo 11000 $hi 11050]
        }
    }
    set layer ""
    set out {}
    foreach line $old {
        if {[regexp {^<< (\S+) >>$} $line -> layer]} {
            lappend out $line
            if {[dict exists $added $layer]} {
                lappend out {*}[dict get $added $layer]
                dict unset added $layer
            }
        } elseif {$layer eq "polysilicon" && [dict exists $edits $line]} {
            set replacement [dict get $edits $line]
            dict unset edits $line
            if {$replacement ne ""} {lappend out $replacement}
        } else {
            lappend out $line
        }
    }
    if {[dict size $edits] || [dict size $added] ||
        [fingerprint $out] ne "22044-796db097-58aed3c1"} {
        error "Output geometry did not match the reviewed trial. No candidate saved."
    }
    return $out
}

# Use a distinct cell name for every load to avoid stale in-memory layouts.
proc ::mg_pl6::check {which cell} {
    set path [file join [pwd] $cell]
    # Tcl has a built-in command named load. Prefer the Magic implementation.
    if {[llength [info commands ::magic::load]]} {
        ::magic::load $path -fail
    } else {
        ::load $path -fail
    }
    set shown [file rootname [file tail [lindex [cellname list window] 0]]]
    if {$shown ne $cell} {error "Could not open $cell as the window root. Use one Magic window."}
    select top cell
    # Entire cell is 0..194 um by 0..92 um. Include a margin.
    box values -3um -3um 197um 95um
    drc check
    drc catchup
    set detail [drc listall why]
    # The two Magic wrappers can report the total differently. Both refer
    # to this one leaf cell. Never infer a clean result from a missing count.
    set total ""
    foreach query {{drc list count total} {drc listall count total}} {
        if {![catch {{*}$query} val] && [string is integer -strict $val] && $val >= 0} {
            set total $val
            break
        }
    }
    if {$total eq "" && ![catch {drc list count} pair] &&
        [llength $pair] == 2 && [lindex $pair 0] eq $cell &&
        [string is integer -strict [lindex $pair 1]]} {
        set total [lindex $pair 1]
    }
    note "$which  $cell   Magic error count = $total"
    if {![string is integer -strict $total] || $total < 0 || [llength $detail] % 2} {
        error "Could not read Magic DRC results reliably. Run drc count and puts \[drc listall why\]."
    }
    set pl6 {}
    foreach {why boxes} $detail {
        note "  $why  $boxes"
        if {[regexp -nocase {PL[.]6([^0-9A-Za-z]|$)} $why]} {
            foreach rect $boxes {
                if {[llength $rect] != 4} {error "Unexpected DRC box format."}
                lappend pl6 [list {*}$rect]
            }
        }
    }
    note "$which  PL.6 boxes = [llength $pl6]"
    return [list $total [lsort $pl6] $detail]
}

# Local copy of just the reference subcircuit supplied with this layout.
proc ::mg_pl6::reference {} {
    return {* Schematic reference from MRTMOS_chip_final.spice
.subckt MG_power_clamp_ESD Vdd GND
*.PININFO Vdd:I GND:I
XC1 net1 GND cap_nmos_06v0 c_width=50e-6 c_length=50e-6
MM_clamp3 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp1 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp2 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp4 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp5 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp6 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp7 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp8 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp9 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp10 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp11 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp12 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
XR5 net2 net3 GND ppolyf_u_1k_6p0 r_width=2e-6 r_length=6e-5
MM_clamp13 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp14 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp15 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp16 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp17 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp18 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp19 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp20 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp21 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp22 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp23 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp24 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_p2 clamp net1 Vdd Vdd pfet_05v0 L=0.9u W=60u nf=10
MM_n2 clamp net1 GND GND nfet_05v0 L=0.9u W=24u nf=4
XR1 net4 net1 GND ppolyf_u_1k_6p0 r_width=2e-6 r_length=6e-5
XR2 net5 net4 GND ppolyf_u_1k_6p0 r_width=2e-6 r_length=6e-5
XR3 net6 net5 GND ppolyf_u_1k_6p0 r_width=2e-6 r_length=6e-5
XR4 net3 net6 GND ppolyf_u_1k_6p0 r_width=2e-6 r_length=6e-5
XR6 net7 net2 GND ppolyf_u_1k_6p0 r_width=2e-6 r_length=6e-5
XR7 net8 net7 GND ppolyf_u_1k_6p0 r_width=2e-6 r_length=6e-5
XR8 Vdd net8 GND ppolyf_u_1k_6p0 r_width=2e-6 r_length=6e-5
MM_clamp25 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
MM_clamp26 Vdd clamp GND GND nfet_05v0 L=0.9u W=25u nf=1
.ends
}
}

proc ::mg_pl6::setupFile {} {
    set candidates {}
    if {[info exists ::env(PDK_ROOT)] && $::env(PDK_ROOT) ne ""} {
        lappend candidates [file join $::env(PDK_ROOT) gf180mcuD libs.tech netgen gf180mcuD_setup.tcl]
    }
    if {![catch {tech filename} techpath] && [file pathtype $techpath] eq "absolute"} {
        lappend candidates [file join [file dirname [file dirname $techpath]] netgen gf180mcuD_setup.tcl]
    }
    foreach file $candidates {
        if {[file isfile $file] && [file readable $file]} {return [file normalize $file]}
    }
    return ""
}

proc ::mg_pl6::compareLVS {cell setup} {
    newfile schematic.spice [reference]
    select clear
    extract all
    if {![file isfile $cell.ext] || [file size $cell.ext] == 0} {
        error "No fresh $cell.ext in the run folder. Check Magic extraction settings."
    }
    ext2spice lvs
    ext2spice -p . -o layout.spice
    if {![file isfile layout.spice] || [file size layout.spice] == 0} {
        error "Magic did not generate layout.spice. Check the extraction warnings."
    }
    set spice [getbytes layout.spice]
    if {![regexp -nocase -line {^[ \t]*\.subckt[ \t]+([^ \t\r\n]+)} $spice -> extracted] ||
        ![string equal -nocase $extracted $cell]} {
        error "Check the top .subckt and port labels in layout.spice before LVS."
    }
    note "Extracted capacitor lines from layout.spice"
    set nc 0
    set joined [regsub -all {\r?\n[ \t]*\+[ \t]*} $spice " "]
    foreach line [split $joined "\n"] {
        if {[regexp -nocase {(^|[ \t])cap_nmos_06v0([ \t\r]|$)} $line]} {
            note "  $line"
            incr nc
        }
    }
    if {!$nc} {note "WARNING - no cap_nmos_06v0 device was recognized. Do not install."}
    note "Review the complete layout.spice including continuation lines and XC1 parameters."
    note "Manual LVS command from this run folder if needed (set PDK_ROOT in the shell)"
    note [format {netgen -batch lvs "layout.spice %s" "schematic.spice MG_power_clamp_ESD" "$PDK_ROOT/gf180mcuD/libs.tech/netgen/gf180mcuD_setup.tcl" lvs_manual.log} $cell]
    set program ""
    if {$setup ne "" && [llength [info commands ::auto_execok]] && [llength [info commands ::exec]]} {
        if {[catch {auto_execok netgen-lvs} program]} {set program ""}
        if {$program eq "" && [catch {auto_execok netgen} program]} {set program ""}
    }
    if {$program eq "" || $setup eq ""} {
        note "LVS NOT RUN - Netgen or the GF180MCU-D setup file was unavailable. Run LVS manually."
        return 0
    }
    note "Running local Netgen LVS with $setup"
    set rc [catch {
        exec {*}$program -batch lvs "layout.spice $cell" "schematic.spice MG_power_clamp_ESD" $setup lvs.log 2>@1
    } result]
    newfile netgen_console.txt "$result\n"
    if {$rc || ![file isfile lvs.log] || ![file size lvs.log]} {
        note "LVS INCOMPLETE - see netgen_console.txt and rerun manually. Do not install."
        return 0
    }
    note "Netgen finished. Review lvs.log and netgen_console.txt including all property errors."
    set both "[getbytes lvs.log]\n$result"
    set warning {do[ \t]+not[ \t]+match|not[ \t]+equivalent|property errors?|mismatch|failed pin matching|has no matching property|cannot open|failed to read|no such file|invalid command name}
    foreach line [split $both "\n"] {
        if {[regexp -nocase {final result|match uniquely|property errors|mismatch|do not match|failed pin matching} $line]} {
            note "  $line"
        }
    }
    # A match can coexist with property errors. Screen both logs and leave
    # final acceptance to review of the complete reports and device values.
    if {!$nc || [regexp -nocase $warning $both] ||
        ![regexp -nocase {(circuits|netlists|graphs) match uniquely} $both]} {
        note "LVS REVIEW REQUIRED - missing match or possible device, pin or property error. Do not install."
        return 0
    }
    note "Netgen reported a match. Check lvs.log and netgen_console.txt, both pins, actual XC1 extraction and timing."
    return 1
}

proc ::mg_pl6::run {} {
    variable here
    variable logfd
    variable markers
    if {[catch {tech name} techname]} {
        error "Source this script inside Tcl-enabled Magic with the gf180mcuD project setup."
    }
    if {![string equal -nocase $techname gf180mcuD]} {
        error "Technology is $techname. Restart Magic using the project gf180mcuD.magicrc."
    }
    set src [file join $here MG_power_clamp_ESD.mag]
    if {![file isfile $src]} {set src [file join $here {MG_power_clamp_ESD(1).mag}]}
    if {![file isfile $src]} {error "Place fix_clamp_PL6_v2.tcl beside the original MG_power_clamp_ESD.mag and source it again."}
    set master [file rootname [file tail $src]]
    if {[lsearch -exact [cellname list modified] $master] >= 0} {
        error "The clamp has unsaved edits. Save your work and restart Magic before running this script."
    }
    set original [getbytes $src]
    set old [records $original]
    set new [repair $old]
    set setup [setupFile]
    set prior [pwd]
    set active [drc status]
    set style [drc list style]
    set inMemory [cellname list allcells]
    for {set n 1} {1} {incr n} {
        set id [format %03d $n]
        set folder [file join $here pl6_run_$id]
        set before PL6_original_$id
        set after MG_power_clamp_ESD_PL6_$id
        if {![file exists $folder] && [lsearch -exact $inMemory $before] < 0 &&
            [lsearch -exact $inMemory $after] < 0} {break}
        if {$n >= 9999} {error "Could not allocate a new run name."}
    }
    file mkdir $folder
    try {
        cd $folder
        set logfd [open PL6_report.txt {WRONLY CREAT EXCL}]
        fconfigure $logfd -buffering line
        note "MG_power_clamp_ESD  /  PL.6 repair test v2"
        note "Source file    $src"
        note "Run folder     $folder"
        note "Technology     $techname   DRC style = $style"
        note "The original master stays unchanged. Use only the files from this run."
        newfile original.mag.bak $original
        if {[getbytes original.mag.bak] ne $original} {error "Backup comparison failed."}
        # Use filesystem time from the just-created copy. All layout input
        # and design modification dates are read-only.
        set stamp [file mtime original.mag.bak]
        if {![string is wideinteger -strict $stamp] || $stamp <= 0} {
            error "No usable timestamp on original.mag.bak."
        }
        newfile $before.mag [asMag $old $stamp]
        drc on
        note "Current DRC ignore settings follow if supported. Inspect any ignored rules."
        if {![catch {drc ignore} ignored] && $ignored ne ""} {note $ignored}
        lassign [check BEFORE $before] origCount origBoxes origWhy
        if {!$origCount || [llength $origWhy] != 2 || $origBoxes ne [lsort $markers]} {
            error "PL.6 boxes did not match the eight reported ones. Check the source, technology, DRC style and grid. No candidate was written."
        }
        note "All eight original PL.6 boxes match the four reported corners."
        if {[getbytes $src] ne $original} {error "The input was modified during DRC. Restart with a saved, matching original."}
        # Give the new layout a distinct timestamp even on a quick rerun.
        set candidateStamp [file mtime $before.mag]
        if {[regexp -line {^timestamp[ \t]+([0-9]+)} $original -> oldStamp] &&
            $candidateStamp == $oldStamp} {
            incr candidateStamp
        }
        newfile $after.mag [asMag $new $candidateStamp]
        if {[records [getbytes $after.mag]] ne $new} {error "Candidate file comparison failed."}
        note "Candidate      $folder/$after.mag"
        lassign [check AFTER $after] newCount newBoxes newWhy
        if {[drc list style] ne $style} {error "The DRC style changed during testing."}
        if {$newCount || [llength $newWhy]} {
            error "DRC errors remain. Keep the original. Inspect PL6_report.txt or use drc find on the candidate."
        }
        note "DRC PASS - Magic reports zero errors for the candidate in $style."
        if {[string match -nocase *fast* $style]} {
            note "This is the fast check. Run full DRC on the candidate before using it."
            if {![catch {drc listall style} styles] && [lsearch -exact $styles drc(full)] >= 0} {
                note "Full DRC commands for the open candidate in Magic"
                foreach cmd {{drc style drc(full)} {select top cell} {drc check} {drc catchup} {drc count} {puts [drc listall why]}} {
                    note "    $cmd"
                }
            }
        }
        note "Do not install until the remaining checks are complete."
        set matched [compareLVS $after $setup]
        note "Review the approved GDS checks and RC timing. See steps 5 and 6 at the top of the script."
        note "The original backup is $folder/original.mag.bak"
        if {$matched && $master eq "MG_power_clamp_ESD"} {
            note "Optional shell command from this run folder ONLY AFTER verification and closing Magic"
            note "cmp original.mag.bak ../MG_power_clamp_ESD.mag && cp $after.mag ../MG_power_clamp_ESD.mag"
        }
        note "Repeat full-chip DRC and LVS. Verify GND and Vdd routing to all three clamps separately."
    } on error {message opts} {
        note "STOP - $message"
        if {$logfd ne ""} {
            if {[dict exists $opts -errorinfo]} {puts $logfd [dict get $opts -errorinfo]}
            note "Diagnostic report    $folder/PL6_report.txt"
        }
        return -options $opts $message
    } finally {
        if {$logfd ne ""} {close $logfd; set logfd ""}
        cd $prior
        if {!$active} {drc off}
    }
    puts "Review $folder/PL6_report.txt"
}

::mg_pl6::run
