"""Rendert die Rundenfilme mit Blender aus derselben Bühne wie das Spiel.

blender -b figur.blend -P runde_film.py -- <Film> <von> <bis> <Schritt> [Ordner]
Die festen Räume sind nachgebaut, im Spiel steht dort die echte Schule.
"""
import json, math, os, random, re, sys
from pathlib import Path
import numpy as np

root = Path(__file__).parent
sys.path.insert(0, str(root))
film, von, bis, schritt = sys.argv[2], *map(int, sys.argv[3:6])
ziel = Path(sys.argv[6] if len(sys.argv) > 6 else "bilder")
ziel.mkdir(exist_ok=True)
bilder = [json.loads(l) for l in open("film_%s.jsonl" % film)]
# Werkstoffe, Skelett und Klassenzimmer wie im Vorspann
quelle = (root / "render.py").read_text()
exec(quelle.split("for line in open('raum.txt')")[0])
import runde_haltung as RH

KLASSE = film in ("Kunst", "Kreidewelt", "Gut")
DX = 48 if KLASSE else 0
rnd = random.Random(1603)
pi, V = math.pi, Vector


def nach(p):
    return V((p[0] + DX, -p[2], p[1]))


if KLASSE:
    exec("for line in open('raum.txt')" + quelle.split("for line in open('raum.txt')")[1].split("def light(")[0])
    for o in chair:
        o.hide_render = True
    # Das Pult würde vor der Tafel stehen
    for o in list(s.objects):
        if not o.parent and o.type == "MESH" and -9 < o.location.y < -4.6 and o.location.z < 4:
            o.hide_render = True
bpy.ops.object.camera_add()
cam = b.object
s.camera = cam

teile = {}
schule = Path("input/modelle_nachsitzen/schulteile.py").read_text()
exec(schule[: schule.index("# ---------- Backen")].replace("for o in list(bpy.data.objects):\n    bpy.data.objects.remove(o)", ""), teile)


def glut(name, farbe, kraft):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    p = m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value = (*farbe, 1)
    p.inputs["Emission Color"].default_value = (*farbe, 1)
    p.inputs["Emission Strength"].default_value = kraft
    return m


messing = material("Messing", (203, 134, 57))
messing.node_tree.nodes.get("Principled BSDF").inputs["Metallic"].default_value = 0.74
holz = material("Holz", (85, 49, 27))


def bauteil(n, mats, at):
    o = teile[n]()
    for m in mats:
        o.data.materials.append(m)
    o.location = at
    return o


def kugel(loc, size, m, eltern=None):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=14, location=loc)
    o = b.object
    o.scale = size
    o.data.materials.append(m)
    for p in o.data.polygons:
        p.use_smooth = True
    o.parent = eltern
    return o


def rohr(path, r, m, eltern=None):
    c = bpy.data.curves.new("Linie", "CURVE")
    c.dimensions, c.bevel_depth, c.bevel_resolution, c.use_fill_caps = "3D", r, 2, True
    p = c.splines.new("POLY")
    p.points.add(len(path) - 1)
    for i, q in enumerate(path):
        p.points[i].co = (*q, 1)
    o = bpy.data.objects.new("Linie", c)
    s.collection.objects.link(o)
    c.materials.append(m)
    o.parent = eltern
    return o


# ------------------------------------------------------------------ Kulissen, im Spiel steht hier die Karte
def kulisse_klasse_hinten():
    box("Putz", 0, 7, 33.62, 28, 14, 0.45, (97, 106, 98))
    box("Decke", 0, 14.3, 24, 28, 0.6, 21, (119, 120, 111))
    box("Dielen", 0, -0.2, 20, 28, 0.4, 30, (70, 48, 33))
    for seite in (-1, 1):
        box("Putz", 13.7 * seite, 7, 24, 0.55, 14, 21, (86, 103, 98))
    for d in (17, 27):
        box("Holz", 0, 13.65, d, 27.2, 0.7, 0.85, (70, 50, 33))
    box("Holz", -1.5, 6.6, 33.36, 9.8, 4.6, 0.16, (81, 52, 31))
    box("Kork", -1.5, 6.6, 33.18, 9.3, 4.1, 0.1, (124, 92, 60))
    for j in range(6):
        box("Notiz", -5 + j * 1.39, 6.55 + rnd.uniform(-0.7, 0.7), 33.06, 1.14, 1.7, 0.025, (172, 164, 144))
    for a in (-7.2, 1.6):
        bauteil("schultisch", [holz, material("Augen", (23, 17, 15)), material("Leinen", (216, 184, 120))], (a, -24.6, 0))


def kulisse_turnhalle():
    karte = Path("input/karte/nachsitzen/erdgeschoss.luau").read_text()
    seile = re.findall(r"\{ ([-\d]+), ([-\d]+) \}", karte.split("local SEILE = {")[1].split("for i, s")[0])
    assert len(seile) == 12
    hanf = material("Seil", (154, 114, 72))
    for a, d in seile:
        a, d = int(a), -int(d)
        # Diese zwei biegen sich im Film und kommen von der Bühne
        o = bauteil("kletterseil", [hanf, messing], (a, d, 3.2))
        if (a, d) in ((8, 78), (18, 74)):
            o["biegt"] = True
    box("Wand", 0, 13, -90.55, 68, 26, 1, (67, 88, 85))
    box("Dach", 0, 26.5, -62, 68, 1, 56, (52, 60, 58))
    for a in (-33.7, 33.7):
        box("Wand", a, 13, -62, 1, 26, 56, (68, 76, 72))
    for a in range(-30, 31, 10):
        box("Feld", a, 0.09, -62, 0.14, 0.02, 48, (206, 203, 176))
    for d in range(38, 87, 8):
        box("Feld", 0, 0.09, -d, 60, 0.02, 0.14, (206, 203, 176))
    box("Schiefer", 0, 0, -62, 68, 0.12, 56, (24, 34, 30))
    for d in range(40, 85, 11):
        box("Holz", 0, 24.9, -d, 67, 1.8, 1.1, (77, 51, 35))
    for a in (-2.5, 2.5):
        box("Tor", a, 5, -89.5, 4.95, 10, 0.8, (45, 72, 54))
    nacht = glut("Nacht", (0.1, 0.29, 0.42), 0.5)
    for a in range(-30, 33, 6):
        box("Fenster", a, 17, -89.93, 4.9, 9, 0.12, (30, 54, 76)).data.materials[0] = nacht
        for o in (-1.2, 0, 1.2):
            box("Holz", a + o, 17, -89.7, 0.12, 9, 0.14, (50, 55, 54))
        for hh in (14, 16.5, 19):
            box("Holz", a, hh, -89.7, 5, 0.15, 0.13, (56, 63, 62))


def kulisse_foyer():
    bauteil("schulvitrine", [holz, messing, material("Wolle", (178, 59, 31))], (0, -49.5, 0))
    box("Samt", 0, 5.53, 50.34, 7.4, 2.1, 0.14, (49, 28, 21))
    for a in (-2.4, 0, 2.4):
        for xx in (-0.71, 0.71):
            for hh in (-0.49, 0.49):
                kugel((a + xx, -48.889, 5.45 + hh), (0.016, 0.012, 0.016), messing)
    for i in range(6):
        for j in range(5):
            box("Marmor", -16.2 + i * 6.48, 0.02, 31 + j * 6.8, 6.38, 0.04, 6.7, (128, 122, 110) if (i + j) % 2 == 0 else (54, 52, 48))
    box("Putz", 0, 7, 62.5, 40, 14, 0.5, (61, 72, 65))
    box("Decke", 0, 14.2, 50, 40, 0.5, 30, (70, 72, 66))
    for a in (-20, 20):
        box("Putz", a, 7, 50, 0.5, 14, 30, (61, 72, 65))
    box("Holz", 0, 5, 62, 12, 10, 0.8, (66, 38, 26))
    for j in range(5):
        box("Holz", 0, 1.8 + j * 1.85, 61.22, 13.6, 0.82, 0.32, (123, 91, 67))
    for xx in (-3.45, 3.45):
        for hh in (2.46, 4.66, 6.81):
            kugel((xx, -48.16, hh), (0.063, 0.07, 0.063), messing)
    for j in range(3):
        rohr([(-3.62, -48.24, 2.58 + j * 2.08), (3.62, -48.24, 2.58 + j * 2.08)], 0.025, messing)


if film == "Kunst":
    kulisse_klasse_hinten()
elif film == "Sport":
    kulisse_turnhalle()
elif film == "Schlecht":
    kulisse_foyer()


# Beispielavatare wie in den freigegebenen Standbildern. Im Spiel stehen hier Kopien der echten Spieler.
def avatar(nr):
    e = bpy.data.objects.new("Gast", None)
    s.collection.objects.link(e)
    farbe = [(46, 96, 137), (178, 59, 31), (74, 128, 70), (150, 104, 40)][nr - 1]
    m = material("Stoff", farbe)
    haut = material("Haut", (168, 105, 72))
    haar = material("Locken", (41, 27, 23))
    schwarz, leinen = material("Augen", (23, 17, 15)), material("Leinen", (216, 184, 120))
    # Vorderseite zeigt nach +y (Blender), Mitte am Boden
    k = lambda p, g, mm: kugel(p, g, mm, e)
    k((0, 0, 3.05), (0.92, 0.64, 1.14), m)
    for q in (-1, 1):
        k((q * 0.83, 0.06, 2.96), (0.32, 0.43, 0.88), m)
        k((q * 0.34, 0, 1.1), (0.36, 0.42, 1.15), material("Hose", (38, 42, 52)))
    k((0, 0, 4.53), (0.76, 0.65, 0.87), haut)
    for q in (-1, 1):
        k((0.28 * q, 0.61, 4.54), (0.058, 0.035, 0.132), schwarz)
    rohr([(dx, 0.603, 4.23 + dx * dx * 0.82) for dx in np.linspace(-0.145, 0.145, 9)], 0.022, haar, e)
    if nr % 2:
        k((0, 0, 5.05), (0.81, 0.68, 0.6), m)
        k((0, 0, 5.69), (0.23, 0.23, 0.23), leinen)
        for i in range(3):
            rohr([(0.796 * math.cos(t), 0.686 * math.sin(t), 4.91 + i * 0.085) for t in np.linspace(0, 2 * pi, 48)], 0.061, [m, leinen, m][i], e)
    else:
        for j in range(11):
            k((0.656 * math.cos(j * 0.57), 0.49 * math.sin(j * 0.57), 5.1 + rnd.uniform(-0.1, 0.1)), (0.28, 0.25, 0.325), haar)
        for q in (-1, 1):
            for j in range(6):
                k((q * (0.74 + 0.06 * (j % 2)), 0.15, 4.82 - 0.203 * j), (0.17, 0.22, 0.2), haar)
    for j in range(2):
        rohr([(0.68 * math.cos(q), 0.6 * math.sin(q), 3.77 + 0.15 * j + 0.13 * math.cos(q)) for q in np.linspace(0, 2 * pi, 56)], 0.136, m, e)
    return e


gaeste = {}

# ------------------------------------------------------------------ Bühne: je Werkstoff ein Netz mit Farben
SCHEIN = {"Kreide": 1.25, "Licht": 0.95, "Roehre": 9.0}
RAU = {"Kakao": 0.3, "Gold": 0.32, "Glas": 0.2, "Stahl": 0.5}


def werkstoff(name):
    key = "B_" + name
    if key in bpy.data.materials:
        return bpy.data.materials[key]
    m = bpy.data.materials.new(key)
    m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links.new
    p = n.get("Principled BSDF")
    f = n.new("ShaderNodeVertexColor")
    f.layer_name = "Farbe"
    if name in SCHEIN:
        p.inputs["Base Color"].default_value = (0, 0, 0, 1)
        l(f.outputs[0], p.inputs["Emission Color"])
        p.inputs["Emission Strength"].default_value = SCHEIN[name]
        return m
    l(f.outputs[0], p.inputs["Base Color"])
    p.inputs["Roughness"].default_value = RAU.get(name, 0.85)
    p.inputs["Metallic"].default_value = 0.75 if name in ("Gold", "Stahl") else 0
    if name in ("Gast1", "Stoff", "Seil"):
        t = n.new("ShaderNodeTexNoise")
        t.inputs["Scale"].default_value = 26
        u = n.new("ShaderNodeBump")
        u.inputs["Strength"].default_value = 0.5
        u.inputs["Distance"].default_value = 0.03
        l(t.outputs[0], u.inputs["Height"])
        l(u.outputs[0], p.inputs["Normal"])
    return m


def zylinder(n):
    w = np.linspace(0, 2 * pi, n, endpoint=False)
    v = [(math.cos(a) / 2, math.sin(a) / 2, e) for e in (0, 1) for a in w]
    f = [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] + [tuple(range(n))[::-1], tuple(range(n, 2 * n))]
    return np.array(v), f


def ball():
    import bmesh

    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=3, radius=0.5)
    v = np.array([x.co[:] for x in bm.verts])
    f = [tuple(x.index for x in q.verts) for q in bm.faces]
    bm.free()
    return v, f


WUERFEL = (
    np.array([(x, y, z) for x in (-0.5, 0.5) for y in (-0.5, 0.5) for z in (-0.5, 0.5)]),
    [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)],
)
STAB, STRICH, BALL = zylinder(20), zylinder(6), ball()
netze = []


def setze(film_bild, kopf):
    for o in netze:
        d = o.data
        bpy.data.objects.remove(o)
        bpy.data.meshes.remove(d)
    netze.clear()
    sammel = {}

    def dazu(art, farbe, form, M):
        v, f = form
        # Farben gelten wie Color3 in Roblox (sRGB), Blender rechnet linear
        farbe = [max(0, c) ** 2.2 for c in farbe]
        l = sammel.setdefault(art, [[], [], [], 0])
        l[0].append(v @ M[:3, :3].T + M[:3, 3])
        l[1].extend(tuple(i + l[3] for i in q) for q in f)
        l[2].append(np.tile((*farbe, 1), (len(v), 1)))
        l[3] += len(v)

    def strich(art, farbe, a, c, d, flach=1.0):
        a, c = np.array(a), np.array(c)
        r = c - a
        n = np.linalg.norm(r)
        if n < 1e-5:
            return
        r /= n
        h = np.array((0, 1, 0)) if abs(r[1]) < 0.9 else np.array((1, 0, 0))
        q = np.cross(r, h)
        q /= np.linalg.norm(q)
        M = np.eye(4)
        M[:3, 0], M[:3, 1], M[:3, 2], M[:3, 3] = q * d, np.cross(q, r) * d * flach, r * (n + d * 0.3), a - r * d * 0.15
        dazu(art, farbe, STRICH if art == "Kreide" else STAB, M)

    for art, *z in film_bild["strich"]:
        strich(art, z[:3], nach(z[3:6]), nach(z[6:9]), z[9])
    if kopf is not None:
        for z in film_bild["gesicht"]:
            a, c = (kopf @ V(P.M.kopfwelt((z[i], z[i + 1], 0.009)).tolist()) for i in (0, 2))
            strich("Kreide", (1, 0.97, 0.89), a, c, z[4] * 1.07)
    U = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))
    for form, art, *z in film_bild["teil"]:
        R = Matrix.Rotation(z[9], 3, "X") @ Matrix.Rotation(z[10], 3, "Y") @ Matrix.Rotation(z[11], 3, "Z")
        M = np.eye(4)
        M[:3, :3] = np.array(U @ R) * np.array(z[6:9])[None, :]
        M[:3, 3] = nach(z[3:6])
        dazu(art, z[:3], BALL if form == "Kugel" else WUERFEL, M)
    for art, (v, f, c, _) in sammel.items():
        m = bpy.data.meshes.new("B")
        m.from_pydata(np.concatenate(v).tolist(), [], f)
        a = m.color_attributes.new("Farbe", "FLOAT_COLOR", "POINT")
        a.data.foreach_set("color", np.concatenate(c).astype("f").ravel())
        m.materials.append(werkstoff(art))
        if art not in ("Kakao", "Licht", "Stahl", "Kreide"):
            m.shade_smooth()
            m.set_sharp_from_angle(angle=0.8)
        o = bpy.data.objects.new("B", m)
        s.collection.objects.link(o)
        if art in ("Kreide", "Licht") and film != "Kreidewelt":
            o.visible_shadow = False
        netze.append(o)


lampen = {}


def leuchten(liste):
    da = set()
    for nr, x, y, z, a, c, d, r, g, bl, watt, groesse, weite in liste:
        nr = int(nr)
        da.add(nr)
        if nr not in lampen:
            bpy.ops.object.light_add(type="AREA")
            lampen[nr] = b.object
            lampen[nr].data.shape = "DISK"
        o = lampen[nr]
        o.location = nach((x, y, z))
        o.rotation_euler = (nach((a, c, d)) - o.location).to_track_quat("-Z", "Y").to_euler()
        o.data.energy, o.data.color, o.data.size = watt, (r, g, bl), groesse
        o.hide_render = watt < 0.01
    for nr, o in lampen.items():
        if nr not in da:
            o.hide_render = True


s.cycles.samples = int(os.getenv("PROBEN", "2"))
s.cycles.use_denoising = True
s.cycles.denoiser = "OPENIMAGEDENOISE"
s.cycles.denoising_input_passes = "RGB_ALBEDO_NORMAL"
s.cycles.denoising_prefilter = "FAST"
s.cycles.denoising_quality = os.getenv("GUETE", "BALANCED")
s.cycles.max_bounces = int(os.getenv('SPRUENGE', '1'))
s.cycles.seed = 7
s.render.use_persistent_data = True
s.render.image_settings.file_format = "PNG"
s.render.image_settings.compression = 20
s.render.resolution_x, s.render.resolution_y = 1280, 720
s.render.resolution_percentage = int(os.getenv("BREITE", "75"))
s.world.color = (0.014, 0.024, 0.041) if film != "Sport" else (0.005, 0.010, 0.017)
s.view_settings.exposure = 0.85
s.render.threads_mode = "FIXED"
s.render.threads = int(os.getenv("KERNE", "4"))

# Weniger Dreiecke: Haare und Stoff sieht man aus dieser Entfernung nicht einzeln
for o in arm.children:
    n = len(o.data.polygons)
    if n > 30000:
        d = o.modifiers.new("Film", "DECIMATE")
        d.ratio = 30000 / n
        b.view_layer.objects.active = o
        with b.temp_override(object=o):
            bpy.ops.object.modifier_move_to_index(modifier="Film", index=0)
            bpy.ops.object.modifier_apply(modifier="Film")

for i in range(von, min(bis, len(bilder)), schritt):
    z = bilder[i]
    datei = ziel / ("%s_%04d.png" % (film, i))
    if datei.exists():
        continue
    k = z["kamera"]
    cam.location = nach(k[:3])
    cam.rotation_euler = (nach(k[3:6]) - cam.location).to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = 36 * 9 / 16 / (2 * math.tan(math.radians(k[6] / 2)))
    kopf = None
    for o in arm.children:
        o.hide_render = not z["roan"]
    if z["roan"]:
        r = list(z["roan"])
        r[0] += DX
        arm.matrix_world = RH.wurzel(r)
        q = dict(z, roan=r)
        if z["spitze"]:
            q["spitze"] = [z["spitze"][0] + DX, *z["spitze"][1:]]
        h = RH.haltung(arm, film, q)
        h.setzen()
        b.view_layer.update()
        kopf = arm.matrix_world @ Matrix((h.p["Kopf"] @ np.linalg.inv(h.ruhe["Kopf"])).tolist())
    for e in gaeste.values():
        e.location.z = -500
    for nr, x, y, d, rot in z["gast"]:
        nr = int(nr)
        if nr not in gaeste:
            gaeste[nr] = avatar(nr)
        gaeste[nr].location = nach((x, y, d))
        gaeste[nr].rotation_euler.z = rot - pi  # Drehung pi = Blick zur Tafel
    if film == "Sport":
        for o in s.objects:
            if o.get("biegt"):
                o.hide_render = z["nr"] > 1
    setze(z, kopf)
    leuchten(z["lampe"])
    s.render.filepath = os.path.abspath(datei)
    bpy.ops.render.render(write_still=True)
