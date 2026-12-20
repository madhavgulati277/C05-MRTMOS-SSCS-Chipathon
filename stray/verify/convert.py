from pathlib import Path
import re,subprocess
p=Path('schematic.spice').read_text()
subckts={x.lower() for x in re.findall(r'(?mi)^\.subckt\s+(\S+)',p)}
out=[]
for line in p.splitlines():
 if line.startswith('X') and line.split()[-1].lower() in subckts: line='x'+line[1:]
 if line.startswith('D'):
  m=re.fullmatch(r"(D\S+ .*?) area='(\d+)u \* 0.9u ' pj='2\*\2u \+ 2\*0.9u '",line)
  assert m,line
  n=int(m[2]);line=f'{m[1]} area={0.9*n:.1f}e-12 pj={2*n+1.8:.1f}e-6'
 out.append(line)
Path('syntax.spice').write_text('\n'.join(out)+'\n')
subprocess.run(['python3','../pdk/lvs/gf180_xschem_klayout_spice_convert.py','syntax.spice','-o','converted.spice'],check=True)
