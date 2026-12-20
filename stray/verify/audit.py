"""Compare the actual GDSII outputs. Run with python3 audit.py original.gds revised.gds"""
import klayout.db as k
import sys
from collections import Counter
from functools import lru_cache
from pathlib import Path
import re
if not __debug__: raise RuntimeError('Run without -O to enable assertions.')
chip='MRTMOS_chip_final'
capname='cap_mim_2p0fF_BE8D2G'
class Export:
 def __init__(self,p):
  self.layout=k.Layout()
  self.layout.read(p)
  self.top=self.layout.top_cell()
  self.cap=self.layout.cell(capname)
  self.inst=[i.trans for i in self.top.each_inst() if i.cell.name==capname]
  assert self.top.name==chip and self.layout.dbu==.001 and len(self.inst)==3
 def shapes(self,c,n,d=0):
  return k.Region(c.begin_shapes_rec(self.layout.layer(n,d))).merged()
 @lru_cache(None)
 def __call__(self,n,d=0):
  return self.shapes(self.top,n,d)
 def texts(self):
  return Counter((l.layer,l.datatype,x.string,x.trans.to_s())for l in self.layout.layer_infos() for x in k.Texts(self.top.begin_shapes_rec(self.layout.layer(l))).each())
 def array(self,n,d=0):
  return self.shapes(self.cap,n,d)
a,b=[Export(p)for p in sys.argv[1:3]]
def same(msg,r,s):
 delta=r^s
 assert delta.is_empty(),(msg,delta.size(),delta.area(),delta.bbox())
 print('PASS',msg)
assert a.texts()==b.texts()
print('PASS all %d GDS labels with transforms and layers unchanged'%sum(a.texts().values()))
for e in (a,b):
 plate=e(75)
 assert plate.size()==9 and all(p.is_box() and p.bbox().width()==p.bbox().height()==100000 for p in plate.each())
 print('9 x 100.00 x 100.00 um, total area %.0f um^2'%(plate.area()*1e-6))
 squares=sorted(p.bbox()for p in e.array(46).each())
 gaps=[(t.bottom-s.top)/1e3 for s,t in zip(squares,squares[1:])]
 assert gaps==([.60]*2 if e is a else [1.35]*2)
 print('M4 gaps in each of three banks (um)',gaps)
 print('Via3 on M4 regions connected to a plate',e(40).interacting(e(46).interacting(e(75))).size(),'inside FuseTop',e(40).interacting(e(75)).size())
for t in a.inst:
 assert t*k.Trans(0,-1500) in b.inst
print('PASS the same bank orientations and anchored positive ends')
for n,d in [(46,0),(75,0),(117,5),(41,0)]:
 translated=k.Region()
 grouped=sorted(r.bbox()for r in a.array(46).each())
 for i,bb in enumerate(grouped):
  r=a.array(n,d)&k.Region(bb)
  if n==41: assert r.size()==17354, r.size()
  translated+=r.moved(0,750*i)
 same('Each square translated intact on %s/%s'%(n,d),translated,b.array(n,d))
# Compare M5 under a piecewise translation at the midpoints of both gaps.
prior=a.array(81)
after=k.Region()
for i,(y1,y2) in enumerate([(-200000,-50900),(-50900,50900),(50900,200000)]):
 after+=(prior&k.Region(k.Box(-60000,y1,60000,y2))).moved(0,750*i)
 if i<2:
  strips=prior&k.Region(k.Box(-60000,y2,60000,y2+750))
  after+=strips.moved(0,750*i)
same('Only original M5 links lengthened across the two wider gaps',after,b.array(81))
for layer in [30,33,34,35,36,38,40,42,49,110,112,115,166,204]:
 dtype={110:5,112:1,115:5,166:5}.get(layer,0)
 same('Whole chip %s/%s unchanged'%(layer,dtype),a(layer,dtype),b(layer,dtype))
same('Gate geometry unchanged',a(30)&a(22),b(30)&b(22))
same('N-type active outside N-well unchanged',(a(22)&a(32))-a(21),(b(22)&b(32))-b(21))
same('P-type active inside N-well unchanged',a(22)&a(31)&a(21),b(22)&b(31)&b(21))
def taps(l):
 return [l(22)&l(32)&l(21),(l(22)&l(31))-l(21)]
for p,q in zip(taps(a),taps(b)):
 assert (p-q).is_empty() and (q-p).merged().not_interacting(p).is_empty()
 assert p.size()==q.size(),(p.size(),q.size())
print('PASS tap extensions are continuous with existing taps and counts unchanged')
slots=b(36,3)
assert slots.size()==3 and (slots-b(36)).is_empty()
assert (slots.sized(200)&(b(35)|b(38))).is_empty()
assert (b(36)-slots).merged().size()==b(36).size()
print('PASS 3 M2 slot markers inside M2 with no Via1 or Via2 overlap. M2 component count unchanged after subtracting slots.')
assert (b(62)-a(62)).merged().size()==21
print('PASS 21 HRES joins exported')
# Discard only the MiM cell contents in these in-memory copies to isolate all external routing.
for e in [a,b]:
 for n in [41,46,81]:
  e.cap.shapes(e.layout.layer(n,0)).clear()
for n in [41,46,81]:
 same('External routing unchanged on %s/0'%n,a.shapes(a.top,n),b.shapes(b.top,n))
if len(sys.argv)>=5:
 db1=k.LayoutVsSchematic()
 db2=k.LayoutVsSchematic()
 db1.read(sys.argv[3])
 db2.read(sys.argv[4])
 assert k.NetlistComparer().compare(db1.netlist(),db2.netlist())
 print('PASS pre- and post-change KLayout layout extractions are equivalent. This is a regression check, separate from schematic LVS.')
