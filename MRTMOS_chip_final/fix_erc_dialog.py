#!/usr/bin/env python3
"""
fix_erc_dialog.py - clears the xschem "Netlist" ERC dialog of the MRTMOS project WITHOUT changing any netlist.

Run it from anywhere inside the project folder (it looks upwards for MRTMOS_chip_final/MRTMOS_chip_final.sch):

    cd /foss/designs/C05-MRTMOS-SSCS-Chipathon && python3 fix_erc_dialog.py

    --check       only show what would change, write nothing
    --no-noconn   leave RN_Gm2 / RN_Gm3 / RN_buffer completely alone (their dummy-resistor "open net"
                  warnings then stay in the dialog)
    --static      do not start xschem at all (works from the file contents only)

What it fixes, and only where the problem is really present:
  1. A symbol pin whose dir= is missing or not exactly in/out/inout (decoder gate symbols).
     xschem does not count such a pin, so its nets show as "open net" / "undriven node".
  2. MG_ESD_protection, pin pin_facing_input: symbol dir=out -> dir=inout AND, in the same
     cell's schematic, its port opin -> iopin (xschem compares the two, they must agree).
     Pad cell + amplifier output both being "out" on GMx_OUT gives "shorted output node".
  3. A port (ipin) that sits AFTER a label of its own wire in the .sch file.
     xschem then counts the ipin twice ("shorted output node: GND" in the decoder).
     The ipin line is moved up in front of that label; no device line moves.
  4. (xschem mode only) A device pin that is left open on purpose (dummy resistor ends, "open net" in
     RN_gm2, RN_gm3, RN_buffer). An xschem "noconn" marker is added at that pin. The netlist only gets
     one comment line "* noconn <net>" per marker.

Safety:
  * With xschem available everything is first rehearsed on a throw-away copy; your files are touched only
    if the rehearsal leaves the netlist identical (all non-comment lines of the chip's LVS netlist) and
    creates no ERC message that is not in the dialog now.
  * Without xschem (--static, or automatically if xschem cannot be driven from Python here) only fixes 1-3 are
    made, and only where the file contents leave no doubt about the right value.
  * In both modes a final audit proves that each changed file differs from its original ONLY in the
    allowed way (dir= value of a symbol pin / port kind of one port / order of lines); otherwise
    nothing is written.
  * Every changed file is copied first to <project>/stray/erc_fix_backup/<same path>.
    To undo everything:  cd <project> && cp -rp stray/erc_fix_backup/. .
"""
import argparse
import collections
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import time

CHIP_REL = os.path.join("MRTMOS_chip_final", "MRTMOS_chip_final.sch")
BACKUP_REL = os.path.join("stray", "erc_fix_backup")
DEFAULT_ROOT = "/foss/designs/C05-MRTMOS-SSCS-Chipathon"
SKIP_DIRS = ("stray", "__pycache__")
VALID_DIRS = ("in", "out", "inout")
LABEL_TYPES = ("label", "show_label")
PORT_TYPES = ("ipin", "opin", "iopin")
PORT_SYMS = {"ipin.sym": "in", "opin.sym": "out", "iopin.sym": "inout"}
OUT_NAME_RE = re.compile(r"^(vout|out|output|q|qn|y|z)\d*$", re.I)
DIR_WORDS = {"input": "in", "i": "in", "output": "out", "o": "out", "io": "inout", "bidir": "inout",
             "bidirectional": "inout", "inputoutput": "inout"}
C_RE = re.compile(r"^C \{([^}]*)\} (\S+) (\S+) (\d+) (\d+) \{(.*)\}\s*$")
W_RE = re.compile(r"^N (\S+) (\S+) (\S+) (\S+) \{.*\}\s*$")
PIN_RE = re.compile(r"^(B 5 \S+ \S+ \S+ \S+ \{)(.*)(\}\s*)$")

# ----------------------------------------------------------------------------- Tcl run inside xschem
# Results are written to a FILE (not to stdout): stdout of a batch xschem can get lost when the program ends.
TCL_WRAP = r"""
set ::ercfix_res $env(ERCFIX_RESULT)
# with a display, xschem opens modal dialogs for some problems - never wait for a click
catch {rename tk_messageBox ::ercfix_orig_messagebox}
proc tk_messageBox {args} {return ok}
proc alert_ {args} {return}
proc ercfix_write {text} {
  set fh [open $::ercfix_res w]
  fconfigure $fh -translation lf
  puts -nonewline $fh $text
  flush $fh
  close $fh
}
if {[catch {source $env(ERCFIX_BODY)} ercfix_msg]} {
  catch {ercfix_write "TCL-ERROR\n$ercfix_msg\n$::errorInfo\n"}
}
catch {xschem exit closewindow force}
exit
"""

TCL_BODIES = {
    "probe.tcl": r"""
ercfix_write "PROBE-OK\n"
""",
    "erc.tcl": r"""
set f $env(ERCFIX_SCH)
set ::lvs_netlist 1
set ::show_infowindow_after_netlist never
xschem load $f
xschem netlist -erc $env(ERCFIX_OUT)/erc.spice
ercfix_write "ERC-MESSAGES-BEGIN\n[xschem get infowindow_text]\nERC-MESSAGES-END\n"
""",
    "pins.tcl": r"""
set f $env(ERCFIX_SCH)
xschem load $f
xschem rebuild_connectivity
set fh [open $f r]
set txt [read $fh]
close $fh
set out {}
foreach line [split $txt "\n"] {
  if {![string match "C \{*" $line]} continue
  if {![regexp {name=([^ \}\n]+)} $line -> name]} continue
  set type [xschem getprop instance $name cell::type]
  foreach p [xschem instance_pins $name] {
    set p [string trim $p "{}"]
    set net [xschem instance_net $name $p]
    set dir [xschem getprop instance_pin $name $p dir]
    lassign [xschem instance_pin_coord $name name $p] n px py
    if {$dir eq ""} {set dir -}
    if {$type eq ""} {set type -}
    append out "PIN $name $type $p $dir $net $px $py\n"
  }
}
append out "PINS-DONE\n"
ercfix_write $out
""",
    "netlist.tcl": r"""
set f $env(ERCFIX_SCH)
set ::lvs_netlist 1
set ::local_netlist_dir 0
set ::show_infowindow_after_netlist never
set ::netlist_dir $env(ERCFIX_OUT)
xschem load $f
xschem netlist $env(ERCFIX_OUT)/ercfix_nl.spice
ercfix_write "NETLIST-DONE\n"
""",
}


# ----------------------------------------------------------------------------- helpers
def lab_of(props):
    """value of lab= in an instance property string (quotes removed), or None"""
    m = re.search(r'(?:^|\s)lab=("[^"]*"|\S+)', props)
    return m.group(1).strip('"') if m else None


def read_text(path):
    with open(path, "rb") as fh:
        return fh.read().decode("latin-1")


def write_text(path, text):
    with open(path, "wb") as fh:
        fh.write(text.encode("latin-1"))


def walk(root, ext):
    res = []
    for d, dirs, files in os.walk(root):
        dirs[:] = sorted(x for x in dirs if x not in SKIP_DIRS and not x.startswith("."))
        for f in sorted(files):
            if f.endswith(ext):
                res.append(os.path.join(d, f))
    return res


def rel(root, path):
    try:
        r = os.path.relpath(path, root)
        return path if r.startswith("..") else r
    except ValueError:
        return path


def run_proc(cmd, env, cwd, timeout):
    """runs cmd in its own process group -> (returncode or None, output, timed_out)"""
    try:
        p = subprocess.Popen(cmd, env=env, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                             stdin=subprocess.DEVNULL, encoding="utf-8", errors="replace",
                             start_new_session=True)
    except OSError as e:
        return None, "cannot start %s: %s" % (cmd[0], e), False
    try:
        out, _ = p.communicate(timeout=timeout)
        return p.returncode, out, False
    except subprocess.TimeoutExpired:
        try:
            os.killpg(p.pid, signal.SIGKILL)
        except OSError:
            pass
        out, _ = p.communicate()
        return None, out, True
    except BaseException:                    # Ctrl-C etc.: never leave an xschem running behind
        try:
            os.killpg(p.pid, signal.SIGKILL)
        except OSError:
            pass
        raise


RCFILE = None


class XschemUnavailable(Exception):
    pass


class Tools:
    """Runs xschem; keeps its helper scripts in a private temp folder (never in the project)."""

    def __init__(self):
        self.tmp = tempfile.mkdtemp(prefix="ercfix_")
        self.wrap = os.path.join(self.tmp, "wrap.tcl")
        write_text(self.wrap, TCL_WRAP)
        for name, body in TCL_BODIES.items():
            write_text(os.path.join(self.tmp, name), body)
        self.n = 0
        self.cwd = None          # folder xschem is started in (None = the folder you started this script in)
        self.xschem = shutil.which("xschem")
        self.cmd = None          # the xschem command line that works here
        self.timeout = 900       # seconds one xschem run may take

    def _newdir(self):
        self.n += 1
        d = os.path.join(self.tmp, "run%d" % self.n)
        os.makedirs(d)
        return d

    def variants(self):
        x = self.xschem
        rc = ["--rcfile", RCFILE] if RCFILE else []
        v = [("xschem -q -x --script", [x] + rc + ["-q", "-x", "--script", self.wrap], False),
             ("xschem -x --script", [x] + rc + ["-x", "--script", self.wrap], False)]
        if shutil.which("xvfb-run"):
            v.append(("xvfb-run -a xschem -q --script", ["xvfb-run", "-a", x] + rc + ["-q", "--script", self.wrap], True))
        if os.environ.get("DISPLAY"):
            v.append(("xschem -q --script  (on your DISPLAY)", [x] + rc + ["-q", "--script", self.wrap], True))
        return v

    def _exec(self, cmd, body, extra, timeout):
        d = self._newdir()
        res = os.path.join(d, "result.txt")
        env = dict(os.environ, ERCFIX_BODY=os.path.join(self.tmp, body), ERCFIX_RESULT=res,
                   ERCFIX_OUT=d, **extra)
        t0 = time.time()
        rc, out, timed_out = run_proc(cmd, env, self.cwd, timeout)
        txt = read_text(res) if os.path.isfile(res) else None
        return rc, out, timed_out, txt, time.time() - t0, d

    def probe(self):
        """finds a way to run a Tcl script inside xschem and get its result back; raises XschemUnavailable"""
        if not self.xschem:
            raise XschemUnavailable("xschem is not in PATH")
        report = []
        for label, cmd, with_x in self.variants():
            rc, out, to, txt, secs, _ = self._exec(cmd, "probe.tcl", {}, 60 if with_x else 90)
            if txt and txt.startswith("PROBE-OK"):
                self.cmd = cmd
                self.timeout = 300 if with_x else 900
                return label
            report.append("  %-42s -> return code %s%s after %.0f s, result file %s\n      output: %s" % (
                label, rc, " (timed out)" if to else "", secs, "NOT written" if txt is None else "written but wrong",
                (out.strip()[-500:] or "(nothing at all)").replace("\n", "\n              ")))
        _, ver, _ = run_proc([self.xschem, "--version"], dict(os.environ), None, 20)
        raise XschemUnavailable("xschem        : %s\nversion       : %s\nDISPLAY       : %s\nfolder        : %s\n%s" % (
            self.xschem, (ver.strip().splitlines() or ["(no output)"])[0], os.environ.get("DISPLAY", "(not set)"),
            self.cwd or os.getcwd(), "\n".join(report)))

    def _call(self, body, sch):
        rc, out, to, txt, secs, d = self._exec(self.cmd, body, {"ERCFIX_SCH": sch}, self.timeout)
        if txt is None or txt.startswith("TCL-ERROR"):
            raise RuntimeError("xschem gave no result for %s (return code %s%s):\n%s\n%s" % (
                sch, rc, ", timed out" if to else "", (txt or "")[-1500:], out.strip()[-1500:]))
        return txt, d

    def erc(self, sch):
        txt, _ = self._call("erc.tcl", sch)
        m = re.search(r"ERC-MESSAGES-BEGIN\n(.*?)ERC-MESSAGES-END", txt, re.S)
        if not m:
            raise RuntimeError("xschem gave no ERC text for %s:\n%s" % (sch, txt[-1500:]))
        secs = collections.OrderedDict()
        cur = None
        last = None
        for line in m.group(1).splitlines():
            if line.startswith("-----------"):
                cur = line[11:].strip()
                secs.setdefault(cur, [])
                last = None
            elif cur is not None and (line.startswith("Warning:") or line.startswith("Error:")):
                if line not in secs[cur]:
                    secs[cur].append(line)
                    last = len(secs[cur]) - 1
                else:
                    last = None
            elif cur is not None and last is not None and line.startswith("    ") \
                    and secs[cur][last].startswith("Error: Symbol "):
                secs[cur][last] += " [" + line.strip() + "]"      # e.g. [opin <--> inout]
                last = None
        return secs

    def netlist(self, sch):
        """non-comment lines of the hierarchical LVS netlist"""
        name = os.path.splitext(os.path.basename(sch))[0] + ".spice"
        out = self._newdir()
        rc = None
        rc, o, to = run_proc([self.xschem] + (["--rcfile", RCFILE] if RCFILE else []) +
                             ["-n", "-s", "-q", "-x", "-o", out, "--tcl", "set lvs_netlist 1", sch],
                             dict(os.environ), self.cwd, 1800)[:3]
        path = os.path.join(out, name)
        if not os.path.isfile(path):                       # second way: the same thing from inside a Tcl run
            _, d = self._call("netlist.tcl", sch)
            hits = sorted(f for f in os.listdir(d) if f.endswith(".spice"))
            path = os.path.join(d, name) if name in hits else (os.path.join(d, hits[0]) if hits else path)
        if not os.path.isfile(path):
            raise RuntimeError("xschem wrote no netlist for %s (return code %s):\n%s" % (sch, rc, (o or "")[-1500:]))
        lines = []
        for ln in read_text(path).split("\n"):
            ln = ln.rstrip()
            if not ln or ln.startswith("*"):
                continue
            lines.append(ln)
        return lines

    def pins(self, sch):
        txt, _ = self._call("pins.tcl", sch)
        if "PINS-DONE" not in txt:
            raise RuntimeError("xschem pin dump failed for %s:\n%s" % (sch, txt[-1500:]))
        res = []
        for ln in txt.splitlines():
            if ln.startswith("PIN "):
                t = ln.split(" ")
                if len(t) == 8:
                    res.append(dict(inst=t[1], type=t[2], pin=t[3], dir=t[4], net=t[5],
                                    x=t[6], y=t[7]))
        return res

    def cleanup(self):
        shutil.rmtree(self.tmp, ignore_errors=True)


class Patcher:
    """mode 'dry': nothing is written | 'copy': written, no backups (rehearsal copy) | 'real': written + backups"""

    def __init__(self, root, mode):
        self.root = root
        self.mode = mode
        self.cur = {}        # path -> pending text
        self.snap = {}       # path -> original text
        self.new_backups = []
        self.new_dirs = []
        self.log = []

    def get(self, path):
        return self.cur[path] if path in self.cur else read_text(path)

    def _backup(self, path):
        dst = os.path.join(self.root, BACKUP_REL, os.path.relpath(path, self.root))
        if os.path.exists(dst):
            return
        todo = []
        d = os.path.dirname(dst)
        while not os.path.isdir(d):
            todo.append(d)
            d = os.path.dirname(d)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        self.new_dirs += todo
        shutil.copy2(path, dst)
        self.new_backups.append(dst)

    def put(self, path, new_text):
        if new_text == self.get(path):
            return
        if path not in self.snap:
            self.snap[path] = read_text(path)
        self.cur[path] = new_text
        if self.mode == "dry":
            return
        if self.mode == "real":
            self._backup(path)
        write_text(path, new_text)

    def rollback(self):
        for path, old in self.snap.items():
            write_text(path, old)
        for b in self.new_backups:
            try:
                os.remove(b)
            except OSError:
                pass
        for d in sorted(self.new_dirs, key=len, reverse=True):
            try:
                os.rmdir(d)
            except OSError:
                pass

    def note(self, msg):
        self.log.append(msg)


# ----------------------------------------------------------------------------- fix 1 + 2: symbols
def sibling_port_hints(sym_path):
    sch = os.path.splitext(sym_path)[0] + ".sch"
    hints = {}
    if not os.path.isfile(sch):
        return hints
    for line in read_text(sch).split("\n"):
        m = C_RE.match(line)
        if not m:
            continue
        sym = os.path.basename(m.group(1))
        lab = lab_of(m.group(6))
        if sym in PORT_SYMS and lab:
            hints[lab] = PORT_SYMS[sym]
    return hints


def symbols_in_play(root, secs):
    """base names of the symbols that are used in schematics showing ERC messages, plus the symbols
    named in 'Error: Symbol ...' messages (nothing else is ever touched)"""
    names = set()
    for sec, msgs in secs.items():
        for m in msgs:
            if m.startswith("Error: Symbol "):
                names.add(os.path.basename(m[len("Error: Symbol "):].split(":")[0].strip()))
        if not [m for m in msgs if not m.startswith("Error: Symbol ")] or not os.path.isfile(sec):
            continue
        for line in read_text(sec).split("\n"):
            m = re.match(r"^C \{([^}]*)\} ", line)
            if m:
                names.add(os.path.basename(m.group(1)))
    return names


def fix_symbols(root, pt, sym_paths, guess=True):
    """guess=False: a pin whose right dir is not certain (no port of the same name in the cell's own
    schematic, no recognisable dir word) is left alone and reported"""
    for sym in sym_paths:
        lines = pt.get(sym).split("\n")
        hints = None
        changed = False
        for i, line in enumerate(lines):
            m = PIN_RE.match(line)
            if not m:
                continue
            props = m.group(2)
            nm = re.search(r"(?:^|\s)name=(\S+)", props)
            if not nm:
                continue
            pin = nm.group(1)
            dm = re.search(r"(?:^|\s)dir=(\"[^\"]*\"|\S*)", props)
            cur = dm.group(1).strip('"') if dm else ""
            if cur in VALID_DIRS:
                continue
            if hints is None:
                hints = sibling_port_hints(sym)
            if pin in hints:                  # the schematic's port type is what xschem compares with
                new, why = hints[pin], "port type in %s" % os.path.basename(os.path.splitext(sym)[0] + ".sch")
            elif cur.lower() in DIR_WORDS:
                new, why = DIR_WORDS[cur.lower()], "same meaning as the dir= word it had"
            elif cur.lower() in VALID_DIRS:
                new, why = cur.lower(), "was upper/mixed case"
            elif not guess:
                pt.note("SKIPPED %-52s pin %-18s dir %-7s - the right value is not certain from the files"
                        % (rel(root, sym), pin, repr(cur) if cur else "missing"))
                continue
            elif OUT_NAME_RE.match(pin):
                new, why = "out", "output-type name"
            else:
                new, why = "in", "default"
            if dm:
                props2 = props[:dm.start(1)] + new + props[dm.end(1):]
            else:
                props2 = props[:nm.end()] + " dir=" + new + props[nm.end():]
            lines[i] = m.group(1) + props2 + m.group(3)
            changed = True
            pt.note("symbol  %-52s pin %-18s dir %-7s -> %-5s (%s)"
                    % (rel(root, sym), pin, repr(cur) if cur else "missing", new, why))
        if changed:
            pt.put(sym, "\n".join(lines))


def esd_pair(root, pt, sym_paths):
    """MG_ESD_protection: pin_facing_input out -> inout in the symbol AND opin -> iopin in the schematic"""
    for sym in sym_paths:
        if os.path.basename(sym) != "MG_ESD_protection.sym":
            continue
        lines = pt.get(sym).split("\n")
        state = None
        for i, line in enumerate(lines):
            m = PIN_RE.match(line)
            if not m:
                continue
            props = m.group(2)
            nm = re.search(r"(?:^|\s)name=(\S+)", props)
            if not nm or nm.group(1) != "pin_facing_input":
                continue
            dm = re.search(r"(?:^|\s)dir=(\"[^\"]*\"|\S*)", props)
            state = dm.group(1).strip('"') if dm else ""
            if state == "out":
                lines[i] = m.group(1) + props[:dm.start(1)] + "inout" + props[dm.end(1):] + m.group(3)
                pt.note("symbol  %-52s pin %-18s dir %-7s -> %-5s (pad cell pin must not count as a 2nd output)"
                        % (rel(root, sym), "pin_facing_input", "'out'", "inout"))
                pt.put(sym, "\n".join(lines))
                state = "inout"
            break
        sch = os.path.splitext(sym)[0] + ".sch"
        if state == "inout" and os.path.isfile(sch):
            sl = pt.get(sch).split("\n")
            ch = False
            for i, line in enumerate(sl):
                m = C_RE.match(line)
                if not m or os.path.basename(m.group(1)) != "opin.sym":
                    continue
                if lab_of(m.group(6)) == "pin_facing_input":
                    sl[i] = line.replace("{" + m.group(1) + "}", "{" + m.group(1)[:-len("opin.sym")] + "iopin.sym}", 1)
                    ch = True
                    pt.note("port    %-52s pin_facing_input: opin -> iopin (must agree with the symbol's dir=inout)"
                            % rel(root, sch))
            if ch:
                pt.put(sch, "\n".join(sl))


def fix_pad_pin(root, pt, tools, secs):
    """xschem mode: only if a net with 'shorted output node' at chip level really carries that pin."""
    chip = os.path.join(root, CHIP_REL)
    flagged = set()
    for sec, msgs in secs.items():
        if os.path.realpath(sec) == os.path.realpath(chip):
            flagged |= set(m.split(": ", 2)[2] for m in msgs if m.startswith("Warning: shorted output node: "))
    if not flagged:
        return
    if not any(p["pin"] == "pin_facing_input" and p["net"] in flagged for p in tools.pins(chip)):
        return
    esd_pair(root, pt, walk(root, ".sym"))


# ----------------------------------------------------------------------------- fix 3: ipin order
def on_seg(w, p):
    x1, y1, x2, y2 = w
    x, y = p
    if abs((x2 - x1) * (y - y1) - (y2 - y1) * (x - x1)) > 1e-6:
        return False
    return (min(x1, x2) - 1e-6 <= x <= max(x1, x2) + 1e-6
            and min(y1, y2) - 1e-6 <= y <= max(y1, y2) + 1e-6)


def wire_groups(wires):
    parent = list(range(len(wires)))

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    for i in range(len(wires)):
        a = wires[i]
        for j in range(i + 1, len(wires)):
            b = wires[j]
            if (on_seg(a, b[:2]) or on_seg(a, b[2:]) or on_seg(b, a[:2]) or on_seg(b, a[2:])):
                parent[find(i)] = find(j)
    return find


def ipin_order(root, pt, sec, names):
    """for each net name: an ipin of that name that comes AFTER a label of the same wire goes in front of it"""
    if not names or not os.path.isfile(sec):
        return
    lines = pt.get(sec).split("\n")
    wires = []
    for ln in lines:
        m = W_RE.match(ln)
        if m:
            try:
                wires.append(tuple(float(v) for v in m.groups()))
            except ValueError:
                pass
    find = wire_groups(wires)

    def groups_at(pt_xy):
        return set(find(k) for k, w in enumerate(wires) if on_seg(w, pt_xy))

    moved = False
    for net in names:
        for ip in range(len(lines)):
            m = C_RE.match(lines[ip])
            if not m or os.path.basename(m.group(1)) != "ipin.sym":
                continue
            if lab_of(m.group(6)) != net:
                continue
            p_ip = (float(m.group(2)), float(m.group(3)))
            g_ip = groups_at(p_ip)
            first = None
            for k in range(ip):
                mk = C_RE.match(lines[k])
                if not mk or os.path.basename(mk.group(1)) not in ("lab_pin.sym", "lab_wire.sym"):
                    continue
                if lab_of(mk.group(6)) != net:
                    continue
                p_k = (float(mk.group(2)), float(mk.group(3)))
                if p_k == p_ip or (g_ip & groups_at(p_k)):
                    first = k
                    break
            if first is None:
                continue
            between = [C_RE.match(x) for x in lines[first + 1:ip]]
            if any(b and os.path.basename(b.group(1)) in PORT_SYMS for b in between):
                pt.note("SKIPPED %-52s ipin %-8s: another port lies between it and its label (order would change)"
                        % (rel(root, sec), net))
                break
            line = lines.pop(ip)
            lines.insert(first, line)
            moved = True
            pt.note("order   %-52s ipin %-8s moved from line %d to line %d (ahead of its own label)"
                    % (rel(root, sec), net, ip + 1, first + 1))
            break
    if moved:
        pt.put(sec, "\n".join(lines))


def fix_port_order(root, pt, secs):
    """xschem mode: nets with 'shorted output node' in a schematic"""
    for sec, msgs in secs.items():
        names = [m.split(": ", 2)[2] for m in msgs if m.startswith("Warning: shorted output node: ")]
        ipin_order(root, pt, sec, names)


# ----------------------------------------------------------------------------- fix 4: noconn
def counted_pins(plist):
    """pins xschem counts for the ERC: not a plain label, and a valid dir= on the symbol pin"""
    return [p for p in plist if p["type"] not in LABEL_TYPES and p["dir"] in VALID_DIRS]


def lone_device_pin(plist):
    """the single counted pin of a net, if it is a device terminal (dir=inout) and nothing else is counted"""
    c = counted_pins(plist)
    if len(c) != 1:
        return None
    p = c[0]
    if p["type"] in PORT_TYPES or p["type"] in ("subcircuit", "noconn") or p["dir"] != "inout":
        return None
    return p


def add_noconn(root, pt, tools, secs):
    for sec, msgs in secs.items():
        opens = [m.split(": ", 2)[2] for m in msgs if m.startswith("Warning: open net: ")]
        if not opens or not os.path.isfile(sec):
            continue
        pins = tools.pins(sec)
        by_net = collections.defaultdict(list)
        for p in pins:
            by_net[p["net"]].append(p)
        chosen = []                                   # (message name, pin)
        unnamed = [n for n in opens if n.startswith("#")]
        for nm in opens:
            if nm.startswith("#"):
                continue
            p = lone_device_pin(by_net.get(nm, []))
            if p:
                chosen.append((nm, p))
        by_name = [(nm, lone_device_pin(by_net.get(nm[1:], []))) for nm in unnamed]
        if all(p for _, p in by_name):
            chosen += by_name
        else:                                         # unnamed-net numbers differ: match by structure
            pool = [(net, lone_device_pin(pl)) for net, pl in by_net.items() if re.fullmatch(r"net\d+", net)]
            pool = [(net, p) for net, p in pool if p]
            if len(pool) == len(unnamed):
                chosen += [("#" + net, p) for net, p in sorted(pool)]
        if not chosen:
            continue
        text = pt.get(sec)
        used = set(re.findall(r"name=(lNC\d+)\b", text))
        k = 0
        add = []
        for nm, p in chosen:
            while "lNC%d" % (k + 1) in used:
                k += 1
            k += 1
            used.add("lNC%d" % k)
            add.append("C {noconn.sym} %s %s 0 0 {name=lNC%d}" % (p["x"], p["y"], k))
            pt.note("noconn  %-52s open pin %s.%s (net %s) at %s %s"
                    % (rel(root, sec), p["inst"], p["pin"], nm, p["x"], p["y"]))
        if not text.endswith("\n"):
            text += "\n"
        pt.put(sec, text + "\n".join(add) + "\n")


# ----------------------------------------------------------------------------- what is below the chip (no xschem)
def reachable(root):
    """(schematics, symbols) of the project that lie below the chip schematic, found by reading the C {..} lines
    the way xschem follows them (relative to the schematic's folder, else by file name inside the project)"""
    by_name = collections.defaultdict(list)
    for p in walk(root, ".sym"):
        by_name[os.path.basename(p)].append(p)
    chip = os.path.join(root, CHIP_REL)
    schs, syms, todo, seen = [], [], [chip], set()
    while todo:
        sch = todo.pop(0)
        if sch in seen or not os.path.isfile(sch):
            continue
        seen.add(sch)
        schs.append(sch)
        here = os.path.dirname(sch)
        for line in read_text(sch).split("\n"):
            m = C_RE.match(line)
            if not m or not m.group(1).endswith(".sym"):
                continue
            ref = m.group(1)
            cand = ref if os.path.isabs(ref) else os.path.normpath(os.path.join(here, ref))
            if not os.path.isfile(cand):
                hits = by_name.get(os.path.basename(ref), [])
                same = [h for h in hits if os.path.dirname(h) == here]
                cand = same[0] if same else (hits[0] if len(hits) == 1 else None)
            if cand is None or rel(root, cand) == cand:          # not part of the project (PDK / xschem library)
                continue
            if any(part in SKIP_DIRS for part in rel(root, cand).split(os.sep)):
                continue
            if cand not in syms:
                syms.append(cand)
            child = os.path.splitext(cand)[0] + ".sch"
            if os.path.isfile(child):
                todo.append(child)
    return schs, syms


def apply_static(root, pt):
    schs, syms = reachable(root)
    fix_symbols(root, pt, syms, guess=False)
    esd_pair(root, pt, syms)
    for sch in schs:
        names = sorted(set(lab_of(m.group(6)) or "" for m in
                           (C_RE.match(x) for x in pt.get(sch).split("\n")) if m
                           and os.path.basename(m.group(1)) == "ipin.sym") - {""})
        ipin_order(root, pt, sch, names)


# ----------------------------------------------------------------------------- audit: only allowed differences
def norm_sym(text):
    """a pin line without its dir= value (added, replaced or removed makes no difference)"""
    text = re.sub(r"(?:(?<=\s)|(?<=\{))dir=(?:\"[^\"]*\"|[^\s}]*)", "", text)
    return re.sub(r" \}", "}", re.sub(r"\{ ", "{", re.sub(r"\s+", " ", text)))


def norm_sch(text):
    out = []
    for ln in text.split("\n"):
        m = C_RE.match(ln)
        if m and os.path.basename(m.group(1)) in PORT_SYMS:
            ln = "C {PORT} %s %s %s %s {%s}" % (m.group(2), m.group(3), m.group(4), m.group(5), m.group(6))
        out.append(ln)
    return sorted(out)


def audit(pt):
    """each changed file may differ from its original only in: dir= values of symbol pins, the kind of a port,
    the order of lines (+ the added noconn lines of xschem mode)"""
    bad = []
    for path, old in pt.snap.items():
        new = pt.cur[path]
        if path.endswith(".sym"):
            lo, ln = old.split("\n"), new.split("\n")
            ok = len(lo) == len(ln) and all(
                (a == b) or (PIN_RE.match(a) and PIN_RE.match(b) and norm_sym(a) == norm_sym(b)) for a, b in zip(lo, ln))
        else:
            a, b = norm_sch(old), norm_sch(new)
            added = [x for x in b if x not in a]
            ok = all(x.startswith("C {noconn.sym} ") for x in added)
            rest = list(b)
            for x in added:
                rest.remove(x)
            ok = ok and sorted(rest) == a and not [x for x in a if x not in b]
        if not ok:
            bad.append(path)
    return bad


# ----------------------------------------------------------------------------- xschem mode driver
def apply_all(root, pt, tools, names, dummies=True):
    fix_symbols(root, pt, [p for p in walk(root, ".sym") if os.path.basename(p) in names])
    chip = os.path.join(root, CHIP_REL)
    secs = tools.erc(chip)
    fix_pad_pin(root, pt, tools, secs)
    fix_port_order(root, pt, secs)
    if dummies:
        secs = tools.erc(chip)
        add_noconn(root, pt, tools, secs)


def count(secs):
    return sum(len(v) for v in secs.values())


def classify(m):
    if "missing all or name or dir" in m:
        return "pin without dir", m.split(",")[0].replace("Error: instance ", "")
    if m.startswith("Error: undriven node: "):
        return "undriven node", m[len("Error: undriven node: "):]
    if m.startswith("Warning: open net: "):
        return "open net", m[len("Warning: open net: "):]
    if m.startswith("Warning: shorted output node: "):
        return "shorted output node", m[len("Warning: shorted output node: "):]
    if m.startswith("Error: Symbol "):
        return "symbol vs schematic", m[len("Error: Symbol "):]
    return "other", m


def tally(root, secs):
    """multiset of messages; unnamed nets (#netNN) are compared by number of messages only"""
    c = collections.Counter()
    for sec, msgs in secs.items():
        for m in msgs:
            kind, name = classify(m)
            where = "" if kind == "symbol vs schematic" else rel(root, sec)   # these are printed after all sections
            c[(where, kind, "#net" if name.startswith("#net") else name)] += 1
    return c


def new_messages(root_a, secs_a, root_b, secs_b):
    """messages in secs_b that were not in secs_a"""
    ca, cb = tally(root_a, secs_a), tally(root_b, secs_b)
    return sorted("%s | %s | %s" % k for k, n in cb.items() if n > ca.get(k, 0))


def show(root, secs, title):
    print(title)
    n = 0
    for sec, msgs in secs.items():
        if not msgs:
            continue
        kinds = collections.OrderedDict()
        for m in msgs:
            n += 1
            kind, name = classify(m)
            kinds.setdefault(kind, [])
            if name not in kinds[kind]:
                kinds[kind].append(name)
        print("  " + rel(root, sec))
        for kind, names in kinds.items():
            shown = " ".join(names[:14]) + (" ... (+%d)" % (len(names) - 14) if len(names) > 14 else "")
            print("      %-20s %2d : %s" % (kind, len(names), shown))
    if n == 0:
        print("  (no messages)")


def diagnose(root, secs, tools):
    for sec, msgs in secs.items():
        nets = []
        for m in msgs:
            for pre in ("Error: undriven node: ", "Warning: open net: ", "Warning: shorted output node: "):
                if m.startswith(pre):
                    nets.append((pre.split(": ")[1].strip(), m[len(pre):]))
        if not nets or not os.path.isfile(sec):
            continue
        pins = tools.pins(sec)
        print("  " + rel(root, sec))
        for kind, nm in nets[:16]:
            net = nm[1:] if nm.startswith("#") else nm
            print("      %s '%s' carries:" % (kind, nm))
            hit = [p for p in pins if p["net"] == net]
            for p in hit:
                print("          %-10s pin %-8s  symbol-type %-10s dir=%s" % (p["inst"], p["pin"], p["type"], p["dir"]))
            if not hit:
                print("          (xschem numbers this unnamed net differently in its pin list)")
        weak = collections.defaultdict(list)
        for p in pins:
            if re.fullmatch(r"net\d+", p["net"]):
                weak[p["net"]].append(p)
        weak = {n: pl for n, pl in weak.items() if len(counted_pins(pl)) <= 1}
        if any(nm.startswith("#") for _, nm in nets) and weak:
            print("      unnamed nets with at most one counted pin:")
            for n, pl in sorted(weak.items()):
                print("          %-8s %s" % (n, ", ".join("%s.%s(%s,dir=%s)" % (p["inst"], p["pin"], p["type"], p["dir"]) for p in pl)))


def run_xschem_mode(root, a, tools):
    chip = os.path.join(root, CHIP_REL)
    print("1/4  reading the ERC dialog and the netlist of the current files ...")
    before_secs = tools.erc(chip)
    before_net = tools.netlist(chip)
    show(root, before_secs, "ERC dialog now (%d messages):" % count(before_secs))

    print("\n2/4  rehearsal on a throw-away copy ...")
    rehearsal = os.path.join(tools.tmp, "copy")

    def ignore(d, names):
        out = []
        for n in names:
            p = os.path.join(d, n)
            if os.path.isdir(p):
                if n in SKIP_DIRS or n.startswith("."):
                    out.append(n)
            elif not (n.endswith(".sch") or n.endswith(".sym") or n in ("xschemrc", ".xschemrc")):
                out.append(n)
        return out

    shutil.copytree(root, rehearsal, ignore=ignore)
    names = symbols_in_play(root, before_secs)
    pt_r = Patcher(rehearsal, "copy")
    if os.path.realpath(os.getcwd()) == os.path.realpath(root):
        tools.cwd = rehearsal            # a project xschemrc is then read from the copy, not from the original
    apply_all(rehearsal, pt_r, tools, names, not a.no_noconn)
    r_secs = tools.erc(os.path.join(rehearsal, CHIP_REL))
    r_net = tools.netlist(os.path.join(rehearsal, CHIP_REL))
    tools.cwd = None
    if not pt_r.log:
        print("  nothing to change - the dialog has no message that this script knows how to clear.")
        return
    for l in pt_r.log:
        print("  " + l.replace(rehearsal, root))
    if r_net != before_net:
        print("\nSTOP: the rehearsal changed the netlist. Your files were NOT touched.")
        import difflib
        for d in list(difflib.unified_diff(before_net, r_net, "before", "after", lineterm=""))[:40]:
            print("   " + d)
        sys.exit(1)
    print("  rehearsal netlist == current netlist (all non-comment lines): YES")
    extra = new_messages(root, before_secs, rehearsal, r_secs)
    if extra:
        print("\nSTOP: the rehearsal would create ERC messages that are not in your dialog now. "
              "Your files were NOT touched.")
        for e in extra[:30]:
            print("   " + e)
        print("Copy this block back to me.")
        sys.exit(1)
    print("  no ERC message that is not in the dialog now: YES")
    bad = audit(pt_r)
    if bad:
        print("\nSTOP: a changed file differs in more than the allowed way: %s. Your files were NOT touched."
              % ", ".join(rel(rehearsal, b) for b in bad))
        sys.exit(1)
    print("  audit (every changed file differs only in an allowed way): YES")
    print("  messages after the rehearsal: %d (now %d)" % (count(r_secs), count(before_secs)))
    if a.check:
        show(rehearsal, r_secs, "\nmessages that would remain:")
        print("\n--check: nothing was written.")
        return

    print("\n3/4  applying to your real files (originals saved in %s/...) ..." % BACKUP_REL)
    pt = Patcher(root, "real")
    try:
        apply_all(root, pt, tools, names, not a.no_noconn)
        after_secs = tools.erc(chip)
        after_net = tools.netlist(chip)
        problem = None
        if after_net != before_net:
            problem = "netlist differs after the change"
        elif new_messages(root, before_secs, root, after_secs):
            problem = "new ERC messages after the change:\n   " + "\n   ".join(
                new_messages(root, before_secs, root, after_secs)[:30])
        elif audit(pt):
            problem = "a changed file differs in more than the allowed way"
    except Exception as e:                      # nothing may stay half-done
        pt.rollback()
        print("STOP: %s\nALL FILES RESTORED." % e)
        sys.exit(1)
    if problem:
        pt.rollback()
        print("STOP: %s - ALL FILES RESTORED." % problem)
        sys.exit(1)

    print("\n4/4  result")
    print("  netlist == netlist before the change (all non-comment lines): YES")
    print("  files changed: %d" % len(pt.snap))
    for p in sorted(pt.snap):
        print("     " + rel(root, p))
    show(root, after_secs, "ERC dialog now (%d messages, were %d):" % (count(after_secs), count(before_secs)))
    if count(after_secs):
        print("\nThe messages above are not caused by pin directions, line order or dummy ends.")
        print("What is on those nets (copy this block back to me):")
        diagnose(root, after_secs, tools)
    print("\nNow close xschem completely and open MRTMOS_chip_final.sch again (xschem keeps old symbols "
          "in memory), then press Netlist.")


def run_static_mode(root, a, forced=False):
    schs, syms = reachable(root)
    print("1/3  reading the files below MRTMOS_chip_final.sch: %d schematics, %d project symbols" % (len(schs), len(syms)))
    plan = Patcher(root, "dry")
    apply_static(root, plan)
    for l in plan.log:
        print("  " + l)
    if not plan.snap:
        print("  nothing to change - no symbol pin without a valid dir, no pad-pin mismatch, no ipin behind its own label.")
        return
    bad = audit(plan)
    if bad:
        print("\nSTOP: a changed file would differ in more than the allowed way: %s. Nothing was written."
              % ", ".join(rel(root, b) for b in bad))
        sys.exit(1)
    print("  audit (every changed file differs only in an allowed way): YES")
    if a.check:
        print("\n--check: nothing was written.")
        return
    print("\n2/3  writing (originals saved in %s/...) ..." % BACKUP_REL)
    pt = Patcher(root, "real")
    try:
        apply_static(root, pt)
        if audit(pt):
            raise RuntimeError("audit failed")
    except Exception as e:
        pt.rollback()
        print("STOP: %s\nALL FILES RESTORED." % e)
        sys.exit(1)
    again = Patcher(root, "dry")
    apply_static(root, again)
    print("\n3/3  result")
    print("  files changed: %d" % len(pt.snap))
    for p in sorted(pt.snap):
        print("     " + rel(root, p))
    print("  second pass finds nothing left to change: %s" % ("YES" if not [l for l in again.log if not l.startswith("SKIPPED")] else "NO"))
    skipped = [l for l in plan.log if l.startswith("SKIPPED")]
    print("\n" + ("xschem was not used (--static)" if forced else "xschem could not be driven from here")
          + ", so the dialog itself was not re-read. These changes cannot alter a netlist "
          "(pin direction attributes, one port kind, line order).")
    if skipped:
        print("%d item(s) were left alone because the files do not say what is right (SKIPPED lines above) - "
              "copy those lines back to me." % len(skipped))
    print("Now close xschem completely, open MRTMOS_chip_final.sch again and press Netlist.")
    print("Dummy-resistor ends in RN_Gm2 / RN_Gm3 / RN_buffer are not touched in this mode (warnings only).")


def find_root(arg):
    if arg:
        return os.path.abspath(arg)
    d = os.getcwd()
    while True:
        if os.path.isfile(os.path.join(d, CHIP_REL)):
            return d
        parent = os.path.dirname(d)
        if parent == d:
            return DEFAULT_ROOT
        d = parent


def main():
    ap = argparse.ArgumentParser(description="Clear the xschem ERC dialog without changing any netlist.")
    ap.add_argument("root", nargs="?", default=None, help="project folder (default: found above the current folder, "
                    "or %s)" % DEFAULT_ROOT)
    ap.add_argument("--check", action="store_true", help="show what would change, do not touch the real files")
    ap.add_argument("--no-noconn", action="store_true", help="do not touch RN_gm2 / RN_gm3 / RN_buffer: their "
                    "open dummy-resistor ends then stay in the dialog as warnings")
    ap.add_argument("--static", action="store_true", help="do not start xschem at all")
    ap.add_argument("--rcfile", default=None, help="xschemrc to hand to xschem (only if xschem does not "
                    "find your PDK symbols when started from this folder)")
    a = ap.parse_args()
    global RCFILE
    RCFILE = os.path.abspath(a.rcfile) if a.rcfile else None
    root = find_root(a.root)
    if not os.path.isfile(os.path.join(root, CHIP_REL)):
        sys.exit("cannot find %s" % os.path.join(root, CHIP_REL))
    print("project: %s" % root)

    tools = Tools()
    try:
        mode = "static"
        if not a.static:
            try:
                how = tools.probe()
                mode = "xschem"
                print("xschem works here (%s)" % how)
            except XschemUnavailable as e:
                print("xschem could not be driven from Python here:\n%s\n" % e)
                print("-> working from the file contents instead (no xschem needed).\n")
        if mode == "xschem":
            try:
                run_xschem_mode(root, a, tools)
            except RuntimeError as e:
                print("\nxschem stopped answering: %s\n" % e)
                print("-> nothing was written so far; working from the file contents instead.\n")
                run_static_mode(root, a)
        else:
            run_static_mode(root, a, forced=a.static)
    finally:
        tools.cleanup()


if __name__ == "__main__":
    main()
