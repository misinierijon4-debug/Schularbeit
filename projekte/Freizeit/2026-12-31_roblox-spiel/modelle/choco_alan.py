"""Modelliert Choco-Alan in Blender (pip install bpy scikit-image scipy).

Start: python choco_alan.py <Ausgabeordner>
Vorne ist -Y, oben ist +Z, 1 Einheit = 1 Stud. Das Gesicht ist frei erfunden.
"""
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Matrix, Vector
from scipy.ndimage import map_coordinates
from scipy.spatial import cKDTree
from skimage.measure import marching_cubes

SPIEL = os.environ.get("ALAN_SPIEL") == "1"  # Haare mit weniger Dreiecken für Roblox
rng = np.random.default_rng(13)
GITTER = rng.random((32, 32, 32)).astype(np.float32)


# ------------------------------------------------------------------ Werkzeuge
def rauschen(p, skala, oktaven=3):
    """Weiches Rauschen, etwa -1 bis 1."""
    aus, staerke = 0, 1
    for o in range(oktaven):
        aus = aus + staerke * (map_coordinates(GITTER, (p * skala * 2**o + 7.3 * o).T, order=1, mode="grid-wrap") * 2 - 1)
        staerke *= 0.5
    return aus


def risse(p, dichte, breite, saat):
    """1 im Riss, 0 daneben (Voronoi-Kanten mit verzerrten Rändern)."""
    q = p + 0.05 * np.stack([rauschen(p + k * 5, 6) for k in range(3)], 1)
    r = np.random.default_rng(saat)
    lo, hi = p.min(0) - 0.2, p.max(0) + 0.2
    punkte = r.uniform(lo, hi, (int(dichte * np.prod(hi - lo)), 3))
    d, _ = cKDTree(punkte).query(q, k=2, workers=-1)
    return np.clip(1 - (d[:, 1] - d[:, 0]) / breite, 0, 1)


def smin(a, b, k):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b + (a - b) * h - k * h * (1 - h)


def smax(a, b, k):
    return -smin(-a, -b, k)


def ellipsoid(p, m, r):
    q = p - np.array(m, np.float32)
    r = np.array(r, np.float32)
    k0 = np.linalg.norm(q / r, axis=-1)
    k1 = np.linalg.norm(q / r**2, axis=-1)
    return k0 * (k0 - 1) / np.maximum(k1, 1e-6)


def stab(p, a, b, ra, rb):
    a, b = np.array(a, np.float32), np.array(b, np.float32)
    ba = b - a
    t = np.clip(((p - a) @ ba) / (ba @ ba), 0, 1)
    return np.linalg.norm(p - a - t[..., None] * ba, axis=-1) - (ra + (rb - ra) * t)


def kette(p, punkte, radien, k):
    d = None
    for i in range(len(punkte) - 1):
        s = stab(p, punkte[i], punkte[i + 1], radien[i], radien[i + 1])
        d = s if d is None else smin(d, s, k)
    return d


def netz(f, lo, hi, h):
    lo, hi = np.array(lo, float), np.array(hi, float)
    n = np.ceil((hi - lo) / h).astype(int) + 1
    achsen = [lo[i] + h * np.arange(n[i]) for i in range(3)]
    feld = np.empty(n, np.float32)
    for i in range(0, n[0], 24):  # in Scheiben, spart Speicher
        g = np.stack(np.meshgrid(achsen[0][i : i + 24], achsen[1], achsen[2], indexing="ij"), -1).astype(np.float32)
        feld[i : i + 24] = f(g)
    v, fl, nrm, _ = marching_cubes(feld, 0, spacing=(h,) * 3)
    nrm = nrm / np.maximum(np.linalg.norm(nrm, axis=1, keepdims=True), 1e-6)
    # Normalen sicher nach außen drehen
    v = v + lo
    if np.mean(f((v + nrm * h).astype(np.float32)[:2000])) < 0:
        nrm = -nrm
    return v, fl, nrm


def objekt(name, v, f, farbe, rau, stoff, eltern_matrix=None):
    me = bpy.data.meshes.new(name)
    me.from_pydata([], [], [])
    me.vertices.add(len(v))
    me.vertices.foreach_set("co", np.asarray(v, np.float32).ravel())
    f = np.asarray(f)
    me.loops.add(f.size)
    me.loops.foreach_set("vertex_index", f.ravel().astype(np.int32))
    me.polygons.add(len(f))
    me.polygons.foreach_set("loop_start", np.arange(0, f.size, f.shape[1], dtype=np.int32))
    me.update(calc_edges=True)
    farbe = np.broadcast_to(np.asarray(farbe, float), (len(v), 3))
    rau = np.broadcast_to(np.asarray(rau, float), (len(v),))
    a = me.color_attributes.new("Farbe", "FLOAT_COLOR", "POINT")
    a.data.foreach_set("color", np.c_[np.clip(farbe, 0, 1) ** 2.2, np.clip(rau, 0, 1)].astype(np.float32).ravel())
    me.polygons.foreach_set("use_smooth", np.ones(len(f), bool))
    import bmesh
    bm = bmesh.new(); bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    me.materials.append(stoff)
    if eltern_matrix is not None:
        o.matrix_world = eltern_matrix
    return o


def material(name, korn, korn_staerke, lack=0.0, unterhaut=0.0, samt=0.0, gewebe=False):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links
    b = n["Principled BSDF"]
    a = n.new("ShaderNodeVertexColor"); a.layer_name = "Farbe"
    l.new(a.outputs["Color"], b.inputs["Base Color"])
    l.new(a.outputs["Alpha"], b.inputs["Roughness"])
    b.inputs["Coat Weight"].default_value = lack
    b.inputs["Coat Roughness"].default_value = 0.08
    b.inputs["Subsurface Weight"].default_value = unterhaut
    b.inputs["Subsurface Radius"].default_value = (0.08, 0.035, 0.015)
    b.inputs["Sheen Weight"].default_value = samt
    k = n.new("ShaderNodeTexCoord")
    t = n.new("ShaderNodeTexNoise"); t.inputs["Scale"].default_value = korn; t.inputs["Detail"].default_value = 6
    l.new(k.outputs["Object"], t.inputs["Vector"])
    bump = n.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = korn_staerke
    bump.inputs["Distance"].default_value = 0.01
    l.new(t.outputs["Fac" if "Fac" in t.outputs else 0], bump.inputs["Height"])
    if gewebe:
        w = n.new("ShaderNodeTexWave"); w.inputs["Scale"].default_value = 28; w.inputs["Distortion"].default_value = 1.2
        w.bands_direction = "DIAGONAL"
        l.new(k.outputs["Object"], w.inputs["Vector"])
        b2 = n.new("ShaderNodeBump"); b2.inputs["Strength"].default_value = 0.12; b2.inputs["Distance"].default_value = 0.004
        l.new(w.outputs[1], b2.inputs["Height"]); l.new(bump.outputs[0], b2.inputs["Normal"])
        l.new(b2.outputs[0], b.inputs["Normal"])
    else:
        l.new(bump.outputs[0], b.inputs["Normal"])
    return m


def misch(a, b, t):
    t = np.clip(np.asarray(t), 0, 1)[..., None]
    return np.asarray(a) * (1 - t) + np.asarray(b) * t


def stufe(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


bpy.ops.wm.read_factory_settings(use_empty=True)
HAUT = material("Weisse_Schokolade", 45, 0.35, lack=0.12, unterhaut=0.12)
NASS = material("Dunkle_Schokolade", 14, 0.12, lack=0.9)
STOFF = material("Stoff", 90, 0.25, samt=0.25, gewebe=True)
HAARE = material("Haare", 60, 0.2, lack=0.25)
ZAHN = material("Zaehne", 30, 0.3, lack=0.7, unterhaut=0.15)
METALL = material("Metall", 40, 0.2)
METALL.node_tree.nodes["Principled BSDF"].inputs["Metallic"].default_value = 0.9
AUGE = material("Auge", 5, 0.0, lack=1.0)
GLUT = bpy.data.materials.new("Glut"); GLUT.use_nodes = True
_b = GLUT.node_tree.nodes["Principled BSDF"]
_b.inputs["Emission Color"].default_value = (1, 0.018, 0.0, 1)
_b.inputs["Emission Strength"].default_value = 1.6
_b.inputs["Base Color"].default_value = (0, 0, 0, 1)

DUNKEL = np.array([0.16, 0.085, 0.05])
ELFENBEIN = np.array([0.74, 0.62, 0.49])
NAVY = np.array([0.10, 0.115, 0.215])
BEIGE = np.array([0.60, 0.44, 0.30])
WEISS = np.array([0.74, 0.71, 0.67])
BRAUN = np.array([0.24, 0.145, 0.09])
BLUT = np.array([0.30, 0.012, 0.012])

# ------------------------------------------------------------------ Kopf
KOPF = Matrix.Translation((0.02, -0.34, 4.72)) @ Matrix.Rotation(math.radians(13), 4, "Y") @ Matrix.Rotation(math.radians(9), 4, "X")


def mund_mitte(x):
    return -0.40 + 1.15 * x * x


def mund_hoehe(x):
    return 0.175 * np.sqrt(np.clip(1 - (np.abs(x) / 0.385) ** 2.4, 0, 1))


def kopf_roh(p):
    q = p.copy(); q[..., 0] = np.abs(q[..., 0])
    d = ellipsoid(p, (0, 0.08, 0.13), (0.53, 0.60, 0.53))
    d = smin(d, ellipsoid(p, (0, -0.10, -0.30), (0.40, 0.42, 0.40)), 0.16)
    d = smin(d, ellipsoid(p, (0, -0.30, -0.66), (0.19, 0.19, 0.13)), 0.16)  # Kinn
    d = smin(d, stab(q, (0.44, 0.02, -0.28), (0.14, -0.30, -0.66), 0.10, 0.09), 0.10)  # Kiefer
    d = smin(d, stab(q, (0.17, -0.46, -0.09), (0.40, -0.25, -0.04), 0.075, 0.09), 0.09)  # Wangenknochen
    d = smin(d, stab(q, (0.06, -0.49, 0.17), (0.36, -0.36, 0.20), 0.075, 0.07), 0.09)  # Brauenwulst
    d = smax(d, -ellipsoid(q, (0.205, -0.53, 0.045), (0.135, 0.17, 0.115)), 0.05)  # Augenhöhle
    d = smax(d, -ellipsoid(q, (0.45, -0.34, -0.27), (0.10, 0.20, 0.12)), 0.12)  # eingefallene Wange
    d = smax(d, -ellipsoid(q, (0.50, -0.22, 0.24), (0.07, 0.17, 0.15)), 0.12)  # Schläfe
    d = smin(d, kette(p, [(0, -0.49, 0.10), (0, -0.585, -0.07), (0, -0.60, -0.115)], [0.04, 0.05, 0.062], 0.04), 0.06)
    d = smin(d, ellipsoid(q, (0.055, -0.555, -0.125), (0.04, 0.05, 0.035)), 0.03)
    d = smax(d, -ellipsoid(q, (0.032, -0.615, -0.158), (0.021, 0.05, 0.026)), 0.012)
    # Ohr
    ohr = ellipsoid(q, (0.545, 0.05, -0.02), (0.05, 0.13, 0.18))
    ohr = smax(ohr, -ellipsoid(q, (0.60, 0.035, 0.0), (0.05, 0.085, 0.125)), 0.02)
    d = smin(d, ohr, 0.03)
    # Hals mit Sehnen
    d = smin(d, stab(p, (0, 0.10, -0.35), (0, 0.28, -1.15), 0.21, 0.24), 0.09)
    d = smin(d, stab(q, (0.20, 0.08, -0.50), (0.07, 0.06, -1.10), 0.035, 0.04), 0.05)
    return d


def kopf_form(p):
    d = kopf_roh(p)
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    spalt = (np.abs(z - mund_mitte(x)) - mund_hoehe(x)) * 0.75
    spalt = np.maximum(spalt, np.abs(x) - 0.385)
    lippe = np.abs(spalt) - 0.012
    d = smin(d, np.maximum(lippe, d - 0.022), 0.02)  # ausgefranster Rand
    d = smax(d, -np.maximum(spalt, y + 0.13), 0.022)
    # Fäden aus geschmolzener Haut im Mund
    for a, b, r in [(-0.31, -0.29, 0.013), (-0.27, -0.21, 0.008), (0.24, 0.27, 0.012), (0.31, 0.305, 0.015), (0.18, 0.17, 0.006)]:
        ob = (a, -0.47 + 0.75 * a * a, mund_mitte(a) + mund_hoehe(a) + 0.015)
        un = (b, -0.44 + 0.75 * b * b, mund_mitte(b) - mund_hoehe(b) - 0.015)
        mi = ((a + b) / 2, (ob[1] + un[1]) / 2, (ob[2] + un[2]) / 2)
        d = smin(d, kette(p, [ob, mi, un], [r * 2, r * 0.7, r * 2], 0.01), 0.03)
    return d


def oberflaeche(x, z, f=kopf_roh, raus=0.0):
    """Punkt auf der Gesichtsseite an (x, z)."""
    y = np.linspace(-1.0, 0.15, 500)
    w = f(np.stack([np.full(500, x), y, np.full(500, z)], -1).astype(np.float32))
    i = np.argmax(w < raus)
    return np.array([x, y[i] if w.min() < raus else 0.1, z])


print("Kopf ...", flush=True)
v, f, nr = netz(kopf_form, (-0.72, -0.78, -1.15), (0.72, 0.80, 0.75), 0.0085)
gesicht_maske = stufe(0.25, -0.1, v[:, 1])
gross = risse(v, 30, 0.018, 3) * stufe(-0.1, 0.25, rauschen(v + 3, 2.2, 2) + 0.12)
fein = risse(v, 260, 0.012, 5) * stufe(0.0, 0.5, rauschen(v + 9, 3, 2))
poren = rauschen(v, 38, 2)
falten = np.sin(v[:, 2] * 95 + 5 * rauschen(v, 5)) * stufe(0.30, 0.16, np.abs(np.abs(v[:, 0]) - 0.2)) * stufe(0.16, 0.02, np.abs(v[:, 2] - 0.05)) * gesicht_maske
innen = stufe(0.02, -0.05, (np.abs(v[:, 2] - mund_mitte(v[:, 0])) - mund_hoehe(v[:, 0]))) * (v[:, 1] < 0) * (np.abs(v[:, 0]) < 0.385)
hoehle = 1 - stufe(0.6, 1.35, np.linalg.norm((np.c_[np.abs(v[:, 0]), v[:, 1], v[:, 2]] - (0.205, -0.50, 0.045)) / (0.135, 0.2, 0.115), axis=1))
v2 = v + nr * (0.010 * rauschen(v, 6) + 0.0022 * poren - 0.022 * gross - 0.007 * fein + 0.0035 * falten)[:, None]
fl = rauschen(v, 4)
c = misch(ELFENBEIN, ELFENBEIN * (0.80, 0.70, 0.60), stufe(-0.3, 0.9, fl))
c = misch(c, (0.42, 0.25, 0.17), 0.45 * stufe(0.2, 1.0, rauschen(v + 4, 9)))
c = misch(c, (0.09, 0.04, 0.03), np.clip(hoehle * 1.1, 0, 0.93))
c = misch(c, DUNKEL * 0.5, np.clip(gross * 1.6 + fein * 0.8, 0, 1))
c = misch(c, (0.07, 0.015, 0.012), innen)
c = misch(c, (0.33, 0.15, 0.10), 0.6 * stufe(0.09, 0.0, np.abs(np.abs(v[:, 2] - mund_mitte(v[:, 0])) - mund_hoehe(v[:, 0]))) * (np.abs(v[:, 0]) < 0.43) * (v[:, 1] < -0.1))
rand = np.abs(v[:, 2] - mund_mitte(v[:, 0])) - mund_hoehe(v[:, 0])
blut = stufe(0.16, 0.0, rand + 0.09 * rauschen(v * (1, 1, 0.35), 7, 3)) * (np.abs(v[:, 0]) < 0.46) * (v[:, 1] < -0.1) * (1 - innen)
c = misch(c, BLUT, 0.88 * blut)
objekt("Kopf", v2, f, c, 0.52 + 0.12 * poren - 0.3 * innen - 0.25 * blut, HAUT, KOPF)


def kugel(name, m, r, farbe, rau, stoff, matrix=KOPF, skala=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=40, ring_count=24)
    o = bpy.context.object
    vv = np.array([w.co for w in o.data.vertices]) * r * np.array(skala) + m
    ff = [list(q.vertices) for q in o.data.polygons]
    bpy.data.objects.remove(o)
    tri = np.array([t for q in ff for t in ([q[:3]] if len(q) == 3 else [q[:3], [q[0], q[2], q[3]]])])
    return objekt(name, vv, tri, farbe, rau, stoff, matrix)


for s in (-1, 1):
    m = np.array([0.205 * s, -0.375, 0.045])
    kugel("Auge", m, 0.105, (0.035, 0.02, 0.02), 0.08, AUGE)
    blick = np.array([-0.06 * s, -1, 0.10]); blick /= np.linalg.norm(blick)
    kugel("Glut", m + blick * 0.094, 0.026, (1, 0.1, 0.02), 0.4, GLUT, skala=(1, 0.6, 1))

# Zähne: unregelmäßige, spitze Kegel
print("Zähne ...", flush=True)
zv, zf, zc = [], [], []


def zahn(wurzel, spitze, r):
    a, b = np.array(wurzel, float), np.array(spitze, float)
    ach = (b - a) / np.linalg.norm(b - a)
    e1 = np.cross(ach, (0, 1, 0.01)); e1 /= np.linalg.norm(e1); e2 = np.cross(ach, e1)
    start = sum(len(k) for k in zv); ringe, seiten = 9, 10
    biege = rng.normal(0, 0.01, 2)
    for i in range(ringe):
        t = i / (ringe - 1)
        rad = r * (1 - t**1.7) * (0.8 + 0.35 * math.sin(min(t * 3, 1) * math.pi)) + 0.002
        m = a + (b - a) * t + (e1 * biege[0] + e2 * biege[1]) * math.sin(t * math.pi)
        w = np.arange(seiten) / seiten * 2 * math.pi
        zv.append(m + rad * (np.cos(w)[:, None] * e1 + 0.75 * np.sin(w)[:, None] * e2))
        zc.append(np.tile(misch((0.30, 0.17, 0.07), (0.72, 0.62, 0.42), stufe(0.0, 0.55, t)) * rng.uniform(0.82, 1.0), (seiten, 1)))
    for i in range(ringe - 1):
        for k in range(seiten):
            n = (k + 1) % seiten
            q = [start + i * seiten + k, start + i * seiten + n, start + (i + 1) * seiten + n, start + (i + 1) * seiten + k]
            zf.extend([[q[0], q[1], q[2]], [q[0], q[2], q[3]]])


for reihe in (1, -1):
    x = -0.345
    while x < 0.35:
        br = rng.uniform(0.036, 0.058)
        h = mund_hoehe(x)
        if rng.random() > 0.07 and h > 0.05:
            y = -0.445 + 1.05 * x * x + (0.035 if reihe < 0 else 0)
            lang = (0.10 + 0.5 * h) * rng.uniform(0.75, 1.3) * (1.0 if reihe > 0 else 0.85)
            oben = mund_mitte(x) + reihe * (h + 0.03)
            zahn((x, y, oben), (x + rng.normal(0, 0.012), y - rng.uniform(0, 0.025), oben - reihe * lang), br * 0.52)
        x += br * 0.93
zv = np.concatenate(zv)
objekt("Zaehne", zv, np.array(zf), misch(np.concatenate(zc), BLUT, 0.85 * stufe(0.0, 0.5, rauschen(zv, 9, 2))), 0.22, ZAHN, KOPF)
kugel("Zunge", np.array([0.0, -0.25, -0.53]), 0.2, (0.20, 0.05, 0.035), 0.2, NASS, skala=(1.0, 0.95, 0.28))

# ------------------------------------------------------------------ Haarkappe und Schmelze
print("Haare ...", flush=True)
ZOPF = np.array([0.17, 0.42, 0.62])


def haar_grenze(p):
    x, y, z = p[..., 0], p[..., 1], p[..., 2]
    vorn = 0.335 - 0.35 * x * x
    seite = np.where(y < -0.12, vorn - 0.9 * np.maximum(0, y + 0.42) , 0.06 - 0.9 * (y + 0.12))
    return z - np.maximum(seite, -0.42)


def kappe(p):
    dick = 0.012 + 0.03 * np.clip(haar_grenze(p), 0, 0.6)
    d = kopf_roh(p) - dick
    d = smax(d, -haar_grenze(p), 0.03)
    return smin(d, ellipsoid(p, ZOPF, (0.13, 0.12, 0.13)), 0.10)


v, f, nr = netz(kappe, (-0.68, -0.72, -0.5), (0.68, 0.85, 0.85), 0.010)
strich = rauschen(v * (1.0, 0.25, 0.6), 22, 3)
v = v + nr * (0.004 * strich)[:, None]
kurz = stufe(0.30, 0.05, v[:, 2])  # Seiten sind kurz rasiert
c = misch(BRAUN * 0.45, BRAUN * 0.8, 0.5 + 0.5 * strich)
c = misch(c, misch(ELFENBEIN * 0.55, BRAUN, 0.55 + 0.3 * strich), 0.45 * kurz)
objekt("Haarkappe", v, f, c, 0.75, HAARE, KOPF)

hv, hf, hc = [], [], []


def straehne(bahn, radius, farbe, seiten=6):
    """Röhre entlang einer Bahn (n x 3), radius je Punkt."""
    bahn, radius = np.asarray(bahn, float), np.asarray(radius, float)
    if SPIEL and len(bahn) > 3 and radius.max() < 0.02:
        w = np.unique(np.linspace(0, len(bahn) - 1, 30 if len(bahn) > 50 else 6).round().astype(int))
        bahn, radius, seiten = bahn[w], radius[w] * 1.15, 3
    tan = np.gradient(bahn, axis=0); tan /= np.linalg.norm(tan, axis=1, keepdims=True) + 1e-9
    n = np.cross(tan[0], (0.3, 0.9, 0.2)); n /= np.linalg.norm(n)
    start = sum(len(k) for k in hv)
    w = np.arange(seiten) / seiten * 2 * math.pi
    for i in range(len(bahn)):
        n = n - tan[i] * (n @ tan[i]); n /= np.linalg.norm(n)
        b = np.cross(tan[i], n)
        hv.append(bahn[i] + radius[i] * (np.cos(w)[:, None] * n + np.sin(w)[:, None] * b))
        hc.append(np.tile(farbe * (0.75 + 0.45 * i / len(bahn)), (seiten, 1)))
    for i in range(len(bahn) - 1):
        for k in range(seiten):
            m = (k + 1) % seiten
            q = [start + i * seiten + k, start + i * seiten + m, start + (i + 1) * seiten + m, start + (i + 1) * seiten + k]
            hf.extend([[q[0], q[1], q[2]], [q[0], q[2], q[3]]])


# gekämmte Strähnen vom Haaransatz bis zum Zopf
def auf_schaedel(p, raus):
    """Schiebt Punkte von innen nach außen bis knapp über den Kopf."""
    m = np.array([0, 0.08, 0.02]); d = p - m; d /= np.linalg.norm(d, axis=1, keepdims=True)
    t = np.linspace(0.3, 1.0, 141)
    w = kopf_roh((m + d[:, None] * t[None, :, None]).astype(np.float32))
    i = (w < 0).shape[1] - 1 - np.argmax((w < 0)[:, ::-1], axis=1)
    return m + d * (t[i] + raus)[:, None]


for k in range(1500):
    w = rng.uniform(-math.pi, math.pi)  # Winkel um den Kopf, 0 = Stirn
    x0, y0 = 0.52 * math.sin(w), 0.08 - 0.58 * math.cos(w)
    z0 = 0.33 - 0.35 * x0 * x0 if abs(w) < 1.0 else max(-0.36, 0.20 - 0.42 * (abs(w) - 1.0))
    a = np.array([x0, y0, z0 + abs(rng.normal(0, 0.05))])
    t = np.linspace(0, rng.uniform(0.75, 1.0), 13)
    b = ZOPF + rng.normal(0, 0.035, 3)
    bahn = a + (b - a) * t[:, None]
    welle = 0.012 * np.sin(t * rng.uniform(6, 14) + k)[:, None] * np.array([1, 0.3, 0.6])
    raus = 0.008 + (0.026 + rng.uniform(0, 0.020)) * np.sin(np.clip(t * 1.6, 0, 1) * math.pi / 2)
    bahn = auf_schaedel(bahn + welle, raus)
    bahn = bahn + (b - bahn) * stufe(0.82, 1.0, t)[:, None]
    straehne(bahn, 0.0095 * (0.35 + np.sin(np.clip(t * 1.2 + 0.05, 0, 1) * math.pi) * 0.65), BRAUN * rng.uniform(0.5, 1.45), 5)
# Haargummi
w = np.linspace(0, 2 * math.pi, 24)
for h in (0.0, 0.035):
    straehne(ZOPF + np.stack([0.115 * np.cos(w), 0.02 + h + 0.05 * np.sin(w), 0.03 + h + 0.105 * np.sin(w)], 1), np.full(24, 0.022), np.array([0.05, 0.04, 0.05]), 8)

# kurzer, gerader Pony
for x in np.linspace(-0.40, 0.40, 150):
    x = x + rng.normal(0, 0.004)
    z0 = 0.43 + rng.uniform(-0.05, 0.09) - 0.35 * x * x
    unten = 0.262 - 0.30 * x * x + rng.normal(0, 0.014)
    t = np.linspace(0, 1, 7)
    bahn = [oberflaeche(x * (1 + 0.04 * k) + 0.006 * math.sin(9 * k + x * 40), z0 + (unten - z0) * k, raus=0.030 - 0.012 * k) for k in t]
    straehne(bahn, 0.0085 * (1 - 0.75 * t**2), BRAUN * rng.uniform(0.55, 1.25), 5)

# Korkenzieherlocken: hoher Zopf, fällt auf seine linke Seite
for k in range(62):
    w = rng.uniform(0, 2 * math.pi); aussen = math.sqrt(rng.random())
    lang = rng.uniform(1.15, 1.75); n = 90
    t = np.linspace(0, 1, n)
    weite = 0.07 + 0.30 * np.sin(np.clip(t * 1.6, 0, 1) * math.pi / 2)
    mx = ZOPF[0] + 0.36 * t**0.8 + np.cos(w) * aussen * weite
    my = ZOPF[1] + 0.06 + 0.22 * np.sin(np.clip(t * 2.4, 0, 1) * math.pi / 2) + np.sin(w) * aussen * weite * 0.6
    mz = ZOPF[2] + 0.06 + 0.24 * np.sin(np.clip(t * 4, 0, 1) * math.pi) - lang * t**1.3
    phase, runden = rng.uniform(0, 6.28), rng.uniform(3.2, 5.0) * lang
    lr = (0.010 + 0.055 * stufe(0.1, 0.6, t)) * rng.uniform(0.8, 1.25) * (1 - 0.35 * t)
    grund = BRAUN * rng.uniform(0.6, 1.35)
    for faden in range(5):  # mehrere Haare laufen in derselben Locke
        ph = phase + t * runden * 2 * math.pi + (faden - 2) * 0.24 + rng.normal(0, 0.05)
        bahn = np.stack([mx + np.cos(ph) * lr, my + np.sin(ph) * lr, mz + (faden - 2) * 0.006], 1)
        dick = rng.uniform(0.009, 0.015) * (1 - 0.8 * t**4)
        straehne(bahn, dick, grund * rng.uniform(0.75, 1.3), 5)
# abstehende feine Haare
for k in range(170):
    if k % 2:
        w = rng.uniform(0, 6.28)
        a = ZOPF + np.array([0.12 * math.cos(w), 0.12 + 0.10 * math.sin(w), rng.uniform(-0.6, 0.15)])
    else:
        x = rng.uniform(-0.4, 0.4); y = rng.uniform(-0.2, 0.4)
        a = np.array([x, y, 0.13 + 0.55 * math.sqrt(max(0, 1 - (x / 0.55) ** 2 - ((y - 0.08) / 0.62) ** 2))])
    r = rng.normal(0, 1, 3); r[2] = abs(r[2]) * 0.5; r /= np.linalg.norm(r)
    t = np.linspace(0, 1, 12)[:, None]
    bahn = a + r * t * rng.uniform(0.12, 0.32) + np.array([0, 0, -0.14]) * t**2 + 0.015 * np.sin(t * 9 + k) * np.roll(r, 1)
    straehne(bahn, np.full(12, 0.0022), BRAUN * 1.2, 3)
objekt("Haare", np.concatenate(hv), np.array(hf), np.concatenate(hc), 0.38, HAARE, KOPF)

# dunkle Schokolade läuft aus Haar, Augen und Mund
print("Schmelze ...", flush=True)
LAEUFE = [(-0.33, 0.33, -0.17, 0.026), (-0.26, 0.34, 0.20, 0.018), (0.30, 0.33, 0.12, 0.024), (0.38, 0.28, -0.30, 0.028),
          (0.05, 0.36, 0.13, 0.020), (-0.41, 0.24, -0.02, 0.018), (0.12, 0.35, 0.24, 0.016),
          (-0.21, -0.05, -0.24, 0.015), (-0.17, -0.05, -0.19, 0.010), (0.22, -0.05, -0.22, 0.017), (0.25, -0.04, -0.15, 0.009),
          (0.08, -0.59, -0.80, 0.020), (-0.10, -0.57, -0.74, 0.015), (-0.02, -0.60, -0.70, 0.011), (0.16, -0.55, -0.68, 0.013)]
bahnen = []
for x, z0, z1, r in LAEUFE:
    t = np.linspace(0, 1, 9)
    pts = [oberflaeche(x + 0.012 * math.sin(4 * k + x * 30), z0 + (z1 - z0) * k, raus=0.004) for k in t]
    if z1 < -0.66:  # tropft frei vom Kinn
        for i in range(1, 9):
            if pts[i][1] > pts[i - 1][1] + 0.02:
                pts[i][1] = pts[i - 1][1] + 0.004
    bahnen.append((pts, r * (0.85 - 0.35 * t) + r * 0.75 * (t > 0.95)))


def schmelze(p):
    d = np.full(p.shape[:-1], 9.0, np.float32)
    for pts, r in bahnen:
        d = smin(d, kette(p, pts, r, 0.012), 0.035)
    return d


v, f, nr = netz(schmelze, (-0.55, -0.75, -0.90), (0.55, 0.15, 0.45), 0.0065)
objekt("Schmelze", v, f, DUNKEL * 0.7, 0.14, NASS, KOPF)

# ------------------------------------------------------------------ Kleidung
print("Jacke ...", flush=True)
SCH = {1: [(0.56, 0.02, 3.66), (0.98, 0.16, 2.62), (0.95, -0.30, 1.72)], -1: [(-0.56, 0.02, 3.66), (-1.06, 0.02, 2.80), (-0.84, -0.93, 2.72)]}


def falten_stoff(p, richtung, dichte):
    q = p + 0.10 * np.stack([rauschen(p + 3 * k, 2.6, 2) for k in range(3)], 1)
    s = 1 - np.abs(rauschen(q * richtung, dichte, 2))
    return np.clip(s, 0, 1) ** 3


def rumpf_f(p):
    d = ellipsoid(p, (0, 0.03, 3.22), (0.70, 0.44, 0.72))
    d = smin(d, ellipsoid(p, (0, 0.02, 2.62), (0.68, 0.47, 0.62)), 0.25)
    d = smin(d, ellipsoid(p, (0, 0.03, 2.25), (0.67, 0.47, 0.42)), 0.2)
    q = p.copy(); q[..., 0] = np.abs(q[..., 0])
    d = smin(d, stab(q, (0.15, 0.06, 3.86), (0.56, 0.02, 3.68), 0.17, 0.25), 0.15)
    d = smax(d, 2.02 - p[..., 2], 0.05)
    loch = ellipsoid(p, (0, -0.10, 4.02), (0.27, 0.36, 0.42))
    d = smax(d, -loch, 0.03)
    return smax(d, -(ellipsoid(p, (0, 0.05, 1.95), (0.58, 0.38, 0.22))), 0.03)


def stoff_netz(name, form, lo, hi, h, farbe_fn, raus_fn):
    v, f, nr = netz(form, lo, hi, h)
    v2 = v + nr * raus_fn(v)[:, None]
    c = farbe_fn(v)
    schmutz = stufe(0.25, 1.0, rauschen(v + 11, 2.2, 4))
    c = misch(c, DUNKEL * 0.9, 0.65 * schmutz) * (1 + 0.10 * rauschen(v, 14, 2))[:, None]
    flecken = stufe(0.70, 0.80, rauschen(v + 21, 3.1, 3))
    c = misch(c, DUNKEL * 0.55, flecken)
    return objekt(name, v2, f, c, 0.92 - 0.65 * flecken, STOFF)


def rumpf_raus(v):
    z = v[:, 2]
    bund = stufe(2.24, 2.20, z)
    fa = 0.075 * falten_stoff(v, np.array([1.0, 1.0, 0.55]), 2.3) + 0.03 * falten_stoff(v + 5, np.array([1, 1, 1.6]), 5)
    fa = fa * (1 - bund) + bund * (0.010 * np.sin(np.arctan2(v[:, 0], -v[:, 1]) * 90) - 0.025)
    naht = -0.02 * np.exp(-((np.abs(v[:, 0]) - 0.075) / 0.008) ** 2) * (v[:, 1] < 0)
    glatt = stufe(0.05, 0.16, np.abs(v[:, 0])) * (v[:, 1] < 0) + (v[:, 1] >= 0)
    return fa * (0.25 + 0.75 * glatt) + naht + 0.02 * rauschen(v, 1.7)


stoff_netz("Jacke", rumpf_f, (-0.95, -0.65, 1.9), (0.95, 0.70, 4.15), 0.013, lambda v: np.tile(NAVY, (len(v), 1)), rumpf_raus)

for s, pk in SCH.items():
    pk = [np.array(a, float) for a in pk]
    hand = pk[2] - pk[1]; hand /= np.linalg.norm(hand)

    def aermel(p, pk=pk):
        d = kette(p, [tuple(a) for a in pk], [0.255, 0.225, 0.185], 0.10)
        ende = (p - pk[2]) @ hand.astype(np.float32)
        return smax(d, ende - 0.02, 0.03)

    def lauf(v, pk=pk):
        """Position entlang des Ärmels: 0 Schulter, 1 Ellbogen, 2 Handgelenk; dazu Punkt auf der Achse."""
        aus, best, achse = np.zeros(len(v)), np.full(len(v), 9.0), np.zeros_like(v)
        for i in range(2):
            ba = pk[i + 1] - pk[i]
            t = np.clip((v - pk[i]) @ ba / (ba @ ba), 0, 1)
            m = pk[i] + t[:, None] * ba
            d = np.linalg.norm(v - m, axis=1)
            j = d < best
            aus[j], best[j], achse[j] = (i + t)[j], d[j], m[j]
        return aus, achse

    def aermel_raus(v):
        t, m = lauf(v)
        ring = 1 - np.abs(np.sin(t * 13 + 1.6 * rauschen(v, 2.2, 2) + 1.5 * np.arctan2(v[:, 1] - m[:, 1], v[:, 0] - m[:, 0])))
        stark = 0.35 + 0.65 * np.exp(-((t - 1) / 0.3) ** 2) + 0.7 * np.exp(-((t - 1.75) / 0.16) ** 2)
        bund = stufe(1.83, 1.87, t)
        return (0.050 * ring**1.2 * stark * stufe(-0.5, 0.5, rauschen(v + 2, 2.5, 2)) + 0.055 * falten_stoff(v, np.array([1, 1, 0.8]), 2.6)) * (1 - bund) + bund * (0.009 * np.sin(np.arctan2((v - m) @ np.cross(hand, (0, 0, 1)), (v - m) @ np.cross(hand, np.cross(hand, (0, 0, 1)))) * 34) - 0.02) - 0.02

    def aermel_farbe(v, s=s):
        t, m = lauf(v)
        r = v - m; r /= np.linalg.norm(r, axis=1, keepdims=True) + 1e-9
        aussen = np.array([s * 0.97, 0.05, 0.25])
        streif = stufe(0.86, 0.885, r @ aussen) * (t < 1.84) * (v[:, 2] < 3.80)
        c = misch(np.tile(NAVY, (len(v), 1)), BEIGE, streif)
        return misch(c, WEISS * 0.85, streif * (t > 1.12))

    a = np.min(pk, 0) - 0.42; b = np.max(pk, 0) + 0.42
    stoff_netz("Aermel_" + ("L" if s > 0 else "R"), aermel, a, b, 0.013, aermel_farbe, aermel_raus)


def kapuze(p):
    # Kragen: dicker, offener Ring; hinten hängt der Sack
    w = np.arctan2(p[..., 0], -(p[..., 1] - 0.04))
    hoch = 3.90 + 0.10 * (1 - np.cos(w)) / 2 - 0.16 * np.exp(-((w / 0.55) ** 2))
    rad = np.sqrt((p[..., 0] / 1.05) ** 2 + (p[..., 1] - 0.04) ** 2)
    d = np.sqrt((np.abs(rad - 0.37) / 0.72) ** 2 + ((p[..., 2] - hoch) / 1.15) ** 2) * 0.8 - 0.115
    d = smax(d, 0.055 - np.where(p[..., 1] < 0, np.abs(p[..., 0]), 1.0), 0.03)
    sack = ellipsoid(p, (0, 0.44, 3.66), (0.50, 0.17, 0.34))
    sack = smin(sack, ellipsoid(p, (0, 0.47, 3.36), (0.24, 0.12, 0.28)), 0.15)
    sack = smax(sack, -ellipsoid(p, (0, 0.40, 3.98), (0.34, 0.11, 0.24)), 0.05)
    return smin(d, sack, 0.07)


stoff_netz("Kapuze", kapuze, (-0.7, -0.6, 2.95), (0.7, 0.85, 4.25), 0.012, lambda v: np.tile(BEIGE, (len(v), 1)),
           lambda v: 0.055 * falten_stoff(v, np.array([1, 1, 1.5]), 3.2) + 0.015 * rauschen(v, 5))

print("Hose ...", flush=True)


def hose(p):
    d = ellipsoid(p, (0, 0.05, 2.12), (0.60, 0.42, 0.40))
    for s in (-1, 1):
        d = smin(d, kette(p, [(0.27 * s, 0.05, 2.0), (0.34 * s, -0.07, 1.18), (0.35 * s, 0.08, 0.40)], [0.36, 0.29, 0.215], 0.10), 0.07)
    return smax(d, 0.30 - p[..., 2], 0.04)


def hose_raus(v):
    z = v[:, 2]
    knie = np.exp(-((z - 1.15) / 0.25) ** 2); unten = np.exp(-((z - 0.52) / 0.16) ** 2)
    ring = 1 - np.abs(np.sin(z * 15 + 1.8 * rauschen(v, 2.0, 2) + 1.2 * np.arctan2(v[:, 1], np.abs(v[:, 0]) - 0.34)))
    bund = stufe(0.44, 0.40, z)
    return (0.045 * ring**1.2 * (0.1 + 0.6 * knie + unten) * stufe(-0.5, 0.5, rauschen(v + 6, 2.2, 2)) + 0.075 * falten_stoff(v, np.array([1, 1, 0.45]), 2.4)) * (1 - bund) + bund * (0.008 * np.sin(np.arctan2(v[:, 1] - 0.08, np.abs(v[:, 0]) - 0.35) * 40) - 0.03) - 0.02


stoff_netz("Hose", hose, (-0.85, -0.65, 0.22), (0.85, 0.65, 2.55), 0.013, lambda v: np.tile(BEIGE * 1.08, (len(v), 1)), hose_raus)

for s in (-1, 1):
    def schuh(p, s=s):
        q = p - np.array([0.36 * s, 0, 0], np.float32)
        q = np.stack([q[..., 0] * 1 + 0.12 * s * q[..., 1], q[..., 1], q[..., 2]], -1)
        d = ellipsoid(q, (0, 0.06, 0.24), (0.20, 0.26, 0.24))
        d = smin(d, ellipsoid(q, (0, -0.30, 0.16), (0.21, 0.32, 0.17)), 0.12)
        sohle = np.maximum(np.sqrt((q[..., 0] / 0.235) ** 2 + ((q[..., 1] + 0.14) / 0.50) ** 2) * 0.235 - 0.235, np.abs(q[..., 2] - 0.05) - 0.05)
        return smax(smin(d, sohle, 0.015), -p[..., 2], 0.01)

    stoff_netz("Schuh", schuh, (0.36 * s - 0.34, -0.72, -0.03), (0.36 * s + 0.34, 0.45, 0.55), 0.011,
               lambda v: misch(np.tile(WEISS * 0.9, (len(v), 1)), WEISS * 0.55, v[:, 2] < 0.1), lambda v: 0.012 * rauschen(v, 5))

# Kordeln und Reißverschluss
hv, hf, hc = [], [], []
for s, l in ((-1, 0.50), (1, 0.36)):
    t = np.linspace(0, 1, 16)
    straehne(np.stack([0.06 * s + 0.05 * s * t + 0.012 * np.sin(t * 9), -0.47 - 0.05 * np.sin(t * 2), 2.10 - l * t], 1), np.full(16, 0.026), WEISS * 0.8, 8)
    straehne(np.stack([np.full(3, 0.11 * s + 0.005), np.full(3, -0.515), 2.10 - l - np.linspace(0, 0.07, 3)], 1), np.full(3, 0.034), WEISS * 0.6, 8)
objekt("Kordeln", np.concatenate(hv), np.array(hf), np.concatenate(hc), 0.9, STOFF)
hv, hf, hc = [], [], []
for i, z in enumerate(np.arange(2.06, 3.62, 0.030)):
    y = oberflaeche(0.0, z, rumpf_f)[1] - 0.018
    straehne([(-0.024 + 0.006 * (i % 2), y, z), (0.018 + 0.006 * (i % 2), y, z)], [0.011, 0.011], np.array([0.30, 0.29, 0.30]), 6)
y = oberflaeche(0.0, 3.55, rumpf_f)[1] - 0.05
straehne([(0, y, 3.60), (0, y - 0.012, 3.53), (0.008, y - 0.012, 3.40)], [0.034, 0.030, 0.022], np.array([0.5, 0.48, 0.46]), 8)
objekt("Reissverschluss", np.concatenate(hv), np.array(hf), np.concatenate(hc), 0.35, METALL)

# ------------------------------------------------------------------ Hände: zu lange Finger
print("Hände ...", flush=True)
for s, pk in SCH.items():
    h0 = np.array(pk[2], float); r = h0 - np.array(pk[1], float); r /= np.linalg.norm(r)
    greift = s < 0
    quer = np.array([1.0, 0, 0]) if greift else np.array([0.25, -1.0, 0.0])
    quer -= r * (quer @ r); quer /= np.linalg.norm(quer)
    hinab = np.cross(r, quer)
    if hinab[2] > 0 and greift: hinab = -hinab
    if not greift and hinab[1] > 0: hinab = -hinab
    if not greift: hinab = np.array([-s * 0.55, -0.5, 0.0])
    ketten = [([h0 - r * 0.15, h0 + r * 0.10], [0.10, 0.105])]
    for i, (o, l) in enumerate(zip((-1.5, -0.5, 0.5, 1.5), (0.88, 1.0, 0.96, 0.78))):
        a = h0 + r * 0.05 + quer * o * 0.05
        b = h0 + r * 0.30 + quer * o * 0.082
        c1 = b + (r * 0.92 + quer * o * 0.13 + (-0.18 if greift else 0.1) * hinab) * 0.30 * l
        d1 = c1 + (r * 0.80 + quer * o * 0.05 + 0.50 * hinab) * 0.26 * l
        e1 = d1 + (r * 0.45 + 0.80 * hinab) * 0.26 * l
        ketten.append(([a, b, c1, d1, e1], [0.060, 0.056, 0.040, 0.032, 0.006]))
        for k, rr in ((b, 0.060), (c1, 0.050), (d1, 0.040)):
            ketten.append(([k, k + r * 0.004], [rr, rr]))
    da = quer * (-1 if greift else 1)
    b = h0 + r * 0.08 + da * 0.08; c1 = b + (r * 0.5 + da * 0.75) * 0.24; d1 = c1 + (r * 0.85 + da * 0.1 + 0.3 * hinab) * 0.26
    ketten.append(([h0, b, c1, d1], [0.06, 0.055, 0.042, 0.008]))
    alle = np.concatenate([np.array(k[0]) for k in ketten])

    def hand_f(p):
        d = np.full(p.shape[:-1], 9.0, np.float32)
        for pts, ra in ketten:
            d = smin(d, kette(p, pts, ra, 0.015), 0.022)
        return d

    v, f, nr = netz(hand_f, alle.min(0) - 0.14, alle.max(0) + 0.14, 0.0075)
    fern = np.clip((v - h0) @ r / 0.75, 0, 1) if greift else np.clip((h0[2] - v[:, 2]) / 0.8, 0, 1)
    ri = risse(v, 260, 0.014, 8)
    v = v + nr * (0.006 * rauschen(v, 11) - 0.010 * ri * (1 - fern))[:, None]
    nass = stufe(0.25, 0.60, fern + 0.18 * rauschen(v, 6))
    c = misch(ELFENBEIN * 0.85, ELFENBEIN * 0.55, stufe(-0.2, 0.8, rauschen(v, 8)))
    c = misch(misch(c, DUNKEL * 0.5, ri), DUNKEL * 0.75, nass)
    c = misch(c, BLUT * 0.9, 0.9 * stufe(0.55, 0.9, fern + 0.3 * rauschen(v, 7)) * greift)
    objekt("Hand_" + ("L" if s > 0 else "R"), v, f, c, 0.5 - 0.34 * nass, NASS)

ziel = sys.argv[1]
bpy.ops.wm.save_as_mainfile(filepath=ziel + "/choco_alan.blend")
print("Dreiecke:", {o.name: len(o.data.polygons) for o in bpy.data.objects if o.type == "MESH"})
