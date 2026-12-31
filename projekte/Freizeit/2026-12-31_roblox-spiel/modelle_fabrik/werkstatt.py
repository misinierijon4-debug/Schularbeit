"""Gemeinsames Werkzeug für fabrikteile.py und raumteile.py: Formen, Oberflächen, Backen, Speichern."""
import bpy  # muss zuerst geladen werden

import math
import os
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

import bmesh
import numpy as np
from mathutils import Matrix, Vector, noise

ORDNER, ZIEL, NUR = sys.argv[1], sys.argv[2], sys.argv[3:]
PI = math.pi
BLECH = {"spind": 0.3, "maschine": 0.25, "zinn": 0.5}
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
    if art == "holz":
        f, rau, hoehe = bilder("Wood035", n, l, 0.32)
        f = mische(n, l, 1.0, f, (0.42, 0.33, 0.25), "MULTIPLY")
        f = mische(n, l, rauschen(n, l, 0.8, 0.45, 0.7, 0, 0.75), f, (0.012, 0.008, 0.005))
        return mische(n, l, 1.0, f, mische(n, l, tief, 0.05, 1.0), "MULTIPLY"), rau, 0.0, hoehe, 0.03
    if art == "jute":
        # Grobes Gewebe aus zwei gekreuzten Fadenmustern
        ko, faeden = n.new("ShaderNodeTexCoord"), []
        for richtung in ("X", "Z"):
            t = n.new("ShaderNodeTexWave")
            t.bands_direction = richtung
            t.inputs["Scale"].default_value = 9
            t.inputs["Distortion"].default_value = 3
            l.new(ko.outputs["Object"], t.inputs["Vector"])
            faeden.append(t.outputs[1])
        netz = rechne(n, l, "MULTIPLY", rechne(n, l, "ADD", faeden[0], faeden[1]), 0.6)
        f = mische(n, l, netz, (0.06, 0.042, 0.025), (0.15, 0.106, 0.064))
        f = mische(n, l, rauschen(n, l, 0.9, 0.42, 0.66, 0, 0.9), f, (0.022, 0.011, 0.006))
        return mische(n, l, 1.0, f, mische(n, l, tief, 0.1, 1.0), "MULTIPLY"), 0.95, 0.0, netz, 0.03
    if art in ("fliese", "putz"):
        f, rau, hoehe = bilder("Concrete044D", n, l, 0.4)
        if art == "putz":
            f = mische(n, l, 1.0, f, (0.13, 0.11, 0.09), "MULTIPLY")
            return f, rau, 0.0, hoehe, 0.06
        f = mische(n, l, rauschen(n, l, 0.35, 0.3, 0.7), (0.36, 0.35, 0.28), (0.24, 0.25, 0.2))
        dreck = rechne(n, l, "ADD", rauschen(n, l, 0.4, 0.46, 0.72, 0, 0.9), rechne(n, l, "SUBTRACT", 0.8, tief))
        f = mische(n, l, dreck, f, (0.024, 0.016, 0.01))
        riss = risse(n, l, 0.62, 0.01)
        f = mische(n, l, riss, f, (0.006, 0.005, 0.004))
        rau = mische(n, l, dreck, 0.16, 0.75)
        return f, rau, 0.0, rechne(n, l, "SUBTRACT", 0.6, riss), 0.02
    if art == "eis":
        f = mische(n, l, rauschen(n, l, 1.3, 0.3, 0.7), (0.2, 0.3, 0.36), (0.5, 0.6, 0.66))
        hoehe = rauschen(n, l, 2.5, 0.3, 0.7)
        return mische(n, l, 1.0, f, mische(n, l, tief, 0.3, 1.0), "MULTIPLY"), 0.12, 0.0, hoehe, 0.05
    # Metall: Rostfotos, darauf Reste von Blech oder Lack
    skala = {"kessel": 0.16, "fass": 0.3, "rad": 1.1, "flansch": 1.0, "kette": 0.8, **BLECH}[art]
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
        "spind": (0.05, 0.105, 0.085),
        "maschine": (0.055, 0.085, 0.06),
        "zinn": (0.2, 0.19, 0.17),
    }[art]
    fleck = rauschen(n, l, {"kessel": 0.42, "fass": 0.9, "rad": 5, "flansch": 4, "kette": 2}.get(art, 0.8), 0.485, 0.53, 0, 1, 9)
    kante = rechne(n, l, "MULTIPLY", fleck, tief)
    farbe = mische(n, l, rechne(n, l, "MULTIPLY", kante, 0.93), f, lack)
    if art in ("kessel", "fass", "spind", "maschine", "zinn"):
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
    arten = art if isinstance(art, tuple) else (art,)
    if len(arten) == 1:
        o.data.materials.clear()
    felder = []
    for i, a in enumerate(arten):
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
        farbe, rau, metall, hoehe, staerke = oberflaeche(a, n, l)
        bump.inputs["Distance"].default_value = staerke
        l.new(hoehe, bump.inputs["Height"])
        l.new(bump.outputs[0], bsdf.inputs["Normal"])
        ziel = n.new("ShaderNodeTexImage")
        n.active = ziel
        felder.append((l, aus, em, bsdf, ziel, {"Farbe": farbe, "Rau": rau, "Metall": metall}))
        if i < len(o.data.materials):
            o.data.materials[i] = m
        else:
            o.data.materials.append(m)
    fertig = {}
    for was in ("Farbe", "Rau", "Metall", "Normal"):
        b = bpy.data.images.new(f"{o.name}_{was}", px, px, alpha=False)
        if was != "Farbe":
            b.colorspace_settings.name = "Non-Color"
        for l, aus, em, bsdf, ziel, werte in felder:
            ziel.image = b
            if was == "Normal":
                l.new(bsdf.outputs[0], aus.inputs[0])
                continue
            wert = werte[was]
            for v in list(em.inputs[0].links):
                l.remove(v)
            if isinstance(wert, (int, float)):
                em.inputs[0].default_value = (wert, wert, wert, 1)
            else:
                l.new(wert, em.inputs[0])
            l.new(em.outputs[0], aus.inputs[0])
        bpy.ops.object.bake(type="NORMAL" if was == "Normal" else "EMIT")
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
    for p in o.data.polygons:
        p.material_index = 0
    o.data.materials.clear()
    o.data.materials.append(f)

def fertigen(liste):
    """Baut jedes Teil in einem eigenen Prozess (vier zugleich) und legt alle in eine GLB-Datei."""
    if not NUR:
        # Mit TEILE=<Ordner> bleiben schon gebackene Teile erhalten
        ordner = os.environ.get("TEILE") or tempfile.mkdtemp()

        def einzeln(eintrag):
            name = eintrag[0].__name__
            ziel = os.path.join(ordner, name + ".glb")
            if os.path.exists(ziel):
                return ziel
            aus = subprocess.run(
                [sys.executable, sys.argv[0], ORDNER, ziel, name], capture_output=True, text=True, check=False
            )
            if aus.returncode or not os.path.exists(ziel):
                raise RuntimeError(f"{name}: {aus.stdout[-1500:]}{aus.stderr[-1500:]}")
            print(*[z for z in aus.stdout.splitlines() if z.startswith("TEIL")], flush=True)
            return ziel

        with ThreadPoolExecutor(4) as helfer:
            dateien = list(helfer.map(einzeln, liste))
        for d in dateien:
            bpy.ops.import_scene.gltf(filepath=d)
    for bauen, art, px in liste:
        if bauen.__name__ not in NUR:
            continue
        o = bauen()
        o.data.update()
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
        print(
            f"TEIL {o.name}: {dreiecke} Dreiecke, {g.x:.2f} x {g.z:.2f} x {g.y:.2f} Studs, "
            f"Mitte {mitte.x:.2f}/{mitte.z:.2f}/{-mitte.y:.2f}",
            flush=True,
        )
    # Nebeneinander ablegen, damit man sie nach dem Import unterscheiden kann
    platz = 0
    for o in szene.objects:
        o.hide_render = False
        platz += o.dimensions.x / 2 + 1
        o.location.x = platz
        platz += o.dimensions.x / 2
    bpy.ops.export_scene.gltf(
        filepath=os.path.abspath(ZIEL),
        export_format="GLB",
        export_image_format="AUTO" if NUR else "JPEG",
        export_image_quality=88,
    )
