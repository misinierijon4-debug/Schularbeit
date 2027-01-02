"""Malt die Bilderreihe für den Kunstraum: Roan (die Spielfigur) kommt den Flur entlang, auf jedem Bild ist er näher.

Start: python roanbilder.py <Roan_Bewegt.glb> <Zielordner> [Nummer ...]
Roan_Bewegt.glb liegt auf dem Zweig erijon/anim-roan unter figuren/roan/. Erst wird die Szene berechnet, dann Pinselstrich
für Pinselstrich in Ölfarbe nachgemalt. Es steckt kein Foto darin.
"""
import bpy  # muss zuerst geladen werden

import math
import os
import sys

import numpy as np
from mathutils import Matrix, Vector
from PIL import Image
from scipy.ndimage import gaussian_filter, sobel

ROAN, ZIEL = sys.argv[1:3]
# Abstand, Blickhöhe auf ihn, Brennweite (Grad), Gesicht
BILDER = {
    1: (40, 3.6, 46, "strich"),
    2: (25, 4.0, 46, "strich"),
    3: (15, 4.6, 46, "laecheln"),
    4: (9.2, 5.4, 46, "laecheln"),
    5: (5.4, 6.9, 44, "laecheln"),
    6: (3.3, 7.25, 40, "runde_augen"),
    7: (None, 3.6, 46, None),
}
NUR = [int(a) for a in sys.argv[3:]] or list(BILDER)
B, H = 704, 912


def material(name, farbe, rau=0.7, karo=None):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links
    p = n["Principled BSDF"]
    p.inputs["Base Color"].default_value = (*farbe, 1)
    p.inputs["Roughness"].default_value = rau
    if karo:
        t, k = n.new("ShaderNodeTexChecker"), n.new("ShaderNodeTexCoord")
        t.inputs["Scale"].default_value = karo[0]
        t.inputs["Color1"].default_value, t.inputs["Color2"].default_value = (*farbe, 1), (*karo[1], 1)
        l.new(k.outputs["Object"], t.inputs["Vector"])
        l.new(t.outputs[0], p.inputs["Base Color"])
    return m


def kasten(x1, x2, y1, y2, z1, z2, m):
    bpy.ops.mesh.primitive_cube_add(size=1, location=((x1 + x2) / 2, (y1 + y2) / 2, (z1 + z2) / 2))
    o = bpy.context.object
    o.scale = (x2 - x1, y2 - y1, z2 - z1)
    bpy.ops.object.transform_apply(location=True, scale=True)
    o.data.materials.append(m)
    return o


def licht(ort, farbe, kraft, groesse=1.5):
    d = bpy.data.lights.new("L", "AREA")
    d.color, d.energy, d.size = farbe, kraft, groesse
    o = bpy.data.objects.new("L", d)
    o.location = ort
    bpy.context.collection.objects.link(o)


def szene(nr):
    """Flur entlang +Y, der Maler steht bei Y = 0."""
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)
    abstand, hoch, winkel, gesicht = BILDER[nr]
    putz, sockel = material("Putz", (0.5, 0.4, 0.2)), material("Sockel", (0.06, 0.16, 0.13))
    holz, spind = material("Holz", (0.12, 0.05, 0.02)), material("Spind", (0.07, 0.14, 0.2), 0.4)
    boden = material("Boden", (0.5, 0.42, 0.24), 0.35, (0.38, (0.07, 0.1, 0.09)))
    kasten(-7, 7, -6, 62, -1, 0, boden)
    kasten(-7, 7, -6, 62, 14, 15, putz)
    for s in (-1, 1):
        kasten(s * 7, s * 8, -6, 62, 4.4, 14, putz)
        kasten(s * 6.9, s * 8, -6, 62, 0, 4.4, sockel)
        kasten(s * 6.75, s * 7.1, -6, 62, 4.3, 4.7, holz)
    kasten(-7, 7, 62, 63, 0, 14, putz)
    kasten(-3, 3, 61.7, 62.2, 0, 10, material("Schwarz", (0.002, 0.002, 0.003)))
    for i in range(9):  # Spinde links
        kasten(-6.9, -5.3, 14 + i * 2.2, 16.05 + i * 2.2, 0.3, 7.4, spind)
    glut = material("Fenster", (0, 0, 0))
    glut.node_tree.nodes["Principled BSDF"].inputs["Emission Color"].default_value = (0.95, 0.5, 0.13, 1)
    glut.node_tree.nodes["Principled BSDF"].inputs["Emission Strength"].default_value = 1.3
    for y in (9, 25, 41):  # Fenster rechts, Abendlicht
        kasten(6.7, 6.95, y, y + 7, 4.9, 11.4, holz)
        for a in (0.4, 3.7):
            for z in (5.3, 8.5):
                kasten(6.6, 6.8, y + a, y + a + 2.9, z, z + 2.6, glut)
        licht((5.9, y + 3.5, 8.6), (1, 0.55, 0.2), 260, 4)
    licht((0, 8, 13.4), (1, 0.85, 0.6), 500, 3)
    licht((0, 33, 13.4), (0.6, 0.85, 0.9), 320, 3)
    licht((-2, -3, 9), (1, 0.8, 0.6), 420, 4)
    if abstand:
        bpy.ops.import_scene.gltf(filepath=ROAN)
        arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
        mass = 8.5 / 3.77
        arm.matrix_world = Matrix.Translation((0, abstand, 0)) @ Matrix.Scale(mass, 4) @ arm.matrix_world
        felder = ("AugeL", "AugeR", "BraueL", "BraueR", "Nase", "Mund1", "Mund2", "Mund3", "Mund4", "GlutL", "GlutR")
        da = {o.name for o in bpy.data.objects}
        for o in bpy.data.objects:
            teil, _, art = o.name.partition("_")
            if teil in felder:
                will = gesicht if f"{teil}_{gesicht}" in da else "laecheln"
                o.hide_render = art != will
            if o.name.startswith(("Gesicht_jagd", "Krawatte_jagd", "Klassenbuch", "Lesebaend", "Icosphere")):
                o.hide_render = True
        for name, dreh in (("Kopf", (0, 0.1 if nr % 2 else -0.08, 0)), ("Oberarm.L", (0.0, 0, 0.2)), ("Oberarm.R", (0.0, 0, -0.2))):
            k = arm.pose.bones[name]
            k.rotation_mode = "XYZ"
            k.rotation_euler = dreh
    else:  # leer: nur eine offene Tür und seine Kreide am Boden
        kasten(-1.4, -0.5, 9.0, 9.2, 0.0, 0.2, material("Kreide", (0.9, 0.9, 0.85)))
    s = bpy.context.scene
    cam = bpy.data.objects.new("K", bpy.data.cameras.new("K"))
    s.collection.objects.link(cam)
    s.camera = cam
    auge = Vector((0.8 if not abstand or abstand > 6 else 0.25, 0, 5.6 if not abstand or abstand > 6 else 6.9))
    cam.location = auge
    cam.rotation_euler = (Vector((0, abstand or 30, hoch)) - auge).to_track_quat("-Z", "Y").to_euler()
    cam.data.sensor_fit = "VERTICAL"
    cam.data.angle = math.radians(winkel)
    s.world = s.world or bpy.data.worlds.new("W")
    s.render.engine = "CYCLES"
    s.cycles.samples, s.cycles.use_denoising, s.cycles.max_bounces = 40, True, 4
    s.render.resolution_x, s.render.resolution_y = B, H
    s.view_settings.view_transform = "AgX"
    s.view_settings.exposure = 0.9
    pfad = f"/tmp/roanbild_{nr}.png"
    s.render.filepath = pfad
    s.render.image_settings.file_format = "PNG"
    bpy.ops.render.render(write_still=True)
    return np.asarray(Image.open(pfad).convert("RGB"), float) / 255


def oel(bild, saat, stufen=(26, 13, 6, 3)):
    """Malt das Bild mit Strichen nach: erst grob, dann fein, dort wo noch etwas fehlt."""
    rnd = np.random.default_rng(saat)
    h, b, _ = bild.shape
    flaeche = np.ones_like(bild) * (0.34, 0.2, 0.1)  # warme Grundierung scheint durch
    relief = np.zeros((h, b))
    yy, xx = np.mgrid[0:h, 0:b]
    for stufe, rad in enumerate(stufen):
        vor = np.dstack([gaussian_filter(bild[..., c], rad * 0.6) for c in range(3)])
        grau = gaussian_filter(vor.mean(2), rad * 0.5)
        gx, gy = sobel(grau, 1), sobel(grau, 0)
        winkel = np.arctan2(gy, gx) + math.pi / 2
        stark = np.hypot(gx, gy)
        weite = max(2, int(rad * 0.85))
        orte = [(y, x) for y in range(0, h, weite) for x in range(0, b, weite)]
        rnd.shuffle(orte)
        for y, x in orte:
            y = int(np.clip(y + rnd.integers(-weite, weite + 1), 0, h - 1))
            x = int(np.clip(x + rnd.integers(-weite, weite + 1), 0, b - 1))
            farbe = vor[y, x]
            if stufe and np.abs(flaeche[y, x] - farbe).sum() < (0.16 if stufe < 2 else 0.13):
                continue
            a = winkel[y, x] if stark[y, x] > 0.02 else 0.9 + 0.5 * math.sin(x * 0.01 + y * 0.013)
            a += rnd.normal(0, 0.16)
            lang = rad * rnd.uniform(1.8, 3.6)
            r = int(lang + rad + 2)
            y1, y2, x1, x2 = max(0, y - r), min(h, y + r), max(0, x - r), min(b, x + r)
            dy, dx = yy[y1:y2, x1:x2] - y, xx[y1:y2, x1:x2] - x
            u, v = dx * math.cos(a) + dy * math.sin(a), -dx * math.sin(a) + dy * math.cos(a)
            v = v + 0.06 * u * u / lang
            d = np.hypot(np.maximum(np.abs(u) - lang * 0.6, 0) / 1.4, v) / (rad * 0.62)
            borsten = 0.5 + 0.5 * np.sin(v * (5.2 / max(rad * 0.28, 1)) + rnd.uniform(0, 6))
            deckt = np.clip((1 - d) * 4, 0, 1) * (0.82 + 0.18 * borsten)
            ton = np.clip(farbe * rnd.uniform(0.9, 1.12) + rnd.normal(0, 0.018, 3), 0, 1)
            f = flaeche[y1:y2, x1:x2]
            f += (ton - f) * deckt[..., None]
            k = relief[y1:y2, x1:x2]
            k += (borsten * 0.7 + 0.3 * (1 - d) - k) * deckt
    gx, gy = sobel(relief, 1), sobel(relief, 0)
    glanz = np.clip(1 + 0.05 * (gx + gy), 0.72, 1.3)
    return np.clip(flaeche * glanz[..., None], 0, 1)


os.makedirs(ZIEL, exist_ok=True)
for nr in NUR:
    roh = szene(nr)
    bild = np.clip((roh - 0.02) * 1.08, 0, 1)
    fertig = oel(bild, nr)
    Image.fromarray((fertig * 255).astype("uint8")).save(f"{ZIEL}/roan{nr}.jpg", quality=88)
    print("BILD", nr, flush=True)
