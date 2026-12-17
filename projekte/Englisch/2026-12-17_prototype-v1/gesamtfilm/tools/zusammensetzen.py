#!/usr/bin/env python3
"""Fertigen Film in GitHub-taugliche Teile zerlegen oder daraus wiederherstellen.

  python3 tools/zusammensetzen.py            # Teile aus Medien/ prüfen und MP4 wiederherstellen
  python3 tools/zusammensetzen.py --teilen   # Prototype-V1-Gesamtfilm.mp4 in Medien/ zerlegen

Jeder Teil und das Ergebnis werden per SHA-256 geprüft (Medien/manifest.json).
"""
import hashlib
import json
import sys
from pathlib import Path

G = Path(__file__).resolve().parents[1]
FILM = G / "Prototype-V1-Gesamtfilm.mp4"
MEDIEN = G / "Medien"
MANIFEST = MEDIEN / "manifest.json"
SIZE = 45 * 1024 * 1024  # unter der 50-MB-Warnschwelle von GitHub


def sha(b):
    return hashlib.sha256(b).hexdigest()


if "--teilen" in sys.argv:
    data = FILM.read_bytes()
    MEDIEN.mkdir(exist_ok=True)
    for old in MEDIEN.glob(FILM.name + ".part*"):
        old.unlink()
    parts = []
    for i in range(0, len(data), SIZE):
        chunk = data[i:i + SIZE]
        name = f"{FILM.name}.part{i // SIZE + 1:02d}"
        (MEDIEN / name).write_bytes(chunk)
        parts.append({"file": name, "bytes": len(chunk), "sha256": sha(chunk)})
    MANIFEST.write_text(json.dumps({"name": FILM.name, "bytes": len(data), "sha256": sha(data),
                                    "parts": parts}, indent=1) + "\n")
    print(f"{len(parts)} Teile in {MEDIEN}")
else:
    m = json.loads(MANIFEST.read_text())
    h = hashlib.sha256()
    tmp = FILM.with_suffix(".mp4.partial")
    with tmp.open("wb") as w:
        for p in m["parts"]:
            b = (MEDIEN / p["file"]).read_bytes()
            if len(b) != p["bytes"] or sha(b) != p["sha256"]:
                sys.exit("Ungültiger Teil: " + p["file"])
            h.update(b)
            w.write(b)
    if tmp.stat().st_size != m["bytes"] or h.hexdigest() != m["sha256"]:
        tmp.unlink()
        sys.exit("Prüfsumme des Films stimmt nicht")
    tmp.replace(FILM)
    print(f"{FILM} | SHA-256 {m['sha256']}")
