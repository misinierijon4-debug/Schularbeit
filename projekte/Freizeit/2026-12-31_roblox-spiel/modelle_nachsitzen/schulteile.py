"""Baut alle 15 3D-Bauteile für „Roans Nachsitzen“ in Blender und backt Farb-, Rauheits-, Metall- und Normalenkarten.

Start: blender --background --python-exit-code 1 --python modelle_nachsitzen/schulteile.py -- modelle_nachsitzen/Schulteile.glb [Teil ...]
Alle Formen und Texturen sind vollständig prozedural berechnet (keine fremden Fotos oder Modelle, CC0 / eigenständig).
Koordinaten wie in modelle_fabrik: Blender +X = Roblox +X, Blender +Z = Roblox +Y (oben), Blender -Y = Roblox +Z (vorn).
"""
import math
import os
import random
import sys
import bpy
import bmesh
import numpy as np
from mathutils import Matrix, Vector, noise

PI = math.pi
T, R = Matrix.Translation, Matrix.Rotation

# Argumente hinter "--" lesen (oder normale sys.argv bei direktem bpy-Aufruf)
args = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else sys.argv[1:]
ZIEL = args[0] if args else "modelle_nachsitzen/Schulteile.glb"
NUR = set(args[1:])

for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)

szene = bpy.context.scene
szene.render.engine = "CYCLES"
szene.cycles.device = "CPU"
szene.cycles.samples = 6
szene.cycles.use_denoising = False
szene.render.bake.margin = 4


# ---------- Grundformen ----------
def objekt(name, bm):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    szene.collection.objects.link(o)
    return o


def aktiv(o):
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.context.view_layer.objects.active = o


def zusatz(o, art, **werte):
    aktiv(o)
    m = o.modifiers.new(art, art)
    for k, w in werte.items():
        setattr(m, k, w)
    bpy.ops.object.modifier_apply(modifier=m.name)


def verbinde(name, teile):
    if len(teile) == 1:
        teile[0].name = teile[0].data.name = name
        return teile[0]
    aktiv(teile[0])
    for t in teile:
        t.select_set(True)
    bpy.ops.object.join()
    teile[0].name = teile[0].data.name = name
    return teile[0]


def mat_idx(o, idx):
    for p in o.data.polygons:
        p.material_index = idx
    return o


def quader(w, d, h, m=Matrix(), fase=0.0, idx=0):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1, matrix=m @ Matrix.Diagonal((w, d, h, 1)))
    if fase > 0:
        bmesh.ops.bevel(bm, geom=bm.edges[:], offset=fase, segments=1, affect="EDGES")
    return mat_idx(objekt("t", bm), idx)


def zylinder(rad, h, m=Matrix(), n=20, fase=0.0, rad2=None, idx=0):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=n, radius1=rad, radius2=rad2 if rad2 is not None else rad, depth=h, matrix=m)
    if fase > 0:
        kanten = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle() > 0.9]
        bmesh.ops.bevel(bm, geom=kanten, offset=fase, segments=1, affect="EDGES")
    return mat_idx(objekt("t", bm), idx)


def kugel(rad, m=Matrix(), n=14, idx=0):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=n, v_segments=max(n // 2, 6), radius=rad, matrix=m)
    return mat_idx(objekt("t", bm), idx)


def kapsel(x, y, z, rx, ry, rz, n=12, idx=0):
    return kugel(1, T((x, y, z)) @ Matrix.Diagonal((rx, ry, rz, 1)), n, idx)


def rohr(punkte, radien, seg=12, idx=0, kappe=True):
    """Glatter gekrümmter Schlauch/Ast/Bügel entlang einer Punktliste."""
    bm = bmesh.new()
    ringe = []
    for i, (p, rad) in enumerate(zip(punkte, radien)):
        p = Vector(p)
        if i == 0:
            tang = (Vector(punkte[1]) - p).normalized()
        elif i == len(punkte) - 1:
            tang = (p - Vector(punkte[i - 1])).normalized()
        else:
            tang = (Vector(punkte[i + 1]) - Vector(punkte[i - 1])).normalized()
        up = Vector((0, 0, 1)) if abs(tang.z) < 0.9 else Vector((1, 0, 0))
        u = tang.cross(up).normalized()
        v = tang.cross(u).normalized()
        kreis = []
        for k in range(seg):
            a = 2 * PI * k / seg
            kreis.append(bm.verts.new(p + (u * math.cos(a) + v * math.sin(a)) * rad))
        ringe.append(kreis)
    for a, b in zip(ringe, ringe[1:]):
        for k in range(seg):
            m = (k + 1) % seg
            bm.faces.new((a[k], a[m], b[m], b[k]))
    if kappe:
        bm.faces.new(list(reversed(ringe[0])))
        bm.faces.new(ringe[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return mat_idx(objekt("t", bm), idx)


def ring(gross, klein, m=Matrix(), n=28, k=8, idx=0):
    bm = bmesh.new()
    kreise = []
    for i in range(n):
        a = 2 * PI * i / n
        mitte = Vector((gross * math.cos(a), gross * math.sin(a), 0))
        aussen = Vector((math.cos(a), math.sin(a), 0))
        kreise.append(
            [bm.verts.new(m @ (mitte + aussen * klein * math.cos(b) + Vector((0, 0, klein * math.sin(b))))) for b in (2 * PI * j / k for j in range(k))]
        )
    for i in range(n):
        for j in range(k):
            bm.faces.new((kreise[i][j], kreise[(i + 1) % n][j], kreise[(i + 1) % n][(j + 1) % k], kreise[i][(j + 1) % k]))
    return mat_idx(objekt("t", bm), idx)


def verschmelzen(name, teile, voxel, ziel, glatt=2, idx=0):
    o = verbinde(name, teile)
    zusatz(o, "REMESH", mode="VOXEL", voxel_size=voxel)
    zusatz(o, "SMOOTH", factor=0.5, iterations=glatt)
    n = sum(len(f.vertices) - 2 for f in o.data.polygons)
    if n > ziel:
        zusatz(o, "DECIMATE", ratio=ziel / n)
    o.data.validate(verbose=False)
    return mat_idx(o, idx)


def rau(o, skala, tiefe):
    for v in o.data.vertices:
        v.co += v.normal * tiefe * noise.noise(v.co * skala)


# ---------- Prozedurale PBR-Materialien ----------
def rauschen(n, l, skala, von, bis, a=0.0, b=1.0, fein=5):
    ko, t, m = n.new("ShaderNodeTexCoord"), n.new("ShaderNodeTexNoise"), n.new("ShaderNodeMapRange")
    t.inputs["Scale"].default_value, t.inputs["Detail"].default_value = skala, fein
    l.new(ko.outputs["Object"], t.inputs["Vector"])
    for k, w in zip(("From Min", "From Max", "To Min", "To Max"), (von, bis, a, b)):
        m.inputs[k].default_value = w
    l.new(t.outputs[0], m.inputs[0])
    return m.outputs[0]


def mische(n, l, k, a, b, art="MIX"):
    m = n.new("ShaderNodeMix")
    m.data_type, m.blend_type = "RGBA", art
    for z, w in ((0, k), (6, a), (7, b)):
        if isinstance(w, (int, float)):
            m.inputs[z].default_value = w if z == 0 else (w, w, w, 1)
        elif isinstance(w, tuple):
            m.inputs[z].default_value = (*w, 1)
        else:
            l.new(w, m.inputs[z])
    return m.outputs[2]


def rechne(n, l, art, a, b):
    m = n.new("ShaderNodeMath")
    m.operation, m.use_clamp = art, True
    for i, w in enumerate((a, b)):
        if isinstance(w, (int, float)):
            m.inputs[i].default_value = w
        else:
            l.new(w, m.inputs[i])
    return m.outputs[0]


def oberflaeche(art, n, l):
    """Prozedurale PBR-Oberfläche: gibt (Farbe, Rauheit, Metall, Höhe, BumpStärke) zurück."""
    ao = n.new("ShaderNodeAmbientOcclusion")
    ao.samples = 8
    ao.inputs["Distance"].default_value = 0.45
    tief = rechne(n, l, "POWER", ao.outputs["AO"], 1.5)

    def mit_ao(col, staerke=0.35):
        return mische(n, l, 1.0, col, mische(n, l, tief, staerke, 1.0), "MULTIPLY")

    if art in ("holz_hell", "holz_dunkel", "holz_lack"):
        ko, wv = n.new("ShaderNodeTexCoord"), n.new("ShaderNodeTexWave")
        wv.wave_type, wv.bands_direction = "BANDS", "X"
        wv.inputs["Scale"].default_value = 3.2
        wv.inputs["Distortion"].default_value = 5.5
        wv.inputs["Detail"].default_value = 4.0
        l.new(ko.outputs["Object"], wv.inputs["Vector"])
        maser = wv.outputs[1]
        if art == "holz_hell":
            c1, c2, rau_v = (0.19, 0.11, 0.055), (0.31, 0.19, 0.095), 0.56
        elif art == "holz_dunkel":
            c1, c2, rau_v = (0.055, 0.03, 0.018), (0.12, 0.065, 0.035), 0.48
        else:  # klavierlack abgeplatzt
            c1, c2, rau_v = (0.015, 0.014, 0.014), (0.032, 0.028, 0.025), 0.18
        f = mische(n, l, maser, c1, c2)
        dreck = rauschen(n, l, 1.8, 0.48, 0.72, 0, 0.65)
        f = mische(n, l, dreck, f, (0.03, 0.025, 0.02))
        rau = mische(n, l, dreck, rau_v, 0.85)
        return mit_ao(f, 0.25), rau, 0.0, maser, 0.035

    if art == "rinde":
        ko, wv = n.new("ShaderNodeTexCoord"), n.new("ShaderNodeTexWave")
        wv.bands_direction, wv.inputs["Scale"].default_value, wv.inputs["Distortion"].default_value = "Z", 5.0, 9.0
        l.new(ko.outputs["Object"], wv.inputs["Vector"])
        h = rechne(n, l, "ADD", rechne(n, l, "MULTIPLY", wv.outputs[1], 0.6), rechne(n, l, "MULTIPLY", rauschen(n, l, 4.5, 0.2, 0.8), 0.4))
        f = mische(n, l, h, (0.032, 0.026, 0.02), (0.095, 0.078, 0.062))
        moos = rauschen(n, l, 1.2, 0.58, 0.76, 0, 0.45)
        f = mische(n, l, moos, f, (0.04, 0.065, 0.035))
        return mit_ao(f, 0.18), 0.92, 0.0, h, 0.09

    if art in ("stahl", "chrom", "messing", "spind_blech"):
        h = rauschen(n, l, 3.5, 0.25, 0.75)
        rost = rauschen(n, l, 1.6, 0.56, 0.75, 0, 0.7)
        if art == "chrom":
            base, rau_b, met_b = (0.48, 0.5, 0.52), 0.22, 0.9
        elif art == "messing":
            base, rau_b, met_b = (0.42, 0.29, 0.11), 0.34, 0.82
        elif art == "spind_blech":
            base, rau_b, met_b = (0.075, 0.115, 0.145), 0.46, 0.48
        else:
            base, rau_b, met_b = (0.08, 0.09, 0.095), 0.42, 0.72
        f = mische(n, l, rost, base, (0.14, 0.065, 0.035))
        rau = mische(n, l, rost, rau_b, 0.84)
        met = mische(n, l, rost, met_b, 0.15)
        return mit_ao(f, 0.22), rau, met, h, 0.04

    if art in ("leder_braun", "leder_rot", "krawatte"):
        h = rauschen(n, l, 9.0, 0.25, 0.75, 0, 1, 6)
        c1, c2 = {
            "leder_braun": ((0.09, 0.042, 0.02), (0.17, 0.085, 0.042)),
            "leder_rot": ((0.16, 0.032, 0.026), (0.28, 0.06, 0.045)),
            "krawatte": ((0.2, 0.022, 0.025), (0.1, 0.012, 0.015)),
        }[art]
        f = mische(n, l, h, c1, c2)
        return mit_ao(f, 0.28), 0.68, 0.0, h, 0.03

    if art == "kreide":
        h = rauschen(n, l, 6.0, 0.2, 0.8, 0, 1, 6)
        f = mische(n, l, h, (0.58, 0.58, 0.54), (0.82, 0.82, 0.78))
        return mit_ao(f, 0.42), 0.94, 0.0, h, 0.045

    if art == "knochen":
        h = rauschen(n, l, 5.0, 0.25, 0.75)
        f = mische(n, l, h, (0.48, 0.44, 0.35), (0.68, 0.64, 0.52))
        return mit_ao(f, 0.25), 0.55, 0.0, h, 0.03

    if art in ("papier", "heft_bunt", "leinwand"):
        h = rauschen(n, l, 4.0, 0.2, 0.8)
        if art == "papier":
            f = mische(n, l, h, (0.46, 0.43, 0.36), (0.66, 0.62, 0.52))
        elif art == "heft_bunt":
            f = mische(n, l, rauschen(n, l, 1.4, 0.3, 0.7), (0.12, 0.16, 0.22), (0.24, 0.11, 0.09))
        else:
            f = mische(n, l, h, (0.36, 0.34, 0.28), (0.52, 0.48, 0.4))
        return mit_ao(f, 0.3), 0.88, 0.0, h, 0.025

    if art == "seil":
        ko, wv = n.new("ShaderNodeTexCoord"), n.new("ShaderNodeTexWave")
        wv.bands_direction, wv.inputs["Scale"].default_value, wv.inputs["Distortion"].default_value = "DIAGONAL", 12.0, 3.0
        l.new(ko.outputs["Object"], wv.inputs["Vector"])
        f = mische(n, l, wv.outputs[1], (0.16, 0.12, 0.072), (0.28, 0.22, 0.135))
        return mit_ao(f, 0.3), 0.94, 0.0, wv.outputs[1], 0.06

    if art == "glas_labor":
        h = rauschen(n, l, 3.0, 0.2, 0.8)
        f = mische(n, l, h, (0.12, 0.22, 0.16), (0.22, 0.34, 0.26))
        return mit_ao(f, 0.4), 0.14, 0.12, h, 0.015

    if art == "tasten_weiss":
        return mit_ao((0.76, 0.73, 0.65), 0.45), 0.28, 0.0, rauschen(n, l, 5, 0.3, 0.7), 0.01

    if art == "samt":
        h = rauschen(n, l, 7.0, 0.2, 0.8)
        f = mische(n, l, h, (0.12, 0.02, 0.02), (0.22, 0.038, 0.035))
        return mit_ao(f, 0.25), 0.92, 0.0, h, 0.025

    # Fallback: dunkler Stoff / Gummi
    return mit_ao((0.06, 0.06, 0.065), 0.3), 0.75, 0.0, rauschen(n, l, 4, 0.3, 0.7), 0.02


# ---------- Die 15 3D-Skulpturen ----------
def schulbaum():
    """Knorriger toter Hofbaum mit Wurzeln und krummen Ästen (Innenhof-Hingucker)."""
    teile = []
    # Hauptstamm mit leichtem Schwung
    teile.append(
        rohr([(0, 0, 0), (0.18, -0.1, 3.2), (-0.25, 0.15, 6.8), (-0.1, -0.12, 10.2), (0.35, 0.2, 13.5)], [1.65, 1.25, 0.95, 0.68, 0.32], 14)
    )
    # 5 kräftige Wurzelanläufe
    for i in range(5):
        a = i * 2 * PI / 5 + 0.3
        ca, sa = math.cos(a), math.sin(a)
        teile.append(rohr([(ca * 0.6, sa * 0.6, 1.6), (ca * 1.9, sa * 1.9, 0.55), (ca * 3.1, sa * 3.1, 0.05)], [0.65, 0.42, 0.16], 8))
    # 7 knorrige Äste + Seitenäste (an denen später Schulranzen hängen)
    rnd = random.Random(19)
    for i in range(7):
        a = i * 2 * PI / 7 + rnd.uniform(-0.2, 0.2)
        h0 = 6.2 + (i % 4) * 1.65
        l1 = rnd.uniform(3.2, 5.4)
        ca, sa = math.cos(a), math.sin(a)
        p1 = (ca * 0.4, sa * 0.4, h0)
        p2 = (ca * l1 * 0.55, sa * l1 * 0.55, h0 + rnd.uniform(1.4, 2.6))
        p3 = (ca * l1, sa * l1, h0 + rnd.uniform(2.5, 4.4))
        p4 = (ca * (l1 + 1.4), sa * (l1 + 1.4), p3[2] + rnd.uniform(0.3, 1.4))
        teile.append(rohr([p1, p2, p3, p4], [0.55, 0.38, 0.22, 0.08], 9))
        # Kleiner Zweig
        a2 = a + rnd.choice((-0.55, 0.55))
        teile.append(
            rohr(
                [p2, (p2[0] + math.cos(a2) * 1.6, p2[1] + math.sin(a2) * 1.6, p2[2] + 1.2), (p2[0] + math.cos(a2) * 2.7, p2[1] + math.sin(a2) * 2.7, p2[2] + 2.0)],
                [0.26, 0.15, 0.06],
                7,
            )
        )
    o = verschmelzen("Schulbaum", teile, 0.14, 11500, 2, 0)
    rau(o, 1.6, 0.07)
    return o


def schulranzen():
    """Alter Leder-Schulranzen mit geschwungener Klappe, Riemen, Messingschnallen und Henkel."""
    teile = [
        quader(1.45, 0.68, 1.38, T((0, 0, 0.72)), 0.12, 0),  # Hauptkörper
        quader(1.5, 0.2, 0.74, T((0, -0.34, 1.08)) @ R(0.14, 4, "X"), 0.07, 0),  # Überwurfklappe
        quader(1.5, 0.74, 0.22, T((0, -0.02, 1.38)), 0.08, 0),  # Deckel oben
        quader(1.18, 0.22, 0.58, T((0, -0.4, 0.52)), 0.06, 0),  # Vordertasche
    ]
    # Tragegriff oben
    teile.append(rohr([(-0.26, 0, 1.46), (-0.18, 0, 1.72), (0.18, 0, 1.72), (0.26, 0, 1.46)], [0.055, 0.06, 0.06, 0.055], 8, 0))
    # Zwei Riemen vorn + Messingschnallen + zwei Schultergurte hinten
    for s in (-1, 1):
        teile.append(quader(0.16, 0.08, 1.15, T((s * 0.42, -0.46, 0.85)), 0.02, 1))
        teile.append(quader(0.22, 0.1, 0.22, T((s * 0.42, -0.5, 0.62)), 0.02, 2))
        teile.append(
            rohr([(s * 0.38, 0.34, 1.32), (s * 0.45, 0.54, 0.88), (s * 0.42, 0.46, 0.32), (s * 0.38, 0.34, 0.16)], [0.06, 0.06, 0.06, 0.06], 6, 1)
        )
    return verbinde("Schulranzen", teile)


def schultisch():
    """Klassischer Doppelschultisch: Stahlrohrgestell, abgeschrägte Holzplatte, Ablagefach, Stiftrille."""
    teile = [
        quader(5.1, 2.25, 0.16, T((0, 0, 2.74)), 0.04, 0),  # Tischplatte
        quader(4.55, 1.75, 0.07, T((0, 0.08, 2.18)), 0.02, 1),  # Buchfach-Boden
        quader(4.55, 0.07, 0.48, T((0, 0.92, 2.42)), 0.02, 1),  # Rückwand des Fachs
        quader(4.55, 0.07, 0.12, T((0, -0.78, 2.24)), 0.02, 1),  # Vorderkante Fach
    ]
    # Seitliche Stahlgestelle als gebogene Kufen
    for sx in (-2.28, 2.28):
        teile.append(
            rohr(
                [(sx, -0.95, 0.08), (sx, 0.95, 0.08), (sx, 0.92, 2.66), (sx, -0.92, 2.66), (sx, -0.95, 0.08)],
                [0.085, 0.085, 0.085, 0.085, 0.085],
                10,
                1,
            )
        )
        # Taschenhaken an der Seite
        teile.append(rohr([(sx, 0, 2.2), (sx + math.copysign(0.22, sx), 0, 2.15), (sx + math.copysign(0.24, sx), 0, 2.3)], [0.04, 0.04, 0.035], 6, 1))
    # Querstange unten
    teile.append(zylinder(0.07, 4.56, T((0, 0.85, 0.85)) @ R(PI / 2, 4, "Y"), 10, 0, None, 1))
    # Kleines offenes Heft + Bleistift auf der Platte
    teile.append(quader(1.3, 0.95, 0.05, T((-1.15, -0.1, 2.85)) @ R(0.12, 4, "Z"), 0.01, 2))
    teile.append(zylinder(0.035, 0.72, T((-0.3, -0.2, 2.86)) @ R(PI / 2, 4, "X") @ R(0.45, 4, "Z"), 8, 0, None, 0))
    return verbinde("Schultisch", teile)


def schulstuhl():
    """Schulstuhl mit gewölbter Schichtholz-Sitzfläche, gebogener Lehne und Stahlrohrbeinen."""
    teile = []
    # Geformte Sitzfläche (vorn leicht abgerundet)
    teile.append(quader(1.88, 1.72, 0.14, T((0, 0, 1.84)), 0.05, 0))
    # Gebogene Rückenlehne aus 5 leicht gewölbten Segmenten
    for i in range(-2, 3):
        a = i * 0.12
        teile.append(quader(0.42, 0.11, 1.05, T((i * 0.36, 0.82 - abs(i) * 0.05, 3.05)) @ R(-a, 4, "Z"), 0.03, 0))
    # Gebogenes Stahlrohrgestell
    for sx in (-0.82, 0.82):
        teile.append(
            rohr(
                [(sx, -0.78, 0.06), (sx, -0.76, 1.75), (sx, 0.78, 1.75), (sx, 0.82, 0.06)],
                [0.075, 0.075, 0.075, 0.075],
                10,
                1,
            )
        )
        teile.append(rohr([(sx, 0.78, 1.75), (sx, 0.84, 3.28)], [0.07, 0.065], 10, 1))
    teile.append(zylinder(0.055, 1.64, T((0, 0, 0.78)) @ R(PI / 2, 4, "Y"), 8, 0, None, 1))
    return verbinde("Schulstuhl", teile)


def kreidefigur():
    """Sitzende Kreidefigur eines vergessenen Schülers (Klassenzimmer 1b & Musikraum)."""
    # Sitzend: Gesäß bei Z=1.9, schaut nach -Y (Roblox +Z)
    k = [
        kapsel(0, 0.1, 2.55, 0.52, 0.36, 0.72),  # Oberkörper leicht nach vorn gebeugt
        kapsel(0, 0.16, 2.02, 0.54, 0.44, 0.34),  # Hüfte
        kapsel(0, -0.02, 3.32, 0.18, 0.18, 0.24),  # Hals
        kapsel(0, -0.08, 3.88, 0.48, 0.52, 0.56),  # Kopf (etwas zu groß, unheimlich)
    ]
    for s in (-1, 1):
        # Oberschenkel nach vorn (-Y) und Unterschenkel hinunter zum Boden
        k.append(rohr([(s * 0.28, 0.05, 1.98), (s * 0.3, -0.82, 1.92), (s * 0.3, -0.88, 0.22)], [0.22, 0.19, 0.14], 10))
        k.append(kapsel(s * 0.3, -1.04, 0.14, 0.16, 0.28, 0.12))
        # Arme ruhen brav auf den Oberschenkeln / dem Tisch
        k.append(rohr([(s * 0.52, 0.08, 3.05), (s * 0.6, -0.22, 2.48), (s * 0.42, -0.88, 2.38)], [0.16, 0.14, 0.12], 10))
    o = verschmelzen("Kreidefigur", k, 0.055, 9500, 3, 0)
    rau(o, 3.8, 0.03)
    return o


def schulskelett():
    """Anatomisches Lehrskelett auf Rollständer mit schiefer Krawatte (Naturwissenschaften-Hingucker)."""
    kn = []
    # Wirbelsäule + Schädel + Kiefer
    kn.append(rohr([(0, 0.08, 2.9), (0, 0.14, 3.7), (0, 0.08, 4.55), (0, 0.02, 5.05)], [0.11, 0.1, 0.09, 0.08], 10, 0))
    kn.append(kapsel(0, -0.02, 5.55, 0.46, 0.52, 0.54, 14, 0))  # Schädel
    kn.append(quader(0.46, 0.34, 0.32, T((0, -0.28, 5.14)), 0.08, 0))  # Kiefer
    # Brustkorb: 6 geschwungene Rippenpaare + Brustbein
    kn.append(quader(0.18, 0.12, 1.15, T((0, -0.34, 4.18)), 0.04, 0))
    for i in range(6):
        z = 4.62 - i * 0.21
        br = 0.56 - abs(i - 2.2) * 0.06
        for s in (-1, 1):
            kn.append(
                rohr(
                    [(s * 0.08, 0.12, z), (s * br, -0.05, z - 0.03), (s * (br * 0.72), -0.34, z - 0.08), (s * 0.08, -0.34, z - 0.08)],
                    [0.055, 0.055, 0.05, 0.045],
                    7,
                    0,
                )
            )
    # Becken & Schultern
    kn.append(kapsel(0, 0.05, 2.95, 0.58, 0.3, 0.34, 12, 0))
    kn.append(rohr([(-0.68, 0.04, 4.78), (0, -0.1, 4.82), (0.68, 0.04, 4.78)], [0.075, 0.075, 0.075], 8, 0))
    # Beine + Arme
    for s in (-1, 1):
        kn.append(rohr([(s * 0.38, 0.02, 2.85), (s * 0.32, -0.06, 1.72), (s * 0.3, 0.02, 0.55)], [0.11, 0.09, 0.08], 9, 0))
        kn.append(kapsel(s * 0.32, -0.06, 1.72, 0.13, 0.13, 0.13, 8, 0))
        kn.append(quader(0.24, 0.54, 0.14, T((s * 0.3, -0.16, 0.45)), 0.04, 0))
        kn.append(rohr([(s * 0.72, 0.04, 4.72), (s * 0.82, -0.06, 3.65), (s * 0.76, -0.22, 2.68)], [0.09, 0.075, 0.065], 8, 0))
    skelett = verschmelzen("SkelettKnochen", kn, 0.045, 11000, 1, 0)
    # Ständer aus Metall (Mat 1) + schiefe rote Krawatte (Mat 2)
    extra = [
        zylinder(0.06, 4.8, T((0, 0.36, 2.5)), 12, 0, None, 1),
        quader(0.1, 0.42, 0.1, T((0, 0.2, 4.88)), 0.02, 1),
    ]
    for i in range(4):
        a = i * PI / 2 + PI / 4
        extra.append(rohr([(0, 0.36, 0.28), (math.cos(a) * 0.95, 0.36 + math.sin(a) * 0.95, 0.12)], [0.06, 0.05], 8, 1))
        extra.append(zylinder(0.09, 0.08, T((math.cos(a) * 0.95, 0.36 + math.sin(a) * 0.95, 0.06)) @ R(PI / 2, 4, "X"), 10, 0, None, 1))
    # Schiefe Krawatte um den Hals!
    extra.append(ring(0.22, 0.055, T((0, 0.0, 4.92)) @ R(0.25, 4, "X"), 18, 6, 2))
    extra.append(quader(0.24, 0.1, 0.22, T((0, -0.25, 4.84)), 0.03, 2))
    extra.append(quader(0.32, 0.07, 1.35, T((0.08, -0.44, 4.12)) @ R(0.12, 4, "Y") @ R(-0.08, 4, "X"), 0.02, 2))
    return verbinde("Schulskelett", [skelett] + extra)


def laborglas():
    """Gruppe aus Kolben, Erlenmeyerkolben, Stativ und gewundenen Glasrohren."""
    teile = [
        quader(2.2, 1.3, 0.12, T((0, 0, 0.06)), 0.03, 1),  # Stativplatte
        zylinder(0.06, 2.5, T((-0.72, 0.25, 1.3)), 12, 0, None, 1),  # Stativstange
        quader(0.85, 0.14, 0.14, T((-0.34, 0.25, 1.75)), 0.02, 1),  # Klemme
        # Rundkolben
        kugel(0.48, T((0.1, 0.15, 0.72)), 18, 0),
        zylinder(0.14, 0.85, T((0.1, 0.15, 1.48)), 16, 0.02, None, 0),
        ring(0.16, 0.03, T((0.1, 0.15, 1.9)), 16, 6, 0),
        # Erlenmeyerkolben
        zylinder(0.46, 0.82, T((0.72, -0.18, 0.52)), 18, 0.03, 0.14, 0),
        zylinder(0.14, 0.45, T((0.72, -0.18, 1.12)), 14, 0.02, None, 0),
        # Kleiner Messzylinder
        zylinder(0.16, 0.92, T((-0.45, -0.25, 0.56)), 14, 0.02, None, 0),
        # Gebogenes Verbindungsglasrohr
        rohr([(0.1, 0.15, 1.88), (0.1, 0.15, 2.24), (0.45, 0, 2.3), (0.72, -0.18, 1.92), (0.72, -0.18, 1.25)], [0.045] * 5, 8, 0),
    ]
    return verbinde("Laborglas", teile)


def schulklavier():
    """Altes schwarzes Schulklavier / Stutzflügel mit geöffnetem Deckel, Tastatur und Messingpedalen."""
    teile = [
        # Korpus (Klavierkasten, Tasten zeigen nach -Y = Roblox +Z)
        quader(6.2, 2.3, 4.3, T((0, 0.55, 2.35)), 0.09, 0),
        # Tastaturtisch ragt nach vorn (-Y)
        quader(6.1, 1.35, 0.48, T((0, -0.78, 2.55)), 0.06, 0),
        # Wangen links/rechts an der Tastatur
        quader(0.32, 1.4, 0.92, T((-2.92, -0.72, 2.86)), 0.05, 0),
        quader(0.32, 1.4, 0.92, T((2.92, -0.72, 2.86)), 0.05, 0),
        # Notenpult
        quader(3.2, 0.1, 1.15, T((0, -0.42, 3.62)) @ R(-0.26, 4, "X"), 0.03, 0),
        # Leicht aufgeklappter Oberdeckel
        quader(6.35, 2.4, 0.18, T((0, 0.62, 4.82)) @ R(0.24, 4, "X"), 0.05, 0),
        # Deckelstütze
        zylinder(0.05, 1.05, T((2.65, -0.35, 4.65)) @ R(-0.25, 4, "X"), 10, 0, None, 2),
        # Geschwungene Vorderbeine unter dem Tastaturtisch
        zylinder(0.16, 2.3, T((-2.72, -1.12, 1.18)), 14, 0.03, 0.11, 0),
        zylinder(0.16, 2.3, T((2.72, -1.12, 1.18)), 14, 0.03, 0.11, 0),
        # Fußsockel hinten
        quader(6.1, 1.8, 0.35, T((0, 0.6, 0.18)), 0.05, 0),
    ]
    # Weiße Tasten (Mat 1) + schwarze Obertasten (Mat 0)
    teile.append(quader(5.35, 0.92, 0.16, T((0, -0.92, 2.84)), 0.02, 1))
    for i in range(18):
        if i % 7 in (2, 6):
            continue
        x = -2.42 + i * 0.285
        teile.append(quader(0.14, 0.52, 0.14, T((x, -0.78, 2.96)), 0.015, 0))
    # Drei Messingpedale unten (Mat 2)
    for px in (-0.42, 0.0, 0.42):
        teile.append(quader(0.16, 0.52, 0.08, T((px, -0.45, 0.32)) @ R(0.14, 4, "X"), 0.02, 2))
    return verbinde("Schulklavier", teile)


def staffelei():
    """Dreibeinige Holz-Staffelei mit Ablage, bespannter Leinwand und Holzrahmen (Kunstraum)."""
    teile = [
        # Zwei Vorderbeine leicht gespreizt
        rohr([(-1.05, -0.45, 0.05), (-0.45, -0.1, 3.2), (-0.18, 0.12, 6.2)], [0.1, 0.095, 0.09], 8, 0),
        rohr([(1.05, -0.45, 0.05), (0.45, -0.1, 3.2), (0.18, 0.12, 6.2)], [0.1, 0.095, 0.09], 8, 0),
        # Hinteres Stützbein
        rohr([(0, 1.85, 0.05), (0, 0.92, 3.4), (0, 0.16, 6.1)], [0.1, 0.095, 0.09], 8, 0),
        # Querstrebe & Bildablage
        quader(2.55, 0.42, 0.14, T((0, -0.35, 2.62)), 0.03, 0),
        quader(1.85, 0.12, 0.14, T((0, -0.18, 1.35)), 0.02, 0),
        quader(0.55, 0.2, 0.18, T((0, 0.12, 6.08)), 0.03, 0),
        # Leinwand auf der Staffelei (Mat 1) mit dunklem Keilrahmen (Mat 0)
        quader(2.35, 0.14, 3.05, T((0, -0.22, 4.22)) @ R(-0.1, 4, "X"), 0.03, 1),
        quader(2.52, 0.18, 0.14, T((0, -0.38, 2.74)) @ R(-0.1, 4, "X"), 0.02, 0),
        quader(2.52, 0.18, 0.14, T((0, -0.06, 5.72)) @ R(-0.1, 4, "X"), 0.02, 0),
    ]
    return verbinde("Staffelei", teile)


def heftberg():
    """Riesiger chaotischer Berg aus gestapelten Schulheften unter Roans Lehrerpult."""
    rnd = random.Random(313)
    teile = []
    # Mehrere unordentliche Stapel in Pyramidenform
    for schicht in range(5):
        z = 0.12 + schicht * 0.42
        rad = 3.6 - schicht * 0.58
        n = 14 - schicht * 2
        for i in range(n):
            a = 2 * PI * i / n + rnd.uniform(-0.35, 0.35)
            d = rnd.uniform(0.15, rad)
            x, y = math.cos(a) * d, math.sin(a) * d * 0.78
            idx = 1 if (i + schicht) % 3 == 0 else 0
            teile.append(
                quader(
                    rnd.uniform(1.05, 1.45),
                    rnd.uniform(1.45, 1.85),
                    rnd.uniform(0.14, 0.24),
                    T((x, y, z + rnd.uniform(-0.04, 0.08))) @ R(rnd.uniform(0, 6), 4, "Z") @ R(rnd.uniform(-0.14, 0.14), 4, "X"),
                    0.02,
                    idx,
                )
            )
    return verbinde("Heftberg", teile)


def schulmikrofon():
    """Altes 50er-Jahre-Durchsagemikrofon aus Chrom und Gusseisen (Direktorat-Hingucker)."""
    teile = [
        # Schwerer runder Gusseisenfuß (Mat 1)
        zylinder(0.58, 0.18, T((0, 0, 0.09)), 24, 0.05, 0.48, 1),
        zylinder(0.42, 0.16, T((0, 0, 0.24)), 24, 0.04, 0.26, 1),
        # Chromstange + Bügel (Mat 0)
        zylinder(0.065, 1.05, T((0, 0, 0.82)), 16, 0, None, 0),
        rohr([(-0.36, 0, 1.72), (-0.36, 0, 1.32), (0, 0, 1.24), (0.36, 0, 1.32), (0.36, 0, 1.72)], [0.045] * 5, 10, 0),
        # Klassischer ovaler Mikrofonkopf mit Rippen
        kapsel(0, 0, 1.78, 0.26, 0.24, 0.38, 16, 0),
    ]
    for k in range(-3, 4):
        teile.append(ring(0.27 - abs(k) * 0.015, 0.022, T((0, 0, 1.78 + k * 0.075)), 20, 6, 1))
    # Spiralkabel hinten heraus
    kabel = [(0, 0.48, 0.12)]
    for i in range(1, 14):
        t = i / 13
        kabel.append((math.sin(i * 1.4) * 0.12, 0.48 + t * 1.1, 0.1 + abs(math.cos(i * 1.4)) * 0.07))
    teile.append(rohr(kabel, [0.03] * len(kabel), 6, 1))
    return verbinde("Schulmikrofon", teile)


def fluruhr():
    """Verzierte doppelseitige Bahnhofsuhr aus dunklem Eisen und Messing mit Wandausleger."""
    # Zifferblatt schaut nach -Y und +Y (in Roblox +Z und -Z entlang des Flurs)
    teile = [
        # Ausleger und geschwungene Zierstrebe (Mat 0 = Eisen)
        quader(0.18, 0.9, 1.5, T((2.15, 0, 0)), 0.03, 0),
        quader(2.15, 0.2, 0.2, T((1.1, 0, 0)), 0.03, 0),
        rohr([(2.1, 0, 1.05), (1.45, 0, 0.65), (0.85, 0, 0.12)], [0.07, 0.06, 0.06], 8, 0),
        rohr([(2.1, 0, -0.95), (1.45, 0, -0.55), (0.95, 0, -0.1)], [0.06, 0.055, 0.055], 8, 0),
        # Schweres Uhrgehäuse + Messing-Zierringe (Mat 1 = Messing)
        zylinder(1.56, 0.78, R(PI / 2, 4, "X"), 32, 0.06, None, 0),
        ring(1.54, 0.11, T((0, -0.38, 0)) @ R(PI / 2, 4, "X"), 32, 10, 1),
        ring(1.54, 0.11, T((0, 0.38, 0)) @ R(PI / 2, 4, "X"), 32, 10, 1),
        # Zifferblätter (Mat 2 = vergilbtes Papier/Emaille)
        zylinder(1.42, 0.84, R(PI / 2, 4, "X"), 32, 0.0, None, 2),
    ]
    # 12 Stundenmarkierungen auf beiden Seiten
    for s in (-1, 1):
        for i in range(12):
            a = i * PI / 6
            lang = 0.28 if i % 3 == 0 else 0.15
            dick = 0.09 if i % 3 == 0 else 0.055
            teile.append(quader(dick, 0.04, lang, T((0, s * 0.44, 0)) @ R(a, 4, "Y") @ T((0, 0, 1.16)), 0.01, 0))
    return verbinde("Fluruhr", teile)


def schulspind():
    """Detailliertes metallenes Schulspind-Türblatt mit Lüftungslamellen, Griffmulde und Rahmen."""
    # Vorderseite zeigt nach -Y (Roblox +Z)
    teile = [
        quader(1.96, 0.14, 6.45, T((0, 0, 0)), 0.025, 0),  # Türblatt
        # Eingelassener Rahmenrand
        quader(2.04, 0.18, 0.16, T((0, -0.02, 3.16)), 0.02, 0),
        quader(2.04, 0.18, 0.16, T((0, -0.02, -3.16)), 0.02, 0),
        # 5 schräge Lüftungslamellen oben und 3 unten
    ]
    for z in (2.55, 2.32, 2.09, 1.86, 1.63, -2.15, -2.38, -2.61):
        teile.append(quader(1.22, 0.12, 0.11, T((0, -0.09, z)) @ R(0.42, 4, "X"), 0.015, 0))
    # Griffmulde, Messinggriff und Namensschildchen (Mat 1 = Messing)
    teile.append(quader(0.32, 0.1, 0.92, T((0.66, -0.08, 0.0)), 0.02, 1))
    teile.append(rohr([(0.66, -0.1, 0.34), (0.66, -0.24, 0.24), (0.66, -0.24, -0.24), (0.66, -0.1, -0.34)], [0.04] * 4, 8, 1))
    teile.append(quader(0.68, 0.07, 0.34, T((0, -0.09, 1.12)), 0.015, 1))
    return verbinde("Schulspind", teile)


def schulvitrine():
    """Antike Holz-Glasvitrine mit Profilkranz, Samtböden und Pokalen (Foyer-Hingucker)."""
    teile = [
        # Unterbau-Sockel (Mat 0 = dunkles Holz)
        quader(7.8, 2.9, 2.3, T((0, 0, 1.15)), 0.08, 0),
        quader(8.15, 3.25, 0.28, T((0, 0, 0.14)), 0.05, 0),
        quader(8.1, 3.15, 0.22, T((0, 0, 2.32)), 0.05, 0),
        # Gesims / Kranz oben
        quader(8.2, 3.25, 0.45, T((0, 0, 7.15)), 0.08, 0),
        quader(7.7, 2.8, 0.22, T((0, 0, 6.82)), 0.04, 0),
        # Samtboden + Mittelbrett (Mat 2 = roter Samt)
        quader(7.4, 2.55, 0.12, T((0, 0, 2.48)), 0.02, 2),
        quader(7.4, 2.35, 0.14, T((0, 0, 4.65)), 0.02, 2),
    ]
    # 4 geschnitzte Eckpfosten
    for sx in (-3.72, 3.72):
        for sy in (-1.28, 1.28):
            teile.append(quader(0.28, 0.28, 4.55, T((sx, sy, 4.62)), 0.04, 0))
    # Drei alte Messingpokale im unteren Fach (Mat 1 = Messing)
    for i, px in enumerate((-2.3, 0.0, 2.3)):
        h = 1.25 if i == 1 else 0.95
        teile.append(zylinder(0.28, 0.18, T((px, 0, 2.62)), 16, 0.03, 0.2, 1))
        teile.append(zylinder(0.08, h * 0.42, T((px, 0, 2.68 + h * 0.22)), 12, 0, None, 1))
        teile.append(zylinder(0.32, h * 0.55, T((px, 0, 2.72 + h * 0.65)), 18, 0.03, 0.16, 1))
    # Gerahmte Klassenfotos ohne Gesichter im oberen Fach
    for px in (-2.4, 0.0, 2.4):
        teile.append(quader(1.65, 0.12, 1.35, T((px, 0.35, 5.42)) @ R(-0.14, 4, "X"), 0.03, 0))
    return verbinde("Schulvitrine", teile)


def kletterseil():
    """Dickes geflochtenes Turnhallen-Kletterseil mit Knoten und Deckenhaken."""
    bm = bmesh.new()
    n, seg = 72, 10
    ringe = []
    for i in range(n + 1):
        t = i / n
        z = t * 22.0
        # Leichter natürlicher Schwung
        cx = math.sin(t * PI * 1.4) * 0.18
        cy = math.cos(t * PI * 0.9) * 0.12
        # Knoten alle 4.5 Studs
        knoten = 0.0
        for kz in (2.2, 6.8, 11.4, 16.0):
            knoten += 0.14 * math.exp(-(((z - kz) / 0.32) ** 2))
        kreis = []
        for j in range(seg):
            b = 2 * PI * j / seg
            r = (0.16 + knoten) * (0.9 + 0.14 * abs(math.sin(1.5 * b + z * 4.5)))
            kreis.append(bm.verts.new((cx + math.cos(b) * r, cy + math.sin(b) * r, z)))
        ringe.append(kreis)
    for a, b in zip(ringe, ringe[1:]):
        for j in range(seg):
            m = (j + 1) % seg
            bm.faces.new((a[j], a[m], b[m], b[j]))
    bm.faces.new(list(reversed(ringe[0])))
    bm.faces.new(ringe[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    seil = mat_idx(objekt("Seil", bm), 0)
    haken = ring(0.28, 0.06, T((0, 0, 22.15)) @ R(PI / 2, 4, "X"), 18, 6, 1)
    return verbinde("Kletterseil", [seil, haken])


# ---------- Backen (Farbe, Rauheit+Metall, Normale) ----------
def backen(o, arten, px=512):
    aktiv(o)
    o.data.validate(verbose=False)
    for f in o.data.polygons:
        f.use_smooth = True
    if hasattr(o.data, "use_auto_smooth"):
        o.data.use_auto_smooth = True
        o.data.auto_smooth_angle = math.radians(38)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.delete_loose()
    bpy.ops.mesh.dissolve_degenerate(threshold=0.0002)
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.006)
    bpy.ops.object.mode_set(mode="OBJECT")
    o.data.validate(verbose=False)

    arten = arten if isinstance(arten, tuple) else (arten,)
    o.data.materials.clear()
    felder = []
    for a in arten:
        m = bpy.data.materials.new("Backen")
        m.use_nodes = True
        n, l = m.node_tree.nodes, m.node_tree.links
        n.clear()
        aus, em, bsdf, bump = (
            n.new("ShaderNodeOutputMaterial"),
            n.new("ShaderNodeEmission"),
            n.new("ShaderNodeBsdfPrincipled"),
            n.new("ShaderNodeBump"),
        )
        farbe, rau_v, met_v, hoehe, staerke = oberflaeche(a, n, l)
        bump.inputs["Distance"].default_value = staerke
        l.new(hoehe, bump.inputs["Height"])
        l.new(bump.outputs[0], bsdf.inputs["Normal"])
        ziel = n.new("ShaderNodeTexImage")
        n.active = ziel
        felder.append((l, aus, em, bsdf, ziel, {"Farbe": farbe, "Rau": rau_v, "Metall": met_v}))
        o.data.materials.append(m)

    fertig = {}
    for was in ("Farbe", "Rau", "Metall", "Normal"):
        img = bpy.data.images.new(f"{o.name}_{was}", px, px, alpha=False)
        if was != "Farbe":
            img.colorspace_settings.name = "Non-Color"
        for l, aus, em, bsdf, ziel, werte in felder:
            ziel.image = img
            if was == "Normal":
                for v in list(aus.inputs[0].links):
                    l.remove(v)
                l.new(bsdf.outputs[0], aus.inputs[0])
                continue
            wert = werte[was]
            for v in list(em.inputs[0].links):
                l.remove(v)
            if isinstance(wert, (int, float)):
                em.inputs[0].default_value = (wert, wert, wert, 1)
            else:
                l.new(wert, em.inputs[0])
            for v in list(aus.inputs[0].links):
                l.remove(v)
            l.new(em.outputs[0], aus.inputs[0])
        bpy.ops.object.bake(type="NORMAL" if was == "Normal" else "EMIT")
        fertig[was] = img

    # glTF ORM-Packung: G = Roughness, B = Metallic
    r_arr = np.array(fertig["Rau"].pixels[:]).reshape(-1, 4)
    m_arr = np.array(fertig["Metall"].pixels[:]).reshape(-1, 4)
    r_arr[:, 0] = 1.0
    r_arr[:, 2] = m_arr[:, 0]
    fertig["Rau"].pixels[:] = r_arr.ravel()

    # Direkt als JPEG speichern und neu laden -> winziger Speicherbedarf beim GLB-Export
    cache = "/tmp/schulteile_tex"
    os.makedirs(cache, exist_ok=True)
    szene.render.image_settings.file_format = "JPEG"
    szene.render.image_settings.quality = 85
    fmat = bpy.data.materials.new(o.name)
    fmat.use_nodes = True
    n, l = fmat.node_tree.nodes, fmat.node_tree.links
    bsdf = n["Principled BSDF"]
    imgs = {}
    for was in ("Farbe", "Rau", "Normal"):
        pfad = os.path.join(cache, f"{o.name}_{was}.jpg")
        fertig[was].filepath_raw = pfad
        fertig[was].file_format = "JPEG"
        fertig[was].save()
        bpy.data.images.remove(fertig[was])
        gel = bpy.data.images.load(pfad)
        if was != "Farbe":
            gel.colorspace_settings.name = "Non-Color"
        t = n.new("ShaderNodeTexImage")
        t.image = gel
        imgs[was] = t
    bpy.data.images.remove(fertig["Metall"])
    l.new(imgs["Farbe"].outputs[0], bsdf.inputs["Base Color"])
    sep, nm = n.new("ShaderNodeSeparateColor"), n.new("ShaderNodeNormalMap")
    l.new(imgs["Rau"].outputs[0], sep.inputs[0])
    l.new(sep.outputs[1], bsdf.inputs["Roughness"])
    l.new(sep.outputs[2], bsdf.inputs["Metallic"])
    l.new(imgs["Normal"].outputs[0], nm.inputs["Color"])
    l.new(nm.outputs[0], bsdf.inputs["Normal"])

    for p in o.data.polygons:
        p.material_index = 0
    o.data.materials.clear()
    o.data.materials.append(fmat)


# ---------- Alle 15 Teile bauen & als Schulteile.glb speichern ----------
LISTE = [
    (schulbaum, "rinde", 512),
    (schulranzen, ("leder_braun", "leder_rot", "messing"), 512),
    (schultisch, ("holz_hell", "stahl", "papier"), 512),
    (schulstuhl, ("holz_hell", "stahl"), 512),
    (kreidefigur, "kreide", 512),
    (schulskelett, ("knochen", "stahl", "krawatte"), 512),
    (laborglas, ("glas_labor", "stahl"), 512),
    (schulklavier, ("holz_lack", "tasten_weiss", "messing"), 512),
    (staffelei, ("holz_hell", "leinwand"), 512),
    (heftberg, ("papier", "heft_bunt"), 512),
    (schulmikrofon, ("chrom", "stahl"), 512),
    (fluruhr, ("stahl", "messing", "papier"), 512),
    (schulspind, ("spind_blech", "messing"), 512),
    (schulvitrine, ("holz_dunkel", "messing", "samt"), 512),
    (kletterseil, ("seil", "stahl"), 512),
]

gebaut = []
gesamt_tris = 0
for bauen, art, px in LISTE:
    if NUR and bauen.__name__ not in NUR:
        continue
    o = bauen()
    o.data.update()
    ecken = [Vector(c) for c in o.bound_box]
    mitte = (ecken[0] + ecken[6]) / 2
    o.data.transform(T(-mitte))
    o.data.update()
    for a in szene.objects:
        a.hide_render = a is not o
    backen(o, art, px)
    tris = sum(len(f.vertices) - 2 for f in o.data.polygons)
    assert tris <= 20000, f"{o.name}: {tris} Dreiecke (> 20000)"
    gesamt_tris += tris
    g = o.dimensions
    # Ausgabe für MASSE-Tabelle in Luau (Roblox: X=g.x, Y=g.z, Z=g.y; Mitte: x, z, -y)
    print(
        f"TEIL {o.name}: {tris} Dreiecke | Groesse=({g.x:.2f}, {g.z:.2f}, {g.y:.2f}) | Mitte=({mitte.x:.2f}, {mitte.z:.2f}, {-mitte.y:.2f})",
        flush=True,
    )
    gebaut.append(o)

# Nebeneinander anordnen, wie modelle_fabrik
platz = 0.0
for o in gebaut:
    o.hide_render = False
    platz += o.dimensions.x / 2 + 1.0
    o.location.x = platz
    platz += o.dimensions.x / 2

os.makedirs(os.path.dirname(os.path.abspath(ZIEL)), exist_ok=True)
bpy.ops.export_scene.gltf(
    filepath=os.path.abspath(ZIEL),
    export_format="GLB",
    export_image_format="AUTO",
)
groesse_mb = os.path.getsize(ZIEL) / (1024 * 1024)
print(f"FERTIG: {ZIEL} ({len(gebaut)} Teile, {gesamt_tris} Dreiecke, {groesse_mb:.2f} MB)", flush=True)
