"""Setzt Teile, Materialien und Skelett in Blender zusammen.  python bauen.py <texturordner> <ziel.blend> [grob]"""
import sys, os
import numpy as np, bpy
from mathutils import Matrix, Vector
import modell as M

FARBE = {"knopf": ((.040, .022, .013), .5, 0), "garn": ((.30, .20, .11), .9, 0), "senkel": ((.035, .020, .013), .85, 0), "sohle": ((.030, .021, .016), .7, 0)}
STAUB = {"tweed": .34, "strick": .16, "schuh": .30, "sohle": .5, "hemd": .15, "krawatte": .18, "holz": .30, "flicken": .25, "guertel": .12, "haut": .0, "buch": .08, "einband": .08, "senkel": .35, "messing": .10}


def bild(tex, name, farbe=True):
    p = f"{tex}/{name}.png"
    im = bpy.data.images.load(p, check_existing=True); im.colorspace_settings.name = "sRGB" if farbe else "Non-Color"; return im


def material(name, tex):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; N, L = nt.nodes, nt.links
    b = N["Principled BSDF"]
    def neu(t, **k):
        n = N.new(t); [setattr(n, a, v) for a, v in k.items()]; return n
    def tx(datei, farbe=True):
        n = neu("ShaderNodeTexImage"); n.image = bild(tex, datei, farbe); return n
    if name in FARBE:
        c, r, me = FARBE[name]; b.inputs["Base Color"].default_value = (*c, 1); b.inputs["Roughness"].default_value = r; fa = None
    else:
        t = tx(name + "_farbe"); fa = t.outputs["Color"]; L.new(fa, b.inputs["Base Color"])
        if name.startswith("gesicht"):
            e = tx(name + "_glut"); L.new(e.outputs["Color"], b.inputs["Emission Color"]); b.inputs["Emission Strength"].default_value = 14 if "jagd" in name else 7
            b.inputs["Roughness"].default_value = .82; b.inputs["Specular IOR Level"].default_value = .3; t.extension = e.extension = "EXTEND"
        for s in ("normal",):
            if os.path.exists(f"{tex}/{name}_normal.png"):
                i = tx(f"{name}_normal", False); nm = neu("ShaderNodeNormalMap"); nm.inputs["Strength"].default_value = {"tweed": 1.1, "strick": 1.3, "haut": .8, "kreide": .9}.get(name, 1.)
                L.new(i.outputs["Color"], nm.inputs["Color"]); L.new(nm.outputs["Normal"], b.inputs["Normal"])
        if os.path.exists(f"{tex}/{name}_rauh.png"):
            i = tx(f"{name}_rauh", False); g = neu("ShaderNodeSeparateColor"); L.new(i.outputs["Color"], g.inputs["Color"]); L.new(g.outputs["Green"], b.inputs["Roughness"])
    if name == "messing": b.inputs["Metallic"].default_value = 1.
    if name in ("tweed", "strick", "hemd"):
        b.inputs["Sheen Weight"].default_value = .07; b.inputs["Sheen Roughness"].default_value = .5; b.inputs["Specular IOR Level"].default_value = .15
        b.inputs["Sheen Tint"].default_value = {"tweed": (.55, .38, .25, 1), "strick": (.3, .45, .33, 1), "hemd": (.8, .7, .6, 1)}[name]
    if name == "haut":
        b.inputs["Subsurface Weight"].default_value = .08; b.inputs["Subsurface Radius"].default_value = (.01, .006, .005); b.inputs["Specular IOR Level"].default_value = .25
    if name == "haar": b.inputs["Roughness"].default_value = .42; b.inputs["Specular IOR Level"].default_value = .45
    if name == "kreide": b.inputs["Roughness"].default_value = .95; b.inputs["Specular IOR Level"].default_value = .1
    st = STAUB.get(name, 0)
    if st:       # Kreidestaub liegt auf allem, was nach oben zeigt
        ge = neu("ShaderNodeNewGeometry"); sp = neu("ShaderNodeSeparateXYZ"); tc = neu("ShaderNodeTexCoord")
        n1 = neu("ShaderNodeTexNoise"); n1.inputs["Scale"].default_value = 5; n1.inputs["Detail"].default_value = 9; n1.inputs["Roughness"].default_value = .68
        n2 = neu("ShaderNodeTexNoise"); n2.inputs["Scale"].default_value = 900; n2.inputs["Detail"].default_value = 2
        L.new(tc.outputs["Object"], n1.inputs["Vector"]); L.new(tc.outputs["Object"], n2.inputs["Vector"]); L.new(ge.outputs["Normal"], sp.inputs[0])
        r = neu("ShaderNodeMapRange"); r.inputs["From Min"].default_value = -.5; r.inputs["From Max"].default_value = 1.; L.new(sp.outputs["Z"], r.inputs["Value"])
        r1 = neu("ShaderNodeMapRange"); r1.inputs["From Min"].default_value = .48; r1.inputs["From Max"].default_value = .74; L.new(n1.outputs[0], r1.inputs["Value"])
        r2 = neu("ShaderNodeMapRange"); r2.inputs["From Min"].default_value = .42; r2.inputs["From Max"].default_value = .62; L.new(n2.outputs[0], r2.inputs["Value"])
        a = neu("ShaderNodeMath", operation="MULTIPLY"); L.new(r.outputs[0], a.inputs[0]); L.new(r1.outputs[0], a.inputs[1])
        a2 = neu("ShaderNodeMath", operation="MULTIPLY"); L.new(a.outputs[0], a2.inputs[0]); L.new(r2.outputs[0], a2.inputs[1])
        a3 = neu("ShaderNodeMath", operation="MULTIPLY", use_clamp=True); L.new(a2.outputs[0], a3.inputs[0]); a3.inputs[1].default_value = st * .95
        mx = neu("ShaderNodeMix", data_type="RGBA"); L.new(a3.outputs[0], mx.inputs["Factor"])
        if fa: L.new(fa, mx.inputs[6])
        else: mx.inputs[6].default_value = (*FARBE[name][0], 1)
        mx.inputs[7].default_value = (.56, .53, .48, 1); L.new(mx.outputs[2], b.inputs["Base Color"])
    return m


def netz(name, v, f, uv, mat, knochen=None):
    me = bpy.data.meshes.new(name); f = np.asarray(f)
    if f.shape[1] == 4:
        tri = f[:, 2] == f[:, 3]
    else: tri = np.ones(len(f), bool)
    tot = np.where(tri, 3, 4); keep = np.ones(f.shape, bool)
    if f.shape[1] == 4: keep[tri, 3] = False
    li = f[keep]; me.vertices.add(len(v)); me.vertices.foreach_set("co", np.asarray(v, np.float32).ravel())
    me.loops.add(len(li)); me.loops.foreach_set("vertex_index", li.astype(np.int32)); me.polygons.add(len(f))
    st = np.r_[0, np.cumsum(tot)[:-1]]; me.polygons.foreach_set("loop_start", st.astype(np.int32))
    u = me.uv_layers.new(name="UV"); u.data.foreach_set("uv", np.asarray(uv)[keep].astype(np.float32).ravel())
    me.update(calc_edges=True); me.validate(); me.shade_smooth()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    if mat: me.materials.append(mat)
    return o


def gruppen(o, teil):
    """Gewichte in Stufen zuweisen (schnell genug fuer grosse Netze)."""
    acc = {}
    for off, n, w in teil.w:
        for k, a in w.items(): acc.setdefault(k, np.zeros(teil.n, np.float32))[off:off + n] = np.asarray(a, np.float32).ravel()[:n]
    for k, a in acc.items():
        q = np.round(np.clip(a, 0, 1) * 200).astype(int)
        if q.max() == 0: continue
        g = o.vertex_groups.new(name=k); od = np.argsort(q, kind="stable"); qs = q[od]; gr = np.flatnonzero(np.diff(qs)) + 1
        for ix in np.split(od, gr):
            z = q[ix[0]]
            if z: g.add(ix.tolist(), z / 200, "REPLACE")


def skelett():
    a = bpy.data.armatures.new("RoanSkelett"); o = bpy.data.objects.new("Roan", a); bpy.context.scene.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o; bpy.ops.object.mode_set(mode="EDIT")
    for k, (h, t, p) in M.K.items():
        e = a.edit_bones.new(k); e.head, e.tail = h, t; e.use_connect = False
        if p: e.parent = a.edit_bones[p]
    bpy.ops.object.mode_set(mode="OBJECT"); a.display_type = "STICK"; return o


def bau(tex, fein=True):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    teile = M.alles(tex, fein); arm = skelett(); mats = {}; ob = {}
    for t in teile:
        if t.mat not in mats: mats[t.mat] = material(t.mat, tex)
        o = netz(t.name, np.concatenate(t.v), np.concatenate(t.f), np.concatenate(t.uv), mats[t.mat]); gruppen(o, t)
        o.parent = arm; md = o.modifiers.new("Skelett", "ARMATURE"); md.object = arm; ob[t.name] = o
    return arm, ob


if __name__ == "__main__":
    import time; t0 = time.time()
    bau(sys.argv[1], not (len(sys.argv) > 3 and sys.argv[3] == "grob")); bpy.ops.wm.save_as_mainfile(filepath=sys.argv[2], compress=False); print("fertig", time.time() - t0)
