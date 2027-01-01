"""Baut aus dem fertigen Roan eine Kopie fuer die Bewegungen. Das Original bleibt unveraendert.

Start: python anpassen.py <Ordner von gesicht_teile.py> <Ziel.glb> <RoanBewegung-Skelett.luau>
Neu: Gelenk "Platte" (Schiefer dreht sich im Rahmen), Gelenk "Klappe" (Bretter hinten gehen auf wie eine Tuer),
das Zackengrinsen auf der Rueckseite der Platte und ein Gesicht aus einzeln schaltbaren Feldern.
"""
import os
import sys

import bpy  # muss zuerst geladen werden
import numpy as np
from mathutils import Vector

HIER = os.path.dirname(os.path.abspath(__file__))
MODELL = os.path.normpath(f"{HIER}/../../../../../Spiel/2027-01-01_roan-3d-modell")
sys.path.insert(0, HIER)
import gesicht_teile as G

TEILE, ZIEL = sys.argv[1:3]
bpy.ops.wm.open_mainfile(filepath=f"{MODELL}/modell/Roan_Spiel.blend")
arm = bpy.data.objects["Roan"]
ob = {o.name: o for o in bpy.data.objects if o.type == "MESH"}


def norm(v):
    return v / np.linalg.norm(v)


TAFEL = np.array([0, -0.300, 2.870])
KN, KH, KX = norm(np.array([0, -1, -0.06])), norm(np.array([0, -0.06, 1.0])), np.array([1.0, 0, 0])


def welt(x, y, t):
    """Tafelkoordinaten -> Modell (wie kopfwelt im Original, unten schmaler)."""
    x, y, t = np.broadcast_arrays(np.asarray(x, float), y, t)
    return TAFEL + (x * (0.875 + 0.125 * y / 0.69))[..., None] * KX + y[..., None] * KH + t[..., None] * KN


DICKE = 0.016
MITTE = welt(0, 0.345, -DICKE / 2)


def wende(p):
    """Halb um die waagerechte Achse der Platte: dort wartet das Zackengrinsen."""
    d = p - MITTE
    return MITTE + 2 * (d @ KX)[..., None] * KX - d


# ------------------------------------------------------------------ Gelenke
bpy.context.view_layer.objects.active = arm
arm.hide_viewport = False
for sp in list(arm.animation_data.nla_tracks):
    arm.animation_data.nla_tracks.remove(sp)
arm.animation_data.action = None
for a in list(bpy.data.actions):
    bpy.data.actions.remove(a)
for pb in arm.pose.bones:
    pb.rotation_mode = "QUATERNION"
    pb.location, pb.rotation_quaternion, pb.scale = (0, 0, 0), (1, 0, 0, 0), (1, 1, 1)
bpy.ops.object.mode_set(mode="EDIT")
for name, kopf in (("Platte", MITTE), ("Klappe", welt(0.262, 0.345, -0.058))):
    e = arm.data.edit_bones.new(name)
    e.head, e.tail = Vector(kopf), Vector(kopf + 0.2 * KH)
    e.parent = arm.data.edit_bones["Kopf"]
bpy.ops.object.mode_set(mode="OBJECT")

# ------------------------------------------------------------------ Bretter und ihre Nieten an die Klappe
ob["Tafelrueckseite"].vertex_groups["Kopf"].name = "Klappe"
nie = ob["Nieten"]
ko = np.array([v.co for v in nie.data.vertices])
hinten = [int(i) for i in np.flatnonzero((ko - TAFEL) @ KN < -0.045)]
nie.vertex_groups["Kopf"].remove(hinten)
nie.vertex_groups.new(name="Klappe").add(hinten, 1, "REPLACE")
print("Nieten hinten:", len(hinten), "von", len(ko))


# ------------------------------------------------------------------ Stoffe
def stoff(name, farbe=None, normal=None, ton=None, glut=None):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    N, L = m.node_tree.nodes, m.node_tree.links
    b = N["Principled BSDF"]
    b.inputs["Roughness"].default_value = 0.82
    b.inputs["Specular IOR Level"].default_value = 0.3
    if farbe:
        t = N.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(f"{TEILE}/{farbe}")
        L.new(t.outputs["Color"], b.inputs["Base Color"])
        i = N.new("ShaderNodeTexImage")
        i.image = bpy.data.images.load(f"{TEILE}/{normal}")
        i.image.colorspace_settings.name = "Non-Color"
        nm = N.new("ShaderNodeNormalMap")
        L.new(i.outputs["Color"], nm.inputs["Color"])
        L.new(nm.outputs["Normal"], b.inputs["Normal"])
    if ton:
        b.inputs["Base Color"].default_value = (*ton, 1)
    if glut:
        b.inputs["Emission Color"].default_value = (*glut, 1)
        b.inputs["Emission Strength"].default_value = 1
    return m


STOFF = {
    "laecheln": stoff("gesicht_grund", "grund_farbe.png", "grund_normal.png"),
    "bogen": stoff("gesicht_striche", "striche_farbe.png", "striche_normal.png"),
    "jagd": stoff("gesicht_rueckseite", "jagd_farbe.png", "jagd_normal.png"),
    "rand": stoff("schieferkante", ton=(0.012, 0.018, 0.015)),
    "glut": stoff("augenglut", ton=(1, 0.72, 0.16), glut=(1, 0.72, 0.16)),
}


def netz(name, p, uv, fl, mat, knochen="Platte", glatt=True):
    """p [n,3], uv [n,2], fl [m,4]: Viereck-Netz mit einem Knochen."""
    be = np.unique(fl)
    neu = -np.ones(len(p), int)
    neu[be] = np.arange(len(be))
    me = bpy.data.meshes.new(name)
    me.from_pydata(p[be].tolist(), [], neu[fl].tolist())
    u = me.uv_layers.new(name="UV")
    u.data.foreach_set("uv", uv[fl].reshape(-1).astype(np.float32))
    if glatt:
        me.shade_smooth()
    me.materials.append(mat)
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    o.vertex_groups.new(name=knochen).add(list(range(len(be))), 1, "REPLACE")
    o.parent = arm
    o.modifiers.new("Skelett", "ARMATURE").object = arm
    return o


daten = np.load(f"{TEILE}/felder.npz")


def wert(feld, x, y):
    from scipy import ndimage as nd

    f = daten[feld]
    ny, nx = f.shape
    return nd.map_coordinates(f, [(G.H - y) / G.H * ny - 0.5, (x + G.W / 2) / G.W * nx - 0.5], order=1, mode="nearest")


def teile(*stuecke):
    """Achse aus mehreren Abschnitten (von, bis, Schritt), Grenzen liegen genau auf dem Raster."""
    l = [np.linspace(a, b, int(round((b - a) / s)) + 1)[:-1] for a, b, s in stuecke]
    return np.r_[np.concatenate(l), stuecke[-1][1]]


MUND = [G.X0, -0.045, 0.0, 0.045, G.X1]
xa = teile((-G.W / 2, G.X0, 0.0075), *[(a, b, 0.0045) for a, b in zip(MUND, MUND[1:])], (G.X1, G.W / 2, 0.0075))
ya = teile((0, G.Y0, 0.0070), (G.Y0, G.NASE, 0.0045), (G.NASE, G.AUGE, 0.0052), (G.AUGE, G.BRAUE, 0.0040), (G.BRAUE, G.Y1, 0.0050), (G.Y1, G.H, 0.0090))
GX, GY = np.meshgrid(xa, ya)
n_x = len(xa)
j, i = np.meshgrid(np.arange(n_x - 1), np.arange(len(ya) - 1))
ALLE = np.stack([i * n_x + j, (i + 1) * n_x + j, (i + 1) * n_x + j + 1, i * n_x + j + 1], -1)
MX, MY = (xa[:-1] + xa[1:]) / 2, (ya[:-1] + ya[1:]) / 2
CX, CY = np.meshgrid(MX, MY)
im_x = (CX > G.X0) & (CX < G.X1)
# L und R aus Roans Sicht. Sein Links liegt auf +x.
FELDER = {
    "AugeL": (CX > 0) & im_x & (CY > G.AUGE) & (CY < G.BRAUE),
    "AugeR": (CX < 0) & im_x & (CY > G.AUGE) & (CY < G.BRAUE),
    "BraueL": (CX > 0) & im_x & (CY > G.BRAUE) & (CY < G.Y1),
    "BraueR": (CX < 0) & im_x & (CY > G.BRAUE) & (CY < G.Y1),
    "Nase": im_x & (CY > G.NASE) & (CY < G.AUGE),
}
for k in range(4):
    FELDER[f"Mund{k + 1}"] = (CX > MUND[k]) & (CX < MUND[k + 1]) & (CY > G.Y0) & (CY < G.NASE)
aussen = ~np.any(list(FELDER.values()), axis=0)
FL = {a: welt(GX, GY, wert(f"h_{a}", GX, GY)).reshape(-1, 3) for a in ("laecheln", "strich", "runde_augen", "wisch", "jagd")}
UVG = np.stack([(GX + G.W / 2) / G.W, GY / G.H], -1).reshape(-1, 2)


def uvbogen(art):
    k = G.BOGEN.index(art)
    r, s = divmod(k, 2)
    u = np.clip((GX - G.X0) / (G.X1 - G.X0), 0.002, 0.998)
    v = np.clip((GY - G.Y0) / (G.Y1 - G.Y0), 0.002, 0.998)
    return np.stack([(s + u) / 2, 1 - (r + 1 - v) / 2], -1).reshape(-1, 2)


probe = np.cross(FL["laecheln"][ALLE[5, 5, 1]] - FL["laecheln"][ALLE[5, 5, 0]], FL["laecheln"][ALLE[5, 5, 2]] - FL["laecheln"][ALLE[5, 5, 1]])
if probe @ KN < 0:
    ALLE = ALLE[..., ::-1]
for o in [o for n, o in ob.items() if n.startswith("Gesicht_")]:
    bpy.data.objects.remove(o)
zahl = {}
zahl["Gesicht_grund"] = netz("Gesicht_grund", FL["laecheln"], UVG, ALLE[aussen], STOFF["laecheln"])
for feld, wahl in FELDER.items():
    zahl[f"{feld}_laecheln"] = netz(f"{feld}_laecheln", FL["laecheln"], UVG, ALLE[wahl], STOFF["laecheln"])
    for art in G.BOGEN:
        if (feld == "Nase" and art != "wisch") or (feld.startswith("Mund") and art == "runde_augen"):
            continue
        zahl[f"{feld}_{art}"] = netz(f"{feld}_{art}", FL[art], uvbogen(art), ALLE[wahl], STOFF["bogen"])
zahl["Gesicht_jagd"] = netz("Gesicht_jagd", wende(FL["jagd"]), UVG, ALLE.reshape(-1, 4), STOFF["jagd"])

# ------------------------------------------------------------------ Glimmen: kleine leuchtende Flaechen auf den Pupillen
for art in ("laecheln", "strich", "runde_augen", "jagd"):
    for seite, s in (("L", 1), ("R", -1)):
        fx, fy = np.linspace(0.03, 0.105, 76) * s, np.linspace(0.245, 0.312, 68)
        X, Y = np.meshgrid(fx, fy)
        g = wert(f"g_{art}", X, Y)
        mitte = np.unravel_index(np.argmax(g), g.shape)
        r = np.hypot(X - X[mitte], Y - Y[mitte])
        an = (g > 0.24) if art == "jagd" else (r < (0.0052 if art == "runde_augen" else 0.0046))
        j, i = np.meshgrid(np.arange(75), np.arange(67))
        f = np.stack([i * 76 + j, (i + 1) * 76 + j, (i + 1) * 76 + j + 1, i * 76 + j + 1], -1)
        f = f[an[f // 76, f % 76].all(-1)]
        p = welt(X, Y, wert(f"h_{art}", X, Y) + 0.0016).reshape(-1, 3)
        if s > 0:
            f = f[:, ::-1]
        nn = np.cross(p[f[0, 1]] - p[f[0, 0]], p[f[0, 2]] - p[f[0, 1]])
        if nn @ KN < 0:
            f = f[:, ::-1]
        if art == "jagd":
            p = wende(p)
        zahl[f"Glut{seite}_{art}"] = netz(f"Glut{seite}_{art}", p, np.zeros((len(p), 2)), f, STOFF["glut"])

# ------------------------------------------------------------------ Kante der Platte: sieht man nur beim Drehen
n = 40
x, y = np.linspace(-G.W / 2, G.W / 2, n)[:-1], np.linspace(0, G.H, n)[:-1]
ring = np.concatenate([np.c_[x, 0 * x], np.c_[0 * y + G.W / 2, y], np.c_[-x, 0 * x + G.H], np.c_[0 * y - G.W / 2, G.H - y]])
v, h = welt(ring[:, 0], ring[:, 1], 0.0), wende(welt(ring[:, 0] * 1.0, G.H - ring[:, 1], 0.0))
k = np.arange(len(ring))
kn = (k + 1) % len(ring)
netz("Plattenkante", np.r_[v, h], np.zeros((2 * len(ring), 2)), np.r_[np.stack([k, k + len(ring), kn + len(ring), kn], 1), np.stack([k, kn, kn + len(ring), k + len(ring)], 1)], STOFF["rand"], glatt=False)

for n_, o in sorted(zahl.items()):
    print(f"{n_:24s}{sum(len(p.vertices) - 2 for p in o.data.polygons):7d} Dreiecke")
for o in bpy.data.objects:
    o.hide_viewport = o.hide_render = False
    o.hide_set(False)
for _ in range(3):
    bpy.ops.outliner.orphans_purge(do_recursive=True)
bpy.ops.export_scene.gltf(filepath=ZIEL, export_format="GLB", export_image_format="JPEG", export_image_quality=86, export_animations=False, export_yup=True, export_skins=True, export_def_bones=False, export_apply=False, export_rest_position_armature=True)
print("GLB", round(os.path.getsize(ZIEL) / 1e6, 1), "MB")

# ------------------------------------------------------------------ Skelett als Tabelle: Roblox-Achsen (rechts, oben, hinten), Studs
if len(sys.argv) > 3:
    MASS = 2.2
    zeilen = []
    offen = [b for b in arm.data.bones if not b.parent]
    while offen:
        b = offen.pop(0)
        offen += sorted(b.children, key=lambda c: c.name)
        p = b.head_local * MASS
        zeilen.append(f'\t{{ "{b.name}", "{b.parent.name if b.parent else ""}", {-p.x:.4f}, {p.z:.4f}, {p.y:.4f} }},')
    open(sys.argv[3], "w").write("\n".join(zeilen) + "\n")
    # Fingerspitzen (letzte Glieder enden nicht an einem Gelenk)
    for b in arm.data.bones:
        if b.name[:-2].endswith("3") or b.name.startswith(("Zehen", "Buch")):
            p = b.tail_local * MASS
            print(f'\t["{b.name}"] = {{ {-p.x:.4f}, {p.z:.4f}, {p.y:.4f} }},')
