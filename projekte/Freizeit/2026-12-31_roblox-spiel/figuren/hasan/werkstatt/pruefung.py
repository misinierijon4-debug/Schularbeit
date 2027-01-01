"""Prüft die fertigen Dateien: python pruefung.py posen.json

Liest glTF neu ein, zählt Dreiecke, prüft UV und Texturen und stellt die Figur in jede Spielpose.
"""
import json
import sys
from pathlib import Path

import bpy
import numpy as np
from PIL import Image

from gelenke import TEILE
from licht import B, STUDIO, kerne

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(STUDIO / "Hasan.gltf"))
masse = json.loads((STUDIO / "messung.json").read_text())
objekte = {o.name: o for o in bpy.data.objects if o.type == "MESH"}
assert set(objekte) == set(TEILE) == set(masse), set(objekte) ^ set(TEILE)
summe, punkte = 0, {}
for name, o in objekte.items():
    me = o.data
    assert not me.validate(verbose=True), name
    n = len(me.polygons)
    summe += n
    assert n <= 20000, f"{name} hat {n} Dreiecke"
    v = np.zeros(len(me.vertices) * 3, np.float32)
    me.vertices.foreach_get("co", v)
    v = v.reshape(-1, 3)
    v = np.c_[v, np.ones(len(v))] @ np.array(o.matrix_world).T @ np.linalg.inv(B).T
    punkte[name] = v
    mitte = (v[:, :3].min(0) + v[:, :3].max(0)) / 2
    assert np.abs(mitte - masse[name][0]).max() < 1e-3, f"{name}: Mitte {mitte}"
    if name != "Glut":
        uv = np.zeros(len(me.loops) * 2, np.float32)
        me.uv_layers[0].data.foreach_get("uv", uv)
        assert uv.min() > -1e-4 and uv.max() < 1.0001, f"{name}: UV außerhalb"
assert len(bpy.data.materials) == 3
bilder = sorted(STUDIO.glob("K*_*.*"))
assert len(bilder) == 6
for b in bilder:
    assert Image.open(b).size == (2048, 2048), f"{b.name} ist nur ein Entwurf"
print(f"{len(objekte)} Meshes, {summe} Dreiecke, 2 Materialien mit je 3 Texturen, {sum(b.stat().st_size for b in bilder) / 1e6:.1f} MB Texturen")

posen = json.loads(Path(sys.argv[1]).read_text())
fehler = []
for zustand, reihe in posen.items():
    tief, hoch, fuss, hand = 9, 0, [], 9
    for pose in reihe:
        M = kerne(pose)
        y = {n: (p @ M[TEILE[n]].T)[:, 1] for n, p in punkte.items()}
        fuss.append(min(y["FussL"].min(), y["FussR"].min()))
        hand = min(hand, y["ArmL3"].min(), y["ArmR2"].min())
        hoch = max(hoch, max(q.max() for q in y.values()))
    print(f"{zustand:10s} Kopfhöhe bis {hoch:4.2f}  tiefster Fuß {min(fuss):5.2f} bis {max(fuss):5.2f}  tiefste Hand {hand:5.2f}")
    if zustand != "Sockel" and hoch > 9:  # auf dem Sockel winkt er, dort ist keine Tür
        fehler.append(f"{zustand}: {hoch:.2f} Studs hoch, Türen haben 9")
    if min(fuss) < -0.08:
        fehler.append(f"{zustand}: Fuß steckt {-min(fuss):.2f} im Boden")
    if hand < -0.02:
        fehler.append(f"{zustand}: Hand steckt {-hand:.2f} im Boden")
assert not fehler, "\n".join(fehler)
