"""Rendert Vorschaubilder des Films (Näherung mit Blender, kein Bild aus Roblox).

Start: python film_rendern.py <bilder.json> <Ordner> [glb=../modelle/ChocoAlan.glb] [breite=960] [proben=32] [teil=0/1]
Die Liste schreibt karte/film_ausgeben.luau. Braucht Python mit bpy, numpy und Pillow.
"""
import bpy  # muss zuerst geladen werden

import json
import math
import os
import sys

from mathutils import Matrix, Vector

QUELLE, ORDNER = sys.argv[1:3]
OPT = dict(a.split("=", 1) for a in sys.argv[3:])
BREITE = int(OPT.get("breite", 960))
daten = json.load(open(QUELLE))
B = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # Roblox (Y hoch) -> Blender
os.makedirs(ORDNER, exist_ok=True)
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
s = bpy.context.scene
bereich = bpy.context.collection


def linear(c):
    return [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c]


def matrix(l):
    x, y, z, *r = l
    return B @ Matrix(((r[0], r[1], r[2], x), (r[3], r[4], r[5], y), (r[6], r[7], r[8], z), (0, 0, 0, 1)))


# ------------------------------------------------------------------ Dunst: eine Gruppe, die in jedem Material steckt
nebel = bpy.data.node_groups.new("Nebel", "ShaderNodeTree")
nebel.interface.new_socket("Shader", in_out="INPUT", socket_type="NodeSocketShader")
nebel.interface.new_socket("Shader", in_out="OUTPUT", socket_type="NodeSocketShader")
n, l = nebel.nodes, nebel.links
ein, aus = n.new("NodeGroupInput"), n.new("NodeGroupOutput")
weg, dichte, mal, hoch, umk, nur = n.new("ShaderNodeLightPath"), n.new("ShaderNodeValue"), *(n.new("ShaderNodeMath") for _ in range(4))
mal.operation, hoch.operation, umk.operation, nur.operation = "MULTIPLY", "EXPONENT", "SUBTRACT", "MULTIPLY"
umk.inputs[0].default_value = 1
l.new(weg.outputs["Ray Length"], mal.inputs[0]); l.new(dichte.outputs[0], mal.inputs[1])
l.new(mal.outputs[0], hoch.inputs[0]); l.new(hoch.outputs[0], umk.inputs[1])
l.new(umk.outputs[0], nur.inputs[0]); l.new(weg.outputs["Is Camera Ray"], nur.inputs[1])
grau, mix = n.new("ShaderNodeEmission"), n.new("ShaderNodeMixShader")
l.new(nur.outputs[0], mix.inputs[0]); l.new(ein.outputs[0], mix.inputs[1]); l.new(grau.outputs[0], mix.inputs[2])
l.new(mix.outputs[0], aus.inputs[0])


def neblig(m, shader):
    n, l = m.node_tree.nodes, m.node_tree.links
    ziel = next(a for a in n if a.type == "OUTPUT_MATERIAL")
    g = n.new("ShaderNodeGroup"); g.node_tree = nebel
    l.new(shader, g.inputs[0]); l.new(g.outputs[0], ziel.inputs[0])


STOFF = {  # Rauheit, Metall, Körnung
    "SmoothPlastic": (0.22, 0, 0), "Neon": (1, 0, 0), "Glass": (0.05, 0, 0), "Metal": (0.42, 0.55, 0.12), "CorrodedMetal": (0.7, 0.3, 0.5),
    "Concrete": (0.85, 0, 0.25), "Brick": (0.85, 0, 0.2), "Marble": (0.25, 0, 0.12), "Fabric": (0.95, 0, 0.1), "WoodPlanks": (0.7, 0, 0.3),
    "Wood": (0.7, 0, 0.3), "DiamondPlate": (0.4, 0.6, 0.1), "Cobblestone": (0.45, 0, 0.4),
}
materialien = {}


def material(name, durch, spiegel):
    k = (name, durch, spiegel)
    if k in materialien:
        return materialien[k]
    m = materialien[k] = bpy.data.materials.new(name); m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links
    b = n["Principled BSDF"]
    farbe = n.new("ShaderNodeObjectInfo").outputs["Color"]
    rau, metall, korn = STOFF.get(name, (0.6, 0, 0.1))
    if name == "Neon":
        e = n.new("ShaderNodeEmission"); e.inputs[1].default_value = 1.7
        l.new(farbe, e.inputs[0]); ausgang = e.outputs[0]
        if durch:
            t, mi = n.new("ShaderNodeBsdfTransparent"), n.new("ShaderNodeMixShader")
            mi.inputs[0].default_value = 1 - durch
            l.new(t.outputs[0], mi.inputs[1]); l.new(ausgang, mi.inputs[2]); ausgang = mi.outputs[0]
        neblig(m, ausgang)
        return m
    ort = n.new("ShaderNodeNewGeometry").outputs["Position"]
    if name in ("Brick", "Cobblestone", "WoodPlanks"):
        t, v, c = n.new("ShaderNodeTexBrick"), n.new("ShaderNodeSeparateXYZ"), n.new("ShaderNodeCombineXYZ")
        l.new(ort, v.inputs[0])
        if name == "Cobblestone":
            l.new(ort, t.inputs["Vector"])
        else:
            a = n.new("ShaderNodeMath"); l.new(v.outputs[0], a.inputs[0]); l.new(v.outputs[1], a.inputs[1])
            l.new(a.outputs[0], c.inputs[0]); l.new(v.outputs[2], c.inputs[1]); l.new(c.outputs[0], t.inputs["Vector"])
        t.inputs["Scale"].default_value = 1
        t.inputs["Brick Width"].default_value, t.inputs["Row Height"].default_value = {"Brick": (1.7, 0.6), "Cobblestone": (1.5, 1.1), "WoodPlanks": (9, 0.8)}[name]
        t.inputs["Mortar Size"].default_value = 0.05
        t.inputs["Color1"].default_value, t.inputs["Color2"].default_value, t.inputs["Mortar"].default_value = (1, 1, 1, 1), (0.6, 0.6, 0.6, 1), (0.25, 0.24, 0.22, 1)
        x = n.new("ShaderNodeMix"); x.data_type, x.blend_type = "RGBA", "MULTIPLY"; x.inputs[0].default_value = 1
        l.new(farbe, x.inputs[6]); l.new(t.outputs[0], x.inputs[7]); farbe = x.outputs[2]
        h = n.new("ShaderNodeBump"); h.inputs["Strength"].default_value, h.inputs["Distance"].default_value = 0.5, 0.1
        h.invert = True; l.new(t.outputs[1], h.inputs["Height"]); l.new(h.outputs[0], b.inputs["Normal"])
    if korn:
        t = n.new("ShaderNodeTexNoise"); t.inputs["Scale"].default_value, t.inputs["Detail"].default_value = 0.9, 8
        l.new(ort, t.inputs["Vector"])
        r = n.new("ShaderNodeMapRange"); r.inputs["From Min"].default_value, r.inputs["From Max"].default_value = 0.3, 0.7
        r.inputs["To Min"].default_value = 1 - korn; l.new(t.outputs[0], r.inputs[0])
        x = n.new("ShaderNodeMix"); x.data_type, x.blend_type = "RGBA", "MULTIPLY"; x.inputs[0].default_value = 1
        l.new(farbe, x.inputs[6]); l.new(r.outputs[0], x.inputs[7]); farbe = x.outputs[2]
    l.new(farbe, b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = max(0.05, rau - spiegel * 0.6); b.inputs["Metallic"].default_value = metall
    if durch:
        b.inputs["Alpha"].default_value = 1 - durch
    neblig(m, b.outputs[0])
    return m


# ------------------------------------------------------------------ Grundkörper
def netz(art):
    if art == "Cylinder":
        bpy.ops.mesh.primitive_cylinder_add(radius=0.5, depth=1, vertices=40, rotation=(0, math.pi / 2, 0))
    elif art in ("Ball", "Ei"):
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.5, segments=32, ring_count=16)
    else:
        bpy.ops.mesh.primitive_cube_add(size=1)
    o = bpy.context.object
    bpy.ops.object.transform_apply(rotation=True)
    me = o.data; bpy.data.objects.remove(o)
    if art == "Keil":  # wie WedgePart: hinten (+Z) hoch, nach vorn schräg bis auf den Boden
        for v in me.vertices:
            if v.co.y > 0 and v.co.z < 0:
                v.co.y = -0.5
    elif art != "Block":
        me.shade_smooth(); me.set_sharp_from_angle(angle=math.radians(40))
    return me


netze = {}
RICHT = {"Back": Matrix.Identity(4), "Front": Matrix.Rotation(math.pi, 4, "Y"), "Right": Matrix.Rotation(math.pi / 2, 4, "Y"), "Left": Matrix.Rotation(-math.pi / 2, 4, "Y")}
SCHRIFT = {}
for k, datei in (("schild", "/usr/share/fonts/truetype/dejavu/DejaVuSansCondensed-Bold.ttf"), ("maschine", "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf")):
    if os.path.exists(datei):
        SCHRIFT[k] = bpy.data.fonts.load(datei)


def leuchte(q):
    """Licht mit der Reichweite von Roblox: Es endet bei `weite`, statt quadratisch auszulaufen."""
    d = bpy.data.lights.new("Licht", "SPOT" if q.get("winkel") else "POINT")
    d.shadow_soft_size, d.use_shadow = 0.12, True
    if q.get("winkel"):
        d.spot_size, d.spot_blend = math.radians(q["winkel"]), 0.55
    d.use_nodes = True
    n, l = d.node_tree.nodes, d.node_tree.links
    e = next(a for a in n if a.type == "EMISSION")
    weg, fall, teil, mal = n.new("ShaderNodeLightPath"), n.new("ShaderNodeLightFalloff"), n.new("ShaderNodeMapRange"), n.new("ShaderNodeMath")
    teil.name = "Weite"; fall.inputs[0].default_value = 1; teil.interpolation_type = "SMOOTHSTEP"
    teil.inputs["To Min"].default_value, teil.inputs["To Max"].default_value = 1, 0
    mal.operation = "MULTIPLY"
    l.new(weg.outputs["Ray Length"], teil.inputs["Value"]); l.new(fall.outputs["Constant"], mal.inputs[0])
    l.new(teil.outputs[0], mal.inputs[1]); l.new(mal.outputs[0], e.inputs["Strength"])
    o = bpy.data.objects.new("Licht", d); bereich.objects.link(o)
    return o


class Teil:
    def __init__(self, fest):
        art = fest["form"]
        if art not in netze:
            netze[art] = netz(art)
        me = netze[art].copy(); me.materials.clear(); me.materials.append(material(fest["material"], fest["durch"] if fest["durch"] < 1 else 0, fest["spiegel"]))
        self.fest, self.o = fest, bpy.data.objects.new(fest["name"], me)
        self.o.visible_shadow = fest["schatten"] and fest["material"] != "Neon"
        bereich.objects.link(self.o)
        self.lichter, self.texte, self.v = [], [], None

    def setze(self, v):
        self.v = v
        g, m = v["groesse"], matrix(v["lage"])
        if self.fest["form"] == "Cylinder":
            g = [g[0], min(g[1:]), min(g[1:])]
        self.o.matrix_world = m @ Matrix.Diagonal((*g, 1))
        self.o.color = (*linear(v["farbe"]), 1)
        while len(self.lichter) < len(v["lichter"]):
            self.lichter.append(leuchte(v["lichter"][len(self.lichter)]))
        for o, q in zip(self.lichter, v["lichter"]):
            o.matrix_world = m
            o.data.color = linear(q["farbe"]); o.data.energy = 4 * math.pi**2 * q["hell"] * 0.9
            o.data.node_tree.nodes["Weite"].inputs["From Max"].default_value = q["weite"]
        for k, farbe in enumerate(v["schrift"]):
            t = self.fest["texte"][k]
            if k >= len(self.texte):
                c = bpy.data.curves.new("Text", "FONT"); c.body = t["text"]; c.align_x = c.align_y = "CENTER"
                f = SCHRIFT.get("maschine" if t["schreibmaschine"] else "schild")
                if f:
                    c.font = f
                o = bpy.data.objects.new("Text", c); bereich.objects.link(o); o.visible_shadow = False
                bpy.context.view_layer.update()
                seite = t["seite"] in ("Left", "Right")
                o["mass"] = min(g[2 if seite else 0] * 0.9 / max(o.dimensions.x, 0.01), g[1] * 0.88 / max(o.dimensions.y, 0.01))
                o["tiefe"] = g[0 if seite else 2] / 2 + 0.02
                mt = bpy.data.materials.new("Schrift"); mt.use_nodes = True
                neblig(mt, mt.node_tree.nodes["Principled BSDF"].outputs[0]); c.materials.append(mt)
                self.texte.append(o)
            o = self.texte[k]
            o.matrix_world = m @ RICHT[t["seite"]] @ Matrix.Translation((0, 0, o["tiefe"])) @ Matrix.Scale(o["mass"], 4)
            q = o.data.materials[0].node_tree.nodes["Principled BSDF"].inputs
            q["Base Color"].default_value = (*linear(farbe), 1)
            q["Emission Color"].default_value = (*linear(farbe), 1); q["Emission Strength"].default_value = 1.5 if t["einfluss"] == 0 else 0

    def zeige(self, raum):
        an = self.fest["raum"] == raum and self.v["da"]
        self.o.hide_render = not (an and self.v["sicht"])
        for o, q in zip(self.lichter, self.v["lichter"]):
            o.hide_render = not (an and q["an"] and q["hell"] > 0.01)
        for o in self.texte:
            o.hide_render = not an


# ------------------------------------------------------------------ Choco-Alan, zusammengesetzt wie in src/server/Figur.luau
GRUPPEN = {
    "Torso": (None, (0, 2, 0), (0, 3.55, 0), (1.02, 1.42, 1)), "Head": ("Neck", (0, 3.85, 0), (0, 6.12, -0.12), (1.18, 1.32, 1.18)),
    "LeftArm": ("Left Shoulder", (-0.56, 3.66, 0.02), (-0.6, 5.85, 0.02), (1, 1.75, 1.45)),
    "RightArm": ("Right Shoulder", (0.56, 3.66, 0.02), (0.6, 5.85, 0.02), (1, 1.75, 1.45)),
    "LeftLeg": ("Left Hip", (-0.27, 2, 0.05), (-0.25, 3.6, 0.05), (0.72, 1.8, 0.75)), "RightLeg": ("Right Hip", (0.27, 2, 0.05), (0.25, 3.6, 0.05), (0.72, 1.8, 0.75)),
}
FARBEN = {"Gesicht": (205, 196, 188), "Jacke": (105, 96, 92), "Aermel": (105, 96, 92), "Kapuze": (92, 74, 62), "Hose": (70, 52, 44), "Becken": (70, 52, 44), "Schuh": (62, 46, 40), "Hand": (190, 175, 165), "Kordeln": (80, 62, 54)}
T = Matrix.Translation


class Alan:
    def __init__(self, glb):
        bpy.ops.import_scene.gltf(filepath=glb)
        neu = [o for o in bpy.context.selected_objects if o.type == "MESH"]
        bpy.context.view_layer.update()
        self.teile, self.glut, self.lichter = [], [], []
        mitte = lambda o: sum((o.matrix_world @ Vector(c) for c in o.bound_box), Vector()) / 8
        nach = {o.name.split(".")[0]: o for o in neu}
        # Blender (Z hoch) -> Studs (Y hoch, Blick nach -Z). Maßstab an Auge und Schuh ablesen
        R = B.inverted()
        auge, schuh = R @ mitte(nach["Head_GlutL"]), R @ mitte(nach["LeftLeg_Schuh"])
        k = (Vector((-0.2099, 4.6560, -0.8111)) - Vector((-0.3803, 0.2342, -0.1346))).length / (auge - schuh).length
        gedreht = (auge.z - schuh.z) > 0  # schaut nach +Z
        dreh = Matrix.Rotation(math.pi, 4, "Y") if gedreht else Matrix.Identity(4)
        versatz = Vector((-0.2099, 4.6560, -0.8111)) - k * (dreh @ auge)
        for o in neu:
            gruppe, _, art = o.name.split(".")[0].partition("_")
            if gruppe not in GRUPPEN:
                o.hide_render = True; continue
            _, alt, ziel, streck = GRUPPEN[gruppe]
            if art == "Schuh":
                streck = (1, 1.8, 1.25)
            o["basis"] = [v for z in (T(ziel) @ Matrix.Diagonal((*streck, 1)) @ T(-Vector(alt)) @ T(versatz) @ Matrix.Scale(k, 4) @ dreh @ R @ o.matrix_world) for v in z]
            o.parent = None
            m = o.data.materials[0].copy(); o.data.materials[0] = m
            m.use_nodes = True
            nn, ll = m.node_tree.nodes, m.node_tree.links
            b = next((a for a in nn if a.type == "BSDF_PRINCIPLED"), None)
            if "Glut" in art:
                e = nn.new("ShaderNodeEmission"); neblig(m, e.outputs[0]); self.glut.append((o, e))
                licht = leuchte({}); licht.data.color = linear((1, 0.157, 0.04)); licht.data.node_tree.nodes["Weite"].inputs["From Max"].default_value = 5
                self.lichter.append((licht, gruppe, o))
            elif b:
                ein = b.inputs["Base Color"]
                x = nn.new("ShaderNodeMix"); x.data_type, x.blend_type = "RGBA", "MULTIPLY"; x.name = "Ton"; x.inputs[0].default_value = 1
                if ein.links:
                    ll.new(ein.links[0].from_socket, x.inputs[6])
                else:
                    x.inputs[6].default_value = ein.default_value
                g = nn.new("ShaderNodeMix"); g.data_type = "RGBA"; g.name = "Glatt"
                ll.new(x.outputs[2], g.inputs[6]); ll.new(g.outputs[2], ein); neblig(m, b.outputs[0])
            self.teile.append((o, gruppe, art, m))

    def setze(self, a, an):
        for o, *_ in self.teile:
            o.hide_render = not (an and a)
        for li, *_ in self.lichter:
            li.hide_render = not (an and a and a["augen"] > 0.02)
        if not (an and a):
            return
        pose = a["pose"]
        rad = lambda name: (lambda g: T((0, g["hoch"], 0)) @ Matrix.Rotation(math.radians(g["x"]), 4, "X") @ Matrix.Rotation(math.radians(g["y"]), 4, "Y") @ Matrix.Rotation(math.radians(g["z"]), 4, "Z"))(pose[name])
        welt = B @ T(a["ort"]) @ Matrix.Rotation(math.radians(a["dreh"]), 4, "Y")
        rumpf = welt @ T(GRUPPEN["Torso"][2]) @ rad("RootJoint") @ T(-Vector(GRUPPEN["Torso"][2]))
        lage = {"Torso": rumpf}
        for g, (name, _, ziel, _) in GRUPPEN.items():
            if name:
                lage[g] = rumpf @ T(ziel) @ rad(name) @ T(-Vector(ziel))
        for o, gruppe, art, m in self.teile:
            w = o["basis"]; basis = Matrix([w[i : i + 4] for i in range(0, 16, 4)])
            o.matrix_world = lage[gruppe] @ basis
            ton = m.node_tree.nodes.get("Ton")
            if ton:
                f = a.get("farbe") or [v / 255 for v in FARBEN.get(art, (255, 255, 255))]
                if "Auge" in art:
                    f = (0.02, 0.012, 0.012) if a["augen"] > 0 or not a.get("farbe") else a["farbe"]
                ton.inputs[7].default_value = (*linear(f), 1)
                g = m.node_tree.nodes["Glatt"]; g.inputs[7].default_value = (*linear(f), 1); g.inputs[0].default_value = 1 if a.get("glatt") else 0
                for q in m.node_tree.nodes:
                    if q.type == "NORMAL_MAP":
                        q.inputs[0].default_value = 0 if a.get("glatt") else 1
        bpy.context.view_layer.update()
        for o, e in self.glut:
            h = a["augen"]
            e.inputs[0].default_value = (*linear((1, 0.18, 0.04)), 1) if h > 0.02 else (0.004, 0.002, 0.002, 1)
            e.inputs[1].default_value = 5 * h if h > 0.02 else 1
        for li, _, o in self.lichter:
            li.location = sum((o.matrix_world @ Vector(c) for c in o.bound_box), Vector()) / 8
            li.data.energy = 4 * math.pi**2 * 0.9 * a["augen"] * 0.9


teile = [Teil(f) for f in daten["teile"]]
alan = Alan(OPT.get("glb", os.path.join(os.path.dirname(os.path.abspath(__file__)), "../modelle/ChocoAlan.glb")))
cam = bpy.data.objects.new("Kamera", bpy.data.cameras.new("Kamera")); s.collection.objects.link(cam); s.camera = cam
cam.data.sensor_fit, cam.data.clip_start, cam.data.clip_end = "VERTICAL", 0.05, 400
s.world = bpy.data.worlds.new("Nacht"); s.world.use_nodes = True
wn, wl = s.world.node_tree.nodes, s.world.node_tree.links
hg = next(a for a in wn if a.type == "BACKGROUND")
pfad, um = wn.new("ShaderNodeLightPath"), wn.new("ShaderNodeMath")
um.operation = "SUBTRACT"; um.inputs[0].default_value = 1
wl.new(pfad.outputs["Is Camera Ray"], um.inputs[1]); wl.new(um.outputs[0], hg.inputs[1])
s.render.engine = "CYCLES"
c = s.cycles
c.samples, c.use_denoising, c.max_bounces, c.diffuse_bounces, c.transparent_max_bounces = int(OPT.get("proben", 32)), True, 3, 1, 12
c.use_light_tree = True
s.render.use_persistent_data = True
s.render.threads_mode, s.render.threads = "FIXED", int(OPT.get("kerne", os.cpu_count()))
s.render.resolution_x, s.render.resolution_y = BREITE, BREITE * 9 // 16
s.view_settings.view_transform = "Standard"
s.render.image_settings.file_format = "PNG"
nr, von = (int(a) for a in OPT.get("teil", "0/1").split("/"))

from PIL import Image, ImageDraw, ImageFont  # noqa: E402


def beschrifte(datei, bild):
    """Abblende, Balken und Untertitel ungefähr so, wie src/client/Film/init.luau sie zeichnet."""
    im = Image.open(datei).convert("RGB") if datei and os.path.exists(datei) else Image.new("RGB", (BREITE, BREITE * 9 // 16))
    if bild["schwarz"] > 0:
        im = Image.blend(im, Image.new("RGB", im.size), min(1, bild["schwarz"]))
    d = ImageDraw.Draw(im); b, h = im.size; r = round(h * 0.085)
    d.rectangle((0, 0, b, r), fill=0); d.rectangle((0, h - r, b, h), fill=0)
    if bild.get("text"):
        de, fr, titel, sicht = bild["text"]
        for zeile, y, g, f in ((de, 0.44 if titel else 0.815, 0.1 if titel else 0.05, (243, 227, 200)), (fr, 0.56 if titel else 0.875, 0.04 if titel else 0.032, (190, 170, 140))):
            schrift = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if zeile == de else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", round(h * g))
            d.text((b / 2, h * y), zeile, font=schrift, anchor="mm", fill=tuple(round(v * sicht) for v in f), stroke_width=max(1, h // 270), stroke_fill=0)
    im.save(datei)


for i, bild in enumerate(daten["bilder"]):
    for k, v in bild["teile"]:
        teile[k].setze(v)
    if i % von != nr:
        continue
    ziel = os.path.join(ORDNER, f"{i:04d}.png")
    if bild["schwarz"] >= 0.999:
        if os.path.exists(ziel):
            os.remove(ziel)
        beschrifte(ziel, bild); continue
    for t in teile:
        t.zeige(bild["raum"])
    alan.setze(bild.get("alan"), True)
    cam.matrix_world = matrix(bild["kamera"]); cam.data.angle = math.radians(bild["winkel"])
    dichte.outputs[0].default_value = -bild["dunst"] * 0.02
    g = bild["grund"]
    grau.inputs[0].default_value = (0.0024 + g[0] * 0.06, 0.002 + g[1] * 0.06, 0.002 + g[2] * 0.06, 1)
    hg.inputs[0].default_value = (*(v * 0.55 for v in g), 1)
    s.render.filepath = ziel
    bpy.ops.render.render(write_still=True)
    beschrifte(ziel, bild)
