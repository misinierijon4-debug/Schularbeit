#!/usr/bin/env python3
"""Recreate and verify a release MP4 split into GitHub-friendly binary chunks."""
import argparse, hashlib, json, os, shutil, tempfile
from pathlib import Path
BASE = Path(__file__).resolve().parent
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--manifest',type=Path,default=BASE/'Export'/'manifest.json')
p.add_argument('--output',type=Path)
o=p.parse_args()
manifest=o.manifest.resolve()
q=json.loads(manifest.read_text())
out=o.output or (BASE/q['filename'])
out.parent.mkdir(parents=True,exist_ok=True)
if out.exists():
    with out.open('rb') as h:
        if hashlib.file_digest(h,'sha256').hexdigest()==q['sha256']:
            print(out,'bereits vollständig verifiziert')
            raise SystemExit(0)
    raise SystemExit(f'Zieldatei existiert mit anderem Inhalt: {out}')
with tempfile.NamedTemporaryFile(dir=out.parent,prefix='.prototype-',delete=False) as t:
    temp=Path(t.name)
    try:
        for i in q['parts']:
            x=manifest.parent/i['name']
            with x.open('rb') as f:
                if x.stat().st_size!=i['bytes'] or hashlib.file_digest(f,'sha256').hexdigest()!=i['sha256']:
                    raise ValueError(f'Teil ist unvollständig oder verändert: {x.name}')
                f.seek(0)
                shutil.copyfileobj(f,t,length=1024**2)
        t.flush()
        os.fsync(t.fileno())
        with temp.open('rb') as f:
            if temp.stat().st_size!=q['bytes'] or hashlib.file_digest(f,'sha256').hexdigest()!=q['sha256']:
                raise ValueError('Der zusammengefügte Film ist unvollständig oder falsch.')
        temp.replace(out)
    finally:
        temp.unlink(missing_ok=True)
print(f'{out} | SHA‑256 {q["sha256"]}')
