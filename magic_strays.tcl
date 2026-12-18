# Magic TkCon / Tcl 8.6+. Sourcing this file only defines commands.
# Save all edits, including edits to children. Do not edit during cleanup.
#
#   source /foss/designs/C05-MRTMOS-SSCS-Chipathon/magic_strays.tcl
#   set strays [::magcheck::check]     ;# read-only
#   ::magcheck::hold $strays           ;# OPTIONAL, after reviewing each path
#
# Restart Magic, reopen both layouts and expand all in each. Source again.
#   set held [::magcheck::held]        ;# review the exact held paths
#   ::magcheck::restore $held          ;# undo, OR
#   ::magcheck::purge $held DELETE     ;# permanent, only after verification
#
# Scope is saved .mag files in the directory trees below. Add other trees
# with lappend ::magcheck::roots /some/other/directory after sourcing.
# A standalone layout can have zero parents. Exclude any you want to keep
# from the list you pass to hold. Never run cleanup on a changing project.
package require Tcl 8.6-
namespace eval ::magcheck {
    variable roots [list /foss/designs/C05-MRTMOS-SSCS-Chipathon]
    variable tops {TG_Gm_ff_Layout.mag RN_GM3_Layout.mag}
    variable reviewed {}
    variable reviewedHeld {}
}

# Include hidden files and directories. Do not follow links into unknown
# trees. A directory alias is fine if its target is already being scanned.
proc ::magcheck::inventory {} {
    variable roots
    variable tops
    set todo $roots
    set seen {}
    set links {}
    set files {}
    set held {}
    set issues {}
    for {set i 0} {$i < [llength $todo]} {incr i} {
        set dir [file dirname [file normalize [file join [lindex $todo $i] __probe__]]]
        if {[dict exists $seen $dir]} continue
        if {![file isdirectory $dir] || ![file readable $dir] || ![file executable $dir]} {
            error "Cannot scan $dir"
        }
        dict set seen $dir 1
        foreach p [glob -nocomplain -directory $dir -- * .*] {
            set name [file tail $p]
            if {$name in {. ..}} continue
            set kind [file type $p]
            if {$kind eq "directory"} {
                lappend todo $p
            } elseif {$kind eq "link" && [file isdirectory $p]} {
                lappend links $p
            } elseif {[string match *.mag $name] || [string match *.mag.magcheck-hold $name]} {
                if {$kind ne "file"} {
                    lappend issues "Not a regular file (possibly a link) $p"
                    continue
                }
                if {[string match *.mag $name]} {
                    dict lappend files $name $p
                } else {
                    lappend held $p
                }
            } elseif {[string match *.mag.gz $name]} {
                lappend issues "Compressed layout outside the supported format $p"
            }
        }
    }
    foreach p $links {
        set target [file dirname [file normalize [file join $p __probe__]]]
        if {![dict exists $seen $target]} {
            lappend issues "Unscanned directory link $p (add $target to roots)"
        }
    }
    set topPaths {}
    set dirs {}
    foreach top $tops {
        set name [file tail $top]
        if {![dict exists $files $name]} {
            error "Top $name missing. Check ::magcheck::roots and the exact case."
        }
        set matches [dict get $files $name]
        if {[file pathtype $top] eq "absolute"} {
            set matches [lsearch -all -inline -exact $matches [file normalize $top]]
        }
        if {[llength $matches] != 1} {
            error "Ambiguous or missing $top. Set ::magcheck::tops to both absolute paths. Found [dict get $files $name]"
        }
        set path [lindex $matches 0]
        lappend topPaths $path
        lappend dirs [file dirname $path]
    }
    return [list $files $held $topPaths $dirs $issues]
}

# Parse only the cell-name field of use records. Never evaluate file text
# as Tcl. ID, array indices, transforms and optional library paths are not
# child names. Every matching basename is protected across all roots.
proc ::magcheck::children {p} {
    set f [open $p r]
    try {
        fconfigure $f -translation auto -encoding iso8859-1
        if {[gets $f line] < 0 || [string trim $line] ne "magic"} {
            error "Missing Magic header in $p"
        }
        set names {}
        set ended 0
        while {[gets $f line] >= 0} {
            if {[string first "\x00" $line] >= 0} {error "Binary data in $p"}
            if {[regexp {^\s*<<\s*end\s*>>\s*$} $line]} {
                set ended 1
                break
            }
            if {![regexp {^\s*use(?:\s|$)} $line]} continue
            if {![regexp {^\s*use\s+(\S+)} $line -> token] ||
                    [regexp {["'{}\\]} $token] || ![string is ascii $token]} {
                error "Unsupported use record in $p ($line)"
            }
            set child [file tail $token]
            if {$child eq "" || $child in {. ..}} {error "Invalid child in $p ($line)"}
            if {![string match *.mag $child]} {append child .mag}
            dict set names $child 1
        }
        if {!$ended} {error "Missing << end >> in $p"}
        return [dict keys $names]
    } finally {
        close $f
    }
}

# A second scan checks all references before an action. This stamp also
# detects replacement or edits to a reviewed candidate between scans.
proc ::magcheck::stamp {p} {
    file lstat $p s
    if {$s(type) ne "file" || $s(nlink) != 1} {error "Linked or non-regular file $p"}
    set f [open $p rb]
    try {
        set crc 0
        while {![eof $f]} {set crc [zlib crc32 [read $f 65536] $crc]}
    } finally {
        close $f
    }
    return [list $s(dev) $s(ino) $s(size) $s(mtime) $s(ctime) $crc]
}

proc ::magcheck::analyze {verbose} {
    lassign [inventory] files held tops dirs issues
    set edges {}
    set parents {}
    set active {}
    dict for {name paths} $files {
        foreach p $paths {lappend active $p}
    }
    # Held parents still protect their children, so successive passes
    # cannot silently dismantle an old hierarchy while it is reversible.
    foreach p [concat $active $held] {
        set names [children $p]
        dict set edges $p $names
        foreach child $names {dict lappend parents $child $p}
    }

    set queue $tops
    set live {}
    for {set i 0} {$i < [llength $queue]} {incr i} {
        set p [lindex $queue $i]
        if {[dict exists $live $p]} continue
        dict set live $p 1
        foreach child [dict get $edges $p] {
            if {![dict exists $files $child]} {
                lappend issues "Cannot find $child used by $p. Add its library to roots."
            } else {
                lappend queue {*}[dict get $files $child]
            }
        }
    }
    set candidates {}
    set safeHeld {}
    if {$verbose} {
        foreach p $tops {puts "TOP     $p"}
        puts "Scanned [llength $active] .mag files. Protected [dict size $live] files in the two hierarchies (including same-name matches)."
    }
    foreach p [lsort $active] {
        if {[file dirname $p] ni $dirs || [dict exists $live $p]} continue
        set name [file tail $p]
        if {[dict exists $parents $name]} {
            if {$verbose} {puts "KEEP    $p\n        Used by [join [dict get $parents $name] {, }]"}
            continue
        }
        file lstat $p s
        if {$s(nlink) != 1 || [llength [dict get $files $name]] > 1 ||
            ![string is ascii $name] || [regexp {\s} $name] || [file exists $p.magcheck-hold]} {
            if {$verbose} {puts "REVIEW  $p (no parent found, ambiguous name, link or existing hold)"}
            continue
        }
        dict set candidates $p [stamp $p]
        if {$verbose} {
            if {[llength $issues]} {puts "UNVERIFIED  $p"} else {puts "STRAY?  $p"}
        }
    }
    foreach h $held {
        if {[file dirname $h] ni $dirs} continue
        set name [file tail [file rootname $h]]
        if {![dict exists $parents $name] && ![dict exists $files $name] &&
                [file rootname $h] ni $tops} {
            dict set safeHeld $h [stamp $h]
        } elseif {$verbose} {
            puts "REVIEW  $h (referenced or a copy with the same name exists)"
        }
    }
    if {[llength $issues]} {
        error "Incomplete scan. Cleanup blocked.\n[join [lsort -unique $issues] \n]"
    }
    if {$verbose} {puts "[dict size $candidates] unreferenced candidate(s). No files changed."}
    return [list $candidates $safeHeld]
}

proc ::magcheck::check {} {
    variable reviewed
    set reviewed {}
    set reviewed [lindex [analyze 1] 0]
    return [dict keys $reviewed]
}

proc ::magcheck::held {} {
    variable reviewedHeld
    set reviewedHeld {}
    lassign [inventory] files held tops dirs
    foreach p [lsort $held] {
        if {[file dirname $p] ni $dirs} continue
        dict set reviewedHeld $p [stamp $p]
        puts "HELD    $p"
    }
    return [dict keys $reviewedHeld]
}

proc ::magcheck::validate {paths old current} {
    if {![llength $paths]} {error "The list is empty. Nothing to do."}
    if {[llength $paths] != [llength [lsort -unique $paths]]} {error "Repeated path"}
    foreach p $paths {
        if {![dict exists $old $p] || ![dict exists $current $p] ||
                [dict get $old $p] ne [dict get $current $p] ||
                [stamp $p] ne [dict get $old $p]} {
            error "Not reviewed, changed or no longer eligible. Check again before acting on $p"
        }
    }
}

# No clobbering, no wildcards. Try to undo earlier moves on any failure.
proc ::magcheck::relocate {paths undo} {
    set moved {}
    try {
        foreach p $paths {
            if {$undo} {set dest [file rootname $p]} else {set dest $p.magcheck-hold}
            if {![catch {file lstat $dest exists}]} {error "Destination already exists $dest"}
            file rename -- $p $dest
            lappend moved [list $p $dest]
        }
    } on error {msg opts} {
        foreach pair [lreverse $moved] {
            lassign $pair p dest
            if {[catch {file rename -- $dest $p} why]} {puts "Check $dest manually ($why)"}
        }
        return -options $opts $msg
    }
    foreach pair $moved {puts "[lindex $pair 0] -> [lindex $pair 1]"}
}

proc ::magcheck::hold {paths} {
    variable reviewed
    validate $paths $reviewed [lindex [analyze 0] 0]
    relocate $paths 0
    set reviewed {}
    puts "Quarantined [llength $paths] file(s). Inspect with ::magcheck::held"
}

proc ::magcheck::restore {paths} {
    variable reviewedHeld
    validate $paths $reviewedHeld $reviewedHeld
    relocate $paths 1
    set reviewedHeld {}
}

proc ::magcheck::purge {paths confirmation} {
    variable reviewedHeld
    if {$confirmation ne "DELETE"} {error "Permanent deletion requires the word DELETE"}
    validate $paths $reviewedHeld [lindex [analyze 0] 1]
    foreach p $paths {
        if {[stamp $p] ne [dict get $reviewedHeld $p]} {error "Changed file $p"}
        file delete -- $p
        puts "Deleted $p"
    }
    set reviewedHeld {}
}
