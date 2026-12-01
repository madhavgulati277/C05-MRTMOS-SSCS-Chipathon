#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
magic_prefix_all.py  -  one script that makes a Magic (gf180mcuD) repository "bulletproof"
=========================================================================================

The problem it removes: the same cell name (nfet_05v0_XXXXXX, nmoscap_6p0_SBPANC, ...) exists in
several folders with different contents.  Magic identifies a cell by NAME, so it quietly loads
one of them for everybody ("Duplicate cell", "__0" copies, wrong sizes, timestamp warnings).

What this script does, for EVERY block folder (MG_*, RN_*, TG_* ...):
  1. renames every cell  X -> <Folder>_X   (file name and cell name), for example
        RN_Gm2/nfet_05v0_UQRLYZ.mag               -> RN_Gm2/RN_Gm2_nfet_05v0_UQRLYZ.mag
        MG_decoder/nfet_05v0_ZZNR9W_MG_decoder.mag -> MG_decoder/MG_decoder_nfet_05v0_ZZNR9W.mag
     Names that already start with the folder name are kept (RN_Gm2_Layout, MG_decoder_Layout...).
     Cells that have a schematic/symbol with the same name in the same folder (MG_and_gate,
     cmos_switch ...) are kept too, because LVS matches them by name (use --prefix-schematic-cells
     to rename those as well).  A kept name must be unique in the whole repository, otherwise it
     is renamed anyway.
  2. rewrites every   use <cell> <instance> [<folder>]   line INSIDE the .mag files (the block
     files and the chip files) so that they use the new names.  Instance names are not touched.
  3. block files only point at cells of their own folder (no folder word at all).  A block that
     used a leaf cell from another folder gets its own copy of it (named <Folder>_<cell>).
     When one name could mean two different files the script decides by evidence (timestamp and
     box that the parent recorded) and shows its reasoning; if the evidence is not clear it stops
     and asks (--decide).
  4. chip files get an exact  ../<Block>  folder word for every block cell they instantiate.
  5. unreferenced  <cell>__N.mag  leftovers and stale .ext files are moved out of the repository.
  6. the result is checked (see "CHECKS"); if any check fails everything is rolled back.

Usage   (run it in the folder where you start Magic, e.g. MRTMOS_chip_final)
-----
    python3 magic_prefix_all.py MRTMOS_chip_final.mag             dry run: shows everything, changes nothing
    python3 magic_prefix_all.py MRTMOS_chip_final.mag --apply     does it   (CLOSE MAGIC FIRST)
    python3 magic_prefix_all.py MRTMOS_chip_final.mag --check     health check only (exit code 0 = fine)
    python3 magic_prefix_all.py --undo /path/to/_magic_prefix_<time>      puts every file back

Options
    --apply                   make the changes (default is a dry run)
    --check                   verify the repository as it is; changes nothing; exit code 1 if not clean
    --undo DIR                restore the files saved in DIR (refuses if files changed since, see --force)
    --blocks A,B,C            block folders to process (default: every top-level folder that holds .mag
                              files, except the chip folder, stray/, final/, librelane/, ip/ ...).
                              Leave it out unless you want a trial on one block: problems in the other
                              blocks are then not part of the checks.
    --decide BLOCK:CELL=WHERE choose by hand which copy a block uses.  WHERE is "local" (the copy in the
                              block folder) or the name of the folder the copy lives in.  Also works for a
                              use that Magic cannot reach at all when the same name exists in another folder.
                              For chip files use  chip:CELL=WHERE.  Repeatable.
    --prefer local|intended   tie-break when the evidence is silent (local = copy next to the parent,
                              intended = the copy the old folder word pointed at)
    --prefix-schematic-cells  also rename cells that have a same-named .sch/.sym
    --repo DIR                repository root (default: nearest folder above the chip file with
                              info.yaml or .git)
    --cwd DIR                 folder Magic is started in (default: current folder)
    --search DIR              extra folder Magic searches by cell name (repeatable)
    --outdir DIR              where backups/reports go (default: the folder that contains the repository,
                              so they cannot end up in a git commit)
    --ignore-running          do not refuse to --apply while a Magic process is running
    --force                   with --undo: restore even if files changed since the apply
    --quiet                   shorter listing

CHECKS (run after --apply and by --check)
    V1  every cell reachable from the chip is found by its exact folder word (no search-path guessing)
    V2  no cell name is loaded from two different files
    V3  every block file only uses cells from its own folder (or an explicit exact word)
    V4  every rewritten file differs from the original ONLY in the cell word / folder word of use lines
    V5  every planned file exists, every moved file is gone, all names follow the rule

Nothing is ever deleted: changed, renamed and moved files are copied to  <outdir>/_magic_prefix_<time>/backup
first, together with manifest.json (used by --undo).  A report (magic_prefix_all_report.txt) and the full
old-name -> new-name list (magic_prefix_all_map.csv) are written to <outdir> on every run.

Exit codes: 0 ok (also a dry run), 1 --check found problems, 2 bad usage, 3 needs your decision,
4 blocked (Magic running, undo would overwrite newer work ...), 5 a check failed after the change and
everything was rolled back (or writing failed and everything was put back).

What it does NOT do: it never edits .sch/.sym/.tcl/.py/.spice files (it lists the ones that still mention
an old name), it does not touch instance names, timestamps or geometry, and it cannot recreate a cell that
exists nowhere (for example a generated cap_mim_* whose file was never saved).  After --apply run  extract all
in Magic before LVS, because the old .ext files are stale.
"""
import argparse
import csv
import hashlib
import json
import os
import re
import shutil
import sys
import time
from collections import Counter, OrderedDict, defaultdict

VERSION = '1.0'
SKIP_DIRS = {'.git', 'librelane', 'final', 'cocotb', 'docs', 'examples', 'ip', 'scripts', 'src',
             'stray', '__pycache__', 'node_modules', '.venv', 'venv', 'sim_build'}
SKIP_PREFIX = ('_magic_fix_backup', '_magic_unused', '_magic_prefix')
USE_RE = re.compile(r'^use\s+(\S+)(?:\s+(\S+))?(?:\s+(\S+))?\s*$')
USE_SUB = re.compile(r'^(use\s+)(\S+)(\s+\S+)?(\s+\S+)?(\s*)$')
SUFFIX_RE = re.compile(r'^(.*)__(\d+)$')
TEXT_EXT = ('.tcl', '.py', '.sh', '.json', '.yaml', '.yml', '.md', '.cfg', '.txt', '.sch', '.sym', '.mk')
EXIT_OK, EXIT_PENDING, EXIT_USAGE, EXIT_DECIDE, EXIT_BLOCKED, EXIT_FAILED = 0, 1, 2, 3, 4, 5


class Fatal(Exception):
    def __init__(self, msg, code=EXIT_USAGE):
        Exception.__init__(self, msg)
        self.code = code


# --------------------------------------------------------------------------- parsing
class Use(object):
    __slots__ = ('idx', 'cell', 'inst', 'path', 'stamp', 'box', 'count')


class Mag(object):
    """One .mag file: header stamp, bounding box of its own geometry, and its use lines."""

    def __init__(self, fn):
        self.fn = os.path.abspath(fn)
        with open(fn, 'rb') as fh:
            self.raw = fh.read()
        self.lines = self.raw.decode('utf-8', 'surrogateescape').split('\n')
        self.tech, self.stamp, self.fixed, self._bb = None, None, None, None
        self.uses = []
        self._first = None
        self._parse()

    @property
    def name(self):
        return os.path.basename(self.fn)[:-4]

    @property
    def dir(self):
        return os.path.dirname(self.fn)

    @property
    def leaf(self):
        return not self.uses

    def bbox(self):
        return self.fixed or self._bb

    def _parse(self):
        L, n = self.lines, len(self.lines)
        body, sect, bb = False, None, None

        def grow(v):
            if bb is None:
                return list(v)
            return [min(bb[0], v[0]), min(bb[1], v[1]), max(bb[2], v[2]), max(bb[3], v[3])]

        for i in range(n):
            s = L[i].rstrip('\r')
            if s.startswith('use '):          # a use stanza is never inside a layer section
                body, sect = True, None
                m = USE_RE.match(s)
                if not m:
                    continue
                u = Use()
                u.idx, u.cell = i, m.group(1)
                u.inst, u.path = m.group(2) or '', m.group(3) or ''
                u.stamp, u.box, u.count = None, None, 1
                for j in range(i + 1, min(i + 6, n)):
                    t = L[j].rstrip('\r').split()
                    if not t:
                        break
                    try:
                        if t[0] == 'timestamp':
                            u.stamp = int(t[1])
                        elif t[0] == 'box':
                            u.box = tuple(int(x) for x in t[1:5])
                            break
                        elif t[0] == 'array' and len(t) >= 7:
                            u.count = (int(t[2]) - int(t[1]) + 1) * (int(t[5]) - int(t[4]) + 1)
                        elif t[0] not in ('transform', 'array'):
                            break
                    except (IndexError, ValueError):
                        break
                self.uses.append(u)
                continue
            if s.startswith('<<'):
                body = True
                t = s.strip('<> \t').split()
                sect = t[0] if t else None
                continue
            t = s.split()
            if not t:
                continue
            if not body:
                try:
                    if t[0] == 'tech':
                        self.tech = t[1]
                    elif t[0] == 'timestamp':
                        self.stamp = int(t[1])
                except (IndexError, ValueError):
                    pass
                continue
            try:
                if t[0] == 'rect' and len(t) >= 5 and sect not in (None, 'checkpaint', 'labels', 'properties', 'end'):
                    bb = grow([int(x) for x in t[1:5]])
                elif t[0] in ('rlabel', 'flabel') and len(t) >= 6:
                    bb = grow([int(x) for x in t[2:6]])
                elif t[0] == 'string' and len(t) >= 6 and t[1] == 'FIXED_BBOX':
                    self.fixed = tuple(int(x) for x in t[2:6])
            except ValueError:
                pass
        self._bb = tuple(bb) if bb else None

    def first_uses(self):
        """cell -> (first use, [all uses]); only the first use of a cell carries the folder word."""
        if self._first is None:
            d = OrderedDict()
            for u in self.uses:
                if u.cell in d:
                    d[u.cell][1].append(u)
                else:
                    d[u.cell] = (u, [u])
            self._first = d
        return self._first

    def digest(self):
        """Hash of the file ignoring timestamps and folder words."""
        h = hashlib.sha1()
        for ln in self.lines:
            s = ln.rstrip('\r').rstrip()
            if s.startswith('timestamp '):
                continue
            if s.startswith('use '):
                s = ' '.join(s.split()[:3])
            h.update(s.encode('utf-8', 'surrogateescape'))
            h.update(b'\n')
        return h.hexdigest()


def rewrite_use_line(line, cell=None, path=None):
    """Change the cell word and/or the folder word of one use line; path '' removes the word."""
    cr = '\r' if line.endswith('\r') else ''
    m = USE_SUB.match(line.rstrip('\r'))
    if not m:
        raise ValueError('cannot parse use line: %r' % line)
    g1, g2, g3, g4, g5 = m.groups()
    g2 = cell if cell is not None else g2
    if path is not None:
        g4 = (' ' + path) if path else ''
    return g1 + g2 + (g3 or '') + (g4 or '') + g5 + cr


def sha1_bytes(b):
    return hashlib.sha1(b).hexdigest()


def sha1_file(p):
    with open(p, 'rb') as fh:
        return sha1_bytes(fh.read())


# --------------------------------------------------------------------------- Magic's lookup rules
def resolve(mag, use, cwd, searchdirs):
    """Mimic Magic 8.3.636: the folder word is relative to the parent file's folder; if the file is
    not there Magic searches its path by cell NAME (cwd, then the search path)."""
    tok = use.path
    if tok.startswith('$') or '${' in tok:
        return None, 'var', [tok]
    if tok == '':
        base = mag.dir
    elif tok.startswith('/'):
        base = tok
    elif tok.startswith('~'):
        base = os.path.expanduser(tok)
    else:
        base = os.path.normpath(os.path.join(mag.dir, tok))
    cand = os.path.join(base, use.cell + '.mag')
    tried = [cand]
    if os.path.isfile(cand):
        return cand, 'exact', tried
    for d in [cwd] + list(searchdirs):
        c = os.path.join(d, use.cell + '.mag')
        tried.append(c)
        if os.path.isfile(c):
            return c, 'fallback', tried
    return None, 'missing', tried


def find_repo(chipfile):
    d = os.path.dirname(chipfile)
    cur = d
    while True:
        if os.path.exists(os.path.join(cur, 'info.yaml')) or os.path.isdir(os.path.join(cur, '.git')):
            return cur
        nxt = os.path.dirname(cur)
        if nxt == cur:
            return os.path.dirname(d)
        cur = nxt


def magic_pids():
    """Running Magic processes (Linux /proc); [] when it cannot tell."""
    out = []
    try:
        pids = [p for p in os.listdir('/proc') if p.isdigit()]
    except OSError:
        return out
    for p in pids:
        if int(p) == os.getpid():
            continue
        try:
            with open('/proc/%s/cmdline' % p, 'rb') as fh:
                argv = [a.decode('utf-8', 'replace') for a in fh.read().split(b'\0') if a]
        except OSError:
            continue
        if not argv:
            continue
        a0 = os.path.basename(argv[0])
        rest = [os.path.basename(a) for a in argv[1:4]]
        if a0 in ('magic', 'magicexec', 'magic.bin', 'tclmagic') or \
                (a0.startswith(('wish', 'tclsh')) and any(r in ('magic.tcl', 'magic') for r in rest)):
            out.append((int(p), ' '.join(argv)[:100]))
    return out


# --------------------------------------------------------------------------- context
class Ctx(object):
    """Repository facts: where the chip and the block folders are, cached parsed files."""

    def __init__(self, repo, cwd, search):
        self.repo = os.path.realpath(repo)
        self.cwd = os.path.realpath(cwd)
        self.search = [os.path.realpath(s) for s in search]
        self.chipdir = None
        self.blockdirs = {}              # realpath(dir) -> block name
        self._m, self._d = {}, {}

    def mag(self, path):
        rp = os.path.realpath(path)
        m = self._m.get(rp)
        if m is None:
            m = self._m[rp] = Mag(rp)
        return m

    def rel(self, path):
        try:
            return os.path.relpath(path, self.repo)
        except ValueError:
            return path

    def scope(self, path):
        rp = os.path.realpath(path)
        d = os.path.dirname(rp)
        if d in self.blockdirs:
            return 'block', self.blockdirs[d]
        if self.chipdir and (rp == self.chipdir or rp.startswith(self.chipdir + os.sep)):
            return 'chip', None
        if rp == self.repo or rp.startswith(self.repo + os.sep):
            return 'other', None
        return 'outside', None

    def deep(self, rp, stack=()):
        """Hash of a cell and everything below it (names of children included)."""
        d = self._d.get(rp)
        if d:
            return d
        if rp in stack:
            return 'cycle'
        m = self.mag(rp)
        h = hashlib.sha1(m.digest().encode())
        for cell, (u, allu) in m.first_uses().items():
            res, how, tried = resolve(m, u, self.cwd, self.search)
            h.update(cell.encode('utf-8', 'surrogateescape'))
            h.update((self.deep(os.path.realpath(res), stack + (rp,)) if res else how).encode())
        d = self._d[rp] = h.hexdigest()
        return d


# --------------------------------------------------------------------------- the model
class Cell(object):
    """One .mag file inside the scope of the script (a block file or a chip file)."""

    def __init__(self, ctx, path, scope, block):
        self.path = path
        self.mag = ctx.mag(path)
        self.scope, self.block = scope, block
        self.dir = os.path.dirname(path)
        self.name = self.mag.name
        self.fate, self.new, self.why = 'keep', self.name, ''
        self.src = None            # fate 'replace': the file whose content is stored under the new name
        self.map = {}              # old cell word -> (new cell word, new folder word or None = leave)
        self.nchanged = 0


class Ref(object):
    """The first use of one cell inside one file, and what Magic does with it today."""

    def __init__(self, F, u, allu):
        self.F, self.u, self.allu, self.cell = F, u, allu, u.cell
        self.kind = 'file'         # file | var | outside | missing
        self.how, self.tried, self.T = None, [], None
        self.cands = []            # [(realpath, tag)]  tag: exact | fallback | local | intended
        self.S = None              # the file this use is meant to reach (after the decision)
        self.new_cell, self.new_word = None, None


class Group(object):
    """All uses of one cell name that must end up at ONE file (per block, or per chip file)."""

    def __init__(self, key, block, cell):
        self.key, self.block, self.cell = key, block, cell
        self.refs, self.cands, self.uses = [], OrderedDict(), []

    def add(self, path, tag):
        tags = self.cands.setdefault(path, [])
        if tag not in tags:
            tags.append(tag)


class Decision(object):
    def __init__(self, g):
        self.g, self.chosen, self.method, self.scores = g, None, '', {}


class Vendor(object):
    def __init__(self, block, cell, src, new):
        self.block, self.cell, self.src, self.new = block, cell, src, new


class Plan(object):
    def __init__(self):
        self.blocks = OrderedDict()
        self.cells = OrderedDict()                 # realpath -> Cell
        self.byname = defaultdict(list)
        self.refs, self.groups, self.decisions, self.needs = [], OrderedDict(), [], []
        self.vendors = OrderedDict()               # (block, cell) -> Vendor
        self.writes, self.wkind, self.removes = OrderedDict(), {}, OrderedDict()
        self.taken, self.reverse = set(), {}
        self.warnings, self.unresolved, self.rows, self.text_hits = [], [], [], []
        self.missing, self.chip, self.srcof, self.referenced = set(), None, {}, set()

    @property
    def empty(self):
        return not self.writes and not self.removes

    @property
    def nmoved(self):
        """files that leave the repository (not counting the old names of renamed files)"""
        return sum(1 for p, why in self.removes.items() if p not in self.writes and not why.startswith('renamed'))


# --------------------------------------------------------------------------- discovery
def discover(ctx, chipfile, only):
    repo, chipdir = ctx.repo, os.path.dirname(chipfile)
    ctx.chipdir = chipdir
    top = os.path.relpath(chipdir, repo).split(os.sep)[0]
    blocks = OrderedDict()
    for nm in (only if only else sorted(os.listdir(repo))):
        d = os.path.join(repo, nm)
        bad = (not os.path.isdir(d) or nm.startswith('.') or nm in SKIP_DIRS or
               nm.startswith(SKIP_PREFIX) or nm == top)
        if bad:
            if only:
                raise Fatal('--blocks: "%s" is not a block folder of %s (missing, the chip folder, or '
                            'a folder this script never touches)' % (nm, repo))
            continue
        if any(f.endswith('.mag') for f in os.listdir(d)):
            blocks[nm] = os.path.realpath(d)
    if not blocks:
        raise Fatal('no block folders with .mag files found in %s' % repo)
    ctx.blockdirs = dict((d, nm) for nm, d in blocks.items())
    return blocks


def add_cell(ctx, P, path, scope, block):
    try:
        c = Cell(ctx, path, scope, block)
    except (OSError, ValueError) as e:
        P.warnings.append('cannot read %s (%s) - left alone' % (ctx.rel(path), e))
        return
    P.cells[path] = c
    P.byname[c.name].append(c)


def scan_cells(ctx, P):
    for nm, d in P.blocks.items():
        nested = 0
        for fn in sorted(os.listdir(d)):
            p = os.path.join(d, fn)
            if os.path.isdir(p) and not fn.startswith(SKIP_PREFIX):
                for dp, dns, fns in os.walk(p):
                    nested += sum(1 for f in fns if f.endswith('.mag'))
            elif fn.endswith('.mag') and os.path.isfile(p):
                if ' ' in fn or os.path.islink(p):
                    P.warnings.append('%s: file name with a space or a symlink - left alone' % ctx.rel(p))
                else:
                    add_cell(ctx, P, p, 'block', nm)
        if nested:
            P.warnings.append('%s: %d .mag file(s) in sub-folders are ignored (blocks must be flat)' % (nm, nested))
    for dp, dns, fns in os.walk(ctx.chipdir):
        dns[:] = sorted(x for x in dns if x not in SKIP_DIRS and not x.startswith(SKIP_PREFIX)
                        and os.path.join(dp, x) not in ctx.blockdirs)
        for fn in sorted(fns):
            p = os.path.join(dp, fn)
            if fn.endswith('.mag') and ' ' not in fn and not os.path.islink(p):
                add_cell(ctx, P, p, 'chip', None)


# --------------------------------------------------------------------------- references
def intended_path(ctx, F, u):
    """Where a stale folder word was meant to point: the Magic 8.3.636 writer stores sibling folders
    relative to the common ancestor, so try the word against each folder above the parent."""
    tok = u.path
    if not tok or tok.startswith(('/', '~', '$')):
        return None
    local = os.path.realpath(os.path.join(F.dir, u.cell + '.mag'))
    anc, d = [], F.dir
    while True:
        par = os.path.dirname(d)
        if par == d:
            break
        d = par
        anc.append(d)
        if d == ctx.repo:
            break
    anc.append(ctx.cwd)
    for a in anc:
        c = os.path.normpath(os.path.join(a, tok, u.cell + '.mag'))
        if os.path.isfile(c) and os.path.realpath(c) != local:
            return os.path.realpath(c)
    return None


def make_ref(ctx, F, u, allu):
    r = Ref(F, u, allu)
    res, how, tried = resolve(F.mag, u, ctx.cwd, ctx.search)
    r.how, r.tried = how, tried

    def add(p, tag):
        p = os.path.realpath(p)
        if p not in [x[0] for x in r.cands]:
            r.cands.append((p, tag))

    if how == 'var':
        r.kind = 'var'
        return r
    if res is not None:
        r.T = os.path.realpath(res)
        if ctx.scope(r.T)[0] == 'outside':
            r.kind = 'outside'
            return r
        add(r.T, how)
    if how != 'exact':                       # the folder word is broken: look for what was meant
        loc = os.path.join(F.dir, u.cell + '.mag')
        if os.path.isfile(loc):
            add(loc, 'local')
        it = intended_path(ctx, F, u)
        if it:
            add(it, 'intended')
    if not r.cands:
        r.kind = 'missing'
    return r


# --------------------------------------------------------------------------- naming rules
def is_prefixed(B, X):
    return X == B or X.lower().startswith(B.lower() + '_')


def core_of(B, X):
    suf = '_' + B
    return X[:-len(suf)] if X.endswith(suf) and len(X) > len(suf) else X


def name_candidates(B, X):
    core, seen = core_of(B, X), []
    for c in (B + '_' + core, B + '_' + X):
        if c not in seen:
            seen.append(c)
            yield c
    k = 2
    while True:
        yield '%s_%s_%d' % (B, core, k)
        k += 1


def alloc(P, B, X):
    for cand in name_candidates(B, X):
        if cand not in P.taken:
            P.taken.add(cand)
            return cand


def classify(ctx, P, args):
    referenced = set()
    for r in P.refs:
        for p, tag in r.cands:
            referenced.add(p)
    for c in P.cells.values():
        if c.scope != 'block':
            continue
        mm = SUFFIX_RE.match(c.name)
        if mm and c.path not in referenced:
            c.fate, c.why = 'quarantine', 'leftover copy "%s" that no file uses (Magic made it for a duplicate)' % c.name
    blockcells = [c for c in P.cells.values() if c.scope == 'block' and c.fate != 'quarantine']
    for c in blockcells:
        if is_prefixed(c.block, c.name):
            c.fate, c.why = 'keep', 'already starts with the folder name'
        elif (not args.prefix_schematic_cells and
              any(os.path.exists(os.path.join(c.dir, c.name + e)) for e in ('.sch', '.sym'))):
            c.fate, c.why = 'keep', 'has a schematic/symbol of the same name (LVS matches by name)'
        else:
            c.fate = 'rename'
    count = Counter(c.name for c in P.cells.values() if c.scope == 'chip')
    count.update(c.name for c in blockcells if c.fate == 'keep')
    for c in blockcells:
        if c.fate == 'keep' and count[c.name] > 1:
            if c.why.startswith('has a schematic'):
                c.fate, c.why = 'rename', 'same name exists elsewhere'
            else:
                P.warnings.append('name "%s" is used by several kept cells - rename one by hand' % c.name)
    P.taken = set(c.name for c in P.cells.values())
    for c in sorted((c for c in blockcells if c.fate == 'rename'), key=lambda x: (x.block, x.name)):
        c.new = alloc(P, c.block, c.name)
        P.reverse[c.new] = c.name
    P.referenced = referenced


# --------------------------------------------------------------------------- decisions
def evidence(ctx, p, uses):
    """How well does file p fit what the parents recorded about it (timestamp 2, box 1 per use)?"""
    K = ctx.mag(p)
    bb = K.bbox() if K.leaf else None
    s = 0
    for u in uses:
        if u.stamp and K.stamp is not None and u.stamp == K.stamp:
            s += 2
        if u.box and tuple(u.box) != (0, 0, 1, 1) and bb is not None and tuple(u.box) == tuple(bb):
            s += 1
    return s


def pick_where(ctx, P, g, where):
    localdir = ctx.blockdirs_rev[g.block] if g.block else os.path.dirname(g.refs[0].F.path)
    pool = list(g.cands) + [c.path for c in P.byname.get(g.cell, []) if c.path not in g.cands]
    hits = []
    for p in pool:
        d = os.path.dirname(p)
        if (where == 'local' and d == localdir) or os.path.basename(d) == where or ctx.rel(d) == where.rstrip('/'):
            hits.append(p)
    return hits[0] if len(hits) == 1 else None


def decide(ctx, P, g, args):
    d = Decision(g)
    paths = list(g.cands)
    d.scores = dict((p, evidence(ctx, p, g.uses)) for p in paths)
    forced = args.decide.get((g.block or 'chip', g.cell))
    if forced:
        args.used_decide.add((g.block or 'chip', g.cell))
        pick = pick_where(ctx, P, g, forced)
        if not pick:
            raise Fatal('--decide %s:%s=%s matches none of: %s' % (
                g.block or 'chip', g.cell, forced, ', '.join(ctx.rel(p) for p in paths)))
        d.chosen, d.method = pick, 'chosen by you (--decide)'
        return d
    if len(paths) == 1:
        d.chosen, d.method = paths[0], 'only candidate'
        return d
    if len(set(ctx.deep(p) for p in paths)) == 1:
        inside = [p for p in paths if ctx.scope(p) == ('block', g.block)]
        d.chosen, d.method = (inside or paths)[0], 'all copies are identical'
        return d
    best = max(d.scores.values())
    win = [p for p in paths if d.scores[p] == best]
    if best > 0 and len(win) == 1:
        d.chosen, d.method = win[0], 'evidence: timestamp/box recorded by the parent match this copy'
        return d
    if args.prefer:
        w = [p for p in paths if args.prefer in g.cands[p]]
        if len(w) == 1:
            d.chosen, d.method = w[0], 'tie-break --prefer ' + args.prefer
    return d


def group_key(F, cell):
    return ('B', F.block, cell) if F.scope == 'block' else ('C', F.path, cell)


def word_for(r, tdir):
    """Folder word for use r when its target will live in folder tdir (None = keep the old text)."""
    if tdir == r.F.dir:
        return ''
    if r.how == 'exact' and r.T and os.path.dirname(r.T) == tdir and r.u.path:
        return None
    return os.path.relpath(tdir, r.F.dir).replace(os.sep, '/')


def vendor_slot(ctx, P, g, S):
    """Block g.block needs the contents of leaf file S (from another folder) under its own prefix."""
    B, c = g.block, g.cell
    loc = [x for x in P.byname.get(c, []) if x.scope == 'block' and x.block == B]
    if loc:
        L = loc[0]
        L.fate, L.src = 'replace', S
        L.why = 'contents replaced by the copy from %s (see DECISIONS)' % ctx.rel(os.path.dirname(S))
        if L.new != L.name:
            P.reverse[L.new] = L.name
        return L.new
    v = P.vendors.get((B, c))
    if v is None:
        v = P.vendors[(B, c)] = Vendor(B, c, S, alloc(P, B, c))
        P.reverse[v.new] = c
    return v.new


def resolve_groups(ctx, P, args):
    ctx.blockdirs_rev = dict((nm, d) for d, nm in ctx.blockdirs.items())
    args.used_decide = set()
    for r in P.refs:
        if r.kind == 'missing' and (r.F.block or 'chip', r.cell) in args.decide:
            tmp = Group(None, r.F.block, r.cell)
            tmp.refs = [r]
            pick = pick_where(ctx, P, tmp, args.decide[(r.F.block or 'chip', r.cell)])
            if pick:                          # the user says which file this use was meant to reach
                r.cands, r.kind = [(pick, 'chosen')], 'file'
        if r.kind == 'missing':
            P.unresolved.append(r)
            P.missing.add(r.cell)
        if r.kind != 'file':
            continue
        k = group_key(r.F, r.cell)
        g = P.groups.get(k)
        if g is None:
            g = P.groups[k] = Group(k, r.F.block, r.cell)
        g.refs.append(r)
        for p, tag in r.cands:
            g.add(p, tag)
        g.uses.extend(r.allu)
    for k, g in P.groups.items():
        d = decide(ctx, P, g, args)
        if d.chosen is None:
            P.needs.append(d)
            continue
        if len(g.cands) > 1 or d.method.startswith('chosen'):
            P.decisions.append(d)
        S = d.chosen
        scS, bS = ctx.scope(S)
        slot_dir = None
        if g.block is not None:
            if scS == 'block' and bS == g.block:
                newcell = P.cells[S].new if S in P.cells else g.cell
                slot_dir = ctx.blockdirs_rev[g.block]
            elif ctx.mag(S).leaf:
                newcell, slot_dir = vendor_slot(ctx, P, g, S), ctx.blockdirs_rev[g.block]
            else:
                newcell = P.cells[S].new if S in P.cells else g.cell
        else:
            newcell = P.cells[S].new if S in P.cells else g.cell
        for r in g.refs:
            r.S, r.new_cell = S, newcell
            r.new_word = word_for(r, slot_dir or os.path.dirname(S))
            r.F.map[r.cell] = (r.new_cell, r.new_word)
    for key in args.decide:
        if key not in args.used_decide:
            P.warnings.append('--decide %s:%s=%s was not needed (no such group)' % (key[0], key[1], args.decide[key]))


# --------------------------------------------------------------------------- the plan
def render(F):
    """The new text of file F: only cell words / folder words of use lines change."""
    lines = list(F.mag.lines)
    first = F.mag.first_uses()
    for u in F.mag.uses:
        cell, word = F.map.get(u.cell, (u.cell, None))
        w = word if (first[u.cell][0] is u or u.path) else None
        nl = rewrite_use_line(lines[u.idx], cell if cell != u.cell else None, w)
        if nl != lines[u.idx]:
            lines[u.idx] = nl
            F.nchanged += 1
    return '\n'.join(lines).encode('utf-8', 'surrogateescape')


def finalize(ctx, P):
    for F in P.cells.values():
        if F.fate == 'quarantine':
            P.removes[F.path] = F.why
            P.rows.append((F.block, F.name, '', 'quarantine', F.why))
            continue
        newpath = os.path.join(F.dir, F.new + '.mag')
        data = ctx.mag(F.src).raw if F.fate == 'replace' else render(F)
        if F.scope == 'block':
            act = 'replace' if F.fate == 'replace' else ('rename' if F.new != F.name else 'keep')
            P.rows.append((F.block, F.name, F.new, act, F.why))
        if newpath == F.path and data == F.mag.raw:
            continue
        P.writes[newpath] = data
        P.srcof[newpath] = F
        P.wkind[newpath] = 'replace' if F.fate == 'replace' else ('rename' if newpath != F.path else 'rewrite')
        if newpath != F.path:
            P.removes[F.path] = 'renamed to %s' % os.path.basename(newpath)
    for (B, c), v in P.vendors.items():
        path = os.path.join(ctx.blockdirs_rev[B], v.new + '.mag')
        P.writes[path] = ctx.mag(v.src).raw
        P.wkind[path] = 'vendor'
        P.rows.append((B, c, v.new, 'copy-in', 'copy of %s' % ctx.rel(v.src)))
    for nm, d in P.blocks.items():            # stale .ext files: Magic rewrites them with  extract all
        for fn in sorted(os.listdir(d)):
            if not fn.endswith('.ext'):
                continue
            p = os.path.join(d, fn)
            C = P.cells.get(os.path.join(d, fn[:-4] + '.mag'))
            if C is None:
                P.removes[p] = 'orphan .ext (no .mag of that name)'
            elif C.fate in ('quarantine', 'replace') or C.new != C.name or C.nchanged:
                P.removes[p] = 'stale .ext (cell renamed or its use lines changed)'


def scan_text(ctx, P):
    """Report (never change) scripts/schematics that still mention a renamed cell by its old name."""
    ren = dict((c.name, c.new) for c in P.cells.values() if c.scope == 'block' and c.new != c.name and c.fate != 'quarantine')
    names = sorted((n for n in ren if len(n) >= 8), key=len, reverse=True)
    if not names:
        return
    rx = re.compile(r'(?<![A-Za-z0-9_])(' + '|'.join(re.escape(n) for n in names) + r')(?![A-Za-z0-9_])')
    for dp, dns, fns in os.walk(ctx.repo):
        dns[:] = sorted(d for d in dns if d not in SKIP_DIRS and not d.startswith(SKIP_PREFIX))
        for fn in sorted(fns):
            if not (fn.endswith(TEXT_EXT) or fn == 'Makefile') or fn in ('magic_prefix_all.py', 'magic_cell_doctor.py'):
                continue
            p = os.path.join(dp, fn)
            try:
                if os.path.getsize(p) > 3000000:
                    continue
                with open(p, 'r', errors='replace') as fh:
                    for ln, line in enumerate(fh, 1):
                        m = rx.search(line)
                        if m:
                            P.text_hits.append((ctx.rel(p), ln, m.group(1), ren[m.group(1)]))
            except OSError:
                pass


def make_plan(ctx, chipfile, args):
    P = Plan()
    P.blocks = discover(ctx, chipfile, args.blocks)
    scan_cells(ctx, P)
    P.chip = os.path.realpath(chipfile)
    if P.chip not in P.cells:
        raise Fatal('the chip file %s was not read (it must be a .mag file inside the repository)' % chipfile)
    for F in P.cells.values():
        for cell, (u, allu) in F.mag.first_uses().items():
            P.refs.append(make_ref(ctx, F, u, allu))
    classify(ctx, P, args)
    resolve_groups(ctx, P, args)
    finalize(ctx, P)
    scan_text(ctx, P)
    return P


# --------------------------------------------------------------------------- health checks V1-V3, V5
def health(ctx, chip, args, baseline=None):
    """Walk the chip hierarchy the way Magic does, and look at every block file.  Returns a dict of
    problem lists (empty lists = clean).  baseline: cell names already missing before (not new)."""
    H = dict(fallback=[], missing=[], dups=[], leafout=[], bfall=[], naming=[], basedup=[], cells=0)
    chip = os.path.realpath(chip)
    seen, q, names = set(), [chip], defaultdict(set)
    names[os.path.basename(chip)[:-4]].add(chip)
    miss = set()

    def note_missing(m, cell):
        key = (ctx.rel(m.fn), cell)
        if key not in miss and (baseline is None or cell not in baseline):
            miss.add(key)
            H['missing'].append(key)

    while q:
        rp = q.pop(0)
        if rp in seen:
            continue
        seen.add(rp)
        m = ctx.mag(rp)
        for cell, (u, allu) in m.first_uses().items():
            res, how, tried = resolve(m, u, ctx.cwd, ctx.search)
            if how == 'var':
                continue
            if res is None:
                note_missing(m, cell)
                continue
            t = os.path.realpath(res)
            if how == 'fallback':
                H['fallback'].append((ctx.rel(m.fn), cell, ctx.rel(t)))
            names[cell].add(t)
            q.append(t)
    H['cells'] = len(seen)
    H['dups'] = [(n, sorted(ctx.rel(p) for p in ps)) for n, ps in sorted(names.items()) if len(ps) > 1]
    allnames = defaultdict(list)
    for d, nm in sorted(ctx.blockdirs.items(), key=lambda x: x[1]):
        for fn in sorted(os.listdir(d)):
            p = os.path.join(d, fn)
            if not fn.endswith('.mag') or ' ' in fn or os.path.islink(p) or not os.path.isfile(p):
                continue
            m = ctx.mag(p)
            allnames[m.name].append(('block', p))
            for cell, (u, allu) in m.first_uses().items():
                res, how, tried = resolve(m, u, ctx.cwd, ctx.search)
                if how == 'var':
                    continue
                if res is None:
                    note_missing(m, cell)
                    continue
                t = os.path.realpath(res)
                if how == 'fallback':
                    H['bfall'].append((ctx.rel(m.fn), cell, ctx.rel(t)))
                elif os.path.dirname(t) != d and ctx.scope(t)[0] != 'outside' and ctx.mag(t).leaf:
                    H['leafout'].append((ctx.rel(m.fn), cell, ctx.rel(t)))
    for dp, dns, fns in os.walk(ctx.chipdir):
        dns[:] = [x for x in dns if x not in SKIP_DIRS and not x.startswith(SKIP_PREFIX)
                  and os.path.join(dp, x) not in ctx.blockdirs]
        for fn in fns:
            if fn.endswith('.mag'):
                allnames[fn[:-4]].append(('chip', os.path.join(dp, fn)))
    for n, lst in sorted(allnames.items()):
        if len(lst) > 1 and any(k == 'block' for k, p in lst):
            H['basedup'].append((n, sorted(ctx.rel(p) for k, p in lst)))
    for d, nm in sorted(ctx.blockdirs.items(), key=lambda x: x[1]):
        for fn in sorted(os.listdir(d)):
            if not fn.endswith('.mag') or ' ' in fn or os.path.islink(os.path.join(d, fn)):
                continue
            n = fn[:-4]
            if is_prefixed(nm, n):
                continue
            linked = any(os.path.exists(os.path.join(d, n + e)) for e in ('.sch', '.sym'))
            if linked and not args.prefix_schematic_cells and len(allnames[n]) == 1:
                continue
            if SUFFIX_RE.match(n):
                continue                        # a leftover copy, reported elsewhere
            H['naming'].append('%s/%s' % (nm, n))
    return H


def problems(H):
    return sum(len(H[k]) for k in ('fallback', 'missing', 'dups', 'leafout', 'bfall', 'basedup', 'naming'))


def lines_equiv(old, new, back):
    """None when the two files differ only in the cell word / folder word of use lines."""
    if len(old) != len(new):
        return 'line count %d -> %d' % (len(old), len(new))
    for i, (a, b) in enumerate(zip(old, new)):
        if a == b:
            continue
        if not (a.startswith('use ') and b.startswith('use ')):
            return 'line %d changed: %r' % (i + 1, a[:60])
        ma, mb = USE_RE.match(a.rstrip('\r')), USE_RE.match(b.rstrip('\r'))
        if not ma or not mb or a.endswith('\r') != b.endswith('\r'):
            return 'use line %d is damaged' % (i + 1)
        if back.get(mb.group(1), mb.group(1)) != ma.group(1) or (ma.group(2) or '') != (mb.group(2) or ''):
            return 'use line %d: %r became %r' % (i + 1, a.strip(), b.strip())
    return None


def verify_apply(ctx, P, args, H0=None):
    """V1-V5 on the files as they are on disk now.  Returns ([(id, title, ok, [details])], H).
    Full run: the repository must be clean (except cells that exist nowhere).  Run limited with
    --blocks: problems that existed before and lie outside the chosen blocks are not held against it."""
    strict = not args.blocks or H0 is None
    ctx2 = Ctx(ctx.repo, ctx.cwd, ctx.search)
    discover(ctx2, P.chip, args.blocks)
    H = health(ctx2, P.chip, args, baseline=P.missing if strict else set(c for f, c in H0['missing']))
    if not strict:
        for key in ('fallback', 'bfall', 'missing', 'dups', 'leafout', 'basedup'):
            kf = (lambda x: x[0]) if key in ('dups', 'basedup') else repr
            old = set(kf(x) for x in H0[key])
            H[key] = [x for x in H[key] if kf(x) not in old]
        H['naming'] = [n for n in H['naming'] if n.split('/')[0] in args.blocks]
    res = []
    d1 = ['%s: "%s" is found only through the search path / by name (-> %s)' % x for x in H['fallback'] + H['bfall']]
    d1 += ['%s: "%s" cannot be found (it was found before!)' % x for x in H['missing']]
    res.append(('V1', 'every cell is found by its exact folder word', not d1, d1))
    d2 = ['"%s" would be loaded from: %s' % (n, ', '.join(ps)) for n, ps in H['dups']]
    d2 += ['file name "%s" exists %d times: %s' % (n, len(ps), ', '.join(ps)) for n, ps in H['basedup']]
    res.append(('V2', 'no cell name belongs to two different files', not d2, d2))
    d3 = ['%s: leaf cell "%s" comes from outside the block (%s)' % x for x in H['leafout']]
    res.append(('V3', 'block files only use cells of their own folder', not d3, d3))
    d4 = []
    for path, kind in P.wkind.items():
        try:
            with open(path, 'rb') as fh:
                got = fh.read()
        except OSError:
            d4.append('%s was not written' % ctx.rel(path))
            continue
        if got != P.writes[path]:
            d4.append('%s differs from what was planned' % ctx.rel(path))
        elif kind in ('rewrite', 'rename'):
            F = P.srcof[path]
            bad = lines_equiv(F.mag.lines, got.decode('utf-8', 'surrogateescape').split('\n'), P.reverse)
            if bad:
                d4.append('%s: %s' % (ctx.rel(path), bad))
    res.append(('V4', 'rewritten files differ only in cell/folder words of use lines', not d4, d4))
    d5 = ['%s is still there' % ctx.rel(p) for p in P.removes if os.path.exists(p) and p not in P.writes]
    d5 += ['name "%s" does not follow the rule' % n for n in H['naming']]
    res.append(('V5', 'moved files are gone, every name follows the rule', not d5, d5))
    return res, H


# --------------------------------------------------------------------------- the report
TAGTXT = {'exact': 'found by its folder word', 'fallback': 'found by name search only',
          'local': 'copy next to the parent', 'intended': 'the old folder word pointed here'}


def plural(n, w):
    return '%d %s%s' % (n, w, '' if n == 1 else 's')


def build_report(ctx, P, args, mode, H0, quiet=False):
    L = []
    R = L.append

    def head(t):
        R('')
        R('=' * 78)
        R(t)
        R('=' * 78)

    R('magic_prefix_all %s    mode: %s' % (VERSION, mode))
    R('repository : %s' % ctx.repo)
    R('chip file  : %s' % ctx.rel(P.chip))
    R('blocks (%d) : %s' % (len(P.blocks), ', '.join(P.blocks)))
    nb = sum(1 for c in P.cells.values() if c.scope == 'block')
    R('read       : %d block files, %d chip files, %d use references' % (nb, len(P.cells) - nb, len(P.refs)))

    head('0. STATE TODAY')
    R('cells reachable from the chip                    : %d' % H0['cells'])
    R('references found only by name search / stale word: %d' % (len(H0['fallback']) + len(H0['bfall'])))
    R('cells Magic cannot find at all                   : %d' % len(H0['missing']))
    R('cell names that would load from two files        : %d' % len(H0['dups']))
    R('leaf cells a block takes from another folder     : %d' % len(H0['leafout']))
    R('file names that exist in more than one folder    : %d' % len(H0['basedup']))
    R('names that do not follow the prefix rule         : %d' % len(H0['naming']))

    per = OrderedDict((b, Counter()) for b in P.blocks)
    for B, old, new, act, why in P.rows:
        if B in per:
            per[B][act] += 1
    moved = Counter()
    for p, why in P.removes.items():
        sc, b = ctx.scope(p)
        if b in per and not why.startswith(('renamed', 'leftover')):
            moved[b] += 1
    head('1. NAMES   (every cell gets its folder name in front)')
    R('%-20s %6s %8s %6s %10s %10s' % ('folder', 'cells', 'renamed', 'kept', 'copied-in', 'moved-out'))
    for b, c in per.items():
        R('%-20s %6d %8d %6d %10d %10d' % (b, c['rename'] + c['keep'] + c['replace'] + c['quarantine'], c['rename'],
                                            c['keep'], c['copy-in'] + c['replace'], moved[b] + c['quarantine']))
    shown = defaultdict(int)
    ex = []
    for B, old, new, act, why in P.rows:
        if act == 'rename' and shown[B] < 2:
            shown[B] += 1
            ex.append('   %s  ->  %s' % (('%s/%s' % (B, old)).ljust(58), new))
    if ex and not quiet:
        R('examples:')
        L.extend(ex[:16])
    names = [r[2] for r in P.rows if r[2]]
    long_ = [n for n in names if len(n) > 32]
    if long_:
        R('%d of the cell names are longer than 32 characters (longest %d). That only matters if the cifoutput style of '
          'the tech file has the option "string-limit"; Magic then shortens GDS names to 32 characters.'
          % (len(long_), max(len(n) for n in long_)))
    R('complete list: %s' % (args.map_path if args.map_path else '(written with --apply)'))

    nuse = sum(F.nchanged for F in P.cells.values())
    nfil = sum(1 for F in P.cells.values() if F.nchanged)
    head('2. USE LINES INSIDE THE .mag FILES')
    R('%s change in %s' % (plural(nuse, 'use line'), plural(nfil, 'file')))
    for F in P.cells.values():
        if F.scope == 'chip' and F.nchanged:
            R('   chip file %s: %s' % (ctx.rel(F.path), plural(F.nchanged, 'use line')))
    wf = [r for r in P.refs if r.kind == 'file' and r.new_word is not None and r.new_word != r.u.path]
    R('folder words repaired / removed: %d' % len(wf))
    for r in wf[:(8 if quiet else 40)]:
        R('   %s : %s   "%s" -> %s' % (ctx.rel(r.F.path), r.cell, r.u.path,
                                        ('"%s"' % r.new_word) if r.new_word else 'no word (the cell is in the same folder)'))
    if len(wf) > (8 if quiet else 40):
        R('   ... and %d more' % (len(wf) - (8 if quiet else 40)))

    head('3. DECISIONS   (one cell name that could mean different files)')
    if not P.decisions:
        R('none')
    for i, d in enumerate(P.decisions, 1):
        g = d.g
        R('[%d] %s : %s   (%s)' % (i, g.block or 'chip', g.cell, plural(len(g.uses), 'use')))
        for p in g.cands:
            R('     %s %-46s evidence %d  (%s)' % ('*' if p == d.chosen else ' ', ctx.rel(p), d.scores[p],
                                                  ', '.join(TAGTXT.get(t, t) for t in g.cands[p])))
        R('     -> %s' % d.method)
        for x in P.cells.values():
            if x.fate == 'replace' and x.block == g.block and x.name == g.cell:
                R('     -> stored as %s/%s.mag ; the old file of the block goes to the backup folder' % (g.block, x.new))
        for (B, c), v in P.vendors.items():
            if B == g.block and c == g.cell:
                R('     -> copied into the block as %s/%s.mag' % (B, v.new))

    head('4. MOVED OUT OF THE REPOSITORY   (copies stay in the backup folder; nothing is deleted)')
    cnt = Counter('leftover' if why.startswith('leftover') else why.split(' (')[0]
                  for p, why in P.removes.items() if not why.startswith('renamed'))
    left = [ctx.rel(p) for p, why in P.removes.items() if why.startswith('leftover')]
    if not cnt:
        R('none')
    for k, v in cnt.items():
        R('   %4d  %s' % (v, 'leftover <cell>__N.mag copies that nobody uses' if k == 'leftover' else k))
    for x in left[:12]:
        R('          %s' % x)
    R('   (stale .ext files are made again by  extract all  in Magic)')

    head('5. NOT FIXABLE BY THIS SCRIPT')
    bycell = OrderedDict()
    for r in P.unresolved:
        bycell.setdefault(r.cell, []).append(r)
    if not bycell:
        R('none')
    for cell, rs in bycell.items():
        n = sum(len(x.allu) for x in rs)
        same = sorted(set(ctx.rel(c.path) for c in P.byname.get(cell, [])))
        R('"%s": %s in %s - %s' % (
            cell, plural(n, 'use'), ', '.join(sorted(set(ctx.rel(x.F.path) for x in rs))),
            ('Magic cannot reach it, but a file with this name exists in: %s\n     if one of them is the right one, run again with  --decide %s:%s=<folder name>' % (
                ', '.join(same), rs[0].F.block or 'chip', cell)) if same else
            'no file with this name exists anywhere in the repository'))
        R('     Magic looks for %s' % ctx.rel(rs[0].tried[0]))
        st = [x.u for x in rs if x.u.stamp == 0]
        if st:
            R('     the parent recorded timestamp 0 and an empty box: the file was never saved. Rebuild the cell in Magic and')
            R('     save it as %s' % ctx.rel(rs[0].tried[0]))
    for r in P.refs:
        if r.kind == 'outside':
            R('outside the repository (left alone): "%s" in %s -> %s' % (r.cell, ctx.rel(r.F.path), r.T))
    for w in P.warnings:
        R('warning: %s' % w)

    head('6. TEXT FILES THAT STILL MENTION AN OLD NAME   (informational - this script never edits them)')
    if not P.text_hits:
        R('none')
    for f, ln, old, new in P.text_hits[:(5 if quiet else 25)]:
        R('   %s:%d   %s  ->  %s' % (f, ln, old, new))
    if len(P.text_hits) > (5 if quiet else 25):
        R('   ... and %d more (all of them are in the report file)' % (len(P.text_hits) - (5 if quiet else 25)))

    if P.needs:
        head('7. NEEDS YOUR DECISION   (nothing is changed until you answer)')
        for d in P.needs:
            g = d.g
            R('%s : %s   (%s)' % (g.block or 'chip', g.cell, plural(len(g.uses), 'use')))
            opts = []
            for p in g.cands:
                dd = os.path.dirname(p)
                loc = (dd == ctx.blockdirs_rev.get(g.block)) if g.block else (dd == os.path.dirname(g.refs[0].F.path))
                w = 'local' if loc else os.path.basename(dd)
                opts.append(w)
                R('     %-46s evidence %d  (%s)' % (ctx.rel(p), d.scores[p], ', '.join(TAGTXT.get(t, t) for t in g.cands[p])))
            R('     choose one:  %s' % '   or   '.join('--decide %s:%s=%s' % (g.block or 'chip', g.cell, w) for w in opts))
    return L


def save_map(P, path):
    with open(path, 'w', newline='') as fh:
        w = csv.writer(fh)
        w.writerow(['folder', 'old_name', 'new_name', 'action', 'note'])
        for row in P.rows:
            w.writerow(row)


# --------------------------------------------------------------------------- apply / rollback / undo
def write_atomic(path, data, like=None):
    d = os.path.dirname(path)
    if not os.path.isdir(d):
        os.makedirs(d)
    tmp = path + '.tmp_prefix_%d' % os.getpid()
    try:
        with open(tmp, 'wb') as fh:
            fh.write(data)
            fh.flush()
            try:
                os.fsync(fh.fileno())
            except OSError:
                pass
        if like and os.path.exists(like):
            try:
                shutil.copymode(like, tmp)
            except OSError:
                pass
        os.replace(tmp, path)
    finally:
        if os.path.exists(tmp):
            os.remove(tmp)


def save_manifest(work, mf):
    tmp = os.path.join(work, 'manifest.json.tmp')
    with open(tmp, 'w') as fh:
        json.dump(mf, fh, indent=1, sort_keys=True)
    os.replace(tmp, os.path.join(work, 'manifest.json'))


def restore(work, force=False):
    """Put every file back from <work>/backup.  Files the script created are moved to undo_removed/."""
    mpath = os.path.join(work, 'manifest.json')
    if not os.path.isfile(mpath):
        raise Fatal('%s is not a backup folder of this script (no manifest.json)' % work)
    with open(mpath) as fh:
        mf = json.load(fh)
    repo, bk = mf['repo'], os.path.join(work, 'backup')
    if mf.get('state') == 'undone':
        raise Fatal('%s was already undone' % work)
    if not force:
        changed = [rel for rel, h in sorted(mf.get('after', {}).items())
                   if not os.path.exists(os.path.join(repo, rel)) or sha1_file(os.path.join(repo, rel)) != h]
        if changed:
            raise Fatal('%d file(s) changed after the script ran (saved by Magic since?), e.g. %s\n'
                        'Undoing would overwrite that work.  Use --force if you really want that.' % (
                            len(changed), ', '.join(changed[:3])), EXIT_BLOCKED)
    trash = os.path.join(work, 'undo_removed')
    for rel in mf['created']:
        p = os.path.join(repo, rel)
        if os.path.exists(p):
            dst = os.path.join(trash, rel)
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.move(p, dst)
    for rel in mf['rewritten'] + mf['removed']:
        dst = os.path.join(repo, rel)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copy2(os.path.join(bk, rel), dst)
    mf['state'] = 'undone'
    save_manifest(work, mf)
    return mf


def execute(ctx, P, args, outdir):
    base = os.path.join(outdir, '_magic_prefix_' + time.strftime('%Y%m%d_%H%M%S'))
    work, n = base, 0
    while os.path.exists(work):
        n += 1
        work = '%s_%d' % (base, n)
    bk = os.path.join(work, 'backup')
    os.makedirs(bk)
    created = [ctx.rel(p) for p in P.writes if not os.path.exists(p)]
    rewritten = [ctx.rel(p) for p in P.writes if os.path.exists(p)]
    removed = [ctx.rel(p) for p in P.removes if p not in P.writes]
    try:
        for rel in rewritten + removed:
            dst = os.path.join(bk, rel)
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copy2(os.path.join(ctx.repo, rel), dst)
    except OSError as e:
        raise Fatal('could not make the backup (%s) - nothing was changed' % e, EXIT_FAILED)
    mf = dict(tool='magic_prefix_all', version=VERSION, repo=ctx.repo, chip=ctx.rel(P.chip),
              time=time.strftime('%Y-%m-%d %H:%M:%S'), created=created, rewritten=rewritten,
              removed=removed, after={}, state='applying')
    save_manifest(work, mf)
    try:
        for p, data in P.writes.items():
            src = P.srcof.get(p)
            write_atomic(p, data, like=src.path if src is not None else None)
        for p in P.removes:
            if p not in P.writes and os.path.exists(p):
                os.remove(p)
        mf['after'] = dict((rel, sha1_file(os.path.join(ctx.repo, rel))) for rel in created + rewritten)
        mf['state'] = 'applied'
        save_manifest(work, mf)
    except BaseException as e:                 # error or Ctrl-C half way: put everything back
        restore(work, force=True)
        raise Fatal('%s - every file was put back exactly as it was' % (
            'interrupted' if isinstance(e, KeyboardInterrupt) else 'writing failed (%s)' % e), EXIT_FAILED)
    return work, mf


# --------------------------------------------------------------------------- command line
PROB_FMT = [('fallback', 'found only by name search / stale folder word: %s: "%s" (found at %s)'),
            ('bfall', 'found only by name search / stale folder word (block): %s: "%s" (found at %s)'),
            ('missing', 'cannot be found by Magic: %s: "%s"'),
            ('dups', 'cell name loaded from several files: "%s" from %s'),
            ('leafout', 'block uses a leaf cell of another folder: %s: "%s" from %s'),
            ('basedup', 'file name exists in several places: "%s": %s'),
            ('naming', 'name does not follow the prefix rule: %s')]


def show_problems(H, out, limit=8):
    for key, fmt in PROB_FMT:
        items = H[key]
        for x in items[:limit]:
            if key in ('dups', 'basedup'):
                x = (x[0], ', '.join(x[1]))
            out('   - ' + (fmt % (x if isinstance(x, tuple) else (x,))))
        if len(items) > limit:
            out('   - ... and %d more of this kind' % (len(items) - limit))


def parse_decides(lst):
    d = OrderedDict()
    for s in lst or []:
        m = re.match(r'^([^:=\s]+):([^=\s]+)=(.+)$', s)
        if not m:
            raise Fatal('--decide wants BLOCK:CELL=WHERE (WHERE = local or a folder name), got "%s"' % s)
        d[(m.group(1), m.group(2))] = m.group(3).strip()
    return d


def try_write(path, text):
    try:
        with open(path, 'w') as fh:
            fh.write(text)
        return True
    except OSError:
        return False


def cmd_undo(args):
    work = os.path.abspath(args.undo)
    if os.path.basename(work) == 'backup':
        work = os.path.dirname(work)
    if os.path.basename(work) == 'manifest.json':
        work = os.path.dirname(work)
    run_ = magic_pids()
    if run_ and not args.ignore_running:
        raise Fatal('Magic seems to be running (pid %s). Close it first (or use --ignore-running).' % run_[0][0], EXIT_BLOCKED)
    mf = restore(work, force=args.force)
    print('Undone: %d file(s) put back, %d file(s) the script had created moved to %s' % (
        len(mf['rewritten']) + len(mf['removed']), len(mf['created']), os.path.join(work, 'undo_removed')))
    return EXIT_OK


def run(args, ap):
    args.decide = parse_decides(args.decide_list)
    args.map_path = None
    if args.undo:
        return cmd_undo(args)
    if not args.chip:
        ap.error('give the chip .mag file (or --undo DIR)')
    chip = os.path.realpath(args.chip)
    if not (chip.endswith('.mag') and os.path.isfile(chip)):
        raise Fatal('chip file not found: %s' % args.chip)
    repo = os.path.realpath(args.repo) if args.repo else os.path.realpath(find_repo(chip))
    if not chip.startswith(repo + os.sep):
        raise Fatal('the chip file is not inside the repository %s (use --repo)' % repo)
    ctx = Ctx(repo, args.cwd or os.getcwd(), args.search or [])
    args.blocks = [b.strip().strip('/') for b in args.blocks.split(',') if b.strip()] if args.blocks else None
    outdir = os.path.realpath(args.outdir) if args.outdir else os.path.dirname(ctx.repo)
    if not os.access(outdir, os.W_OK):
        raise Fatal('cannot write to %s (use --outdir)' % outdir)
    args.map_path = os.path.join(outdir, 'magic_prefix_all_map.csv')
    mode = 'APPLY' if args.apply else ('CHECK' if args.check else 'DRY RUN - nothing is changed')
    P = make_plan(ctx, chip, args)
    H0 = health(ctx, chip, args)

    if args.check:
        out = print
        out('magic_prefix_all --check    chip: %s' % ctx.rel(chip))
        out('cells reachable from the chip: %d    problems: %d' % (H0['cells'], problems(H0)))
        show_problems(H0, out, 12)
        if not P.empty:
            out('pending: %d file(s) would be written, %d moved out (run without --check to see the plan)' % (
                len(P.writes), P.nmoved))
        for d in P.needs:
            out('needs your decision: %s : %s' % (d.g.block or 'chip', d.g.cell))
        ok = problems(H0) == 0 and P.empty and not P.needs
        out('RESULT: %s' % ('CLEAN' if ok else 'NOT CLEAN (exit code 1)'))
        return EXIT_OK if ok else EXIT_PENDING

    text = '\n'.join(build_report(ctx, P, args, mode, H0)) + '\n'
    try_write(os.path.join(outdir, 'magic_prefix_all_report.txt'), text)
    save_map(P, args.map_path)
    print('\n'.join(build_report(ctx, P, args, mode, H0, quiet=True)) + '\n' if args.quiet else text)
    if P.needs:
        print('NOT READY: %s needed - see section 7 above. Nothing was changed.' % plural(len(P.needs), 'decision'))
        return EXIT_DECIDE
    if P.empty:
        print('Nothing to rename or rewrite: every name and folder word already follows the rules.')
        if problems(H0):
            print('Problems this script cannot fix (see section 5):')
            show_problems(H0, print, 12)
        return EXIT_OK
    if not args.apply:
        print('Dry run only - nothing was changed: %d file(s) would be written (renamed / rewritten / copied in), '
              '%d stale file(s) moved out.' % (len(P.writes), P.nmoved))
        print('To do it: close Magic, then run the same command again with --apply')
        print('(report: %s)' % os.path.join(outdir, 'magic_prefix_all_report.txt'))
        return EXIT_OK
    run_ = magic_pids()
    if run_ and not args.ignore_running:
        raise Fatal('Magic seems to be running (pid %d: %s).\nClose it first - it would overwrite these files '
                    'when it saves (or use --ignore-running).' % run_[0], EXIT_BLOCKED)
    work, mf = execute(ctx, P, args, outdir)
    results, H = verify_apply(ctx, P, args, H0)
    print('')
    print('=' * 78)
    print('CHECKS AFTER THE CHANGE')
    print('=' * 78)
    bad = False
    for vid, title, ok, det in results:
        print('  %s  %s  %s' % (vid, 'PASS' if ok else 'FAIL', title))
        if not ok:
            bad = True
            for x in det[:10]:
                print('        - %s' % x)
    if bad:
        restore(work, force=True)
        raise Fatal('a check failed, so EVERY file was put back exactly as it was (nothing is changed).\n'
                    'Please send the lines above and %s' % os.path.join(outdir, 'magic_prefix_all_report.txt'), EXIT_FAILED)
    try_write(os.path.join(work, 'report.txt'), text)
    save_map(P, os.path.join(work, 'rename_map.csv'))
    print('')
    print('DONE: %d file(s) written (renamed / rewritten / copied in), %d stale file(s) moved out, %d use line(s) changed.' % (
        len(P.writes), P.nmoved, sum(F.nchanged for F in P.cells.values())))
    print('backup, rename list and undo information: %s' % work)
    print('undo everything:  python3 %s --undo %s' % (os.path.basename(sys.argv[0]), work))
    print('')
    print('Now in Magic:  open the chip (the log should show no "couldn\'t be read" / "Duplicate cell" lines,'
          ' except for cells listed in section 5),')
    print('               run  extract all  (the old .ext files were stale), then DRC / LVS, and save with  writeall.')
    print('After EVERY Magic session run   python3 %s %s --check   (Magic 8.3.636 can write folder words wrongly again).' % (
        os.path.basename(sys.argv[0]), args.chip))
    return EXIT_OK


def main(argv=None):
    ap = argparse.ArgumentParser(prog='magic_prefix_all.py', description=__doc__.split('\n')[1],
                                 formatter_class=argparse.RawDescriptionHelpFormatter,
                                 epilog='Run with no options for a dry run.  Full description: see the top of this file.')
    ap.add_argument('chip', nargs='?', help='the chip .mag file, e.g. MRTMOS_chip_final.mag')
    ap.add_argument('--apply', action='store_true', help='make the changes (default: dry run)')
    ap.add_argument('--check', action='store_true', help='verify the repository as it is; exit code 1 if not clean')
    ap.add_argument('--undo', metavar='DIR', help='restore the files saved by an earlier --apply')
    ap.add_argument('--force', action='store_true', help='with --undo: restore even if files changed since')
    ap.add_argument('--blocks', help='comma separated block folders (default: all that hold .mag files)')
    ap.add_argument('--decide', dest='decide_list', action='append', metavar='BLOCK:CELL=WHERE',
                    help='choose which copy a block uses (WHERE = local or a folder name); chip files: chip:CELL=WHERE')
    ap.add_argument('--prefer', choices=('local', 'intended'), help='tie-break when the evidence is silent')
    ap.add_argument('--prefix-schematic-cells', action='store_true', help='also rename cells that have a same-named .sch/.sym')
    ap.add_argument('--repo', help='repository root (default: folder above the chip file holding info.yaml or .git)')
    ap.add_argument('--cwd', help='folder Magic is started in (default: current folder)')
    ap.add_argument('--search', action='append', metavar='DIR', help='extra folder Magic searches by cell name')
    ap.add_argument('--outdir', help='where backups and reports go (default: the folder containing the repository)')
    ap.add_argument('--ignore-running', action='store_true', help='do not refuse while Magic is running')
    ap.add_argument('--quiet', action='store_true', help='shorter listing')
    args = ap.parse_args(argv)
    try:
        return run(args, ap)
    except Fatal as e:
        print('\nERROR: %s' % e)
        return e.code


if __name__ == '__main__':
    sys.exit(main())
