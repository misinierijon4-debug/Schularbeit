"""Zeigen die Flächen eines GLB nach außen? Roblox zeigt jede Fläche nur von einer Seite, ein auf links gedrehtes
Modell sieht dort durchsichtig aus. Blender-Bilder verraten das nicht, sie zeigen beide Seiten.

python werkzeug/flaechen.py DATEI.glb …             prüft, Ende mit Fehler bei falschen Modellen
python werkzeug/flaechen.py --drehen DATEI.glb …    dreht falsche Teile richtig herum (Ecken und Normalen)
"""
import json
import struct
import sys

import numpy as np

TYP = {5121: np.uint8, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
ZAHL = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}


def laden(datei):
    roh = bytearray(open(datei, "rb").read())
    n = struct.unpack("<I", roh[12:16])[0]
    return roh, json.loads(roh[20 : 20 + n]), 28 + n


def feld(roh, j, anfang, nr):
    a = j["accessors"][nr]
    v = j["bufferViews"][a["bufferView"]]
    k, t = ZAHL[a["type"]], TYP[a["componentType"]]
    assert v.get("byteStride") in (None, k * t().itemsize)
    ort = anfang + v.get("byteOffset", 0) + a.get("byteOffset", 0)
    return np.frombuffer(roh, t, a["count"] * k, ort).reshape(-1, k)


def rauminhalt(p, i):
    """Mit Vorzeichen, um die Mitte gerechnet. Negativ: Die Flächen zeigen nach innen."""
    q = p.astype(float) - p.mean(0)
    return (q[i[:, 0]] * np.cross(q[i[:, 1]], q[i[:, 2]])).sum() / 6


def offen(p, i):
    """Anteil der Kanten ohne Gegenstück. Nur bei (fast) geschlossenen Teilen sagt der Rauminhalt etwas aus."""
    _, ecke = np.unique(np.round(p, 4), axis=0, return_inverse=True)
    e = ecke.ravel()[i]
    k = np.concatenate([e[:, [0, 1]], e[:, [1, 2]], e[:, [2, 0]]]).astype(np.int64)
    gross = k.max() + 1
    return (~np.isin(k[:, 0] * gross + k[:, 1], k[:, 1] * gross + k[:, 0])).mean()


def main():
    drehen = "--drehen" in sys.argv
    falsch = 0
    for datei in [x for x in sys.argv[1:] if x != "--drehen"]:
        roh, j, anfang = laden(datei)
        namen = []
        for m in j["meshes"]:
            for teil in m["primitives"]:
                p = feld(roh, j, anfang, teil["attributes"]["POSITION"])
                i = feld(roh, j, anfang, teil["indices"]).reshape(-1, 3)
                if rauminhalt(p, i) < 0 and offen(p, i) < 0.035:
                    namen.append(m["name"])
                    if drehen:
                        i[:, [1, 2]] = i[:, [2, 1]].copy()
                        feld(roh, j, anfang, teil["attributes"]["NORMAL"])[:] *= -1
        if namen:
            print(datei, "auf links:", len(namen), "von", len(j["meshes"]), ", ".join(namen))
        if namen and drehen:
            open(datei, "wb").write(roh)
        falsch += len(namen)
    sys.exit(1 if falsch and not drehen else 0)


if __name__ == "__main__":
    main()
