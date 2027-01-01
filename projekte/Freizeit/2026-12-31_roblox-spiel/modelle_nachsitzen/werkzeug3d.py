"""Gemeinsame Werkzeuge für schulteile.py und detailteile.py: Formen, Oberflächen, Backen, Speichern.

Koordinaten: Blender +X = Roblox +X, Blender +Z = Roblox +Y (oben), Blender -Y = Roblox +Z (vorn).
"""
import math
import os
import random
import re
import subprocess
import sys
import tempfile

import bpy
import bmesh
import numpy as np
from mathutils import Matrix, Vector, noise

PI = math.pi
T, R = Matrix.Translation, Matrix.Rotation
HIER = os.path.dirname(os.path.abspath(__file__))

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
    """Merkt sich die Oberfläche als eigenes Merkmal, weil Blender material_index beim Verbinden verwirft."""
    a = o.data.attributes.get("Art") or o.data.attributes.new("Art", "INT", "FACE")
    a.data.foreach_set("value", [idx] * len(o.data.polygons))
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


def bildflaeche(w, h, m=Matrix(), idx=0, biegen=None, nx=1, nz=1):
    """Flache Bildseite nach vorn (Blender -Y); biegen(u, v) gibt den Versatz nach vorn."""
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("Bild")
    gitter = [[None] * (nz + 1) for _ in range(nx + 1)]
    wo = {}
    for i in range(nx + 1):
        for k in range(nz + 1):
            u, v = i / nx, k / nz
            p = bm.verts.new(m @ Vector(((u - 0.5) * w, -(biegen(u, v) if biegen else 0), (v - 0.5) * h)))
            gitter[i][k], wo[p] = p, (u, v)
    for i in range(nx):
        for k in range(nz):
            f = bm.faces.new((gitter[i][k], gitter[i + 1][k], gitter[i + 1][k + 1], gitter[i][k + 1]))
            for s in f.loops:
                s[uv].uv = wo[s.vert]
    return mat_idx(objekt("t", bm), idx)


def projiziere(o, mitte, gross, wie="vorn"):
    """Legt die UV-Ebene "Bild" flach von vorn (x/z) oder von oben (x/y) über das ganze Objekt."""
    uv = o.data.uv_layers.get("Bild") or o.data.uv_layers.new(name="Bild")
    k = 1 if wie == "oben" else 2
    for s in o.data.loops:
        c = o.data.vertices[s.vertex_index].co
        uv.data[s.index].uv = ((c.x - mitte[0]) / gross[0] + 0.5, (c[k] - mitte[k]) / gross[1] + 0.5)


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

    if art.startswith("bild:"):  # gemaltes Bild aus bilder/, liegt auf der UV-Ebene "Bild"
        uv, t = n.new("ShaderNodeUVMap"), n.new("ShaderNodeTexImage")
        uv.uv_map = "Bild"
        t.image = bpy.data.images.load(os.path.join(HIER, "bilder", art[5:]), check_existing=True)
        l.new(uv.outputs[0], t.inputs[0])
        hell = n.new("ShaderNodeGamma")
        hell.inputs[1].default_value = 0.8 if art.startswith("bild:roan") else 1.0
        l.new(t.outputs[0], hell.inputs[0])
        return mit_ao(hell.outputs[0], 0.6), 0.82, 0.0, rauschen(n, l, 5, 0.3, 0.7), 0.01

    if art.startswith("farbe:"):  # farbe:r,g,b[,rau[,metall]] mit Schmutz und Abrieb
        w = [float(x) for x in art[6:].split(",")]
        c = tuple(w[:3])
        fleck = rauschen(n, l, 2.2, 0.42, 0.72, 0, 0.6)
        f = mische(n, l, fleck, c, tuple(x * 0.45 + 0.008 for x in c))
        f = mische(n, l, rauschen(n, l, 11, 0.6, 0.72, 0, 0.35), f, tuple(min(1, x * 1.5 + 0.03) for x in c))
        return mit_ao(f, 0.28), w[3] if len(w) > 3 else 0.75, w[4] if len(w) > 4 else 0.0, rauschen(n, l, 6, 0.3, 0.7), 0.006

    if art.startswith("altholz"):  # altes Schulholz; altholz1..3 mit Kritzeleien auf der UV-Ebene "Bild"
        ko, st = n.new("ShaderNodeTexCoord"), n.new("ShaderNodeMapping")
        st.inputs["Scale"].default_value = (0.9, 7.0, 7.0)
        l.new(ko.outputs["Object"], st.inputs[0])
        t = n.new("ShaderNodeTexNoise")
        t.inputs["Scale"].default_value, t.inputs["Detail"].default_value, t.inputs["Distortion"].default_value = 2.0, 8.0, 0.7
        l.new(st.outputs[0], t.inputs["Vector"])
        maser = t.outputs[0]
        f = mische(n, l, rechne(n, l, "MULTIPLY", rechne(n, l, "SUBTRACT", maser, 0.3), 2.2), (0.05, 0.028, 0.014), (0.17, 0.098, 0.05))
        f = mische(n, l, rauschen(n, l, 1.1, 0.45, 0.7, 0, 0.7), f, (0.032, 0.022, 0.015))
        if art != "altholz":
            uv, k = n.new("ShaderNodeUVMap"), n.new("ShaderNodeTexImage")
            uv.uv_map = "Bild"
            k.image = bpy.data.images.load(os.path.join(HIER, "bilder", f"kritzel{art[7:]}.jpg"), check_existing=True)
            k.image.colorspace_settings.name = "Non-Color"
            l.new(uv.outputs[0], k.inputs[0])
            f = mische(n, l, rechne(n, l, "MULTIPLY", k.outputs[0], 0.75), f, (0.34, 0.235, 0.14))
        return mit_ao(f, 0.25), 0.62, 0.0, maser, 0.04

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

    if art.startswith("aufkleber:"):  # Spindblech mit durchsichtigem Aufkleberbild darüber
        f, rau, met, h, st = oberflaeche("spind_blech", n, l)
        uv, t = n.new("ShaderNodeUVMap"), n.new("ShaderNodeTexImage")
        uv.uv_map = "Bild"
        t.image = bpy.data.images.load(os.path.join(HIER, "bilder", art[10:]), check_existing=True)
        t.extension = "CLIP"
        l.new(uv.outputs[0], t.inputs[0])
        return mische(n, l, t.outputs[1], f, t.outputs[0]), mische(n, l, t.outputs[1], rau, 0.7), mische(n, l, t.outputs[1], met, 0.0), h, st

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


# ---------- Backen (Farbe, Rauheit+Metall, Normale) ----------
def backen(o, arten, px=512):
    aktiv(o)
    o.data.validate(verbose=False)
    for f in o.data.polygons:
        f.use_smooth = True
    if hasattr(o.data, "use_auto_smooth"):
        o.data.use_auto_smooth = True
        o.data.auto_smooth_angle = math.radians(38)
    back = o.data.uv_layers.new(name="Backen")
    o.data.uv_layers.active = back
    back.active_render = True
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

    merkmal = o.data.attributes["Art"]
    for p, a in zip(o.data.polygons, merkmal.data):
        p.material_index = min(a.value, len(arten) - 1)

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
    o.data.attributes.remove(o.data.attributes["Art"])
    # Die Hilfsebene "Bild" wird im Spiel nicht gebraucht
    if "Bild" in o.data.uv_layers:
        o.data.uv_layers.remove(o.data.uv_layers["Bild"])


# ---------- Bauen, prüfen, als eine GLB speichern ----------
def teil_backen(bauen, art, px):
    random.seed(bauen.__name__)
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
    g = o.dimensions
    # Maße für karte/nachsitzen (Roblox: X = x, Y = z, Z = -y)
    print(
        f"TEIL {o.name}: {tris} Dreiecke | Groesse=({g.x:.2f}, {g.z:.2f}, {g.y:.2f}) | Mitte=({mitte.x:.2f}, {mitte.z:.2f}, {-mitte.y:.2f})",
        flush=True,
    )
    return o


def speichere(ziel, liste, nur=(), prozesse=None):
    """Backt alle Teile (aufgeteilt auf mehrere Prozesse) und legt sie nebeneinander in eine GLB."""
    liste = [x for x in liste if not nur or x[0].__name__ in nur]
    helfer = os.environ.get("TEILE_HELFER")
    if helfer:  # dieser Prozess backt nur seinen Anteil und gibt ihn als .blend zurück
        k, von, datei = helfer.split("|")
        fertig = [teil_backen(*x) for x in liste[int(k) :: int(von)]]
        bpy.data.libraries.write(datei, set(fertig), fake_user=True)
        return
    prozesse = min(prozesse or os.cpu_count() or 1, len(liste))
    with tempfile.TemporaryDirectory() as ordner:
        laufend = []
        for k in range(prozesse):
            datei = os.path.join(ordner, f"{k}.blend")
            umwelt = dict(os.environ, TEILE_HELFER=f"{k}|{prozesse}|{datei}")
            laufend.append((datei, subprocess.Popen([sys.executable, *sys.argv], env=umwelt, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)))
        gebaut, masse = [], []
        for datei, p in laufend:
            aus = p.communicate()[0]
            if p.returncode:
                raise SystemExit(aus)
            masse += [z for z in aus.splitlines() if z.startswith("TEIL ")]
            with bpy.data.libraries.load(datei) as (quelle, hier):
                hier.objects = list(quelle.objects)
            gebaut += hier.objects
        print("\n".join(sorted(masse)))
        platz = 0.0
        for o in sorted(gebaut, key=lambda o: o.name):
            szene.collection.objects.link(o)
            o.hide_render = False
            platz += o.dimensions.x / 2 + 1.0
            o.location = (platz, 0, 0)
            platz += o.dimensions.x / 2
        os.makedirs(os.path.dirname(os.path.abspath(ziel)), exist_ok=True)
        bpy.ops.export_scene.gltf(filepath=os.path.abspath(ziel), export_format="GLB", export_image_format="AUTO")
    if not nur:  # Größe, Mitte und Dreiecke für die Karte, damit nie jemand Zahlen abtippt
        name = os.path.splitext(os.path.basename(ziel))[0]
        zeilen = [re.match(r"TEIL (\w+): (\d+) .*?=\((.*?)\).*?=\((.*?)\)", z).groups() for z in sorted(masse)]
        with open(os.path.join(HIER, "..", "karte", "nachsitzen", "masse", name + ".luau"), "w") as f:
            f.write(f"-- Automatisch geschrieben von modelle_nachsitzen für {name}.glb: Größe, Mitte, Dreiecke. Nicht von Hand ändern.\nreturn {{\n")
            for n, d, g, m in zeilen:
                f.write(f"\t{n} = {{ gross = {{ {g} }}, mitte = {{ {m.replace('-0.00', '0.00')} }}, dreiecke = {d} }},\n")
            f.write("}\n")
    summe = sum(int(z.split(": ")[1].split()[0]) for z in masse)
    print(f"FERTIG: {ziel} ({len(gebaut)} Teile, {summe} Dreiecke, {os.path.getsize(ziel) / 1048576:.2f} MB)", flush=True)
