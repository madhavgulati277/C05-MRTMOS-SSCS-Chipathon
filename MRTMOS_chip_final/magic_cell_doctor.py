#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
magic_cell_doctor.py  -  find and repair broken cell references in Magic .mag files
===================================================================================

Why this exists
---------------
In a .mag file every sub-cell is written as

        use <cellname>  <instancename>  [<folder>]

The optional <folder> is written only on the FIRST instance of each cell in a file.
Magic 8.3.636 has a bug when it writes that folder: for a cell that lives in a SIBLING
folder it stores the folder relative to the common parent (e.g. "RN_Gm2") instead of
relative to the file being saved (it should be "../RN_Gm2").  On the next load Magic
looks for  <folder of the parent file>/RN_Gm2/<cell>.mag , which does not exist, and the
cell comes up "unavailable" (no layout, only an empty box).

Other things this script reports
  * cells that exist nowhere (for example a generated device whose file was never saved)
  * cells with the same name in different folders loaded into the same chip (Magic
    renames one of them  <cell>__0  and writes an extra file)
  * leftover  <cell>__N.mag  files

Usage  (start it in the folder where you start Magic, e.g. MRTMOS_chip_final)
-----
    python3 magic_cell_doctor.py MRTMOS_chip_final_complete.mag
          report only, nothing is changed

    python3 magic_cell_doctor.py MRTMOS_chip_final_complete.mag --fix-paths
          shows the repairs it would make to the broken folder words

    python3 magic_cell_doctor.py MRTMOS_chip_final_complete.mag --fix-paths --apply
          makes them.  CLOSE MAGIC FIRST.  Every changed file is copied to
          _magic_fix_backup_<time>/ before it is touched.  That folder (and the report
          file) is created NEXT TO the repository folder, not inside it, so it cannot
          end up in a git commit.

    --uniquify      same name in two folders -> rename the later copies  <name>_<folder>
                    (leaf device cells only; dry run unless --apply)
    --tidy          move unreferenced  <cell>__N.mag  files to _magic_unused_<time>/
                    (dry run unless --apply)
    --prefer local|original
                    when the stale folder points at one copy and a different copy sits
                    next to the parent: choose which one wins (default: ask you)
    --repo DIR      repository root (default: nearest folder above the chip file that
                    contains info.yaml or .git, else the folder above the chip file)
    --cwd DIR       folder Magic is started in (default: current folder)
    --search DIR    extra folder Magic searches by cell name (repeatable)
    --dups          also list same-named files in several folders (whole repository)
    --no-find       do not search the disk for cells that are missing everywhere
    --outdir DIR    where backups, quarantined files and the report go
                    (default: the folder that contains the repository)

Nothing is ever deleted: files are moved or copied to backup folders.
"""
import argparse
import difflib
import hashlib
import os
import re
import shutil
import sys
import time
from collections import OrderedDict, defaultdict

SKIP_DIRS = {'.git', 'librelane', 'final', 'cocotb', 'docs', 'examples', 'ip',
             '__pycache__', 'node_modules', '.venv', 'venv', 'sim_build'}
SKIP_PREFIX = ('_magic_fix_backup', '_magic_unused')
USE_RE = re.compile(r'^use\s+(\S+)(?:\s+(\S+))?(?:\s+(\S+))?\s*$')
USE_SUB = re.compile(r'^(use\s+)(\S+)(\s+\S+)?(\s+\S+)?(\s*)$')
SUFFIX_RE = re.compile(r'^(.*)__(\d+)$')


# --------------------------------------------------------------------------- parsing
class Use(object):
    __slots__ = ('idx', 'cell', 'inst', 'path', 'stamp', 'box')


class Mag(object):
    def __init__(self, fn):
        self.fn = os.path.abspath(fn)
        with open(fn, 'rb') as fh:
            self.text = fh.read().decode('utf-8', 'surrogateescape')
        self.lines = self.text.split('\n')
        self.tech = None
        self.magscale = (1, 1)
        self.uses = []
        self._parse()

    @property
    def name(self):
        return os.path.basename(self.fn)[:-4]

    @property
    def dir(self):
        return os.path.dirname(self.fn)

    def _parse(self):
        L, n = self.lines, len(self.lines)
        for i in range(n):
            s = L[i].rstrip('\r')
            if s.startswith('tech '):
                t = s.split()
                if len(t) > 1:
                    self.tech = t[1]
            elif s.startswith('magscale '):
                t = s.split()
                try:
                    self.magscale = (int(t[1]), int(t[2]))
                except (IndexError, ValueError):
                    pass
            elif s.startswith('use '):
                m = USE_RE.match(s)
                if not m:
                    continue
                u = Use()
                u.idx, u.cell = i, m.group(1)
                u.inst, u.path = m.group(2) or '', m.group(3) or ''
                u.stamp, u.box = None, None
                for j in range(i + 1, min(i + 6, n)):
                    t = L[j].rstrip('\r')
                    if t.startswith('timestamp '):
                        try:
                            u.stamp = int(t.split()[1])
                        except (IndexError, ValueError):
                            pass
                    elif t.startswith('box '):
                        try:
                            u.box = tuple(int(x) for x in t.split()[1:5])
                        except ValueError:
                            pass
                        break
                    elif not t.startswith(('array', 'transform')):
                        break
                self.uses.append(u)

    def first_uses(self):
        """cell -> (first use, [all uses]); the folder word lives on the first use."""
        d = OrderedDict()
        for u in self.uses:
            if u.cell in d:
                d[u.cell][1].append(u)
            else:
                d[u.cell] = (u, [u])
        return d

    def digest(self):
        """Hash of the layout text, ignoring timestamps and folder words."""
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

    def norm_lines(self):
        out = []
        for ln in self.lines:
            s = ln.rstrip('\r').rstrip()
            if s.startswith('timestamp '):
                continue
            if s.startswith('use '):
                s = ' '.join(s.split()[:3])
            out.append(s)
        return out

    def is_leaf(self):
        return not self.uses

    def write(self):
        data = '\n'.join(self.lines).encode('utf-8', 'surrogateescape')
        with open(self.fn, 'wb') as fh:
            fh.write(data)


def rewrite_use_line(line, cell=None, path=None):
    """Change the cell word and/or the folder word of one 'use' line, keeping the rest."""
    cr = '\r' if line.endswith('\r') else ''
    body = line.rstrip('\r')
    m = USE_SUB.match(body)
    if not m:
        raise ValueError('cannot parse use line: %r' % line)
    g1, g2, g3, g4, g5 = m.groups()
    g2 = cell if cell is not None else g2
    if path is not None:
        g4 = (' ' + path) if path else ''
    return g1 + g2 + (g3 or '') + (g4 or '') + g5 + cr


# --------------------------------------------------------------------------- repo scan
def is_stray(path):
    return 'stray' in os.path.normpath(path).split(os.sep)


def scan_repo(repo):
    mags = OrderedDict()
    for dp, dns, fns in os.walk(repo):
        dns[:] = sorted(d for d in dns if d not in SKIP_DIRS and not d.startswith(SKIP_PREFIX))
        for fn in sorted(fns):
            if fn.endswith('.mag'):
                p = os.path.join(dp, fn)
                try:
                    mags[os.path.realpath(p)] = Mag(p)
                except OSError:
                    pass
    return mags


def build_by_name(mags):
    by = defaultdict(list)
    for rp, m in mags.items():
        if not is_stray(m.fn):
            by[m.name].append(m.fn)
    return by


def find_repo(root):
    d = os.path.dirname(os.path.abspath(root))
    cur = d
    while True:
        if os.path.exists(os.path.join(cur, 'info.yaml')) or os.path.isdir(os.path.join(cur, '.git')):
            return cur
        nxt = os.path.dirname(cur)
        if nxt == cur:
            return os.path.dirname(d)
        cur = nxt


# --------------------------------------------------------------------------- resolution
def resolve(mag, use, cwd, searchdirs):
    """Mimic Magic 8.3.636: folder word is relative to the parent file's folder; if the
    file is not there Magic falls back to searching its search path by cell NAME."""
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


class Issue(object):
    def __init__(self, parent, use, uses, tried):
        self.parent, self.use, self.uses, self.tried = parent, use, uses, tried
        self.diag = None


def analyse(root, cwd, searchdirs, mags):
    root = os.path.abspath(root)
    seen = OrderedDict()
    refs = OrderedDict()          # cell -> [realpaths in discovery order]
    issues, fallbacks, varpaths = [], [], []
    q = [root]
    rm = mags.get(os.path.realpath(root)) or Mag(root)
    refs[rm.name] = [os.path.realpath(root)]
    while q:
        p = q.pop(0)
        rp = os.path.realpath(p)
        if rp in seen:
            continue
        m = mags.get(rp) or Mag(p)
        seen[rp] = m
        for cell, (u, allu) in m.first_uses().items():
            res, how, tried = resolve(m, u, cwd, searchdirs)
            if how == 'var':
                varpaths.append((m, u))
                continue
            if res is None:
                issues.append(Issue(m, u, allu, tried))
                continue
            rr = os.path.realpath(res)
            lst = refs.setdefault(cell, [])
            if rr not in lst:
                lst.append(rr)
            if how == 'fallback':
                fallbacks.append((m, u, res))
            q.append(res)
    return seen, refs, issues, fallbacks, varpaths


# --------------------------------------------------------------------------- diagnosis
def get_mag(path, mags):
    return mags.get(os.path.realpath(path)) or Mag(path)


def diagnose(issue, repo, cwd, by_name, mags, prefer):
    m, u = issue.parent, issue.use
    local = os.path.join(m.dir, u.cell + '.mag')
    local = local if os.path.isfile(local) else None
    intended = None
    tok = u.path
    if tok and not tok.startswith(('/', '~', '$')):
        anc, d = [], m.dir
        while True:
            par = os.path.dirname(d)
            if par == d:
                break
            d = par
            anc.append(d)
            if d == repo:
                break
        anc.append(cwd)
        for a in anc:
            c = os.path.normpath(os.path.join(a, tok, u.cell + '.mag'))
            if os.path.isfile(c) and (local is None or os.path.realpath(c) != os.path.realpath(local)):
                intended = c
                break
    skip = set()
    if local:
        skip.add(os.path.realpath(local))
    if intended:
        skip.add(os.path.realpath(intended))
    others = [p for p in by_name.get(u.cell, []) if os.path.realpath(p) not in skip]
    d = {'local': local, 'intended': intended, 'others': others, 'action': None,
         'why': '', 'diff': []}
    if local and intended:
        a, b = get_mag(local, mags), get_mag(intended, mags)
        if a.digest() == b.digest():
            d['action'], d['why'] = ('drop',), 'the copy next to the parent is identical to the original the stale path was recorded against'
        elif prefer == 'local':
            d['action'], d['why'] = ('drop',), 'copies differ; --prefer local chosen'
        elif prefer == 'original':
            d['action'], d['why'] = ('set', intended), 'copies differ; --prefer original chosen'
        else:
            d['action'] = ('ambiguous',)
            d['why'] = 'the copy next to the parent DIFFERS from the original the stale path points at'
            d['diff'] = list(difflib.unified_diff(b.norm_lines(), a.norm_lines(),
                                                  'original', 'local', lineterm='', n=0))[:14]
    elif local:
        d['action'], d['why'] = ('drop',), 'the folder named in the stale path does not exist; the copy next to the parent is used'
    elif intended:
        d['action'], d['why'] = ('set', intended), 'file found where the stale path was meant to point'
    elif len(others) == 1:
        d['action'], d['why'] = ('set', others[0]), 'only one file with this name exists in the repository'
    elif others:
        dg = set(get_mag(p, mags).digest() for p in others)
        if len(dg) == 1:
            last = os.path.basename(tok.rstrip('/')) if tok else ''
            pick = sorted(others, key=lambda p: (os.path.basename(os.path.dirname(p)) != last, p))[0]
            d['action'], d['why'] = ('set', pick), 'several identical copies exist; the one in the folder named by the path was chosen'
        else:
            d['action'], d['why'] = ('ambiguous',), 'several DIFFERENT files with this name exist'
    else:
        d['action'], d['why'] = ('none',), 'no file with this name exists in the repository'
    issue.diag = d


def relpath_token(target_file, parent_dir):
    r = os.path.relpath(os.path.dirname(target_file), parent_dir)
    return '' if r == '.' else r


# --------------------------------------------------------------------------- utilities
class Out(object):
    def __init__(self):
        self.lines = []

    def __call__(self, s=''):
        self.lines.append(s)
        print(s)


def make_rel(repo):
    def rel(p):
        try:
            r = os.path.relpath(p, repo)
        except ValueError:
            return p
        return r if r.count('..') <= 1 else p
    return rel


def backup_file(path, repo, bdir):
    try:
        r = os.path.relpath(path, repo)
        if r.startswith('..'):
            r = os.path.basename(path)
    except ValueError:
        r = os.path.basename(path)
    dst = os.path.join(bdir, r)
    if not os.path.exists(dst):
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copy2(path, dst)


def size_um(box, magscale, lambda_um=0.05):
    if not box:
        return None
    n, d = magscale
    f = (n / float(d)) * lambda_um
    return (abs(box[2] - box[0]) * f, abs(box[3] - box[1]) * f)


def search_disk(names, roots, limit_s=25):
    """Look for <name>.mag outside the repo (bounded time)."""
    hits = defaultdict(list)
    t0 = time.time()
    want = {n + '.mag': n for n in names}
    for r in roots:
        if not os.path.isdir(r):
            continue
        for dp, dns, fns in os.walk(r):
            if time.time() - t0 > limit_s:
                return hits, True
            dns[:] = [d for d in dns if d not in ('.git', 'node_modules', 'runs', '.cache', 'proc', 'sys')]
            for fn in fns:
                if fn in want:
                    hits[want[fn]].append(os.path.join(dp, fn))
    return hits, False


# --------------------------------------------------------------------------- main
def main():
    ap = argparse.ArgumentParser(description='Find and repair broken cell references in Magic .mag files.',
                                 formatter_class=argparse.RawDescriptionHelpFormatter,
                                 epilog=__doc__)
    ap.add_argument('root', help='top cell, e.g. MRTMOS_chip_final_complete.mag')
    ap.add_argument('--repo')
    ap.add_argument('--cwd')
    ap.add_argument('--search', action='append', default=[])
    ap.add_argument('--fix-paths', action='store_true')
    ap.add_argument('--uniquify', action='store_true')
    ap.add_argument('--tidy', action='store_true')
    ap.add_argument('--apply', action='store_true')
    ap.add_argument('--prefer', choices=['local', 'original'])
    ap.add_argument('--dups', action='store_true')
    ap.add_argument('--no-find', action='store_true')
    ap.add_argument('--outdir')
    ap.add_argument('--report')
    a = ap.parse_args()

    if not os.path.isfile(a.root):
        sys.exit('ERROR: cannot find %s (run this from the folder that holds it, or give the path)' % a.root)
    root = os.path.abspath(a.root)
    cwd = os.path.abspath(a.cwd) if a.cwd else os.getcwd()
    repo = os.path.abspath(a.repo) if a.repo else find_repo(root)
    searchdirs = [os.path.abspath(s) for s in a.search]
    rel = make_rel(repo)
    out = Out()
    stamp = time.strftime('%Y%m%d_%H%M%S')
    if a.outdir:
        outdir = os.path.abspath(a.outdir)
        os.makedirs(outdir, exist_ok=True)
    else:
        outdir = os.path.dirname(repo)
        if not os.access(outdir, os.W_OK):
            outdir = cwd
    bdir = os.path.join(outdir, '_magic_fix_backup_' + stamp)

    out('magic_cell_doctor   chip: %s' % rel(root))
    out('repository: %s     Magic started in: %s' % (repo, cwd))
    mags = scan_repo(repo)
    by_name = build_by_name(mags)
    out('scanned %d .mag files in the repository' % len(mags))
    out('')

    seen, refs, issues, fallbacks, varpaths = analyse(root, cwd, searchdirs, mags)
    for it in issues:
        diagnose(it, repo, cwd, by_name, mags, a.prefer)

    conflicts = OrderedDict((c, f) for c, f in refs.items() if len(f) > 1)
    suffixed = [(rp, m) for rp, m in mags.items() if SUFFIX_RE.match(m.name) and not is_stray(m.fn)]

    # ---------------------------------------------------------------- section 1
    out('=' * 78)
    out('1. CELLS MAGIC CANNOT LOAD   (%d reference(s) are broken, %d cell files are reachable from the chip)'
        % (len(issues), len(seen)))
    out('=' * 78)
    if not issues:
        out('none - every cell reachable from the chip resolves to a file.')
    for k, it in enumerate(issues, 1):
        m, u, d = it.parent, it.use, it.diag
        out('[%d] cell "%s"   used %d time(s) in %s' % (k, u.cell, len(it.uses), rel(m.fn)))
        out('    line %d : %s' % (u.idx + 1, m.lines[u.idx].rstrip('\r').strip()))
        out('    Magic looks for : %s   -> not found' % rel(it.tried[0]))
        if u.stamp is not None:
            out('    timestamp stored in the parent: %s%s' % (u.stamp, '   <- 0 means the cell was never saved to disk' if u.stamp == 0 else ''))
        sz = size_um(u.box, m.magscale)
        if sz:
            out('    box recorded in the parent: %s  (about %.1f x %.1f um at 0.05 um per lambda)' % (list(u.box), sz[0], sz[1]))
        if d['intended']:
            out('    the stale path was meant to reach : %s' % rel(d['intended']))
        if d['local']:
            out('    copy next to the parent           : %s' % rel(d['local']))
        if d['others']:
            out('    same name elsewhere in the repo   : %s' % ', '.join(rel(p) for p in d['others'][:6]))
        act = d['action']
        if act[0] == 'drop':
            out('    FIX: remove the folder word "%s" from that line -> %s' % (u.path or '(none)', d['why']))
        elif act[0] == 'set':
            out('    FIX: set the folder word to "%s" -> %s' % (relpath_token(act[1], m.dir), d['why']))
        elif act[0] == 'ambiguous':
            out('    NEEDS YOUR DECISION: %s' % d['why'])
            for ln in d['diff']:
                out('        ' + ln)
            out('        (re-run with --prefer local  or  --prefer original)')
        else:
            out('    NOT FOUND ANYWHERE in the repository: %s' % d['why'])
        out('')

    if fallbacks:
        out('(info) %d reference(s) have a wrong or missing folder word and only work because Magic falls back' % len(fallbacks))
        out('       to searching the folder it was started in by cell name (--fix-paths repairs them too):')
        for m, u, res in fallbacks[:8]:
            out('    %s  line %d  "%s"  ->  %s' % (rel(m.fn), u.idx + 1, u.cell, rel(res)))
        out('')
    if varpaths:
        out('(info) %d reference(s) use a $VARIABLE folder (e.g. $PDK_ROOT) and were not checked.' % len(varpaths))
        out('')

    # missing everywhere: look outside the repo
    nowhere = sorted(set(it.use.cell for it in issues if it.diag['action'][0] == 'none'))
    if nowhere and not a.no_find:
        roots = [os.path.dirname(repo), '/foss/designs', os.path.expanduser('~')]
        seen_roots, rr = set(), []
        for r in roots:
            if r and r not in seen_roots and os.path.isdir(r):
                seen_roots.add(r)
                rr.append(r)
        hits, cut = search_disk(nowhere, rr)
        out('Search for the files that exist nowhere in the repository (outside it):')
        for c in nowhere:
            if hits.get(c):
                for h in hits[c]:
                    out('    FOUND  %s.mag -> %s   (copy it into the folder of its parent)' % (c, h))
            else:
                out('    %s.mag : not found on disk%s' % (c, '  (search stopped after 25 s)' if cut else ''))
        out('')

    # ---------------------------------------------------------------- section 2
    out('=' * 78)
    out('2. SAME CELL NAME FROM DIFFERENT FILES INSIDE THE CHIP   (%d)' % len(conflicts))
    out('=' * 78)
    if not conflicts:
        out('none - no cell name is loaded from two different files.')
    else:
        out('Magic keeps only one definition per name; for the second file it prints')
        out('"Duplicate cell ..." and renames the first one  <name>__0  (and later writes that file).')
        out('')
    for c, files in conflicts.items():
        digs = set(get_mag(f, mags).digest() for f in files)
        out('"%s"  -  %d files, contents %s' % (c, len(files), 'IDENTICAL' if len(digs) == 1 else 'DIFFERENT'))
        for f in files:
            out('      %s' % rel(f))
    if conflicts:
        out('')

    # ---------------------------------------------------------------- section 3
    out('=' * 78)
    out('3. LEFTOVER  <cell>__N  FILES   (%d)' % len(suffixed))
    out('=' * 78)
    refd = defaultdict(list)
    for rp, m in mags.items():
        for cell in m.first_uses():
            refd[cell].append(m)
    tidy = []
    for rp, m in suffixed:
        base = SUFFIX_RE.match(m.name).group(1)
        bfile = os.path.join(m.dir, base + '.mag')
        if os.path.isfile(bfile):
            same = 'identical to %s.mag' % base if get_mag(bfile, mags).digest() == m.digest() else 'DIFFERENT from %s.mag' % base
        else:
            same = 'no %s.mag next to it' % base
        users = [x for x in refd.get(m.name, []) if not is_stray(x.fn)]
        in_chip = rp in seen
        if users:
            st = 'in use by ' + ', '.join(rel(x.fn) for x in users[:3])
        else:
            st = 'not referenced by any .mag file'
            tidy.append(m)
        out('%-46s %-40s %s%s' % (rel(m.fn), same, st, '  [in chip]' if in_chip else ''))
    if not suffixed:
        out('none')
    out('')

    # ---------------------------------------------------------------- section 4
    if a.dups:
        out('=' * 78)
        out('4. SAME FILE NAME IN SEVERAL FOLDERS (whole repository)')
        out('=' * 78)
        n_diff = 0
        for name, files in sorted(by_name.items()):
            if len(files) > 1:
                dg = defaultdict(list)
                for f in files:
                    dg[get_mag(f, mags).digest()].append(f)
                tag = 'IDENTICAL' if len(dg) == 1 else 'DIFFERENT (%d versions)' % len(dg)
                if len(dg) > 1:
                    n_diff += 1
                out('%-44s %d copies  %s' % (name, len(files), tag))
                if len(dg) > 1:
                    for g in dg.values():
                        out('        ' + ' = '.join(rel(f) for f in g))
        out('%d name(s) have different content in different folders.' % n_diff)
        out('')

    # ---------------------------------------------------------------- actions
    changed = False
    if a.fix_paths:
        out('=' * 78)
        out('ACTION: fix folder words   (%s)' % ('APPLYING' if a.apply else 'dry run - add --apply to make the changes'))
        out('=' * 78)
        todo = [it for it in issues if it.diag['action'][0] in ('drop', 'set')]
        skipped = [it for it in issues if it.diag['action'][0] not in ('drop', 'set')]
        bymag = defaultdict(list)
        touched = set()
        for it in todo:
            bymag[it.parent.fn].append(it)
        for fn, its in bymag.items():
            m = get_mag(fn, mags)
            for it in its:
                act = it.diag['action']
                new = '' if act[0] == 'drop' else relpath_token(act[1], m.dir)
                old = m.lines[it.use.idx]
                newline = rewrite_use_line(old, path=new)
                out('%s line %d' % (rel(fn), it.use.idx + 1))
                out('    - %s' % old.rstrip('\r').strip())
                out('    + %s' % newline.rstrip('\r').strip())
                if a.apply:
                    if not changed:
                        os.makedirs(bdir, exist_ok=True)
                    backup_file(fn, repo, bdir)
                    m.lines[it.use.idx] = newline
                    changed = True
            if a.apply:
                m.write()
        for m, u, res in fallbacks:
            new = relpath_token(res, m.dir)
            if new == u.path:
                continue
            mm = get_mag(m.fn, mags)
            old = mm.lines[u.idx]
            newline = rewrite_use_line(old, path=new)
            out('%s line %d   (works only through the name search)' % (rel(m.fn), u.idx + 1))
            out('    - %s' % old.rstrip('\r').strip())
            out('    + %s' % newline.rstrip('\r').strip())
            todo.append(None)
            if a.apply:
                if not changed:
                    os.makedirs(bdir, exist_ok=True)
                backup_file(m.fn, repo, bdir)
                mm.lines[u.idx] = newline
                changed = True
                touched.add(mm.fn)
        if a.apply:
            for fn in touched:
                get_mag(fn, mags).write()
        if not todo:
            out('nothing to repair automatically.')
        for it in skipped:
            out('left alone: "%s" in %s (%s)' % (it.use.cell, rel(it.parent.fn), it.diag['why']))
        out('')

    if a.uniquify:
        out('=' * 78)
        out('ACTION: make cell names unique   (%s)' % ('APPLYING' if a.apply else 'dry run - add --apply to make the changes'))
        out('=' * 78)
        if any(it.diag['action'][0] in ('drop', 'set') for it in issues):
            out('note: some broken references can still be repaired (--fix-paths --apply); do that first,')
            out('      otherwise parts of the chip are not checked for name clashes yet.')
        if not conflicts:
            out('no conflicting names inside the chip.')
        used_names = set(by_name.keys())
        plans = []
        for c, files in conflicts.items():
            mm = [get_mag(f, mags) for f in files]
            if not all(x.is_leaf() for x in mm):
                out('"%s": contains sub-cells - rename it by hand (not touched).' % c)
                continue
            for x in mm[1:]:
                folder = os.path.basename(x.dir)
                new = '%s_%s' % (c, folder)
                k = 2
                while new in used_names:
                    new = '%s_%s_%d' % (c, folder, k)
                    k += 1
                used_names.add(new)
                plans.append((c, x, new))
        for c, x, new in plans:
            out('rename  %s  ->  %s.mag   (keeps "%s" in %s)' % (rel(x.fn), new, c, rel(get_mag(conflicts[c][0], mags).dir)))
            parents = []
            for rp, pm in mags.items():
                if is_stray(pm.fn):
                    continue
                fu = pm.first_uses()
                if c in fu:
                    res, how, tried = resolve(pm, fu[c][0], cwd, searchdirs)
                    if res and os.path.realpath(res) == os.path.realpath(x.fn):
                        parents.append(pm)
            for pm in parents:
                out('    updates %d use line(s) in %s' % (len(pm.first_uses()[c][1]), rel(pm.fn)))
            if a.apply:
                os.makedirs(bdir, exist_ok=True)
                backup_file(x.fn, repo, bdir)
                for pm in parents:
                    backup_file(pm.fn, repo, bdir)
                    tok = relpath_token(x.fn, pm.dir)
                    for idx, u in enumerate(pm.first_uses()[c][1]):
                        pm.lines[u.idx] = rewrite_use_line(pm.lines[u.idx], cell=new,
                                                           path=(tok if u is pm.first_uses()[c][0] else None))
                    pm.write()
                dst = os.path.join(x.dir, new + '.mag')
                shutil.move(x.fn, dst)
                changed = True
        out('')

    if a.tidy:
        out('=' * 78)
        out('ACTION: move unreferenced  <cell>__N  files away   (%s)' % ('APPLYING' if a.apply else 'dry run - add --apply to make the changes'))
        out('=' * 78)
        udir = os.path.join(outdir, '_magic_unused_' + stamp)
        if not tidy:
            out('nothing to move.')
        for m in tidy:
            files = [m.fn] + [os.path.splitext(m.fn)[0] + e for e in ('.ext',) if os.path.isfile(os.path.splitext(m.fn)[0] + e)]
            for f in files:
                out('move  %s  ->  %s' % (rel(f), os.path.join(udir, os.path.relpath(f, repo))))
                if a.apply:
                    dst = os.path.join(udir, os.path.relpath(f, repo))
                    os.makedirs(os.path.dirname(dst), exist_ok=True)
                    shutil.move(f, dst)
                    changed = True
        out('')

    # ---------------------------------------------------------------- after
    if a.apply and changed:
        mags2 = scan_repo(repo)
        seen2, refs2, issues2, fb2, vp2 = analyse(root, cwd, searchdirs, mags2)
        by2 = build_by_name(mags2)
        for it in issues2:
            diagnose(it, repo, cwd, by2, mags2, a.prefer)
        conf2 = [c for c, f in refs2.items() if len(f) > 1]
        out('=' * 78)
        out('AFTER THE CHANGES')
        out('=' * 78)
        out('broken references still left : %d' % len(issues2))
        for it in issues2:
            out('    "%s" in %s  (%s)' % (it.use.cell, rel(it.parent.fn), it.diag['why']))
        out('names loaded from two files   : %d  %s' % (len(conf2), ', '.join(conf2)))
        out('backup of every changed file  : %s' % bdir)
        out('')
        out('Now open Magic, load the chip and check the log: there must be no "couldn\'t be read" lines')
        out('left except for the cells listed above.  Then run  extract all  again before LVS.')
    elif (a.fix_paths or a.uniquify or a.tidy) and not a.apply:
        out('Dry run only - nothing was changed.')

    rpt = a.report or os.path.join(outdir, 'magic_cell_doctor_report.txt')
    try:
        with open(rpt, 'w') as fh:
            fh.write('\n'.join(out.lines) + '\n')
        print('\n(report saved to %s)' % os.path.abspath(rpt))
    except OSError:
        pass


if __name__ == '__main__':
    main()
