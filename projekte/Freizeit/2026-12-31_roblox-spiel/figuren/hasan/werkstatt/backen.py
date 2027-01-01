"""Baut aus den Stücken Blender-Objekte, backt die Texturen und schreibt Studio/Hasan.gltf."""
import json
import time
from math import radians
from pathlib import Path

import bpy
import numpy as np

import stoffe

T0 = time.time()



def leeren():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def _blender(P):
    return np.stack([P[:, 0], -P[:, 2], P[:, 1]], 1)


def _normalen(P, F):
    n = np.zeros_like(P)
    q = np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]])
    for i in range(3):
        np.add.at(n, F[:, i], q)
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)


def objekt(name, netz, mat, kante, versatz=(0, 0, 0), attribute=True, sammlung=None):
    P, F, M, U = netz
    if M is None:
        M = np.zeros((len(F), 3, 3))
    _, erst, nr = np.unique(np.round(P, 5), axis=0, return_index=True, return_inverse=True)
    Q, G = P[erst], nr.ravel()[F]
    gut = (G[:, 0] != G[:, 1]) & (G[:, 1] != G[:, 2]) & (G[:, 0] != G[:, 2])
    G, M = G[gut], M[gut]
    U = None if U is None else U[gut]
    me = bpy.data.meshes.new(name)
    me.vertices.add(len(Q))
    me.vertices.foreach_set("co", (_blender(Q) + np.array(versatz)).astype(np.float32).ravel())
    me.loops.add(len(G) * 3)
    me.loops.foreach_set("vertex_index", G.astype(np.int32).ravel())
    me.polygons.add(len(G))
    me.polygons.foreach_set("loop_start", np.arange(0, len(G) * 3, 3, dtype=np.int32))
    me.polygons.foreach_set("use_smooth", np.ones(len(G), bool))
    me.update(calc_edges=True)
    if attribute:
        a = me.attributes.new("muster", "FLOAT_VECTOR", "CORNER")
        a.data.foreach_set("vector", M.astype(np.float32).ravel())
        a = me.attributes.new("ort", "FLOAT_VECTOR", "POINT")
        a.data.foreach_set("vector", Q.astype(np.float32).ravel())
        if mat == "gesicht":
            from kopf import S

            L = np.zeros_like(Q)
            L[G.ravel()] = M.reshape(-1, 3)
            b = np.stack([(627 + L[:, 0] / S * 463) / 1254, 1 - (644 - L[:, 1] / S * 506) / 1254, 0 * L[:, 0]], 1)
            a = me.attributes.new("bild", "FLOAT_VECTOR", "POINT")
            a.data.foreach_set("vector", b.astype(np.float32).ravel())
            n = _normalen(L, G)[:, 2]
            t = np.clip((0.3 - n) / 0.25, 0, 1)
            a = me.attributes.new("seite", "FLOAT_VECTOR", "POINT")
            a.data.foreach_set("vector", np.repeat(t[:, None], 3, 1).astype(np.float32).ravel())
    if U is not None:
        uv = me.uv_layers.new(name="UV")
        uv.data.foreach_set("uv", U.astype(np.float32).ravel())
    if len(G) < 60000:
        me.set_sharp_from_angle(angle=radians(kante))
    o = bpy.data.objects.new(name, me)
    (sammlung or bpy.context.scene.collection).objects.link(o)
    me.materials.append(stoffe.MAT[mat]["m"])
    return o


def waehlen(obj, aktiv=None):
    bpy.ops.object.select_all(action="DESELECT")
    for o in obj:
        o.select_set(True)
    bpy.context.view_layer.objects.active = aktiv or obj[0]


def fuers_spiel(s, versatz):
    """Spielnetz: fertiges Gitter oder verkleinerte Skulptur, mit UV in Studs mal Dichte"""
    if isinstance(s["lo"], int):
        o = objekt(s["name"] + "_lo", s["hi"][:3] + (None,), s["mat"], 180, versatz, False)
        m = o.modifiers.new("weniger", "DECIMATE")
        m.ratio = min(1, s["lo"] / len(s["hi"][1]))
        waehlen([o])
        bpy.ops.object.modifier_apply(modifier=m.name)
        o.data.set_sharp_from_angle(angle=radians(75))
        ausklappen = True
    else:
        o = objekt(s["name"] + "_lo", s["lo"], s["mat"], s["kante"], versatz, False)
        ausklappen = s["lo"][3] is None
    me = o.data
    if ausklappen:
        waehlen([o])
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        if s["mat"] == "gesicht":
            bpy.ops.uv.smart_project(angle_limit=radians(80), island_margin=0.004, area_weight=0.6)
        else:
            bpy.ops.uv.smart_project(angle_limit=radians(66), island_margin=0.004)
        bpy.ops.object.mode_set(mode="OBJECT")
    # Maßstab: gleiche Pixeldichte für alle, gewichtet mit `dichte`
    me.calc_loop_triangles()
    U = np.zeros(len(me.loops) * 2, np.float32)
    me.uv_layers[0].data.foreach_get("uv", U)
    U = U.reshape(-1, 3, 2)
    u1, u2 = U[:, 1] - U[:, 0], U[:, 2] - U[:, 0]
    fl = np.abs(u1[:, 0] * u2[:, 1] - u1[:, 1] * u2[:, 0]).sum() / 2
    echt = sum(p.area for p in me.polygons)
    U = U * np.sqrt(echt / max(fl, 1e-9)) * s["dichte"]
    me.uv_layers[0].data.foreach_set("uv", U.astype(np.float32).ravel())
    me.uv_layers[0].name = "UV"
    return o


def backen(stuecke, ziel, aufloesung, proben=6):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.use_denoising = False
    sc.cycles.samples = proben
    sc.render.bake.margin = 6
    sc.render.bake.margin_type = "EXTEND"
    ziel = Path(ziel)
    fertig = {}
    for atlas in ("Kopf", "Koerper"):
        gruppe = [s for s in stuecke if s["atlas"] == atlas]
        if not gruppe:
            continue
        his, los = [], []
        for i, s in enumerate(gruppe):
            v = ((i % 24) * 12.0, (i // 24) * 12.0, 0)
            his.append(objekt(s["name"] + "_hi", s["hi"][:3] + (None,), s["mat"], s["kante"], v))
            o = fuers_spiel(s, v)
            los.append(o)
            g = o.data.attributes.new("stueck", "INT", "POINT")
            g.data.foreach_set("value", np.full(len(o.data.vertices), i, np.int32))
        # Skulptur zu einem Objekt verbinden, sonst prüft Blender jeden Bildpunkt gegen jedes Stück
        waehlen(his)
        bpy.ops.object.join()
        his = [bpy.context.view_layer.objects.active]
        # UV aller Stücke gemeinsam packen
        waehlen(los)
        bpy.ops.object.join()
        lo = bpy.context.view_layer.objects.active
        lo.name = atlas + "_lo"
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.select_all(action="SELECT")
        bpy.ops.uv.pack_islands(rotate=True, scale=True, margin_method="FRACTION", margin=2.5 / aufloesung[atlas], shape_method="CONCAVE")
        bpy.ops.object.mode_set(mode="OBJECT")
        uv = np.zeros(len(lo.data.loops) * 2, np.float32)
        lo.data.uv_layers[0].data.foreach_get("uv", uv)
        uv = uv.reshape(-1, 3, 2)
        a, b = uv[:, 1] - uv[:, 0], uv[:, 2] - uv[:, 0]
        print(f"{atlas}: {len(lo.data.polygons)} Dreiecke, Atlas zu {50 * np.abs(a[:, 0] * b[:, 1] - a[:, 1] * b[:, 0]).sum():.0f} % gefüllt", flush=True)
        # ein Backmaterial für alle
        m = bpy.data.materials.new(atlas)
        m.use_nodes = True
        nt = m.node_tree
        bildknoten = nt.nodes.new("ShaderNodeTexImage")
        nt.nodes.active = bildknoten
        lo.data.materials.clear()
        lo.data.materials.append(m)
        lo.data.polygons.foreach_set("material_index", np.zeros(len(lo.data.polygons), np.int32))
        n = aufloesung[atlas]
        bilder = {}
        for was in ("farbe", "rau", "metall", "form"):
            im = bpy.data.images.new(f"{atlas}_{was}", n, n, float_buffer=True, is_data=was != "farbe")
            bildknoten.image = im
            stoffe.schalten(was)
            waehlen(his + [lo], lo)
            kw = dict(type="NORMAL", normal_space="TANGENT") if was == "form" else dict(type="EMIT")
            bpy.ops.object.bake(use_selected_to_active=True, cage_extrusion=0.035, max_ray_distance=0.11, use_clear=True, **kw)
            a = np.zeros(n * n * 4, np.float32)
            im.pixels.foreach_get(a)
            bilder[was] = a.reshape(n, n, 4)[:, :, :3].copy()
            print("gebacken", atlas, was, f"{time.time() - T0:.0f} s", flush=True)
        for o in his:
            bpy.data.objects.remove(o)
        # zurück an die echte Stelle
        g = np.zeros(len(lo.data.vertices), np.int32)
        lo.data.attributes["stueck"].data.foreach_get("value", g)
        co = np.zeros(len(g) * 3, np.float32)
        lo.data.vertices.foreach_get("co", co)
        co = co.reshape(-1, 3)
        co[:, 0] -= (g % 24) * 12.0
        co[:, 1] -= (g // 24) * 12.0
        lo.data.vertices.foreach_set("co", co.ravel())
        lo.data.update()
        fertig[atlas] = (lo, bilder, m, bildknoten, g, gruppe)
    # Umgebungsverdeckung an der ganzen Figur, damit Kleidung und Körper zusammengehören
    sc.cycles.samples = 24
    sc.world = sc.world or bpy.data.worlds.new("Welt")
    sc.world.light_settings.distance = 0.9
    for atlas, (lo, bilder, m, kn, g, gruppe) in fertig.items():
        n = aufloesung[atlas]
        im = bpy.data.images.new(atlas + "_ao", n, n, float_buffer=True, is_data=True)
        kn.image = im
        waehlen([lo])
        bpy.ops.object.bake(type="AO", use_selected_to_active=False, use_clear=True)
        a = np.zeros(n * n * 4, np.float32)
        im.pixels.foreach_get(a)
        bilder["ao"] = a.reshape(n, n, 4)[:, :, :1]
        print("gebacken", atlas, "Verdeckung", f"{time.time() - T0:.0f} s", flush=True)
    objekte = speichern(fertig, ziel, aufloesung)
    objekte.append(glut(stuecke))
    return ausgeben(objekte, ziel)


def glut(stuecke):
    """Das Auge leuchtet ohne Textur"""
    s = next(s for s in stuecke if s["atlas"] == "Glut")
    o = objekt("Glut", s["lo"], s["mat"], 180, attribute=False)
    m = bpy.data.materials.new("Glut")
    m.use_nodes = True
    p = m.node_tree.nodes["Principled BSDF"]
    p.inputs["Base Color"].default_value = (1, 0.42, 0.03, 1)
    p.inputs["Emission Color"].default_value = (1, 0.36, 0.03, 1)
    p.inputs["Emission Strength"].default_value = 1.0
    o.data.materials.clear()
    o.data.materials.append(m)
    return o


def _sichern(a, pfad, farbe=False, q=93):
    from PIL import Image

    a = np.clip(a, 0, 1)
    if farbe:
        a = np.where(a <= 0.0031308, a * 12.92, 1.055 * np.maximum(a, 1e-9) ** (1 / 2.4) - 0.055)
    a = (a[::-1] * 255 + 0.5).astype(np.uint8)
    Image.fromarray(a).save(pfad, quality=q, subsampling=0)


def speichern(fertig, ziel, aufloesung):
    from scipy.ndimage import distance_transform_edt, gaussian_filter

    objekte = []
    for atlas, (lo, b, m, kn, g, gruppe) in fertig.items():
        # Bildpunkte ohne Treffer (kein Relief) vom nächsten gültigen Nachbarn füllen
        leer = b["form"].sum(2) < 0.05
        if leer.any():
            i, j = distance_transform_edt(leer, return_distances=False, return_indices=True)
            for was in ("farbe", "rau", "metall", "form"):
                b[was] = b[was][i, j]
        ao = gaussian_filter(b["ao"][:, :, 0], 1.2)[:, :, None]
        farbe = b["farbe"] * (0.22 + 0.78 * np.clip(ao, 0, 1) ** 1.15)
        # Handys zeigen dunkle Flächen oft als Schwarz: Tiefen leicht anheben
        farbe = np.clip(farbe * 1.12 + 0.0022, 0, 1)
        _sichern(farbe, ziel / f"{atlas}_Farbe.jpg", True)
        _sichern(b["form"], ziel / f"{atlas}_Relief.png")
        orm = np.dstack([np.ones_like(ao), b["rau"][:, :, :1], b["metall"][:, :, :1]])
        _sichern(orm, ziel / f"{atlas}_Oberflaeche.jpg")
        nt = m.node_tree
        nt.nodes.clear()
        aus, bs = nt.nodes.new("ShaderNodeOutputMaterial"), nt.nodes.new("ShaderNodeBsdfPrincipled")
        nt.links.new(bs.outputs[0], aus.inputs[0])

        def tex(datei, daten):
            t = nt.nodes.new("ShaderNodeTexImage")
            t.image = bpy.data.images.load(str(ziel / datei))
            t.image.colorspace_settings.name = "Non-Color" if daten else "sRGB"
            return t.outputs[0]

        nt.links.new(tex(f"{atlas}_Farbe.jpg", False), bs.inputs["Base Color"])
        nm = nt.nodes.new("ShaderNodeNormalMap")
        nt.links.new(tex(f"{atlas}_Relief.png", True), nm.inputs["Color"])
        nt.links.new(nm.outputs[0], bs.inputs["Normal"])
        sep = nt.nodes.new("ShaderNodeSeparateColor")
        nt.links.new(tex(f"{atlas}_Oberflaeche.jpg", True), sep.inputs[0])
        nt.links.new(sep.outputs[1], bs.inputs["Roughness"])
        nt.links.new(sep.outputs[2], bs.inputs["Metallic"])
        m.use_backface_culling = True
        # nach Körperteilen trennen
        namen = [s["teil"] for s in gruppe]
        for teil in dict.fromkeys(namen):
            k = lo.copy()
            k.data = lo.data.copy()
            bpy.context.scene.collection.objects.link(k)
            weg = np.array([namen[i] != teil for i in range(len(namen))])[g]
            waehlen([k])
            k.data.vertices.foreach_set("select", weg)
            f = np.zeros(len(k.data.polygons) * 3, np.int32)
            k.data.loops.foreach_get("vertex_index", f)
            k.data.polygons.foreach_set("select", weg[f.reshape(-1, 3)].all(1))
            k.data.edges.foreach_set("select", np.zeros(len(k.data.edges), bool))
            bpy.ops.object.mode_set(mode="EDIT")
            bpy.ops.mesh.select_mode(type="VERT")
            bpy.ops.object.mode_set(mode="OBJECT")
            k.data.vertices.foreach_set("select", weg)
            bpy.ops.object.mode_set(mode="EDIT")
            bpy.ops.mesh.delete(type="VERT")
            bpy.ops.object.mode_set(mode="OBJECT")
            k.data.attributes.remove(k.data.attributes["stueck"])
            k.name = k.data.name = teil
            objekte.append(k)
        bpy.data.objects.remove(lo)
    return objekte


def ausgeben(objekte, ziel):
    """Mitte jedes Teils auf seinen Ursprung legen, messen und als glTF schreiben"""
    from mathutils import Matrix, Vector

    messung = {}
    for o in objekte:
        e = np.array([v[:] for v in o.bound_box])
        mn, mx = e.min(0), e.max(0)
        m = (mn + mx) / 2
        o.data.transform(Matrix.Translation(-Vector(m)))
        o.location = Vector(m)
        d = mx - mn
        messung[o.name] = [[float(m[0]), float(m[2]), float(-m[1])], [float(d[0]), float(d[2]), float(d[1])], len(o.data.polygons)]
    waehlen(objekte)
    for f in ("GLTF_SEPARATE", "GLB"):
        bpy.ops.export_scene.gltf(filepath=str(ziel / ("Hasan" if f != "GLB" else "Hasan-Nacht")), export_format=f, use_selection=True, export_yup=True, export_image_format="AUTO", export_tangents=False, export_keep_originals=f != "GLB", export_animations=False)
    (ziel / "messung.json").write_text(json.dumps(messung, indent=1))
    return messung
