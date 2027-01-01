"""Rendert Hasan in den Posen des Spiels.

    lune run posen posen.json
    python licht.py posen.json <Zielordner> <Ansicht> [<Ansicht> ...]

Ansichten stehen unten in ANSICHTEN. `atelier` zeigt das Modell neutral, `nacht` mit Taschenlampe wie im Spiel.
"""
import json
import sys
from math import cos, radians, sin
from pathlib import Path

import bpy
import numpy as np
from mathutils import Matrix, Vector

sys.path.insert(0, str(Path(__file__).parent))
from gelenke import KERNE, TEILE

STUDIO = Path(__file__).resolve().parent.parent / "Studio"
B = np.array([[1, 0, 0, 0], [0, 0, -1, 0], [0, 1, 0, 0], [0, 0, 0, 1]], float)

# Zustand, Bild der Pose, Winkel, Zielhöhe, Kamerahöhe, Abstand, Brennweite, Licht, Breite, Höhe
ANSICHTEN = {
    "ruhe_v": ("Ruhe", 3, 0, 4.2, 4.6, 16, 62, "atelier", 520, 900),
    "ruhe_s": ("Ruhe", 3, 62, 4.2, 4.6, 16, 62, "atelier", 620, 900),
    "ruhe_h": ("Ruhe", 3, 200, 4.2, 4.6, 16, 62, "atelier", 620, 900),
    "streife": ("Streife", 9, 30, 4.1, 4.6, 16, 62, "atelier", 620, 900),
    "jagd": ("Jagd", 10, 28, 3.9, 4.4, 16, 56, "atelier", 860, 900),
    "jagd_s": ("Jagd", 15, 88, 3.9, 4.4, 17, 52, "atelier", 1000, 900),
    "horchen": ("Horchen", 14, 30, 4.1, 4.6, 16, 62, "atelier", 620, 900),
    "suche": ("Suche", 20, 32, 3.9, 4.6, 16, 62, "atelier", 760, 900),
    "starren": ("Starren", 46, 0, 4.2, 4.6, 16, 62, "atelier", 620, 900),
    "benommen": ("Benommen", 20, 30, 3.9, 4.6, 16, 62, "atelier", 760, 900),
    "sockel": ("Sockel", 5, 0, 4.4, 4.6, 17, 58, "atelier", 760, 900),
    "erwachen": ("Erwachen", 12, 10, 4.4, 4.6, 17, 58, "atelier", 760, 900),
    "bind": (None, 0, 25, 4.3, 4.6, 16.5, 60, "atelier", 560, 900),
    "maske": (None, 0, 12, 7.15, 7.1, 5, 70, "atelier", 700, 860),
    "fern": ("Streife", 9, 12, 4.1, 4.9, 34, 50, "nacht", 900, 500),
    "gang": ("Jagd", 10, 8, 4.6, 5.0, 11, 32, "nacht", 1200, 680),
    "starr_nacht": ("Starren", 46, 6, 5.3, 5.0, 9, 34, "nacht", 1200, 680),
    "fang": ("Fang", 7, 0, 0, 0, 0, 0, "fang", 1200, 680),
    "fang_biss": ("Fang", 11, 0, 0, 0, 1, 0, "fang", 1200, 680),
}


def winkel(g):
    """CFrame.Angles(x, y, z), umgerechnet auf die glTF-Achsen (180 Grad um y gedreht)"""
    a, b, c = (radians(g[k]) for k in "xyz")
    X = np.array([[1, 0, 0], [0, cos(a), -sin(a)], [0, sin(a), cos(a)]])
    Y = np.array([[cos(b), 0, sin(b)], [0, 1, 0], [-sin(b), 0, cos(b)]])
    Z = np.array([[cos(c), -sin(c), 0], [sin(c), cos(c), 0], [0, 0, 1]])
    d = np.diag([-1, 1, -1])
    return d @ X @ Y @ Z @ d


def kerne(pose):
    """Weltlage jedes Kerns als 4x4 in glTF-Achsen"""
    M = {"HumanoidRootPart": np.eye(4)}
    for kern, gelenk, eltern, punkt, *_ in KERNE:
        g = pose.get(gelenk, dict(x=0, y=0, z=0, hoch=0)) if pose else dict(x=0, y=0, z=0, hoch=0)
        p = np.array(punkt, float)
        T = np.eye(4)
        T[:3, :3] = winkel(g)
        T[:3, 3] = p + [0, g["hoch"], 0] - T[:3, :3] @ p
        M[kern] = M[eltern] @ T
    return M


def main():
    posen = json.load(open(sys.argv[1]))
    ziel = Path(sys.argv[2])
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(STUDIO / "Hasan.gltf"))
    sc = bpy.context.scene
    obj = {n: bpy.data.objects[n] for n in TEILE}
    ruhe = {n: np.array(o.matrix_world) for n, o in obj.items()}
    p = bpy.data.materials["Glut"].node_tree.nodes["Principled BSDF"]
    p.inputs["Emission Strength"].default_value = 2
    sc.render.engine = "CYCLES"
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 3
    sc.view_settings.view_transform = "AgX"
    sc.world = bpy.data.worlds.new("Welt")
    sc.world.use_nodes = True
    welt = sc.world.node_tree.nodes["Background"]
    cam = bpy.data.objects.new("Kamera", bpy.data.cameras.new("Kamera"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    lichter = []

    def licht(art, ort, ziel_, farbe, energie, groesse, **k):
        d = bpy.data.lights.new("Licht", art)
        d.energy, d.color = energie, farbe
        if art == "AREA":
            d.size = groesse
        else:
            d.shadow_soft_size = groesse
        for a, b in k.items():
            setattr(d, a, b)
        o = bpy.data.objects.new("Licht", d)
        sc.collection.objects.link(o)
        o.location = ort
        o.rotation_euler = (Vector(ziel_) - Vector(ort)).to_track_quat("-Z", "Y").to_euler()
        lichter.append(o)

    def grund(farbe, name):
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        q = m.node_tree.nodes["Principled BSDF"]
        q.inputs["Base Color"].default_value = (*farbe, 1)
        q.inputs["Roughness"].default_value = 0.7
        return m

    bpy.ops.mesh.primitive_plane_add(size=200)
    boden = bpy.context.object
    hell, dunkel = grund((0.09, 0.095, 0.11), "Hell"), grund((0.05, 0.048, 0.046), "Dunkel")
    boden.data.materials.append(hell)
    waende = []
    for x, y, d in ((-6.5, -20, (0.5, 80, 24)), (6.5, -20, (0.5, 80, 24)), (0, 12, (13, 0.5, 24))):
        bpy.ops.mesh.primitive_cube_add(size=1, location=(x, y, 0))
        w = bpy.context.object
        w.scale = d
        w.data.materials.append(dunkel)
        waende.append(w)

    for name in sys.argv[3:]:
        zustand, bild, a, th, kh, ab, mm, art, br, ho = ANSICHTEN[name]
        M = kerne(posen[zustand][bild] if zustand else None)
        for n, o in obj.items():
            o.matrix_world = Matrix(B @ M[TEILE[n]] @ np.linalg.inv(B) @ ruhe[n])
        for o in lichter:
            bpy.data.objects.remove(o)
        lichter.clear()
        sc.render.resolution_x, sc.render.resolution_y = br, ho
        a = radians(a)
        if art == "fang":
            # Kamera und Lampe wie in Jumpscare.luau: Gesicht bei Abstand 2,3 bzw. 1,5
            r = lambda g: winkel(dict(x=g, y=0, z=0))
            gesicht = np.array([0, 3.55, 0]) + r(-20) @ (np.array([0, 2.57, 0.12]) + r(20) @ np.array([0, 0.85, 0.6]))
            q = (B[:3, :3] @ gesicht) + np.array([0, -(1.5 if ab else 2.3), 0])
            cam.location = Vector(q)
            cam.rotation_euler = (radians(90), 0, 0)
            cam.data.sensor_fit = "VERTICAL"
            cam.data.sensor_height = 24
            cam.data.lens = 12 / np.tan(radians(35))
            licht("POINT", q + np.array([0, 0.6, -0.6]), (0, 0, 0), (1, 0.75, 0.59), 55, 0.1)
        else:
            cam.data.sensor_fit = "AUTO"
            cam.data.sensor_height = 24
            cam.data.lens = mm
            cam.location = (ab * sin(a), -ab * cos(a), kh)
            cam.rotation_euler = (Vector((0, 0 if zustand != "Jagd" else -0.8, th)) - cam.location).to_track_quat("-Z", "Y").to_euler()
        cam.data.clip_start = 0.05
        nacht = art != "atelier"
        for w in waende:
            w.hide_render = not nacht
        boden.data.materials[0] = dunkel if nacht else hell
        if nacht:
            welt.inputs[0].default_value = (0.05, 0.065, 0.1, 1)
            welt.inputs[1].default_value = 0.35
            auge = obj["Glut"].matrix_world.translation
            licht("POINT", auge + Vector((0, -0.12, 0)), (0, 0, 0), (1, 0.3, 0.05), 1.2, 0.05)
            if art == "nacht":
                licht("SPOT", cam.location + Vector((0.5, 0, -0.7)), (0, 0, th), (1, 0.93, 0.8), 2600 if ab < 20 else 7000, 0.08, spot_size=radians(46), spot_blend=0.7)
            sc.view_settings.look = "None"
        else:
            welt.inputs[0].default_value = (0.3, 0.33, 0.4, 1)
            welt.inputs[1].default_value = 0.55
            c, s_ = cos(a), sin(a)
            um = lambda x, y, z: (x * c - y * s_, x * s_ + y * c, z)
            licht("AREA", um(-5, -9, 9), (0, 0, 4.6), (1, 0.93, 0.85), 1500, 2)
            licht("AREA", um(6, 5, 8), (0, 0, 5), (0.5, 0.68, 1), 1500, 2)
        sc.cycles.samples = 20 if not nacht else 40
        sc.render.filepath = str(ziel / f"{name}.png")
        bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    main()
