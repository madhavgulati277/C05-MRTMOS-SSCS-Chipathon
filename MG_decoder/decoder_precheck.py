#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
decoder_precheck.py  -  read-only check of the decoder LAYOUT netlist against the SCHEMATIC netlist,
to run before netgen.  Nothing is written or changed; the schematic is only read.

    python3 decoder_precheck.py MG_decoder_layout.spice MG_decoder.spice

It answers, in plain words:
  1. do both sides have the same pins (names)?
  2. do both sides have the same gates (how many NOT / OR / AND)?
  3. ignoring Vdd and GND, is every gate wired the way the schematic says?  Gates whose two inputs
     are the right nets but on the wrong pins (Vin_A <-> Vin_B) are listed separately, because
     netgen reports those as errors even though the logic is the same.
  4. are the gates' Vdd and GND joined?
  5. are the transistors written the same way on both sides?  (netgen needs "XM1 ..." in the schematic
     netlist, because Magic writes the layout devices as "X" lines; plain "M1 ..." lines make it fail.)
and ends with a verdict.  Exit code 0 = ready for netgen, 1 = not ready, 2 = bad input.

Options:  --layout-cell NAME  (default MG_decoder_Layout)    --schem-cell NAME  (default MG_decoder)
          -v   also print which layout gate corresponds to which schematic gate
"""
import argparse
import re
import sys
from collections import defaultdict

GATES = {'MG_not_gate': ['Vin'], 'MG_or_gate': ['Vin_A', 'Vin_B'], 'MG_and_gate': ['Vin_A', 'Vin_B']}
KIND = {'MG_not_gate': 'NOT', 'MG_or_gate': 'OR', 'MG_and_gate': 'AND'}
POWER = ('Vdd', 'GND')


# --------------------------------------------------------------------------- reading
def read_lines(path):
    raw = open(path, errors='replace').read().splitlines()
    lines = []
    for s in raw:
        s = s.rstrip()
        if re.match(r'^\*\*\.(subckt|ends)\b', s, re.I):      # xschem writes the top cell commented
            s = s[2:]
        if s.startswith('+') and lines:
            lines[-1] += ' ' + s[1:].strip()
        else:
            lines.append(s)
    return lines


def parse_subckts(path):
    subs, cur = {}, None
    for s in read_lines(path):
        t = s.split()
        if not t or t[0].startswith('*'):
            continue
        k = t[0].lower()
        if k == '.subckt' and len(t) > 1:
            cur = {'pins': [w for w in t[2:] if '=' not in w], 'lines': []}
            subs[t[1]] = cur
        elif k == '.ends':
            cur = None
        elif cur is not None:
            cur['lines'].append(s)
    return subs


class Side(object):
    def __init__(self, title, path, top):
        self.title, self.path, self.top = title, path, top
        subs = parse_subckts(path)
        self.mlines = [(c, l.split()[0]) for c, sub in subs.items() for l in sub['lines'] if l[:1] in 'Mm']
        if top not in subs:
            low = dict((n.lower(), n) for n in subs)
            if top.lower() in low:
                top = self.top = low[top.lower()]
            else:
                raise SystemExit('ERROR: %s has no .subckt %s.  Cells in it: %s' % (path, top, ', '.join(sorted(subs))))
        self.pins = subs[top]['pins']
        self.gatepins = dict((c, subs[c]['pins']) for c in GATES if c in subs)
        self.insts, self.problems = {}, []
        for s in subs[top]['lines']:
            t = s.split()
            if t[0][0] not in 'xX':
                continue
            words = [w for w in t[1:] if '=' not in w]
            if not words:
                continue
            cell, nets = words[-1], words[:-1]
            name = t[0][1:]
            if cell not in GATES:
                self.problems.append('%s is an instance of "%s", which is not one of the gate cells' % (name, cell))
                continue
            if cell not in self.gatepins:
                self.problems.append('%s: this netlist has no .subckt %s, so its pin order is unknown' % (name, cell))
                continue
            gp = self.gatepins[cell]
            if len(gp) != len(nets):
                self.problems.append('%s has %d nets but %s has %d pins' % (name, len(nets), cell, len(gp)))
                continue
            pm = dict(zip(gp, nets))
            need = GATES[cell] + ['Vout']
            if any(p not in pm for p in need):
                self.problems.append('%s: cell %s has no pin named %s' % (name, cell, ', '.join(p for p in need if p not in pm)))
                continue
            self.insts[name] = (cell, pm)
        # signal graph and power nets
        self.att = defaultdict(list)                  # signal net -> [(inst, role)]
        self.power = dict((p, defaultdict(list)) for p in POWER)   # 'Vdd' -> net -> [inst]
        for name, (cell, pm) in self.insts.items():
            self.att[pm['Vout']].append((name, 'out'))
            for p in GATES[cell]:
                self.att[pm[p]].append((name, 'in'))
            for p in POWER:
                if p in pm:
                    self.power[p][pm[p]].append(name)

    def anchors(self):
        return set(self.pins) - set(POWER)

    def describe(self, net):
        if net in self.anchors():
            return net
        for inst, role in self.att.get(net, []):
            if role == 'out':
                return 'output of %s' % inst
        return 'net %s (nothing drives it)' % net


# --------------------------------------------------------------------------- matching (grow outward from the pins)
class _St(object):
    """one state of the search: which layout net is which schematic net, which gate is which"""
    def __init__(self):
        self.nmap, self.used, self.imap = {}, set(), {}      # layout net -> schematic net ; schematic nets taken
        self.remL, self.remS, self.conflicts = {}, {}, []

    def copy(self):
        t = _St()
        t.nmap, t.used, t.imap = dict(self.nmap), set(self.used), dict(self.imap)
        t.remL, t.remS, t.conflicts = dict(self.remL), dict(self.remS), list(self.conflicts)
        return t


def _bind(st, a, b):
    if st.nmap.get(a) == b:
        return
    if a in st.nmap or b in st.used:
        st.conflicts.append((a, b))
        return
    st.nmap[a] = b
    st.used.add(b)


def _classes(st):
    """group the gates not yet paired by (cell, output net, input nets) using only what is known so far"""
    cl, cs = defaultdict(list), defaultdict(list)
    for n, (c, pm) in st.remL.items():
        cl[(c, st.nmap.get(pm['Vout']), tuple(sorted(str(st.nmap.get(pm[p])) for p in GATES[c])))].append(n)
    for n, (c, pm) in st.remS.items():
        cs[(c, pm['Vout'] if pm['Vout'] in st.used else None,
            tuple(sorted(str(pm[p] if pm[p] in st.used else None) for p in GATES[c])))].append(n)
    return cl, cs


def _informative(sig):
    return sig[1] is not None or any(x != 'None' for x in sig[2])


def _pair(st, ln, sn):
    (c, lpm), (_, spm) = st.remL.pop(ln), st.remS.pop(sn)
    st.imap[ln] = sn
    if lpm['Vout'] not in st.nmap and spm['Vout'] not in st.used:
        _bind(st, lpm['Vout'], spm['Vout'])
    ul, us = [], []
    for p in GATES[c]:
        if lpm[p] not in st.nmap and lpm[p] not in ul:
            ul.append(lpm[p])
        if spm[p] not in st.used and spm[p] not in us:
            us.append(spm[p])
    if len(ul) == 1 and len(us) == 1:
        _bind(st, ul[0], us[0])


def _propagate(st):
    """pair every gate that is the only one of its kind with its known nets; repeat until nothing new"""
    while st.remL and st.remS:
        cl, cs = _classes(st)
        pick = None
        for sig in sorted(cl, key=repr):
            if sig in cs and len(cl[sig]) == 1 and len(cs[sig]) == 1 and _informative(sig):
                pick = (cl[sig][0], cs[sig][0])
                break
        if pick is None:
            return
        _pair(st, *pick)


def _wrong(L, S, st):
    """paired gates whose nets do not agree with the net pairs"""
    bad = []
    for ln, sn in st.imap.items():
        (c, lpm), (_, spm) = L.insts[ln], S.insts[sn]
        if st.nmap.get(lpm['Vout']) != spm['Vout']:
            bad.append(ln)
            continue
        mapped = sorted(str(st.nmap.get(lpm[p])) for p in GATES[c])
        if 'None' not in mapped and mapped != sorted(spm[p] for p in GATES[c]):
            bad.append(ln)
    return bad


def _score(L, S, st):
    return (len(st.imap) - len(_wrong(L, S, st)), -len(st.conflicts))


def match(L, S, budget=4000):
    """Pair layout gates with schematic gates the way a person traces a circuit: start from the named pins,
    pair a gate when it is the only one of its kind on those known nets, pair its unknown net with the
    schematic's, repeat.  If that stalls because several gates look exactly alike from the pins' side (a
    symmetric circuit) it tries the possible pairings one after the other (bounded) and keeps the first
    that makes everything fit.  The result is always re-checked pair by pair."""
    st = _St()
    for n in sorted(L.anchors() & S.anchors()):
        if n in L.att and n in S.att:
            st.nmap[n] = n
            st.used.add(n)
    st.remL, st.remS = dict(L.insts), dict(S.insts)
    left = [budget]
    best = [None]                      # (score, state, free choices) of the most complete state seen

    def done(t):
        return not t.remL and not t.remS and not t.conflicts and not _wrong(L, S, t)

    def search(t, depth):
        _propagate(t)
        sc = _score(L, S, t)
        if best[0] is None or sc > best[0][0]:
            best[0] = (sc, t, depth)
        if done(t):
            return t, depth
        if not t.remL or not t.remS:
            return None
        cl, cs = _classes(t)
        ties = [k for k in cl if k in cs and len(cl[k]) == len(cs[k]) > 1 and _informative(k)]
        if not ties:
            return None
        k = min(ties, key=lambda k: (len(cl[k]), repr(k)))
        ln = sorted(cl[k])[0]
        lpm = t.remL[ln][1]

        def turned(sn):          # prefer the partner whose inputs sit on the same pins (fewest swaps)
            spm = t.remS[sn][1]
            return sum(1 for p in GATES[k[0]] if t.nmap.get(lpm[p]) != spm[p])
        for sn in sorted(cs[k], key=lambda x: (turned(x), x)):
            left[0] -= 1
            if left[0] < 0:
                return None
            t2 = t.copy()
            _pair(t2, ln, sn)
            r = search(t2, depth + 1)
            if r is not None:
                return r
        return None

    res = search(st, 0)
    if res is not None:
        fin, depth = res
    else:
        _, fin, depth = best[0]
    cl, cs = _classes(fin)
    ambiguous = [(sorted(cl[k]), sorted(cs[k])) for k in cl if k in cs and len(cl[k]) == len(cs[k]) > 1 and _informative(k)]
    return {'imap': fin.imap, 'nmap': fin.nmap, 'unL': sorted(fin.remL), 'unS': sorted(fin.remS), 'ambiguous': ambiguous,
            'conflicts': fin.conflicts, 'wrong': _wrong(L, S, fin), 'free_choices': depth}


# --------------------------------------------------------------------------- report
def main():
    ap = argparse.ArgumentParser(description='Read-only pre-LVS check of the decoder layout netlist against the schematic.')
    ap.add_argument('layout')
    ap.add_argument('schematic')
    ap.add_argument('--layout-cell', default='MG_decoder_Layout')
    ap.add_argument('--schem-cell', default='MG_decoder')
    ap.add_argument('-v', action='store_true', help='also list which layout gate is which schematic gate')
    a = ap.parse_args()
    try:
        L = Side('layout', a.layout, a.layout_cell)
        S = Side('schematic', a.schematic, a.schem_cell)
    except IOError as e:
        print('ERROR: %s' % e)
        return 2
    ok = {}
    print('PRE-LVS CHECK   layout: %s (cell %s)    schematic: %s (cell %s)\n' % (a.layout, L.top, a.schematic, S.top))

    # 1. pins -----------------------------------------------------------------------------------
    print('1. PINS')
    lp, sp = set(L.pins), set(S.pins)
    sig_l, sig_s = lp - set(POWER), sp - set(POWER)
    print('   layout    %2d pins: %s' % (len(L.pins), ' '.join(L.pins)))
    print('   schematic %2d pins: %s' % (len(S.pins), ' '.join(S.pins)))
    miss, extra = sorted(sp - lp), sorted(lp - sp)
    sig_ok = sig_l == sig_s
    print('   signal pins (everything except Vdd, GND): %s' % ('all %d match by name' % len(sig_s) if sig_ok else 'DIFFER'))
    if sorted(sig_s - sig_l):
        print('     missing in the layout: %s' % ' '.join(sorted(sig_s - sig_l)))
    if sorted(sig_l - sig_s):
        print('     extra in the layout  : %s' % ' '.join(sorted(sig_l - sig_s)))
    pw_miss = [p for p in POWER if p in miss]
    if pw_miss:
        print('   power pins missing in the layout: %s   (label the Vdd and GND rails with these names)' % ' '.join(pw_miss))
    ok['signal pins'] = sig_ok
    ok['power pins'] = not pw_miss and not [p for p in extra if p in POWER]

    # 2. gates ----------------------------------------------------------------------------------
    print('\n2. GATES')
    for side in (L, S):
        cnt = dict((c, sum(1 for v in side.insts.values() if v[0] == c)) for c in GATES)
        print('   %-9s %2d gates: %s' % (side.title, len(side.insts), '   '.join('%d %s' % (cnt[c], KIND[c]) for c in GATES)))
        for p in side.problems:
            print('     PROBLEM: %s' % p)
    cl = sorted(v[0] for v in L.insts.values())
    cs = sorted(v[0] for v in S.insts.values())
    ok['gates'] = cl == cs and not L.problems and not S.problems
    print('   -> %s' % ('same gates on both sides' if ok['gates'] else 'the gates differ'))

    # 3. wiring ---------------------------------------------------------------------------------
    print('\n3. SIGNAL WIRING   (Vdd and GND left out)')
    m = match(L, S)
    imap, nmap, unL, unS = m['imap'], m['nmap'], m['unL'], m['unS']
    inv = dict((b, a) for a, b in nmap.items())
    swapped = []
    for ln, sn in imap.items():
        lc, lpm = L.insts[ln]
        sc, spm = S.insts[sn]
        if len(GATES[lc]) != 2 or ln in m['wrong']:
            continue
        a_l, b_l = lpm['Vin_A'], lpm['Vin_B']
        a_s, b_s = spm['Vin_A'], spm['Vin_B']
        ma, mb = nmap.get(a_l), nmap.get(b_l)
        if ma is None or mb is None or a_s == b_s or (ma, mb) == (a_s, b_s):
            continue
        if (ma, mb) == (b_s, a_s):
            swapped.append((ln, sn, lc, a_l, b_l))
    print('   %d of %d layout gates are paired with a schematic gate that has the same wiring%s' % (
        len(imap) - len(m['wrong']), len(L.insts), ' (the two inputs of AND/OR counted as interchangeable)'))
    if unL or unS or m['wrong'] or m['conflicts']:
        print('\n   WHERE THEY DISAGREE:')
        shown_s = set()
        for ln in unL:
            lc, lpm = L.insts[ln]
            partner = None
            out_s = nmap.get(lpm['Vout'])
            for sn in unS:
                if S.insts[sn][0] == lc and S.insts[sn][1]['Vout'] == out_s:
                    partner = sn
            if partner:
                shown_s.add(partner)
                spm = S.insts[partner][1]
                print('     %s (schematic %s) drives the same net, but its inputs differ:' % (ln, partner))
                lins = [(x, nmap.get(x)) for x in [lpm[p] for p in GATES[lc]]]
                sins = [spm[p] for p in GATES[lc]]
                left = list(sins)
                extra = []
                for x, mx in lins:
                    if mx in left:
                        left.remove(mx)
                    else:
                        extra.append(x)
                for x, y in zip(extra, left):
                    print('        layout has   : %s' % L.describe(x))
                    print('        schematic has: %s%s' % (S.describe(y), ('   (= layout: %s)' % L.describe(inv[y])) if y in inv else ''))
            else:
                print('     layout gate %s (%s) has no schematic gate with this wiring: out: %s   in: %s' % (
                    ln, KIND[lc], L.describe(lpm['Vout']), ',  '.join(L.describe(lpm[p]) for p in GATES[lc])))
        for sn in unS:
            if sn in shown_s:
                continue
            sc, spm = S.insts[sn]
            print('     schematic gate %s (%s) has no layout gate with this wiring: out: %s   in: %s' % (
                sn, KIND[sc], S.describe(spm['Vout']), ',  '.join(S.describe(spm[p]) for p in GATES[sc])))
        for ln in m['wrong']:
            print('     %s was paired with %s but their nets do not agree' % (ln, imap[ln]))
        for a_, b_ in m['conflicts']:
            print('     net %s of the layout cannot be paired with schematic net %s (already used)' % (a_, b_))
    for la, sb in m['ambiguous']:
        print('   note: these gates look exactly alike from the pins, so they cannot be told apart: layout %s / schematic %s' % (' '.join(la), ' '.join(sb)))
    if m['free_choices'] and not (unL or unS or m['wrong'] or m['conflicts']):
        print('   note: %d gate(s) are interchangeable (the circuit is symmetric there); any pairing of them fits, so which one is called which is arbitrary' % m['free_choices'])
    if swapped:
        print('\n   %d gate(s) have the right two input nets on the WRONG pins (swap the two input wires):' % len(swapped))
        print('     %-15s %-10s %-4s %-38s %s' % ('layout gate', 'schematic', '', 'Vin_A is on now', 'Vin_B is on now'))
        for ln, sn, lc, a_l, b_l in sorted(swapped):
            print('     %-15s %-10s %-4s %-38s %s' % (ln, sn, KIND[lc], L.describe(a_l), L.describe(b_l)))
    if a.v:
        print('\n   gate correspondence (layout -> schematic):')
        for ln in sorted(imap):
            print('     %-16s -> %s' % (ln, imap[ln]))
    ok['wiring'] = not unL and not unS and not m['wrong'] and not m['conflicts'] and ok['gates'] and not m['ambiguous']
    ok['inputs on the right pins'] = not swapped
    if ok['wiring'] and not swapped:
        print('   -> every gate is wired exactly as in the schematic')
    elif ok['wiring']:
        print('   -> the logic is the same as the schematic; only the pin order above differs')
    else:
        print('   -> the wiring differs from the schematic')

    # 4. power ----------------------------------------------------------------------------------
    print('\n4. POWER')
    for p in POWER:
        nets = L.power[p]
        n_g = sum(len(v) for v in nets.values())
        if len(nets) == 1:
            net = list(nets)[0]
            tag = '' if net == p else '   (named %s; the pin %s does not exist yet)' % (net, p) if p not in L.pins else ''
            print('   %-3s all %d gates on one net%s%s' % (p, n_g, ' "%s"' % net, tag))
            ok['power ' + p] = (net == p or p in L.pins)
        else:
            print('   %-3s %d gates sit on %d separate nets (e.g. %s) -> not joined by metal' % (
                p, n_g, len(nets), ', '.join(sorted(nets)[:3])))
            ok['power ' + p] = False
    for net in sorted(set(L.att) & set(n for p in POWER for n in L.power[p])):
        print('   PROBLEM: net %s is on a power pin and on a signal pin (short)' % net)
        ok['no short'] = False
    ok.setdefault('no short', True)

    # 5. transistor lines -------------------------------------------------------------------------
    print('\n5. TRANSISTOR LINES')
    nl, ns = len(L.mlines), len(S.mlines)
    if ns and not nl:
        print('   the schematic still has %d transistor lines that start with "M" (e.g. %s in %s)' % (ns, S.mlines[0][1], S.mlines[0][0]))
        print('   the layout netlist writes its transistors as "X" lines, so netgen would not match them.')
        print("   fix (the one change allowed on the schematic netlist):   sed -i 's/^M\\([^ ]*\\) /XM\\1 /' %s" % a.schematic)
        ok['transistor lines'] = False
    elif nl and not ns:
        print('   the layout netlist has %d transistor lines that start with "M" but the schematic writes them as "X" lines' % nl)
        ok['transistor lines'] = False
    else:
        print('   both sides write the transistors the same way')
        ok['transistor lines'] = True

    # verdict -------------------------------------------------------------------------------------
    print('\nSUMMARY')
    for k, v in ok.items():
        print('   [%s] %s' % ('ok' if v else '!!', k))
    ready = all(ok.values())
    print('\nVERDICT: %s' % ('READY for netgen.' if ready else 'NOT READY - fix the [!!] items above, save, extract, and run this check again.'))
    return 0 if ready else 1


if __name__ == '__main__':
    sys.exit(main())
