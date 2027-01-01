"""Oberflächen und Backen: macht aus einer fein geschnitzten Skulptur ein leichtes 3D-Teil mit Texturen.

Alles ist selbst berechnet (Lack, Grundierung, Holz, Rost, Staub, Wasserspuren), ohne fremde Bilder.
"""
import bpy  # muss zuerst geladen werden

import math
import time

import numpy as np
from scipy.ndimage import distance_transform_edt
from scipy.sparse import coo_matrix

szene = bpy.context.scene


def leeren():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)


def stoff(rgb, rau=0.5, metall=0.0, platzt=0.5, rost=0.0, roh=0.0, tuch=0.0):
    """Ein Material: Farbe (linear), Rauheit, Metall, wie leicht der Lack platzt, Rost statt Holz, rohes Holz, Gewebe."""
    return (*rgb, rau, metall, platzt, rost, roh, tuch)


def woelbung(v, f, mal=3):
    """Außenkanten positiv, Vertiefungen negativ, ungefähr -1..1."""
    n = np.zeros_like(v)
    k = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    for i in range(3):
        np.add.at(n, f[:, i], k)
    n /= np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
    i, j = np.r_[f[:, 0], f[:, 1], f[:, 2]], np.r_[f[:, 1], f[:, 2], f[:, 0]]
    a = coo_matrix((np.ones(len(i), np.float32), (i, j)), (len(v),) * 2).tocsr()
    a = a + a.T
    g = np.asarray(a.sum(1)).ravel()
    w = v
    for _ in range(mal):
        w = (a @ w) / g[:, None]
    h = ((v - w) * n).sum(1)
    for _ in range(2):
        h = (a @ h) / g
    return np.clip(h / max(np.percentile(np.abs(h), 97), 1e-9), -1.5, 1.5)


def fein(name, v, f, art, palette, offen):
    """Hochaufgelöstes Modell mit den Materialwerten an jedem Punkt."""
    me = bpy.data.meshes.new(name)
    me.vertices.add(len(v))
    me.vertices.foreach_set("co", v.astype("f").ravel())
    me.loops.add(len(f) * 3)
    me.loops.foreach_set("vertex_index", f.astype("i").ravel())
    me.polygons.add(len(f))
    me.polygons.foreach_set("loop_start", np.arange(0, len(f) * 3, 3, dtype="i"))
    me.update(calc_edges=True)
    me.shade_smooth()
    w = np.asarray(palette, "f")[art]
    for titel, spalten in (("Farbe", w[:, :3]), ("WerteA", w[:, 3:6]), ("WerteB", w[:, 6:9])):
        c = me.color_attributes.new(titel, "FLOAT_COLOR", "POINT")
        c.data.foreach_set("color", np.c_[spalten, np.ones(len(v))].astype("f").ravel())
    c = me.attributes.new("Kante", "FLOAT", "POINT")
    c.data.foreach_set("value", woelbung(v, f).astype("f"))
    c = me.attributes.new("Offen", "FLOAT", "POINT")
    c.data.foreach_set("value", offen.astype("f"))
    o = bpy.data.objects.new(name, me)
    szene.collection.objects.link(o)
    return o


class Knoten:
    """Kurzschrift für Blender-Materialknoten."""

    def __init__(self, m):
        m.use_nodes = True
        self.n, self.l = m.node_tree.nodes, m.node_tree.links
        self.n.clear()

    def setz(self, ziel, w):
        if hasattr(w, "links"):
            self.l.new(w, ziel)
        elif isinstance(w, tuple):
            ziel.default_value = (*w, 1) if len(ziel.default_value) == 4 else w
        else:
            ziel.default_value = w if not hasattr(ziel.default_value, "__len__") else (w,) * 3 + (1,) * (len(ziel.default_value) - 3)

    def attr(self, name):
        k = self.n.new("ShaderNodeAttribute")
        k.attribute_name = name
        return k

    def zahl(self, art, a, b=0.0, c=None, klemmen=False):
        k = self.n.new("ShaderNodeMath")
        k.operation, k.use_clamp = art, klemmen
        for i, w in enumerate((a, b) if c is None else (a, b, c)):
            self.setz(k.inputs[i], w)
        return k.outputs[0]

    def mal(self, a, b):
        return self.zahl("MULTIPLY", a, b)

    def stufe(self, w, von, bis, a=0.0, b=1.0):
        k = self.n.new("ShaderNodeMapRange")
        k.interpolation_type = "SMOOTHSTEP"
        for i, x in enumerate((w, von, bis, a, b)):
            self.setz(k.inputs[i], x)
        return k.outputs[0]

    def misch(self, t, a, b, art="MIX"):
        k = self.n.new("ShaderNodeMix")
        k.data_type, k.blend_type = "RGBA", art
        for i, w in ((0, t), (6, a), (7, b)):
            self.setz(k.inputs[i], w)
        return k.outputs[2]

    def rausch(self, skala, streck=(1, 1, 1), fein_=5, rau=0.55, saat=0.0):
        ko, mp, k = self.n.new("ShaderNodeTexCoord"), self.n.new("ShaderNodeMapping"), self.n.new("ShaderNodeTexNoise")
        mp.inputs["Scale"].default_value = streck
        mp.inputs["Location"].default_value = (saat * 3.7, saat * 1.3, saat * 7.1)
        self.l.new(ko.outputs["Object"], mp.inputs[0])
        self.l.new(mp.outputs[0], k.inputs["Vector"])
        k.inputs["Scale"].default_value, k.inputs["Detail"].default_value = skala, fein_
        k.inputs["Roughness"].default_value = rau
        return k.outputs[0]

    def netzrisse(self, skala, breit, saat=0.0):
        ko, mp, k = self.n.new("ShaderNodeTexCoord"), self.n.new("ShaderNodeMapping"), self.n.new("ShaderNodeTexVoronoi")
        mp.inputs["Location"].default_value = (saat, saat * 2, saat * 3)
        self.l.new(ko.outputs["Object"], mp.inputs[0])
        k.feature = "DISTANCE_TO_EDGE"
        k.inputs["Scale"].default_value = skala
        self.l.new(mp.outputs[0], k.inputs["Vector"])
        return self.stufe(k.outputs["Distance"], 0.0, breit, 1.0, 0.0)


def oberflaeche(m, saat, alter, massstab, faser):
    """Baut das gealterte Material. Gibt Farbe, Rauheit, Metall und BSDF-Knoten zurück."""
    k = Knoten(m)
    s = 1 / massstab
    farbe = k.attr("Farbe").outputs[0]
    ta, tb = k.n.new("ShaderNodeSeparateColor"), k.n.new("ShaderNodeSeparateColor")
    k.l.new(k.attr("WerteA").outputs[0], ta.inputs[0])
    k.l.new(k.attr("WerteB").outputs[0], tb.inputs[0])
    rau, metall, platzt = ta.outputs
    rost, roh, tuch = tb.outputs
    kante = k.attr("Kante").outputs[2]
    hoehlung = k.stufe(k.attr("Offen").outputs[2], 0.3, 0.88, 1.0, 0.0)
    geo = k.n.new("ShaderNodeNewGeometry")
    nz = k.n.new("ShaderNodeSeparateXYZ")
    k.l.new(geo.outputs["Normal"], nz.inputs[0])
    oben = k.stufe(nz.outputs[2], 0.25, 0.95)

    # Wo ist der Lack ab? Große Flächen, kleine Splitter, und vor allem an den Kanten
    gross = k.rausch(1.5 * s, saat=saat, fein_=9, rau=0.62)
    klein = k.rausch(9 * s, saat=saat + 1, fein_=6, rau=0.6)
    w = k.zahl("ADD", k.mal(gross, 1.0), k.mal(klein, 0.34))
    w = k.zahl("ADD", w, k.mal(kante, 0.13))
    w = k.zahl("ADD", w, k.mal(k.zahl("SUBTRACT", platzt, 0.5), 0.5))
    w = k.zahl("ADD", w, alter)
    grund = k.stufe(w, 0.755, 0.77)
    holz_frei = k.zahl("MAXIMUM", k.stufe(w, 0.785, 0.802), roh)
    blank = k.mal(holz_frei, k.zahl("SUBTRACT", 1.0, tuch))
    grund = k.mal(grund, k.zahl("SUBTRACT", 1.0, tuch))

    # Holz mit Maserung längs der Faser
    lang = tuple(0.09 if i == faser else 1.0 for i in range(3))
    mas = k.rausch(13 * s, lang, 6, 0.65, saat + 2)
    poren = k.rausch(42 * s, tuple(a * 0.6 for a in lang), 3, 0.5, saat + 3)
    holz = k.misch(k.stufe(mas, 0.32, 0.68), (0.045, 0.026, 0.015), (0.2, 0.128, 0.075))
    holz = k.misch(k.stufe(k.rausch(1.2 * s, saat=saat + 4), 0.42, 0.66), holz, (0.13, 0.115, 0.098), "MIX")
    holz = k.misch(k.mal(k.stufe(poren, 0.55, 0.7), 0.7), holz, (0.02, 0.012, 0.008))
    # Roh belassene Teile behalten ihre Eigenfarbe
    holz = k.misch(roh, holz, k.misch(k.stufe(mas, 0.3, 0.7), k.misch(1.0, farbe, (0.35, 0.33, 0.32), "MULTIPLY"), farbe))
    rostfarbe = k.misch(k.stufe(k.rausch(7 * s, saat=saat + 5, fein_=8), 0.35, 0.65), (0.055, 0.017, 0.007), (0.2, 0.072, 0.022))
    unten = k.misch(rost, holz, rostfarbe)

    # Lack: ausgeblichen, fleckig, mit feinen Haarrissen
    f = k.misch(k.mal(k.stufe(k.rausch(0.9 * s, saat=saat + 6), 0.35, 0.7), 0.3), farbe, k.misch(0.5, farbe, (0.24, 0.2, 0.15)))
    f = k.misch(1.0, f, k.misch(k.stufe(klein, 0.25, 0.75), 0.72, 1.12), "MULTIPLY")
    # Feine Haarrisse, nur in Flecken, dazu lange Risse entlang der Faser
    haar = k.mal(k.netzrisse(26 * s, 0.05, saat), k.stufe(k.rausch(1.9 * s, saat=saat + 7), 0.5, 0.62))
    lang_riss = k.rausch(5 * s, tuple(0.1 if i == faser else 1.0 for i in range(3)), 3, 0.5, saat + 12)
    lang_riss = k.stufe(k.zahl("ABSOLUTE", k.zahl("SUBTRACT", lang_riss, 0.5)), 0.0, 0.007, 1.0, 0.0)
    haar = k.zahl("MAXIMUM", k.mal(haar, 0.7), k.mal(lang_riss, k.stufe(k.rausch(1.3 * s, saat=saat + 13), 0.48, 0.58)))
    haar = k.mal(haar, k.mal(k.zahl("SUBTRACT", 1.0, tuch), k.zahl("SUBTRACT", 1.0, metall)))
    f = k.misch(k.mal(haar, 0.75), f, (0.03, 0.02, 0.014))
    # Gewebe ausgeblichen und stockfleckig
    fleck = k.mal(tuch, k.stufe(k.rausch(1.1 * s, saat=saat + 8, fein_=7), 0.5, 0.64))
    f = k.misch(k.mal(fleck, 0.7), f, (0.035, 0.026, 0.017))
    grundfarbe = k.misch(rost, (0.36, 0.3, 0.21), k.misch(1.0, farbe, (0.4, 0.28, 0.2), "MULTIPLY"))
    f = k.misch(grund, f, grundfarbe)
    f = k.misch(blank, f, unten)
    # Wasserspuren nach unten, Ruß in den Vertiefungen, Staub oben
    spur = k.stufe(k.rausch(3.2 * s, (1, 1, 0.07), 5, 0.6, saat + 9), 0.53, 0.7)
    spur = k.mal(spur, k.zahl("SUBTRACT", 1.0, oben))
    f = k.misch(k.mal(spur, 0.62), f, (0.03, 0.019, 0.011))
    f = k.misch(k.mal(hoehlung, 0.82), f, (0.014, 0.0095, 0.006))
    staub = k.mal(k.mal(oben, k.stufe(k.rausch(2.6 * s, saat=saat + 10, fein_=7), 0.34, 0.66)), 0.4)
    f = k.misch(staub, f, (0.17, 0.145, 0.115))

    r = k.misch(k.stufe(klein, 0.3, 0.7), k.mal(rau, 0.75), k.mal(rau, 1.35))
    r = k.misch(blank, r, k.misch(roh, 0.86, rau))
    r = k.misch(k.zahl("MAXIMUM", staub, k.zahl("MAXIMUM", k.mal(hoehlung, 0.8), k.mal(spur, 0.35))), r, 0.9)
    me = k.mal(metall, k.zahl("SUBTRACT", 1.0, k.zahl("MAXIMUM", blank, k.zahl("MAXIMUM", staub, k.mal(hoehlung, 0.8)))))

    # Höhe: Lackschicht, Maserung, Haarrisse, Rostnarben, Gewebefäden
    h = k.mal(k.zahl("SUBTRACT", 1.0, k.zahl("MAXIMUM", k.mal(grund, 0.35), blank)), 0.5)
    h = k.zahl("SUBTRACT", h, k.mal(haar, 0.3))
    h = k.zahl("ADD", h, k.mal(k.mal(k.zahl("MAXIMUM", blank, roh), k.stufe(mas, 0.3, 0.7)), 0.45))
    h = k.zahl("SUBTRACT", h, k.mal(k.mal(blank, k.stufe(poren, 0.55, 0.7)), 0.3))
    h = k.zahl("ADD", h, k.mal(klein, 0.12))
    bsdf, bump = k.n.new("ShaderNodeBsdfPrincipled"), k.n.new("ShaderNodeBump")
    bump.inputs["Distance"].default_value = 0.014 * massstab
    k.l.new(h, bump.inputs["Height"])
    k.l.new(bump.outputs[0], bsdf.inputs["Normal"])
    return k, {"Farbe": f, "Rau": r, "Metall": me}, bsdf


def aktiv(o, *mehr):
    bpy.ops.object.select_all(action="DESELECT")
    for a in (*mehr, o):
        a.select_set(True)
    bpy.context.view_layer.objects.active = o


def vereinfachen(hoch, name, dreiecke):
    o = hoch.copy()
    o.data = hoch.data.copy()
    o.name = o.data.name = name
    szene.collection.objects.link(o)
    for a in list(o.data.color_attributes):
        o.data.color_attributes.remove(a)
    aktiv(o)
    ist = len(o.data.polygons)
    if ist > dreiecke:
        m = o.modifiers.new("Weniger", "DECIMATE")
        m.ratio = dreiecke / ist
        bpy.ops.object.modifier_apply(modifier=m.name)
    # An langen Kanten bleiben manchmal Splitterdreiecke stehen: eng Beieinanderliegendes verschmelzen, dann weiter
    for weite in (0.02, 0.035, 0.05):
        ist = len(o.data.polygons)
        if ist <= dreiecke * 1.15:
            break
        for art, wert in (("WELD", weite), ("DECIMATE", None)):
            m = o.modifiers.new("Weniger", art)
            if wert:
                m.merge_threshold = wert
            else:
                m.ratio = min(1.0, dreiecke / len(o.data.polygons))
            bpy.ops.object.modifier_apply(modifier=m.name)
    return o


def backen(hoch, o, px, saat=1.0, alter=0.0, massstab=1.0, faser=1, weit=0.05):
    """Farbe, Rauheit/Metall und Normalen von der feinen Skulptur auf das leichte Teil übertragen."""
    aktiv(o)
    o.data.shade_smooth()
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.0025)
    bpy.ops.object.mode_set(mode="OBJECT")
    mh = bpy.data.materials.new("Fein")
    k, werte, bsdf = oberflaeche(mh, saat, alter, massstab, faser)
    hoch.data.materials.clear()
    hoch.data.materials.append(mh)
    aus, em = k.n.new("ShaderNodeOutputMaterial"), k.n.new("ShaderNodeEmission")
    f = bpy.data.materials.new(name=o.name)
    f.use_nodes = True
    n, l = f.node_tree.nodes, f.node_tree.links
    o.data.materials.clear()
    o.data.materials.append(f)
    szene.render.engine = "CYCLES"
    szene.cycles.samples = 2
    b = szene.render.bake
    b.use_selected_to_active, b.cage_extrusion, b.max_ray_distance, b.margin = True, weit, weit * 2.2, 8
    fertig = {}
    for was in ("Farbe", "Rau", "Metall", "Normal"):
        bild = bpy.data.images.new(f"{o.name}_{was}", px, px, alpha=was == "Farbe")
        if was == "Farbe":
            bild.generated_color = (0, 0, 0, 0)
        if was != "Farbe":
            bild.colorspace_settings.name = "Non-Color"
        t = n.new("ShaderNodeTexImage")
        t.image = bild
        n.active = t
        fertig[was] = (t, bild)
        for v in list(aus.inputs[0].links):
            k.l.remove(v)
        if was == "Normal":
            k.l.new(bsdf.outputs[0], aus.inputs[0])
        else:
            for v in list(em.inputs[0].links):
                k.l.remove(v)
            k.l.new(werte[was], em.inputs[0])
            k.l.new(em.outputs[0], aus.inputs[0])
        aktiv(o, hoch)
        bpy.ops.object.bake(type="NORMAL" if was == "Normal" else "EMIT")
    felder = {}
    for was, (_, bild) in fertig.items():
        felder[was] = np.empty(px * px * 4, "f")
        bild.pixels.foreach_get(felder[was])
        felder[was] = felder[was].reshape(px, px, 4)
    # Stellen, die der Strahl verfehlt hat, vom nächsten guten Bildpunkt füllen
    loch = felder["Farbe"][..., 3] < 0.5
    naechst = distance_transform_edt(loch, return_distances=False, return_indices=True)
    for was in felder:
        felder[was] = felder[was][tuple(naechst)]
        felder[was][..., 3] = 1
    # Bei dünnem Stoff trifft der Strahl manchmal die Rückseite, dann zeigt die Normale nach innen: umdrehen
    innen = felder["Normal"][..., 2] < 0.5
    felder["Normal"][innen, :3] = 1 - felder["Normal"][innen, :3]
    felder["Rau"][..., 2], felder["Rau"][..., 0] = felder["Metall"][..., 0], 1
    for was in ("Farbe", "Rau", "Normal"):
        fertig[was][1].pixels.foreach_set(felder[was].ravel())
    n.remove(fertig["Metall"][0])
    p = n["Principled BSDF"]
    l.new(fertig["Farbe"][0].outputs[0], p.inputs["Base Color"])
    s, nm = n.new("ShaderNodeSeparateColor"), n.new("ShaderNodeNormalMap")
    l.new(fertig["Rau"][0].outputs[0], s.inputs[0])
    l.new(s.outputs[1], p.inputs["Roughness"])
    l.new(s.outputs[2], p.inputs["Metallic"])
    l.new(fertig["Normal"][0].outputs[0], nm.inputs["Color"])
    l.new(nm.outputs[0], p.inputs["Normal"])
    for was in ("Farbe", "Rau", "Normal"):
        fertig[was][1].pack()


def fertigen(name, skulptur, palette, dreiecke, px, ziel, **wie):
    """Skulptur -> eine GLB-Datei. Gibt Maße und Mitte zurück (für die Karte)."""
    t = time.time()
    v, f, art = skulptur.netz()
    leeren()
    hoch = fein("Hoch", v, f, art, palette, skulptur.offenheit(v, wie.get("massstab", 1.0)))
    o = vereinfachen(hoch, name, dreiecke)
    backen(hoch, o, px, weit=max(0.03, skulptur.h * 3), **wie)
    bpy.data.objects.remove(hoch)
    e = np.array([c[:] for c in o.bound_box])
    mitte = (e.min(0) + e.max(0)) / 2
    from mathutils import Matrix

    o.data.transform(Matrix.Translation([-a for a in mitte]))
    o.data.update()
    aktiv(o)
    bpy.ops.export_scene.gltf(filepath=ziel, export_format="GLB", use_selection=True, export_image_format="JPEG", export_image_quality=90)
    zahl = sum(len(p.vertices) - 2 for p in o.data.polygons)
    assert zahl <= 20000, f"{name}: {zahl} Dreiecke"
    g = e.max(0) - e.min(0)
    print(f"TEIL {name}: {zahl} Dreiecke, fein {len(f)}, {time.time() - t:.0f} s", flush=True)
    # in Roblox-Achsen: x, hoch, -y
    return dict(groesse=[g[0], g[2], g[1]], mitte=[mitte[0], mitte[2], -mitte[1]], dreiecke=zahl)
