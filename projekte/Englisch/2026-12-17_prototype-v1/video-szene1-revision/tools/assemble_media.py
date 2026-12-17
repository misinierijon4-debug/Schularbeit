#!/usr/bin/env python3
"""Assemble the exact Full-HD export and stereo mix, verifying SHA-256."""
import hashlib
import io
import json
from pathlib import Path
import tempfile
import zipfile

root = Path(__file__).resolve().parents[1]
def sha(data):
    return hashlib.sha256(data).hexdigest()

for destination, spec in json.loads((root / 'Medien/manifest.json').read_text()).items():
    raw = b''.join((root / member).read_bytes() for member in spec['parts'])
    if sha(raw) != spec['packed_sha256']:
        raise SystemExit(f'Unvollständige oder falsche Teile: {destination}')
    data = zipfile.ZipFile(io.BytesIO(raw)).read(Path(destination).name) if spec['zip'] else raw
    if len(data) != spec['bytes'] or sha(data) != spec['sha256']:
        raise SystemExit(f'Falscher Medieninhalt: {destination}')
    dest = root / destination
    dest.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=dest.parent, delete=False) as tmp:
        tmp.write(data)
    Path(tmp.name).replace(dest)
    print(f'{destination} | SHA‑256 {spec["sha256"]}')
