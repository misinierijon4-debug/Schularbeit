"""Kontrollbilder der Kirmes: benutzt karte/ansicht.py und fügt Mond, Himmel und Nebel hinzu.

Start: python karte/kirmes/ansicht.py <teile.json> <Materialordner> <Ausgabe.png> x,y,z zielx,y,z [Optionen]
Optionen wie in karte/ansicht.py, dazu mond=1 (Stärke) und alle=1 (alle GLB-Dateien aus modelle_kirmes laden).

Fehlen im Materialordner Texturen, werden einfache Muster als Ersatz berechnet. Die Bausteine (Boden, Zäune, Rohbau)
sehen damit anders aus als in Roblox. Die 3D-Teile bringen ihre eigenen Texturen mit und sind nicht betroffen.
"""
import glob
import os
import sys

import bpy  # muss vor numpy geladen werden
import numpy as np

HIER = os.path.dirname(os.path.abspath(__file__))
WURZEL = os.path.dirname(os.path.dirname(HIER))
MATERIAL = ("brick", "concrete", "corrodedmetal", "diamondplate", "metal", "slate", "wood", "woodplanks", "cobblestone", "fabric", "glass", "mud", "pebble", "leafygrass", "marble", "foil", "granite", "grass", "sand", "plastic", "rock", "ground", "asphalt")  # fmt: skip


def ersatztexturen(ordner):
    from PIL import Image
    from scipy.ndimage import gaussian_filter

    n = 512
    y, x = np.mgrid[0:n, 0:n] / n
    for nr, name in enumerate(MATERIAL):
        if os.path.exists(f"{ordner}/{name}/diffuse.png"):
            continue
        r = np.random.default_rng(nr)
        h = sum(gaussian_filter(r.standard_normal((n, n)), s, mode="wrap") * s * g for s, g in ((1, 0.5), (4, 0.8), (16, 1), (40, 1)))
        h = (h - h.mean()) / h.std()
        fuge = np.zeros((n, n))
        if name in ("brick", "cobblestone"):
            b, t = (4, 8) if name == "brick" else (7, 7)
            v = y * t
            u = x * b + 0.5 * (np.floor(v) % 2)
            fuge = np.clip(1 - np.minimum(np.minimum(u % 1, 1 - u % 1) * n / b, np.minimum(v % 1, 1 - v % 1) * n / t) / 5, 0, 1)
        elif name == "woodplanks":
            fuge = np.clip(1 - np.minimum(x * 6 % 1, 1 - x * 6 % 1) * n / 6 / 3, 0, 1)
        if name in ("wood", "woodplanks"):
            h = gaussian_filter(r.standard_normal((n, n)), (30, 1.2), mode="wrap")
            h = h / h.std()
        hell = np.clip(0.86 + 0.09 * h - 0.7 * fuge, 0.05, 1.1) * 0.85
        g = np.gradient(gaussian_filter(h * 0.35 - fuge * 4, 1, mode="wrap"))
        metall = name in ("metal", "diamondplate", "foil")
        os.makedirs(f"{ordner}/{name}", exist_ok=True)
        rau = np.clip((0.35 if metall or name in ("glass", "marble") else 0.8) + 0.06 * h, 0.05, 1)

        def speichern(art, r_, g_, b_, a_):
            Image.fromarray((np.clip(np.stack([np.broadcast_to(k, (n, n)) for k in (r_, g_, b_, a_)], -1), 0, 1) * 255).astype("u1")).save(f"{ordner}/{name}/{art}.png")

        speichern("diffuse", hell, hell, hell, 1.0)
        speichern("reflection", 0.7 if metall else 0.0, rau, 0.0, 1.0)
        speichern("normal", 1.0, 0.5 + g[0], 1.0, 0.5 - g[1])
    if not os.path.exists(f"{ordner}/fleck.png"):
        q = np.hypot(x - 0.5, y - 0.5) * 2
        a = np.clip(1 - q, 0, 1) ** 1.3
        Image.fromarray((np.stack([a * 0 + 1, a * 0 + 1, a * 0 + 1, a], -1) * 255).astype("u1")).save(f"{ordner}/fleck.png")


wahl = dict(a.split("=", 1) for a in sys.argv[6:])
ersatztexturen(sys.argv[2])
if wahl.get("alle"):
    sys.argv.append("glb=" + ",".join(sorted(glob.glob(f"{WURZEL}/modelle_kirmes/*.glb"))))
quelle = open(f"{WURZEL}/karte/ansicht.py").read()
ende = "bpy.ops.render.render(write_still=True)"
assert quelle.rstrip().endswith(ende)
exec(compile(quelle.rstrip()[: -len(ende)], "ansicht.py", "exec"))

# Mond: schwaches, kaltes, gerichtetes Licht mit weichem Schatten, dazu ein Hauch Himmel
mond = float(wahl.get("mond", 1)) * 9.0
if mond and not OBEN:  # noqa: F821
    d = bpy.data.lights.new("Mond", "SUN")
    d.energy, d.color, d.angle = 0.075 * mond, (0.5, 0.68, 1.0), 0.03
    o = bpy.data.objects.new("Mond", d)
    o.rotation_euler = Vector((0.55, 0.62, -0.62)).to_track_quat("-Z", "Y").to_euler()  # noqa: F821
    bpy.context.collection.objects.link(o)
    w = bpy.context.scene.world.node_tree.nodes["Background"].inputs[0]
    w.default_value = (0.0016 * mond, 0.0023 * mond, 0.004 * mond, 1)
    for m in bpy.data.materials:  # Nebel leuchtet im Mondlicht bläulich
        for k in m.node_tree.nodes if m.node_tree else []:
            if k.type == "EMISSION" and not k.inputs[0].links:
                k.inputs[0].default_value = (0.0022 * mond, 0.0031 * mond, 0.0052 * mond, 1)
bpy.ops.render.render(write_still=True)
