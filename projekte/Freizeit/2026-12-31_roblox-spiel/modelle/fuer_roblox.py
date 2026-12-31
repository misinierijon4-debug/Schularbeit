"""Macht aus der fein modellierten Figur eine Version für Roblox.

Start: ALAN_SPIEL=1 python choco_alan.py <Ordner> && python fuer_roblox.py <Ordner> <Ziel.glb>
Höchstens 20.000 Dreiecke je Teil. Feine Details stecken in Farb-, Rauheits- und Normalentexturen.
"""
import math
import sys

import bpy  # muss zuerst geladen werden

import addon_utils
import bmesh
import numpy as np
from mathutils import Matrix

ordner, ziel = sys.argv[1], sys.argv[2]
bpy.ops.wm.open_mainfile(filepath=ordner + "/choco_alan.blend")
addon_utils.enable("cycles")
S = bpy.context.scene
S.render.engine = "CYCLES"
S.cycles.device, S.cycles.samples = "CPU", 1
O = bpy.data.objects


def waehle(aktiv, *andere):
    bpy.ops.object.select_all(action="DESELECT")
    for o in (*andere, aktiv):
        o.select_set(True)
    bpy.context.view_layer.objects.active = aktiv


def schneide(quelle, name, ebenen):
    """Kopie, an Ebenen (Punkt, Normale) abgeschnitten; behalten wird die Seite gegen die Normale."""
    o = quelle.copy(); o.data = quelle.data.copy(); o.name = name
    bpy.context.collection.objects.link(o)
    bm = bmesh.new(); bm.from_mesh(o.data)
    for punkt, normale in ebenen:
        r = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=punkt, plane_no=normale, clear_outer=True)
        bmesh.ops.holes_fill(bm, edges=[e for e in r["geom_cut"] if isinstance(e, bmesh.types.BMEdge)], sides=0)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    bm.to_mesh(o.data); bm.free()
    return o


hose = O["Hose"]
schneide(hose, "Becken", [((0, 0, 1.72), (0, 0, -1))])
schneide(hose, "Bein_L", [((0, 0, 1.98), (0, 0, 1)), ((0.0, 0, 0), (-1, 0, 0))])
schneide(hose, "Bein_R", [((0, 0, 1.98), (0, 0, 1)), ((0.0, 0, 0), (1, 0, 0))])
O.remove(hose)
links = O["Schuh"].data.vertices[0].co.x > 0
O["Schuh"].name, O["Schuh.001"].name = ("Schuh_L", "Schuh_R") if links else ("Schuh_R", "Schuh_L")

# Quelle: (Name im Spiel, Dreiecke, Texturgröße). Der Anfang des Namens sagt, an welchem Gelenk es hängt.
TEILE = {
    "Kopf": ("Head_Gesicht", 19500, 2048), "Schmelze": ("Head_Schmelze", 9000, 1024), "Zaehne": ("Head_Zaehne", 4800, 512),
    "Zunge": ("Head_Zunge", 900, 256), "Haarkappe": ("Head_Haarkappe", 6000, 512),
    "Jacke": ("Torso_Jacke", 17000, 2048), "Kapuze": ("Torso_Kapuze", 9000, 1024), "Becken": ("Torso_Becken", 4000, 512),
    "Kordeln": ("Torso_Kordeln", 544, 256), "Reissverschluss": ("Torso_Reissverschluss", 668, 256),
    "Aermel_L": ("LeftArm_Aermel", 9000, 1024), "Aermel_R": ("RightArm_Aermel", 9000, 1024),
    "Hand_L": ("LeftArm_Hand", 9000, 1024), "Hand_R": ("RightArm_Hand", 9000, 1024),
    "Bein_L": ("LeftLeg_Hose", 9000, 1024), "Bein_R": ("RightLeg_Hose", 9000, 1024),
    "Schuh_L": ("LeftLeg_Schuh", 3000, 512), "Schuh_R": ("RightLeg_Schuh", 3000, 512),
}
for m in bpy.data.materials:  # nur die reine Farbe übernehmen, keine Lichteffekte
    b = m.node_tree.nodes.get("Principled BSDF") if m.node_tree else None
    if b:
        for k in ("Metallic", "Subsurface Weight", "Sheen Weight", "Coat Weight"):
            b.inputs[k].default_value = 0


def textur_material(name, bilder):
    m = bpy.data.materials.new(name); m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links
    b = n["Principled BSDF"]
    for art, bild in bilder.items():
        t = n.new("ShaderNodeTexImage"); t.image = bild; t.name = art
        if art == "Normal":
            nm = n.new("ShaderNodeNormalMap"); l.new(t.outputs[0], nm.inputs["Color"]); l.new(nm.outputs[0], b.inputs["Normal"])
        else:
            l.new(t.outputs[0], b.inputs[art])
    return m


fertig = []
for quelle, (name, dreiecke, px) in TEILE.items():
    hoch = O[quelle]
    tief = hoch.copy(); tief.data = hoch.data.copy(); tief.name = tief.data.name = name
    bpy.context.collection.objects.link(tief)
    waehle(tief)
    anzahl = len(tief.data.polygons)
    if anzahl > dreiecke:
        d = tief.modifiers.new("d", "DECIMATE"); d.ratio = dreiecke / anzahl
        bpy.ops.object.modifier_apply(modifier="d")
    tief.data.color_attributes.remove(tief.data.color_attributes["Farbe"])
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.004)
    bpy.ops.object.mode_set(mode="OBJECT")
    bilder = {}
    for art in ("Base Color", "Roughness", "Normal"):
        i = bpy.data.images.new(f"{name}_{art.replace(' ', '')}", px, px)
        if art != "Base Color":
            i.colorspace_settings.name = "Non-Color"
        bilder[art] = i
    mat = textur_material(name, bilder)
    # Während des Backens nur leere Bildknoten, sonst gibt es einen Kreis
    back = bpy.data.materials.new("back"); back.use_nodes = True
    knoten = back.node_tree.nodes.new("ShaderNodeTexImage"); back.node_tree.nodes.active = knoten
    tief.data.materials.clear(); tief.data.materials.append(back)
    waehle(tief, hoch)
    for o in O:
        o.hide_render = o not in (hoch, tief)
    for art, typ in (("Base Color", "DIFFUSE"), ("Roughness", "ROUGHNESS"), ("Normal", "NORMAL")):
        knoten.image = bilder[art]
        bpy.ops.object.bake(type=typ, pass_filter={"COLOR"}, use_selected_to_active=True, cage_extrusion=0.03, max_ray_distance=0.08, margin=6)
        bilder[art].pack()
    tief.data.materials.clear(); tief.data.materials.append(mat)
    fertig.append(tief)
    print(name, anzahl, "->", len(tief.data.polygons), flush=True)

# Haare: echte Strähnen behalten, auf Teile unter 20.000 Dreiecke verteilen; Farbe über Farbstreifen
haare = O["Haare"]
n = len(haare.data.vertices)
farbe = np.empty(n * 4, np.float32); haare.data.color_attributes["Farbe"].data.foreach_get("color", farbe)
farbe = farbe.reshape(-1, 4)[:, :3]
hell = farbe[:, 0]; ordnung = np.argsort(hell); stufen = 256
grenzen = np.quantile(hell, np.linspace(0, 1, stufen + 1))
fach = np.clip(np.searchsorted(grenzen, hell) - 1, 0, stufen - 1)
streifen = np.zeros((4, stufen, 4), np.float32); streifen[..., 3] = 1
for k in range(stufen):
    w = fach == k
    streifen[:, k, :3] = farbe[w].mean(0) if w.any() else streifen[0, k - 1, :3]
# Vertexfarben sind linear, Bilddateien sRGB
srgb = streifen.copy(); srgb[..., :3] = np.where(streifen[..., :3] < 0.0031308, streifen[..., :3] * 12.92, 1.055 * streifen[..., :3] ** (1 / 2.4) - 0.055)
bild = bpy.data.images.new("Haarfarben", stufen, 4); bild.pixels = srgb.ravel(); bild.pack()
mh = textur_material("Haare", {"Base Color": bild}); mh.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.4
co = np.empty(n * 3, np.float32); haare.data.vertices.foreach_get("co", co); co = co.reshape(-1, 3)
fl = np.empty(len(haare.data.polygons) * 3, np.int32); haare.data.loops.foreach_get("vertex_index", fl); fl = fl.reshape(-1, 3)
fl = fl[np.argsort(fl.min(1), kind="stable")]
teile = math.ceil(len(fl) / 18000)
for k, stueck in enumerate(np.array_split(fl, teile)):
    ecken, neu = np.unique(stueck, return_inverse=True)
    neu = neu.reshape(-1, 3)
    me = bpy.data.meshes.new(f"Head_Haare{k + 1}")
    me.from_pydata(co[ecken].tolist(), [], neu.tolist())
    uv = me.uv_layers.new()
    u = (fach[ecken] + 0.5) / stufen
    uv.data.foreach_set("uv", np.stack([u[neu.ravel()], np.full(neu.size, 0.5)], 1).astype(np.float32).ravel())
    me.polygons.foreach_set("use_smooth", np.ones(len(me.polygons), bool)); me.materials.append(mh)
    o = bpy.data.objects.new(me.name, me); o.matrix_world = haare.matrix_world; bpy.context.collection.objects.link(o)
    fertig.append(o)

for alt, name, rgb, rau in (("Auge", "Head_AugeR", (0.002, 0.001, 0.001, 1), 0.05), ("Auge.001", "Head_AugeL", (0.002, 0.001, 0.001, 1), 0.05), ("Glut", "Head_GlutR", (1, 0.03, 0, 1), 0.5), ("Glut.001", "Head_GlutL", (1, 0.03, 0, 1), 0.5)):
    o = O[alt]; o.name = o.data.name = name; o.hide_render = False
    m = bpy.data.materials.new(name); m.use_nodes = True; b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = rgb; b.inputs["Roughness"].default_value = rau
    if "Glut" in name:
        b.inputs["Emission Color"].default_value = rgb; b.inputs["Emission Strength"].default_value = 1.6
    o.data.color_attributes.remove(o.data.color_attributes["Farbe"])
    o.data.materials.clear(); o.data.materials.append(m)
    fertig.append(o)

dreh = Matrix.Rotation(math.pi, 4, "Z")  # in Roblox ist vorne -Z
for o in fertig:
    o.hide_render = False
    o.data.transform(dreh @ o.matrix_world); o.matrix_world = Matrix()
    anz = sum(len(p.vertices) - 2 for p in o.data.polygons)
    assert anz <= 20000, (o.name, anz)
waehle(fertig[0], *fertig[1:])
bpy.ops.export_scene.gltf(filepath=ziel, export_format="GLB", use_selection=True, export_image_format="JPEG", export_image_quality=95, export_yup=True)
print("Gesamt:", len(fertig), "Teile,", sum(len(p.vertices) - 2 for o in fertig for p in o.data.polygons), "Dreiecke")
