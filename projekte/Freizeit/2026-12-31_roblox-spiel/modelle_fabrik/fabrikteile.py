"""Baut die mehrfach verwendbaren 3D-Teile der Fabrik und backt ihre Texturen.

Start: python fabrikteile.py <Texturordner> <Ziel.glb> [Teil ...]
Texturordner: entpackte 1K-JPG-Pakete von ambientCG (Lizenz CC0), siehe README.md.
Maße in Studs, Roblox-Achsen X/Y/Z entsprechen hier X/Z/-Y. Jedes Teil sitzt mittig im Ursprung.
"""
import bpy  # muss zuerst geladen werden

import math
import os
import random
import sys

import bmesh
import numpy as np
from mathutils import Matrix, Vector, noise

ORDNER, ZIEL, NUR = sys.argv[1], sys.argv[2], sys.argv[3:]
PI = math.pi
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
szene = bpy.context.scene
szene.render.engine = "CYCLES"
szene.cycles.samples = 6
szene.render.bake.margin = 6


# ---------- Formen ----------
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
    aktiv(teile[0])
    for t in teile:
        t.select_set(True)
    bpy.ops.object.join()
    teile[0].name = teile[0].data.name = name
    return teile[0]


def quader(w, d, h, m=Matrix(), fase=0.0):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1, matrix=m @ Matrix.Diagonal((w, d, h, 1)))
    if fase:
        bmesh.ops.bevel(bm, geom=bm.edges[:], offset=fase, segments=1, affect="EDGES")
    return objekt("t", bm)


def zylinder(rad, h, m=Matrix(), n=24, fase=0.0, rad2=None):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=n, radius1=rad, radius2=rad2 or rad, depth=h, matrix=m)
    if fase:
        kanten = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle() > 1]
        bmesh.ops.bevel(bm, geom=kanten, offset=fase, segments=2, affect="EDGES")
    return objekt("t", bm)


def kugel(rad, m=Matrix(), n=10):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=n, v_segments=max(n // 2, 4), radius=rad, matrix=m)
    return objekt("t", bm)


def ring(gross, klein, m=Matrix(), n=32, k=8, strecken=0.0):
    """Ring um die Z-Achse; `strecken` macht daraus ein längliches Kettenglied."""
    bm = bmesh.new()
    kreise = []
    for i in range(n):
        a = 2 * PI * i / n
        mitte = Vector((gross * math.cos(a), gross * math.sin(a) + math.copysign(strecken, math.sin(a)), 0))
        aussen = Vector((math.cos(a), math.sin(a), 0))
        kreise.append(
            [
                bm.verts.new(m @ (mitte + aussen * klein * math.cos(b) + Vector((0, 0, klein * math.sin(b)))))
                for b in (2 * PI * j / k for j in range(k))
            ]
        )
    for i in range(n):
        for j in range(k):
            bm.faces.new(
                (kreise[i][j], kreise[(i + 1) % n][j], kreise[(i + 1) % n][(j + 1) % k], kreise[i][(j + 1) % k])
            )
    return objekt("t", bm)


def verschmelzen(name, kugeln, fein, ziel, glatt=2):
    """Weiche Schokolade: überlappende Körper zu einer Haut verschmelzen und auf `ziel` Dreiecke bringen."""
    o = verbinde(name, kugeln)
    zusatz(o, "REMESH", mode="VOXEL", voxel_size=fein)
    zusatz(o, "SMOOTH", factor=0.5, iterations=glatt)
    n = len(o.data.polygons) * 2
    if n > ziel:
        zusatz(o, "DECIMATE", ratio=ziel / n)
    return o


def kapsel(x, y, z, rx, ry, rz):
    return kugel(1, Matrix.Translation((x, y, z)) @ Matrix.Diagonal((rx, ry, rz, 1)), 16)


def strang(punkte, dicken):
    """Kette aus Körpern entlang einer Linie, wird später verschmolzen."""
    aus = []
    for (p, a), (q, b) in zip(zip(punkte, dicken), list(zip(punkte, dicken))[1:]):
        p, q = Vector(p), Vector(q)
        n = max(2, int((q - p).length / (min(a, b) * 0.6)))
        for i in range(n):
            t = i / n
            c = p.lerp(q, t)
            s = a + (b - a) * t
            aus.append(kapsel(c.x, c.y, c.z, s, s, s))
    p, a = Vector(punkte[-1]), dicken[-1]
    aus.append(kapsel(p.x, p.y, p.z, a, a, a * 1.3))
    return aus


# ---------- Teile ----------
def bodenplatte():
    """Leicht unebene Platte. Die Risse entstehen beim Backen als Farbe und Relief."""
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, x_segments=60, y_segments=60, size=5)
    for v in bm.verts:
        z = 0.02 * noise.noise(v.co * 0.45) + 0.008 * noise.noise(v.co * 1.7)
        if 5 - max(abs(v.co.x), abs(v.co.y)) < 0.05:
            z -= 0.03
        loch = (v.co - Vector((2.6, -2.2, 0))).length + 0.7 * noise.noise(v.co * 1.3)
        if loch < 1:
            z -= 0.05 * min(1, (1 - loch) * 5) - 0.02 * noise.noise(v.co * 5)
        v.co.z = z
    o = objekt("Bodenplatte", bm)
    zusatz(o, "DECIMATE", ratio=0.25)
    return o


def kesselplatte():
    """Ein Sechzehntel der Kesselwand: zwei gebogene Bleche mit Beulen, Stoßband und Nieten."""
    r0, halb = 11.55, PI / 16
    teile = []

    def blech(z0, z1, rad, dick, w0, w1, nx, nz, beule):
        bm = bmesh.new()
        netz = []
        for i in range(nx + 1):
            zeile = []
            for j in range(nz + 1):
                w = w0 + (w1 - w0) * i / nx
                z = z0 + (z1 - z0) * j / nz
                r = rad + dick
                innen = min(i, nx - i) > 0 and min(j, nz - j) > 0
                if innen:
                    r += beule * noise.noise(Vector((w * 6, z * 0.45, rad)))
                zeile.append(bm.verts.new((math.sin(w) * r, -math.cos(w) * r, z)))
            netz.append(zeile)
        rueck = [
            [bm.verts.new((math.sin(w0 + (w1 - w0) * i / nx) * rad, -math.cos(w0 + (w1 - w0) * i / nx) * rad, z)) for z in (z0, z1)]
            for i in range(nx + 1)
        ]
        for i in range(nx):
            for j in range(nz):
                bm.faces.new((netz[i][j], netz[i + 1][j], netz[i + 1][j + 1], netz[i][j + 1]))
            bm.faces.new((rueck[i][0], rueck[i + 1][0], netz[i + 1][0], netz[i][0]))
            bm.faces.new((netz[i][nz], netz[i + 1][nz], rueck[i + 1][1], rueck[i][1]))
        for i in (0, nx):
            f = bm.faces.new([netz[i][j] for j in range(nz + 1)] + [rueck[i][1], rueck[i][0]])
            if i == 0:
                f.normal_flip()
        bm.normal_update()
        return objekt("t", bm)

    teile.append(blech(-5.45, 0.12, r0, 0.16, -halb, halb, 12, 14, 0.13))
    teile.append(blech(0, 5.45, r0 + 0.12, 0.16, -halb, halb, 12, 14, 0.13))
    teile.append(blech(-5.45, 5.45, r0 + 0.2, 0.2, -halb, -halb + 0.062, 2, 10, 0.02))

    def niete(w, z, rad):
        m = Matrix.Rotation(w, 4, "Z") @ Matrix.Translation((0, -rad, z)) @ Matrix.Diagonal((1, 0.65, 1, 1))
        teile.append(kugel(0.15, m, 8))

    for i in range(13):
        for w in (0.016, 0.046):
            niete(-halb + w, -5.1 + i * 0.85, r0 + 0.4)
    for i in range(7):
        niete(-halb + 0.1 + i * 0.045, 0.3, r0 + 0.3)
        niete(-halb + 0.1 + i * 0.045, -5.1, r0 + 0.18)
    return verbinde("Kesselplatte", teile)


def kesselguss():
    """Achtel des Kesselrands mit übergelaufener, erstarrter Schokolade."""
    rnd = random.Random(21)
    teile = []

    def ort(w, r, z):
        return (math.sin(w) * r, -math.cos(w) * r, z)

    n = 24
    for i in range(n + 1):
        w = -PI / 8 + PI / 4 * i / n
        teile.append(kapsel(*ort(w, 11.7, 3.75), 0.75, 0.75, 0.36 + 0.06 * noise.noise(Vector((i * 0.7, 0, 0)))))
        t = 0.5 + 0.9 * (0.5 + noise.noise(Vector((i * 0.55, 4, 1))))
        teile.append(kapsel(*ort(w, 12.15, 3.6 - t / 2), 0.36, 0.3, 0.4 + t / 2))
    for i in range(11):
        w = -PI / 8 + PI / 4 * (i + 0.5) / 11 + rnd.uniform(-0.02, 0.02)
        l = 1.1 + rnd.random() ** 1.8 * 5.6
        s = rnd.uniform(0.15, 0.32)
        teile += strang(
            [ort(w, 12.24, 3.4), ort(w + rnd.uniform(-0.01, 0.01), 12.18, 3.4 - l * 0.6), ort(w, 12.2, 3.4 - l)],
            [s * 1.5, s * 0.8, s * 1.25],
        )
    return verschmelzen("Kesselguss", teile, 0.1, 9000)


def guss():
    """Dicker Strahl, der sich verdreht, mit Fäden und einem Berg am Boden. 3.25 x 7.8 Studs."""
    teile = []
    rnd = random.Random(8)
    h = 3.85
    for s in range(5):
        a0 = s * 2 * PI / 5
        p = []
        for i in range(9):
            t = i / 8
            a = a0 + t * 2.4
            weit = 0.34 - 0.2 * t + 0.03 * math.sin(i * 2 + s)
            p.append((math.cos(a) * weit, math.sin(a) * weit, h - t * 7.1))
        teile += strang(p, [0.4 - 0.17 * i / 8 for i in range(9)])
    for i in range(6):
        a = i * 1.1
        l = rnd.uniform(0.8, 4)
        teile += strang(
            [(math.cos(a) * 0.68, math.sin(a) * 0.68, h - 0.1), (math.cos(a) * 0.62, math.sin(a) * 0.62, h - l)],
            [0.12, 0.13],
        )
    for i in range(6):
        teile.append(kapsel(0.05 * i, -0.04 * i, -h + 0.12 + 0.17 * i, 1.55 - 0.24 * i, 1.5 - 0.23 * i, 0.16))
    return verschmelzen("Guss", teile, 0.07, 9000, 3)


def pfuetze():
    """Zähe Pfütze mit wulstigem Rand, 10 x 8 Studs, 0.14 hoch."""
    bm = bmesh.new()
    n, k = 96, 12
    mitte = bm.verts.new((0, 0, 0.07))
    vorher = None
    for j in range(1, k + 1):
        t = j / k
        kreis = []
        for i in range(n):
            a = 2 * PI * i / n
            q = Vector((math.cos(a) * 1.3, math.sin(a) * 1.3, 0.3))
            r = 0.78 + 0.34 * noise.noise(q) + 0.16 * noise.noise(q * 2.7)
            z = 0.07 + 0.045 * t**3 + 0.012 * noise.noise(Vector((math.cos(a) * t * 3, math.sin(a) * t * 3, 5)))
            if j == k - 1:
                z = 0.1
            if j == k:
                z = 0
            f = t if j < k - 1 else (0.965 if j == k - 1 else 1)
            kreis.append(bm.verts.new((math.cos(a) * r * 5 * f, math.sin(a) * r * 4 * f, z)))
        for i in range(n):
            if vorher is None:
                bm.faces.new((mitte, kreis[i], kreis[(i + 1) % n]))
            else:
                bm.faces.new((vorher[i], kreis[i], kreis[(i + 1) % n], vorher[(i + 1) % n]))
        vorher = kreis
    return objekt("Pfuetze", bm)


def ventilrad():
    """Handrad 1 x 1 x 0.42, Achse nach vorn (-Y)."""
    vorn = Matrix.Rotation(PI / 2, 4, "X")
    teile = [ring(0.44, 0.05, vorn @ Matrix.Translation((0, 0, 0.12)), 36, 8)]
    for i in range(5):
        a = 2 * PI * i / 5
        m = vorn @ Matrix.Rotation(a, 4, "Z") @ Matrix.Translation((0.22, 0, 0.12))
        teile.append(quader(0.44, 0.075, 0.045, m, 0.012))
        knauf = vorn @ Matrix.Rotation(a + 0.3, 4, "Z") @ Matrix.Translation((0.44, 0, 0.12))
        teile.append(kugel(0.062, knauf, 8))
    teile.append(zylinder(0.1, 0.13, vorn @ Matrix.Translation((0, 0, 0.12)), 16, 0.015))
    teile.append(zylinder(0.045, 0.42, vorn, 10))
    teile.append(zylinder(0.065, 0.07, vorn @ Matrix.Translation((0, 0, 0.175)), 6))
    teile.append(zylinder(0.13, 0.12, vorn @ Matrix.Translation((0, 0, -0.15)), 14, 0.015))
    return verbinde("Ventilrad", teile)


def flansch():
    teile = []
    for z in (-0.045, 0.045):
        teile.append(zylinder(0.5, 0.078, Matrix.Translation((0, 0, z)), 36, 0.012))
    teile.append(zylinder(0.475, 0.03, Matrix(), 28))
    for i in range(8):
        a = 2 * PI * (i + 0.5) / 8
        for z in (-0.088, 0.088):
            teile.append(zylinder(0.046, 0.026, Matrix.Translation((math.cos(a) * 0.42, math.sin(a) * 0.42, z)), 6))
    for z in (-0.09, 0.09):
        teile.append(ring(0.34, 0.012, Matrix.Translation((0, 0, z)), 28, 6))
    return verbinde("Flansch", teile)


def kette():
    teile = []
    for i in range(12):
        m = Matrix.Translation((0, 0, 3.66 - i * 0.665)) @ Matrix.Rotation(PI / 2 * (i % 2), 4, "Z")
        m = m @ Matrix.Rotation(0.05 * math.sin(i * 2), 4, "Y") @ Matrix.Rotation(PI / 2, 4, "X")
        teile.append(ring(0.2, 0.066, m, 16, 7, 0.2))
    return verbinde("Kette", teile)


def fass():
    """Verbeultes Blechfass, 2.9 x 4.1."""
    bm = bmesh.new()
    profil = [(0, -1.95), (1.3, -1.95), (1.35, -2.05), (1.44, -2.05), (1.44, -1.92), (1.36, -1.86)]
    for z in (-1.3, -0.64, -0.1, 0.5, 0.64, 1.3):
        if abs(abs(z) - 0.64) < 0.01:
            profil += [(1.36, z - 0.1), (1.44, z - 0.03), (1.44, z + 0.03), (1.36, z + 0.1)]
        else:
            profil.append((1.36, z))
    profil += [(1.36, 1.86), (1.44, 1.92), (1.44, 2.05), (1.35, 2.05), (1.3, 1.9), (0, 1.9)]
    n = 40
    kreise = []
    for r, z in profil:
        kreis = []
        for i in range(n):
            a = 2 * PI * i / n
            e = 0
            if r > 1:
                e = -0.24 * max(0, 1 - ((a - 2.1) ** 2 * 5 + (z - 0.2) ** 2 * 0.9)) - 0.17 * max(
                    0, 1 - ((a - 4.9) ** 2 * 6 + (z + 1.1) ** 2 * 1.6)
                )
                e += 0.018 * noise.noise(Vector((math.cos(a) * 2, math.sin(a) * 2, z)))
            kreis.append(bm.verts.new((math.cos(a) * (r + e), math.sin(a) * (r + e), z)))
        kreise.append(kreis)
    for a, b in zip(kreise, kreise[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.001)
    o = objekt("Fass", bm)
    return verbinde("Fass", [o, zylinder(0.2, 0.1, Matrix.Translation((0.75, 0, 1.95)), 12, 0.02)])


def schutt():
    rnd = random.Random(5)
    teile = []
    for i in range(34):
        a, l = i * 2.4, 1.75 * math.sqrt(i / 34)
        hoch = max(0, 0.62 - l * 0.36) * rnd.random()
        m = Matrix.Translation((math.cos(a) * l, math.sin(a) * l * 0.8, 0.13 + hoch))
        m = m @ Matrix.Rotation(rnd.uniform(0, 6), 4, "Z") @ Matrix.Rotation(rnd.uniform(-0.45, 0.45), 4, "X")
        ganz = 0.3 + 0.7 * rnd.random()
        t = quader(0.95 * ganz, 0.42, 0.27, m, 0.0)
        zusatz(t, "SUBSURF", levels=2, subdivision_type="SIMPLE")
        for v in t.data.vertices:
            v.co += 0.055 * noise.noise_vector(v.co * 3.3 + Vector((i, 0, 0)))
            v.co.z = max(v.co.z, 0)
        teile.append(t)
    return verbinde("Schutt", teile)


# ---------- Oberflächen ----------
def bilder(paket, n, l, skala):
    """Farbe, Rauheit und Höhe eines CC0-Pakets, über alle Seiten projiziert."""
    ko, mp = n.new("ShaderNodeTexCoord"), n.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (skala,) * 3
    l.new(ko.outputs["Object"], mp.inputs[0])
    aus = []
    for art in ("Color", "Roughness", "Displacement"):
        t = n.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(f"{ORDNER}/{paket}/{paket}_1K-JPG_{art}.jpg", check_existing=True)
        t.projection, t.projection_blend = "BOX", 0.3
        if art != "Color":
            t.image.colorspace_settings.name = "Non-Color"
        l.new(mp.outputs[0], t.inputs[0])
        aus.append(t.outputs[0])
    return aus


def rauschen(n, l, skala, von, bis, a=0.0, b=1.0, feinheit=5):
    ko, t, m = n.new("ShaderNodeTexCoord"), n.new("ShaderNodeTexNoise"), n.new("ShaderNodeMapRange")
    t.inputs["Scale"].default_value, t.inputs["Detail"].default_value = skala, feinheit
    l.new(ko.outputs["Object"], t.inputs["Vector"])
    for i, w in zip(("From Min", "From Max", "To Min", "To Max"), (von, bis, a, b)):
        m.inputs[i].default_value = w
    l.new(t.outputs[0], m.inputs[0])
    return m.outputs[0]


def mische(n, l, k, a, b, art="MIX"):
    m = n.new("ShaderNodeMix")
    m.data_type, m.blend_type = "RGBA", art
    for ziel, w in ((0, k), (6, a), (7, b)):
        if isinstance(w, (int, float)):
            m.inputs[ziel].default_value = w if ziel == 0 else (w, w, w, 1)
        elif isinstance(w, tuple):
            m.inputs[ziel].default_value = (*w, 1)
        else:
            l.new(w, m.inputs[ziel])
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


def risse(n, l, skala, breit):
    """Dünne, zackige Linien. Bei feinen Rissen bleiben nur einzelne Stellen übrig."""
    ko, w, v = n.new("ShaderNodeTexCoord"), n.new("ShaderNodeTexNoise"), n.new("ShaderNodeTexVoronoi")
    w.inputs["Scale"].default_value, w.inputs["Detail"].default_value = 0.9, 6
    l.new(ko.outputs["Object"], w.inputs["Vector"])
    ort = mische(n, l, 0.28, ko.outputs["Object"], w.outputs["Color"], "ADD")
    v.feature, v.inputs["Scale"].default_value = "DISTANCE_TO_EDGE", skala
    l.new(ort, v.inputs["Vector"])
    m = n.new("ShaderNodeMapRange")
    m.inputs["From Max"].default_value = breit
    m.inputs["To Min"].default_value, m.inputs["To Max"].default_value = 1, 0
    l.new(v.outputs["Distance"], m.inputs[0])
    if skala < 0.4:
        return m.outputs[0]
    return rechne(n, l, "MULTIPLY", m.outputs[0], rauschen(n, l, 0.5, 0.52, 0.58))


def oberflaeche(art, n, l):
    """Gibt Farbe, Rauheit, Metall und Höhe zurück."""
    ao = n.new("ShaderNodeAmbientOcclusion")
    ao.samples = 12
    ao.inputs["Distance"].default_value = {"rad": 0.12, "kette": 0.15}.get(art, 0.5)
    tief = rechne(n, l, "POWER", ao.outputs["AO"], 1.6)
    if art == "schokolade":
        farbe = mische(n, l, rauschen(n, l, 1.1, 0.35, 0.7), (0.021, 0.0095, 0.0042), (0.048, 0.022, 0.0095))
        # Mattes, helleres Fett auf alter Schokolade
        reif = rauschen(n, l, 2.4, 0.55, 0.75)
        farbe = mische(n, l, rechne(n, l, "MULTIPLY", reif, 0.35), farbe, (0.1, 0.06, 0.036))
        rau = mische(n, l, reif, 0.17, 0.5)
        hoehe = rauschen(n, l, 3, 0.3, 0.7)
        return mische(n, l, 1.0, farbe, mische(n, l, tief, 0.45, 1.0), "MULTIPLY"), rau, 0.0, hoehe, 0.02
    if art == "beton":
        f, rau, hoehe = bilder("Concrete044D", n, l, 0.17)
        f = mische(n, l, 1.0, f, (0.44, 0.4, 0.34), "MULTIPLY")
        f = mische(n, l, rauschen(n, l, 0.5, 0.42, 0.68, 0, 0.85), f, (0.02, 0.014, 0.01))
        # Feuchte Stellen glänzen
        nass = rauschen(n, l, 0.33, 0.52, 0.62)
        f = mische(n, l, rechne(n, l, "MULTIPLY", nass, 0.6), f, (0.012, 0.009, 0.007))
        rau = mische(n, l, nass, rau, 0.16)
        for skala, breit in ((0.2, 0.011), (0.62, 0.006)):
            riss = risse(n, l, skala, breit)
            f = mische(n, l, riss, f, (0.004, 0.003, 0.002))
            hoehe = rechne(n, l, "SUBTRACT", hoehe, rechne(n, l, "MULTIPLY", riss, 0.9))
        return mische(n, l, 1.0, f, mische(n, l, tief, 0.05, 1.0), "MULTIPLY"), rau, 0.0, hoehe, 0.05
    if art == "ziegel":
        f, rau, hoehe = bilder("Concrete044D", n, l, 0.5)
        f = mische(n, l, 1.0, f, (0.36, 0.14, 0.085), "MULTIPLY")
        f = mische(n, l, rauschen(n, l, 1.6, 0.5, 0.62, 0, 0.8), f, (0.2, 0.17, 0.14))
        return mische(n, l, 1.0, f, mische(n, l, tief, 0.1, 1.0), "MULTIPLY"), 0.9, 0.0, hoehe, 0.04
    # Metall: Rostfotos, darauf Reste von Blech oder Lack
    skala = {"kessel": 0.16, "fass": 0.3, "rad": 1.1, "flansch": 1.0, "kette": 0.8}[art]
    f, rau, hoehe = bilder("Rust009", n, l, skala)
    f2, _, _ = bilder("Rust004", n, l, skala * 1.3)
    f = mische(n, l, rauschen(n, l, 0.8 / max(skala, 0.3) * 0.5, 0.4, 0.62), f, f2)
    f = mische(n, l, 1.0, f, (0.62, 0.5, 0.44), "MULTIPLY")
    lack = {
        "kessel": (0.035, 0.033, 0.032),
        "fass": (0.035, 0.075, 0.06),
        "rad": (0.17, 0.018, 0.012),
        "flansch": (0.04, 0.038, 0.036),
        "kette": (0.03, 0.028, 0.026),
    }[art]
    fleck = rauschen(n, l, {"kessel": 0.42, "fass": 0.9, "rad": 5, "flansch": 4, "kette": 2}[art], 0.485, 0.53, 0, 1, 9)
    kante = rechne(n, l, "MULTIPLY", fleck, tief)
    farbe = mische(n, l, rechne(n, l, "MULTIPLY", kante, 0.93), f, lack)
    if art in ("kessel", "fass"):
        # Dunkle Laufspuren nach unten
        ko, mp, t = n.new("ShaderNodeTexCoord"), n.new("ShaderNodeMapping"), n.new("ShaderNodeTexNoise")
        mp.inputs["Scale"].default_value = (2.3, 2.3, 0.12)
        t.inputs["Detail"].default_value = 4
        l.new(ko.outputs["Object"], mp.inputs[0])
        l.new(mp.outputs[0], t.inputs["Vector"])
        spur = n.new("ShaderNodeMapRange")
        spur.inputs["From Min"].default_value, spur.inputs["From Max"].default_value = 0.52, 0.7
        l.new(t.outputs[0], spur.inputs[0])
        farbe = mische(n, l, rechne(n, l, "MULTIPLY", spur.outputs[0], 0.8), farbe, (0.012, 0.007, 0.005))
    rau = mische(n, l, kante, rau, 0.42)
    metall = rechne(n, l, "MULTIPLY", kante, 0.55)
    hoch = rechne(n, l, "ADD", rechne(n, l, "MULTIPLY", hoehe, 0.6), rechne(n, l, "MULTIPLY", fleck, 0.35))
    return mische(n, l, 1.0, farbe, mische(n, l, tief, 0.07, 1.0), "MULTIPLY"), rau, metall, hoch, 0.05


def backen(o, art, px):
    aktiv(o)
    for f in o.data.polygons:
        f.use_smooth = True
    o.data.set_sharp_from_angle(angle=math.radians(38))
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.004)
    bpy.ops.object.mode_set(mode="OBJECT")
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
    farbe, rau, metall, hoehe, staerke = oberflaeche(art, n, l)
    bump.inputs["Distance"].default_value = staerke
    l.new(hoehe, bump.inputs["Height"])
    l.new(bump.outputs[0], bsdf.inputs["Normal"])
    o.data.materials.clear()
    o.data.materials.append(m)
    ziel = n.new("ShaderNodeTexImage")
    n.active = ziel
    fertig = {}
    for was, wert in (("Farbe", farbe), ("Rau", rau), ("Metall", metall), ("Normal", None)):
        b = bpy.data.images.new(f"{o.name}_{was}", px, px, alpha=False)
        if was != "Farbe":
            b.colorspace_settings.name = "Non-Color"
        ziel.image = b
        if was == "Normal":
            l.new(bsdf.outputs[0], aus.inputs[0])
            bpy.ops.object.bake(type="NORMAL")
        else:
            for v in list(em.inputs[0].links):
                l.remove(v)
            if isinstance(wert, (int, float)):
                em.inputs[0].default_value = (wert, wert, wert, 1)
            else:
                l.new(wert, em.inputs[0])
            l.new(em.outputs[0], aus.inputs[0])
            bpy.ops.object.bake(type="EMIT")
        fertig[was] = b
    # Rauheit (Grün) und Metall (Blau) in ein Bild, wie glTF es erwartet
    r = np.array(fertig["Rau"].pixels[:]).reshape(-1, 4)
    r[:, 2] = np.array(fertig["Metall"].pixels[:]).reshape(-1, 4)[:, 0]
    r[:, 0] = 1
    fertig["Rau"].pixels[:] = r.ravel()
    f = bpy.data.materials.new(o.name)
    f.use_nodes = True
    n, l = f.node_tree.nodes, f.node_tree.links
    b = n["Principled BSDF"]
    t = {}
    for was in ("Farbe", "Rau", "Normal"):
        t[was] = n.new("ShaderNodeTexImage")
        fertig[was].pack()
        t[was].image = fertig[was]
    l.new(t["Farbe"].outputs[0], b.inputs["Base Color"])
    s, nm = n.new("ShaderNodeSeparateColor"), n.new("ShaderNodeNormalMap")
    l.new(t["Rau"].outputs[0], s.inputs[0])
    l.new(s.outputs[1], b.inputs["Roughness"])
    l.new(s.outputs[2], b.inputs["Metallic"])
    l.new(t["Normal"].outputs[0], nm.inputs["Color"])
    l.new(nm.outputs[0], b.inputs["Normal"])
    o.data.materials.clear()
    o.data.materials.append(f)


TEILE = [
    (bodenplatte, "beton", 1024),
    (kesselplatte, "kessel", 1024),
    (kesselguss, "schokolade", 512),
    (guss, "schokolade", 512),
    (pfuetze, "schokolade", 512),
    (ventilrad, "rad", 512),
    (flansch, "flansch", 512),
    (kette, "kette", 512),
    (fass, "fass", 1024),
    (schutt, "ziegel", 512),
]
platz = 0
for bauen, art, px in TEILE:
    if NUR and bauen.__name__ not in NUR:
        continue
    o = bauen()
    ecken = [Vector(c) for c in o.bound_box]
    mitte = (ecken[0] + ecken[6]) / 2
    o.data.transform(Matrix.Translation(-mitte))
    o.data.update()
    # Einzeln backen, damit sich die Teile nicht gegenseitig verdunkeln
    for a in szene.objects:
        a.hide_render = a is not o
    backen(o, art, px)
    dreiecke = sum(len(f.vertices) - 2 for f in o.data.polygons)
    assert dreiecke <= 20000, f"{o.name}: {dreiecke} Dreiecke"
    g = o.dimensions
    print(f"TEIL {o.name}: {dreiecke} Dreiecke, {g.x:.2f} x {g.z:.2f} x {g.y:.2f} Studs, Mitte {mitte.x:.2f}/{mitte.z:.2f}/{-mitte.y:.2f}", flush=True)
# Nebeneinander ablegen, damit man sie nach dem Import unterscheiden kann
for o in szene.objects:
    o.hide_render = False
    platz += o.dimensions.x / 2 + 1
    o.location.x = platz
    platz += o.dimensions.x / 2
bpy.ops.export_scene.gltf(
    filepath=os.path.abspath(ZIEL), export_format="GLB", export_image_format="JPEG", export_image_quality=88
)
