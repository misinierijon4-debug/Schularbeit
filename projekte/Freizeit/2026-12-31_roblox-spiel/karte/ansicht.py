"""Rendert die Karte zur Kontrolle (Näherung, kein Bild aus Roblox Studio).

Start: python ansicht.py <teile.json> <Materialordner> <Ausgabe.png> x,y,z zielx,y,z [Optionen]
Optionen: strom=1 lampe=1 breite=960 proben=48 oben=0 pruef=2 nah=60 glb=<Datei.glb,Datei.glb> hell=1 belichtung=0
Der Materialordner enthält die Texturen aus Roblox (content-textures3.zip), als PNG, und bleibt außerhalb des Repos.
"""
import bpy  # muss zuerst geladen werden

import json
import math
import os
import sys

import numpy as np
from mathutils import Matrix, Vector

QUELLE, TEXTUREN, ZIEL = sys.argv[1:4]
AUGE = Vector([float(a) for a in sys.argv[4].split(",")])
BLICK = Vector([float(a) for a in sys.argv[5].split(",")])
OPT = dict(a.split("=", 1) for a in sys.argv[6:])


def opt(name, sonst):
    return type(sonst)(OPT.get(name, sonst))


STROM, LAMPE, BREITE = opt("strom", 1), opt("lampe", 1), opt("breite", 960)
OBEN = opt("oben", 0.0)
teile = json.load(open(QUELLE))
B = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # Roblox (Y hoch) -> Blender
KACHEL = {"Brick": 10, "Concrete": 14, "CorrodedMetal": 10, "DiamondPlate": 5, "Metal": 8}
ORDNER = {"SmoothPlastic": None, "Neon": None, "Foil": "foil"}

for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)


def linear(c):
    return [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c]


def lage(p):
    x, y, z, *r = p["lage"]
    return B @ Matrix(((r[0], r[1], r[2], x), (r[3], r[4], r[5], y), (r[6], r[7], r[8], z), (0, 0, 0, 1)))


def material(name, durch):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links
    b = n["Principled BSDF"]
    farbe = n.new("ShaderNodeVertexColor")
    farbe.layer_name = "Farbe"
    if name == "Neon":
        b.inputs["Emission Strength"].default_value = 1.6
        l.new(farbe.outputs[0], b.inputs["Emission Color"])
        l.new(farbe.outputs[0], b.inputs["Base Color"])
        return m
    ordner = ORDNER.get(name, name.lower())
    if ordner is None:
        l.new(farbe.outputs[0], b.inputs["Base Color"])
        b.inputs["Roughness"].default_value = 0.28
    else:

        def bild(art, daten):
            t = n.new("ShaderNodeTexImage")
            t.image = bpy.data.images.load(f"{TEXTUREN}/{ordner}/{art}.png")
            t.image.alpha_mode = "CHANNEL_PACKED"
            if daten:
                t.image.colorspace_settings.name = "Non-Color"
            return t

        d, r, w = bild("diffuse", False), bild("reflection", True), bild("normal", True)
        # Alpha der Farbtextur sagt, wie stark die Teilfarbe wirkt
        tint = n.new("ShaderNodeMix")
        tint.data_type = "RGBA"
        tint.inputs[6].default_value = (1, 1, 1, 1)
        l.new(d.outputs[1], tint.inputs[0])
        l.new(farbe.outputs[0], tint.inputs[7])
        mal = n.new("ShaderNodeMix")
        mal.data_type, mal.blend_type = "RGBA", "MULTIPLY"
        mal.inputs[0].default_value = 1
        l.new(tint.outputs[2], mal.inputs[6])
        l.new(d.outputs[0], mal.inputs[7])
        l.new(mal.outputs[2], b.inputs["Base Color"])
        s = n.new("ShaderNodeSeparateColor")
        l.new(r.outputs[0], s.inputs[0])
        l.new(s.outputs[1], b.inputs["Roughness"])
        l.new(s.outputs[0], b.inputs["Metallic"])
        # Normalen: X liegt im Alphakanal, Y im Grünkanal
        g = n.new("ShaderNodeSeparateColor")
        l.new(w.outputs[0], g.inputs[0])
        c = n.new("ShaderNodeCombineColor")
        c.inputs[2].default_value = 1
        l.new(w.outputs[1], c.inputs[0])
        l.new(g.outputs[1], c.inputs[1])
        nm = n.new("ShaderNodeNormalMap")
        l.new(c.outputs[0], nm.inputs["Color"])
        l.new(nm.outputs[0], b.inputs["Normal"])
    if durch > 0:
        b.inputs["Alpha"].default_value = 1 - durch
    return m


def koerper(form, sx, sy, sz, k):
    """Punkte, Flächen und Texturlage in Studs, wie Roblox sie je Teil anlegt."""
    x, y, z = sx / 2, sy / 2, sz / 2
    v, f, u = [], [], []

    def flaeche(ecken, uv):
        i = len(v)
        v.extend(ecken)
        f.append(tuple(range(i, i + len(ecken))))
        u.extend([(a / k, c / k) for a, c in uv])

    if form == "Cylinder":
        rad, n = min(y, z), 48 if min(sy, sz) > 3 else 14
        ring = [(rad * math.cos(2 * math.pi * i / n), rad * math.sin(2 * math.pi * i / n)) for i in range(n + 1)]
        for i in range(n):
            (a, b), (c, d) = ring[i], ring[i + 1]
            s, t = 2 * math.pi * rad * i / n, 2 * math.pi * rad * (i + 1) / n
            flaeche([(-x, a, b), (-x, c, d), (x, c, d), (x, a, b)], [(-x, s), (-x, t), (x, t), (x, s)])
        flaeche([(x, a, b) for a, b in ring[:n]], ring[:n])
        flaeche([(-x, a, b) for a, b in ring[:n]][::-1], ring[:n][::-1])
    elif form in ("Ball", "Ei"):
        n, h = (28, 12) if max(x, y, z) > 0.4 else (10, 6)
        rad = min(x, y, z)
        rx, ry, rz = (x, y, z) if form == "Ei" else (rad, rad, rad)

        def kugel(i, j):
            a, b = 2 * math.pi * i / n, math.pi * j / h
            return (-rx * math.sin(b) * math.cos(a), ry * math.cos(b), rz * math.sin(b) * math.sin(a))

        for i in range(n):
            for j in range(h):
                e = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
                flaeche([kugel(*q) for q in e], [(q[0] * rad * 0.3, q[1] * rad * 0.3) for q in e])
    elif form == "Wedge":
        flaeche([(-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z)], [(-x, -y), (x, -y), (x, y), (-x, y)])
        flaeche([(-x, -y, -z), (x, -y, -z), (x, -y, z), (-x, -y, z)], [(-x, -z), (x, -z), (x, z), (-x, z)])
        flaeche([(-x, -y, -z), (-x, y, z), (x, y, z), (x, -y, -z)], [(-x, -z), (-x, z), (x, z), (x, -z)])
        flaeche([(x, -y, -z), (x, y, z), (x, -y, z)], [(-z, -y), (z, y), (z, -y)])
        flaeche([(-x, -y, -z), (-x, -y, z), (-x, y, z)], [(-z, -y), (z, -y), (z, y)])
    else:
        flaeche([(-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z)], [(-x, -y), (x, -y), (x, y), (-x, y)])
        flaeche([(x, -y, -z), (-x, -y, -z), (-x, y, -z), (x, y, -z)], [(-x, -y), (x, -y), (x, y), (-x, y)])
        flaeche([(x, -y, z), (x, -y, -z), (x, y, -z), (x, y, z)], [(-z, -y), (z, -y), (z, y), (-z, y)])
        flaeche([(-x, -y, -z), (-x, -y, z), (-x, y, z), (-x, y, -z)], [(-z, -y), (z, -y), (z, y), (-z, y)])
        flaeche([(-x, y, z), (x, y, z), (x, y, -z), (-x, y, -z)], [(-x, -z), (x, -z), (x, z), (-x, z)])
        flaeche([(-x, -y, -z), (x, -y, -z), (x, -y, z), (-x, -y, z)], [(-x, -z), (x, -z), (x, z), (-x, z)])
    return v, f, u


SEITEN = {
    "Top": (Matrix.Rotation(-math.pi / 2, 4, "X"), 0, 2, 1),
    "Back": (Matrix.Identity(4), 0, 1, 2),
    "Front": (Matrix.Rotation(math.pi, 4, "Y"), 0, 1, 2),
    "Right": (Matrix.Rotation(math.pi / 2, 4, "Y"), 2, 1, 0),
    "Left": (Matrix.Rotation(-math.pi / 2, 4, "Y"), 2, 1, 0),
}


def schild(p, s):
    dreh, b, h, t = SEITEN[s["seite"]]
    g = p["groesse"]
    c = bpy.data.curves.new("Text", "FONT")
    c.body = s["text"]
    c.align_x = c.align_y = "CENTER"
    o = bpy.data.objects.new("Text", c)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.update()
    f = min(g[b] * 0.95 / max(o.dimensions.x, 0.01), g[h] * 0.85 / max(o.dimensions.y, 0.01))
    o.matrix_world = lage(p) @ dreh @ Matrix.Translation((0, 0, g[t] / 2 + 0.02)) @ Matrix.Scale(f, 4)
    m = bpy.data.materials.new("Schrift")
    m.use_nodes = True
    q = m.node_tree.nodes["Principled BSDF"]
    q.inputs["Base Color"].default_value = (*linear(s["farbe"]), 1)
    if s["einfluss"] == 0:
        q.inputs["Emission Color"].default_value = (*linear(s["farbe"]), 1)
        q.inputs["Emission Strength"].default_value = 1.2
    c.materials.append(m)


FLECK = {}


def fleck(p, s, lagen):
    """Weicher Schmutz als Bild auf einer Seite des Teils."""
    schluessel = (tuple(s["farbe"]), round(s["durch"], 2), lagen)
    m = FLECK.get(schluessel)
    if m is None:
        m = FLECK[schluessel] = bpy.data.materials.new("Fleck")
        m.use_nodes = True
        n, l = m.node_tree.nodes, m.node_tree.links
        b = n["Principled BSDF"]
        t = n.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(f"{TEXTUREN}/fleck.png", check_existing=True)
        t.extension = "CLIP"
        b.inputs["Base Color"].default_value = (*linear(s["farbe"]), 1)
        b.inputs["Roughness"].default_value = 0.8
        mal = n.new("ShaderNodeMath")
        mal.operation = "MULTIPLY"
        mal.inputs[1].default_value = 1 - s["durch"]
        l.new(t.outputs[1], mal.inputs[0])
        rest, hoch, deckt = (n.new("ShaderNodeMath") for _ in range(3))
        rest.operation, hoch.operation, deckt.operation = "SUBTRACT", "POWER", "SUBTRACT"
        rest.inputs[0].default_value = deckt.inputs[0].default_value = 1
        hoch.inputs[1].default_value = lagen
        l.new(mal.outputs[0], rest.inputs[1])
        l.new(rest.outputs[0], hoch.inputs[0])
        l.new(hoch.outputs[0], deckt.inputs[1])
        l.new(deckt.outputs[0], b.inputs["Alpha"])
    if s["seite"] == "Top":
        dreh, b, h, t = Matrix.Rotation(-math.pi / 2, 4, "X"), 0, 2, 1
    else:
        dreh, b, h, t = SEITEN[s["seite"]]
    g = p["groesse"]
    x, y, z = g[b] / 2, g[h] / 2, g[t] / 2 + 0.005
    me = bpy.data.meshes.new("Fleck")
    me.from_pydata([(-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z)], [], [(0, 1, 2, 3)])
    uv = me.uv_layers.new(name="UV")
    for i, q in enumerate([(0, 0), (1, 0), (1, 1), (0, 1)]):
        uv.data[i].uv = q
    me.materials.append(m)
    o = bpy.data.objects.new("Fleck", me)
    o.matrix_world = lage(p) @ dreh
    o.visible_shadow = False
    bpy.context.collection.objects.link(o)


def leuchte(ort, farbe, hell, weite, winkel=None, richtung=None, schatten=True):
    """Licht mit der Reichweite von Roblox: Es endet bei `weite`, statt quadratisch auszulaufen."""
    d = bpy.data.lights.new("Licht", "SPOT" if winkel else "POINT")
    d.color = linear(farbe)
    d.energy = 4 * math.pi**2 * hell * 0.9
    d.shadow_soft_size = 0.12
    d.use_shadow = schatten
    if winkel:
        d.spot_size, d.spot_blend = math.radians(winkel), 0.55
    d.use_nodes = True
    n, l = d.node_tree.nodes, d.node_tree.links
    e = next(a for a in n if a.type == "EMISSION")
    weg, fall = n.new("ShaderNodeLightPath"), n.new("ShaderNodeLightFalloff")
    fall.inputs[0].default_value = 1
    teil = n.new("ShaderNodeMapRange")
    teil.interpolation_type = "SMOOTHSTEP"
    teil.inputs["From Max"].default_value = weite
    teil.inputs["To Min"].default_value, teil.inputs["To Max"].default_value = 1, 0
    l.new(weg.outputs["Ray Length"], teil.inputs["Value"])
    mal = n.new("ShaderNodeMath")
    mal.operation = "MULTIPLY"
    l.new(fall.outputs["Constant"], mal.inputs[0])
    l.new(teil.outputs[0], mal.inputs[1])
    l.new(mal.outputs[0], e.inputs["Strength"])
    o = bpy.data.objects.new("Licht", d)
    o.location = ort
    if richtung is not None:
        o.rotation_euler = richtung.to_track_quat("-Z", "Y").to_euler()
    bpy.context.collection.objects.link(o)


glb = {}
for datei in filter(None, OPT.get("glb", "").split(",")):
    bpy.ops.import_scene.gltf(filepath=datei)
    for o in list(bpy.context.selected_objects):
        if o.type == "MESH":
            glb[o.name] = o
            o.hide_render = True

auge, blick = B @ AUGE, B @ BLICK
haufen = {}
licht_liste = []
lampen_nr = 0
for p in teile:
    if OBEN and (p["name"] in ("Decke",) or p["lage"][1] - p["groesse"][1] / 2 > OBEN):
        continue
    m = lage(p)
    if any(q["name"] in ("Licht", "Strahler") and not q["an"] for q in p["lichter"]):
        # wie Runde.luau: Mit dem Strom gehen nur etwa 35 % der Lampen an, alle gleich hell
        lampen_nr += 1
        geht = STROM and lampen_nr * 7 % 20 < 7
        for q in p["lichter"]:
            q["hell"], q["an"], q["defekt"] = 0.7, geht, not geht
    for q in p["lichter"]:
        strahlt = q["an"]
        if strahlt and q["name"] != "Alarm" and (m.translation - auge).length < 90:
            licht_liste.append((m, q))
    if (m.translation - auge).length - max(p["groesse"]) / 2 > opt("nah", 999.0):
        continue
    if p["durch"] >= 1:
        if p["name"] != "Platz" and not p["schilder"] and not p.get("flecken"):
            continue
    haut = p.get("haut")
    if haut in glb or p.get("bauteil") in glb:
        if haut in glb or p["name"] == "Platz":
            quelle = glb[haut if haut in glb else p["bauteil"]]
            o = quelle.copy()
            o.hide_render = False
            g, ist = p["groesse"], quelle.dimensions  # Blender: X, Z, Y
            o.matrix_world = m @ Matrix.Diagonal((g[0] / ist.x, g[1] / ist.z, g[2] / ist.y, 1)) @ B.inverted()
            bpy.context.collection.objects.link(o)
        continue
    for s in p["schilder"]:
        schild(p, s)
    if p.get("flecken"):
        fleck(p, p["flecken"][0], len(p["flecken"]))
    if p["durch"] >= 1:
        continue
    if any("defekt" in q and not q["defekt"] for q in p["lichter"]):  # wie Runde.luau: Mit dem Strom leuchtet auch das Teil selbst
        p["material"] = "Neon"
    form = "Wedge" if p["klasse"] == "WedgePart" else p["form"]
    v, f, u = koerper(form, *p["groesse"], KACHEL.get(p["material"], 8))
    wirft = p.get("wirft", True) and not p["lichter"]
    h = haufen.setdefault((p["material"], p["durch"], form in ("Cylinder", "Ball", "Ei"), wirft), ([], [], [], []))
    i = len(h[0])
    h[0].extend([m @ Vector(a) for a in v])
    h[1].extend([tuple(a + i for a in b) for b in f])
    h[2].extend(u)
    h[3].extend([(*linear(p["farbe"]), 1)] * len(v))

for (name, durch, rund, wirft), (v, f, u, c) in haufen.items():
    me = bpy.data.meshes.new(name)
    me.from_pydata(v, [], f)
    uv = me.uv_layers.new(name="UV")
    ecken = np.empty(len(me.loops), int)
    me.loops.foreach_get("vertex_index", ecken)
    uv.data.foreach_set("uv", np.array(u, "f")[ecken].ravel())
    farbe = me.color_attributes.new("Farbe", "FLOAT_COLOR", "POINT")
    farbe.data.foreach_set("color", np.array(c, "f").ravel())
    me.materials.append(material(name, durch))
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    o.visible_shadow = wirft
    if rund:
        import bmesh

        bm = bmesh.new()
        bm.from_mesh(me)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0005)
        bm.to_mesh(me)
        bm.free()
        me.shade_smooth_by_angle(angle=math.radians(40)) if hasattr(me, "shade_smooth_by_angle") else me.shade_smooth()
        me.set_sharp_from_angle(angle=math.radians(40))

RICHTUNG = {"Bottom": (0, -1, 0), "Top": (0, 1, 0), "Front": (0, 0, -1), "Back": (0, 0, 1), "Right": (1, 0, 0), "Left": (-1, 0, 0)}
for m, q in licht_liste:
    if q["art"] == "SpotLight":
        r = m.to_3x3() @ Vector(RICHTUNG[q["seite"]])
        leuchte(m.translation, q["farbe"], q["hell"], q["weite"], q.get("winkel"), r, q["schatten"])
    else:
        leuchte(m.translation, q["farbe"], q["hell"], q["weite"], schatten=q["schatten"])
if LAMPE and not OBEN:
    r = (blick - auge).normalized()
    seite = r.cross(Vector((0, 0, 1)))
    # Wie Taschenlampe in Level/Fabrik.luau: heller Kegel mit Schatten, dazu breites Streulicht ohne Schatten
    hand = auge + seite * 0.7 - Vector((0, 0, 0.8))
    leuchte(hand, (1, 0.9, 0.76), opt("kegelhell", 4.4), opt("kegelweite", 60.0), opt("kegel", 84.0), r)
    if opt("streu", 135.0):
        leuchte(hand, (1, 0.9, 0.76), 1.4, 30, opt("streu", 135.0), r, False)

if opt("pruef", 0.0):  # nur zur Kontrolle: Licht an der Kamera, damit man den ganzen Raum erkennt
    leuchte(auge, (1, 0.95, 0.9), opt("pruef", 0.0), 90, schatten=False)

s = bpy.context.scene
cam = bpy.data.objects.new("Kamera", bpy.data.cameras.new("Kamera"))
s.collection.objects.link(cam)
s.camera = cam
cam.location = auge
cam.rotation_euler = (blick - auge).to_track_quat("-Z", "Y").to_euler()
cam.data.sensor_fit = "VERTICAL"
cam.data.angle = math.radians(opt("winkel", 70.0))
cam.data.clip_start = 0.05
cam.data.clip_end = 1000
if OBEN:
    cam.data.type = "ORTHO"
    cam.data.sensor_fit = "HORIZONTAL"
    cam.data.ortho_scale = opt("weite", 170.0)
    cam.rotation_euler = (0, 0, 0)
s.world = s.world or bpy.data.worlds.new("Nacht")
s.world.use_nodes = True
grund = 0.7 if OBEN else 0.0013 * opt("hell", 1.0)
s.world.node_tree.nodes["Background"].inputs[0].default_value = (grund, grund * 0.86, grund * 0.83, 1)
s.render.engine = "CYCLES"
s.cycles.samples = opt("proben", 48)
s.cycles.use_denoising = True
s.cycles.max_bounces = 3
s.cycles.diffuse_bounces = 1
s.render.resolution_x = BREITE
s.render.resolution_y = opt("hoehe", BREITE * 9 // 16)
s.view_settings.view_transform = "ACES 1.3"
s.view_settings.exposure = opt("belichtung", 0.0)  # heller zum Prüfen, 0 = wie im Spiel
s.render.filepath = os.path.abspath(ZIEL)
s.render.image_settings.file_format = "PNG"

# Dunst nach Entfernung, ähnlich wie Atmosphere in Roblox
if not OBEN:
    w = bpy.data.materials
    dichte = opt("dunst", 0.007)
    for m in w:
        if not m.use_nodes or m.name.startswith("Fleck"):
            continue
        n, l = m.node_tree.nodes, m.node_tree.links
        aus = next((a for a in n if a.type == "OUTPUT_MATERIAL"), None)
        if aus is None or not aus.inputs[0].links:
            continue
        alt = aus.inputs[0].links[0].from_socket
        weg, mal, hoch = n.new("ShaderNodeLightPath"), n.new("ShaderNodeMath"), n.new("ShaderNodeMath")
        mal.operation, hoch.operation = "MULTIPLY", "EXPONENT"
        mal.inputs[1].default_value = -dichte
        l.new(weg.outputs["Ray Length"], mal.inputs[0])
        l.new(mal.outputs[0], hoch.inputs[0])
        umkehr = n.new("ShaderNodeMath")
        umkehr.operation = "SUBTRACT"
        umkehr.inputs[0].default_value = 1
        l.new(hoch.outputs[0], umkehr.inputs[1])
        nur = n.new("ShaderNodeMath")
        nur.operation = "MULTIPLY"
        l.new(umkehr.outputs[0], nur.inputs[0])
        l.new(weg.outputs["Is Camera Ray"], nur.inputs[1])
        nebel, mix = n.new("ShaderNodeEmission"), n.new("ShaderNodeMixShader")
        nebel.inputs[0].default_value = (0.0024, 0.002, 0.002, 1)
        l.new(nur.outputs[0], mix.inputs[0])
        l.new(alt, mix.inputs[1])
        l.new(nebel.outputs[0], mix.inputs[2])
        l.new(mix.outputs[0], aus.inputs[0])
bpy.ops.render.render(write_still=True)
