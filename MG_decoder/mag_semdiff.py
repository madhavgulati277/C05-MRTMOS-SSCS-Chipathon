#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
mag_semdiff.py  -  read-only, order-independent comparison of two Magic .mag files of ONE cell
(use it on the backup made by decoder_relabel.tcl and on the file after the script).

    python3 mag_semdiff.py BEFORE.mag AFTER.mag

A plain `diff` of two .mag files is useless after Magic re-saves: it re-orders the `use` blocks, rewrites
the timestamp, adds a checkpaint section and may re-cut the metal rectangles.  This script compares what
matters instead:

  1. instances : same cells, same names, same positions?          (nothing moved, nothing added or lost)
  2. paint     : per layer, the AREA that was added / removed      (not the way Magic cut it into rectangles)
  3. labels    : port by port, old text -> new text, layer and position

Exit code 0 = nothing but labels and added paint changed, 1 = something else changed, 2 = bad input.
"""
import re
import sys
from collections import OrderedDict, defaultdict


def parse(path):
    d = {'tech': None, 'scale': None, 'paint': defaultdict(list), 'inst': OrderedDict(), 'labels': [], 'other': []}
    sect, cur_inst, cur_lab = None, None, None
    for ln in open(path, errors='replace').read().splitlines():
        t = ln.split()
        if not t:
            continue
        if ln.startswith('<<'):
            sect = ln.strip('< >').strip()
            cur_inst = cur_lab = None
            continue
        k = t[0]
        if k == 'tech':
            d['tech'] = ' '.join(t[1:])
        elif k == 'magscale':
            d['scale'] = ' '.join(t[1:])
        elif k == 'timestamp':
            continue
        elif sect == 'labels':
            if k in ('rlabel', 'flabel'):
                cur_lab = {'kind': k, 'layer': t[1], 'rect': tuple(int(x) for x in t[2:6]), 'pos': t[6] if k == 'rlabel' else '',
                           'text': ' '.join(t[7:]) if k == 'rlabel' else ' '.join(t[-1:]), 'port': None}
                d['labels'].append(cur_lab)
            elif k == 'port' and cur_lab is not None:
                cur_lab['port'] = (int(t[1]), ' '.join(t[2:]))
            else:
                d['other'].append(ln)
        elif k == 'use':
            cur_inst = {'cell': t[1], 'name': t[2] if len(t) > 2 else '', 'transform': None, 'box': None}
            d['inst'][cur_inst['name'] or ('#%d' % len(d['inst']))] = cur_inst
        elif k == 'transform' and cur_inst is not None:
            cur_inst['transform'] = tuple(int(x) for x in t[1:7])
        elif k == 'box' and cur_inst is not None:
            cur_inst['box'] = tuple(int(x) for x in t[1:5])
        elif k == 'rect' and sect not in (None, 'labels', 'end', 'checkpaint'):
            d['paint'][sect].append(tuple(int(x) for x in t[1:5]))
    return d


def cover(rects, xs, ys):
    xi = dict((x, i) for i, x in enumerate(xs))
    yi = dict((y, i) for i, y in enumerate(ys))
    cells = set()
    for x1, y1, x2, y2 in rects:
        for i in range(xi[min(x1, x2)], xi[max(x1, x2)]):
            for j in range(yi[min(y1, y2)], yi[max(y1, y2)]):
                cells.add((i, j))
    return cells


def boxes(cells, xs, ys):
    """merge a set of grid cells into a few rectangles (row strips, then stacked when equal)"""
    rows = defaultdict(list)
    for i, j in sorted(cells):
        rows[j].append(i)
    strips = []
    for j in sorted(rows):
        run = None
        for i in rows[j]:
            if run and i == run[1] + 1:
                run[1] = i
            else:
                if run:
                    strips.append((run[0], run[1], j, j))
                run = [i, i]
        strips.append((run[0], run[1], j, j))
    merged = []
    for s in strips:
        for m in merged:
            if m[0] == s[0] and m[1] == s[1] and m[3] + 1 == s[2]:
                m[3] = s[3]
                break
        else:
            merged.append(list(s))
    return [(xs[m[0]], ys[m[2]], xs[m[1] + 1], ys[m[3] + 1]) for m in merged]


def main():
    if len(sys.argv) != 3:
        print(__doc__)
        return 2
    try:
        a, b = parse(sys.argv[1]), parse(sys.argv[2])
    except IOError as e:
        print('ERROR: %s' % e)
        return 2
    print('MAG COMPARE   before: %s\n              after : %s\n' % (sys.argv[1], sys.argv[2]))
    changed_other = False

    print('0. HEADER')
    same = (a['tech'], a['scale']) == (b['tech'], b['scale'])
    print('   tech %s, magscale %s  ->  %s' % (b['tech'], b['scale'], 'same as before' if same else 'DIFFERENT (before: %s, %s)' % (a['tech'], a['scale'])))
    changed_other |= not same

    print('\n1. INSTANCES (cell instances placed in this cell)')
    ia = dict((n, (v['cell'], v['transform'], v['box'])) for n, v in a['inst'].items())
    ib = dict((n, (v['cell'], v['transform'], v['box'])) for n, v in b['inst'].items())
    gone, new = sorted(set(ia) - set(ib)), sorted(set(ib) - set(ia))
    moved = sorted(n for n in set(ia) & set(ib) if ia[n] != ib[n])
    print('   before %d, after %d' % (len(ia), len(ib)))
    for n in gone:
        print('   REMOVED  %s (%s)' % (n, ia[n][0]))
    for n in new:
        print('   ADDED    %s (%s)' % (n, ib[n][0]))
    for n in moved:
        print('   CHANGED  %s: before %s  after %s' % (n, ia[n][1:], ib[n][1:]))
    if not (gone or new or moved):
        print('   -> identical: every instance has the same name, cell and position (Magic only re-ordered them)')
    changed_other |= bool(gone or new or moved)

    print('\n2. PAINT in this cell (area, not rectangles)')
    added_total = 0
    for layer in sorted(set(a['paint']) | set(b['paint'])):
        ra, rb = a['paint'].get(layer, []), b['paint'].get(layer, [])
        xs = sorted(set(c for r in ra + rb for c in (r[0], r[2])))
        ys = sorted(set(c for r in ra + rb for c in (r[1], r[3])))
        ca, cb = cover(ra, xs, ys), cover(rb, xs, ys)
        add, rem = cb - ca, ca - cb
        if not add and not rem:
            print('   %-8s unchanged' % layer)
            continue
        for kind, cells in (('ADDED  ', add), ('REMOVED', rem)):
            for (x1, y1, x2, y2) in boxes(cells, xs, ys):
                print('   %-8s %s  rect %d %d %d %d' % (layer, kind, x1, y1, x2, y2))
        added_total += len(boxes(add, xs, ys))
        changed_other |= bool(rem)
    if added_total == 0 and not changed_other:
        print('   -> no paint changed')

    print('\n3. LABELS AND PORTS (matched by port number)')
    pa = dict((l['port'][0], l) for l in a['labels'] if l['port'])
    pb = dict((l['port'][0], l) for l in b['labels'] if l['port'])
    print('   before %d labels (%d ports), after %d labels (%d ports)' % (len(a['labels']), len(pa), len(b['labels']), len(pb)))
    print('   %-5s %-12s %-12s %-9s %-26s %s' % ('port', 'before', 'after', 'layer', 'rect (after)', 'direction'))
    for n in sorted(set(pa) | set(pb)):
        la, lb = pa.get(n), pb.get(n)
        if la and lb:
            tag = '' if la['text'] == lb['text'] else '   <- renamed'
            if la['text'] == lb['text'] and (la['layer'], la['rect']) != (lb['layer'], lb['rect']):
                tag = '   <- label moved'
            print('   %-5d %-12s %-12s %-9s %-26s %s%s' % (n, la['text'], lb['text'], lb['layer'], ' '.join(str(x) for x in lb['rect']), lb['port'][1], tag))
        elif la:
            print('   %-5d %-12s %-12s   <- PORT REMOVED' % (n, la['text'], '-'))
            changed_other = True
        else:
            print('   %-5d %-12s %-12s %-9s %-26s %s   <- new port' % (n, '-', lb['text'], lb['layer'], ' '.join(str(x) for x in lb['rect']), lb['port'][1]))
    noport_a = [l for l in a['labels'] if not l['port']]
    noport_b = [l for l in b['labels'] if not l['port']]
    for l in noport_b:
        print('   (label without a port: %s on %s)' % (l['text'], l['layer']))
    texts = [l['text'] for l in b['labels']]
    dup = sorted(set(t for t in texts if texts.count(t) > 1))
    if dup:
        print('   WARNING: the same text is used on more than one label: %s' % ' '.join(dup))
        changed_other = True
    print('\nRESULT: %s' % ('only labels/ports changed and paint was added - nothing was moved or removed.' if not changed_other
                            else 'something other than labels and added paint changed - look at the lines marked above.'))
    return 1 if changed_other else 0


if __name__ == '__main__':
    sys.exit(main())
