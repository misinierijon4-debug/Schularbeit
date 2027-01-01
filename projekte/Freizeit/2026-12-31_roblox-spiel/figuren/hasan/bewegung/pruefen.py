"""Misst die Szenen aus ausgeben.luau am echten Mesh: python pruefen.py <Datenordner> [<Szene> ...]

Rutschen der Füße, Teile im Boden, Hände und Unterarme im Körper, Beine ineinander, Höhe von Kopf und Hut.
"""
import json
import sys
from pathlib import Path

import numpy as np
from scipy import ndimage

STUDIO = Path(__file__).resolve().parent.parent / "Studio"
KERN = dict(Kopf="Head", Kiefer="Jaw", Rumpf="Torso", ArmL1="LeftArm", ArmL2="LeftForearm", ArmL3="LeftHand", ArmR1="RightArm", ArmR2="RightForearm", BeinL1="LeftLeg", BeinL2="LeftShin", BeinR1="RightLeg", BeinR2="RightShin", FussL="LeftFoot", FussR="RightFoot", Schoesse="Coat")
RASTER = 0.05


def netze():
    g = json.loads((STUDIO / "Hasan.gltf").read_text())
    roh = (STUDIO / "Hasan.bin").read_bytes()
    typ = {5126: np.float32, 5125: np.uint32, 5123: np.uint16}

    def lies(i, n):
        a = g["accessors"][i]
        v = g["bufferViews"][a["bufferView"]]
        assert "byteStride" not in v or v["byteStride"] == n * np.dtype(typ[a["componentType"]]).itemsize
        return np.frombuffer(roh, typ[a["componentType"]], a["count"] * n, v.get("byteOffset", 0) + a.get("byteOffset", 0)).reshape(-1, n)

    aus = {}
    for k in g["nodes"]:
        if k["name"] in KERN:
            p = g["meshes"][k["mesh"]]["primitives"][0]
            v = lies(p["attributes"]["POSITION"], 3) + np.array(k["translation"])
            aus[k["name"]] = (v * [-1, 1, -1], lies(p["indices"], 1).reshape(-1, 3))  # Roblox-Achsen
    return aus


def koerper(v, f):
    """Tiefe unter der Oberfläche als Raster. Löcher und offene Ränder werden vorher geschlossen."""
    u = []
    for a in np.linspace(0, 1, 9):
        for b in np.linspace(0, 1 - a, 9):
            u.append((a, b, 1 - a - b))
    p = np.concatenate([a * v[f[:, 0]] + b * v[f[:, 1]] + c * v[f[:, 2]] for a, b, c in u])
    null = v.min(0) - 6 * RASTER
    i = ((p - null) / RASTER).astype(int)
    r = np.zeros(i.max(0) + 7, bool)
    r[tuple(i.T)] = True
    zu = ndimage.binary_closing(r, iterations=2)
    innen = ndimage.binary_fill_holes(zu)
    return null, ndimage.distance_transform_edt(innen) * RASTER


def dreh(q):
    x, y, z, w = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)], [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)], [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


N = netze()
G = {n: koerper(*N[n]) for n in ("Kopf", "Kiefer", "Rumpf", "BeinL1", "BeinR1", "BeinL2", "BeinR2")}
PAARE = [(a, b) for a in ("ArmL2", "ArmL3", "ArmR2") for b in ("Kopf", "Kiefer", "Rumpf", "BeinL1", "BeinR1", "BeinL2", "BeinR2")]
PAARE += [("BeinL2", "BeinR2"), ("FussL", "BeinR2"), ("FussR", "BeinL2"), ("ArmL3", "ArmR2")][:3]
GRENZE = 0.11  # Stoff und Finger dürfen sich berühren, aber nicht durchstecken
ordner = Path(sys.argv[1])
szenen = sys.argv[2:] or [p.stem for p in sorted(ordner.glob("*_*.json"))]
fehler = 0
for name in szenen:
    d = json.loads((ordner / f"{name}.json").read_text())
    tief, kopf, hut, weg = {}, [], [], dict(FussL=0.0, FussR=0.0)
    rutsch, vorher, boden = dict(FussL=0.0, FussR=0.0), {}, (9, None)
    for nr, b in enumerate(d["bilder"]):
        if b["zustand"] == "Enttarnt" and nr / d["fps"] - d["vor"] < 0.15 - 1e-6:
            continue  # da steht noch die Kopie
        L = {k: (dreh(q[3:]), np.array(q[:3])) for k, q in b["teile"].items()}
        P = {n: N[n][0] @ L[KERN[n]][0].T + L[KERN[n]][1] for n in N}
        x, z, g = b["wurzel"]
        W = dreh([0, np.sin(np.radians(g) / 2), 0, np.cos(np.radians(g) / 2)])
        for n, p in P.items():
            if p[:, 1].min() < boden[0]:
                boden = (p[:, 1].min(), f"{n} Bild {nr} {b['zustand']}")
        kopf.append((b["zustand"], L["Head"][0] @ [0, 7, 0] + L["Head"][1]))
        hut.append(P["Kopf"][:, 1].max())
        for n in weg:
            p = P[n] @ W.T + [x, 0, z]
            unten = p[:, 1] < 0.05
            if n in vorher:
                beide = unten & vorher[n][1]
                if beide.any():
                    weg[n] += np.median(np.linalg.norm((p - vorher[n][0])[beide][:, [0, 2]], axis=1))
                    rutsch[n] = max(rutsch[n], weg[n])
                else:
                    weg[n] = 0
            vorher[n] = (p, unten)
        for a, k in PAARE:
            R, o = L[KERN[k]]
            q = (P[a] - o) @ R
            null, t = G[k]
            i = ((q - null) / RASTER).astype(int)
            ok = ((i >= 0) & (i < t.shape)).all(1)
            if ok.any():
                m = t[tuple(i[ok].T)].max()
                if m > GRENZE:
                    tief.setdefault((a, k), []).append((round(float(m), 2), nr))
    y = np.array([k[1][1] for k in kopf if k[0] == "Streife"])
    print(f"\n{name}: rutscht L {rutsch['FussL']:.2f} R {rutsch['FussR']:.2f} | tiefster Punkt {boden[0]:.2f} ({boden[1]}) | Hut bis {max(hut):.2f}" + (f" | Kopf schwankt {np.ptp(y):.3f}" if len(y) else ""))
    fehler += max(rutsch.values()) > 0.15 or boden[0] < -0.08
    for k, v in tief.items():
        fehler += 1
        print(f"   {k[0]} in {k[1]}: {len(v)} Bilder, am tiefsten {max(v)[0]} in Bild {max(v)[1]}, Bilder {[i for _, i in v][:14]}")
print("\nalles sauber" if not fehler else f"\n{fehler} Fehler")
sys.exit(fehler > 0)
