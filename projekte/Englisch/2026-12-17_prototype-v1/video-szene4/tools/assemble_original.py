#!/usr/bin/env python3
"""Reconstruct the already approved full-HD original, without re-encoding."""
import hashlib,json
from pathlib import Path
r=Path(__file__).resolve().parents[1]
e=r/'Export'
m=json.loads((e/'original.json').read_text())
o=r/'out';o.mkdir(exist_ok=True)
tmp=o/(m['name']+'.partial');final=o/m['name'];h=hashlib.sha256()
with tmp.open('wb') as w:
 for i in m['parts']:
  b=(e/i['file']).read_bytes()
  if len(b)!=i['bytes'] or hashlib.sha256(b).hexdigest()!=i['sha256']: raise SystemExit('Ungültiger Teil: '+i['file'])
  h.update(b);w.write(b)
if tmp.stat().st_size!=m['bytes'] or h.hexdigest()!=m['sha256']: raise SystemExit('Ungültiger Master')
tmp.replace(final)
print(final)
