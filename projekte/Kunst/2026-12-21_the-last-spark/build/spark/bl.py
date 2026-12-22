"""bl.py - Blender-Anbindung: Szene, Objekte, Animations-Baking, Render-Einstellungen."""
import math
import bpy
import numpy as np
from mathutils import Matrix


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    import addon_utils
    addon_utils.enable("cycles")
    s = bpy.context.scene; s.render.engine = "CYCLES"; s.cycles.device = "CPU"
    return s


def obj(name, me, M=None, coll=None):
    o = bpy.data.objects.new(name, me); (coll or bpy.context.scene.collection).objects.link(o)
    o.rotation_mode = "QUATERNION"
    if M is not None: set_m(o, M)
    return o


def set_m(o, M):
    o.matrix_world = Matrix(np.asarray(M).tolist())


def decompose(Ms):
    """(F,4,4) -> loc, quat (kontinuierlich), scale."""
    Ms = np.asarray(Ms, float); loc = Ms[:, :3, 3]; A = Ms[:, :3, :3]
    sc = np.linalg.norm(A, axis=1); Q = np.zeros((len(Ms), 4))
    for i in range(len(Ms)):
        q = Matrix((A[i] / np.maximum(sc[i], 1e-9)).tolist()).to_quaternion(); q = np.array(q)
        if i and np.dot(q, Q[i - 1]) < 0: q = -q
        Q[i] = q
    return loc, Q, sc


def bake(o, Ms, f0=0):
    """Schreibt pro Frame Lage-Keyframes (linear), damit Cycles korrekte Bewegungsunschaerfe rechnet."""
    loc, Q, sc = decompose(Ms); n = len(Ms); fr = np.arange(f0, f0 + n, dtype=np.float32)
    if n > 1 and np.allclose(Ms, Ms[0], atol=1e-7): set_m(o, Ms[0]); return False
    if o.animation_data is None: o.animation_data_create()
    act = o.animation_data.action or bpy.data.actions.new(o.name); o.animation_data.action = act
    for path, arr in (("location", loc), ("rotation_quaternion", Q), ("scale", sc)):
        for k in range(arr.shape[1]):
            if np.ptp(arr[:, k]) < 1e-7:
                getattr(o, path)[k] = float(arr[0, k]); continue
            curve(act, o, path, k, fr, arr[:, k])
    return True


def curve(act, o, path, k, fr, val):
    fc = act.fcurve_ensure_for_datablock(o, path, index=k); kp = fc.keyframe_points
    kp.clear() if len(kp) else None
    kp.add(len(fr)); co = np.empty(2 * len(fr), np.float32); co[0::2] = fr; co[1::2] = val
    kp.foreach_set("co", co); kp.foreach_set("interpolation", np.ones(len(fr), np.int32)); fc.update()


def bake_prop(idb, path, vals, f0=0, k=-1):
    if idb.animation_data is None: idb.animation_data_create()
    act = idb.animation_data.action or bpy.data.actions.new(idb.name); idb.animation_data.action = act
    fr = np.arange(f0, f0 + len(vals), dtype=np.float32)
    fc = act.fcurve_ensure_for_datablock(idb, path) if k < 0 else act.fcurve_ensure_for_datablock(idb, path, index=k)
    kp = fc.keyframe_points; kp.add(len(fr)); co = np.empty(2 * len(fr), np.float32); co[0::2] = fr; co[1::2] = np.asarray(vals, np.float32)
    kp.foreach_set("co", co); kp.foreach_set("interpolation", np.ones(len(fr), np.int32)); fc.update()


def camera(name="cam"):
    c = bpy.data.cameras.new(name); o = bpy.data.objects.new(name, c); bpy.context.scene.collection.objects.link(o)
    o.rotation_mode = "QUATERNION"; c.clip_start = .005; c.clip_end = 5000; return o


def look(eye, tgt, roll=0.0, up=(0, 0, 1)):
    from .kit import R, norm
    f = norm(np.asarray(tgt, float) - np.asarray(eye, float)); r = norm(np.cross(f, up)); u = np.cross(r, f)
    m = np.eye(4); m[:3, 0], m[:3, 1], m[:3, 2], m[:3, 3] = r, u, -f, eye
    return m @ R("z", roll)


def light(name, kind, energy, col, M=None, size=.1, **kw):
    l = bpy.data.lights.new(name, kind); l.energy = energy; l.color = col
    if kind in ("POINT", "SPOT"): l.shadow_soft_size = size
    if kind == "AREA": l.size = size
    if kind == "SUN": l.angle = size
    for k, v in kw.items(): setattr(l, k, v)
    o = bpy.data.objects.new(name, l); bpy.context.scene.collection.objects.link(o); o.rotation_mode = "QUATERNION"
    if M is not None: set_m(o, M)
    return o


def render_setup(s, w=1920, h=1080, spp=16, denoise=True, bounces=4, exr=False, mblur=True):
    r, c = s.render, s.cycles
    r.resolution_x, r.resolution_y, r.resolution_percentage = w, h, 100; r.fps = 24
    c.samples = spp; c.use_adaptive_sampling = False; c.use_denoising = denoise
    c.max_bounces = max(bounces, 8); c.diffuse_bounces = 2; c.glossy_bounces = 3; c.transmission_bounces = 8; c.transparent_max_bounces = 12
    c.volume_bounces = 0; c.caustics_reflective = False; c.caustics_refractive = False; c.blur_glossy = 1.0
    c.sample_clamp_indirect = 4.0; c.sample_clamp_direct = 0; c.use_light_tree = True
    r.use_persistent_data = True; r.use_motion_blur = mblur; r.motion_blur_shutter = .26
    if denoise: c.denoiser = "OPENIMAGEDENOISE"; c.denoising_input_passes = "RGB_ALBEDO_NORMAL"; c.denoising_prefilter = "ACCURATE"
    s.view_settings.view_transform = "AgX"; s.view_settings.look = "AgX - Medium High Contrast"
    r.film_transparent = False


def shot(s, path, frame=None):
    if frame is not None: s.frame_set(frame)
    s.render.filepath = path; s.render.image_settings.file_format = "PNG" if path.endswith("png") else "JPEG"
    bpy.ops.render.render(write_still=True)


def exr_output(s, mist=(0.0, 90.0), beauty=True):
    """Multilayer-EXR (halb) mit Combined + Mist (gemittelte, kantenglatte Tiefe)."""
    i = s.render.image_settings
    if hasattr(i, "media_type"): i.media_type = "MULTI_LAYER_IMAGE"
    i.file_format = "OPEN_EXR_MULTILAYER"; i.color_depth = "16"; i.exr_codec = "DWAA"
    vl = s.view_layers[0]; vl.use_pass_mist = True; vl.use_pass_combined = True
    m = s.world.mist_settings; m.start, m.depth, m.falloff = mist[0], mist[1], "LINEAR"


def render_exr(s, path):
    s.render.filepath = path; bpy.ops.render.render(write_still=True)


def volume_mode(s, density=.012, albedo=(.93, .97, 1.0), g=.35, size=(90, 90, 80), centre=(0, 0, 0), spp=24, res=(480, 270), mesh=None):
    """Alle Oberflaechen schwarz, homogenes Medium: liefert nur gestreutes Licht mit echten Schatten."""
    from .kit import T, S
    k = bpy.data.materials.new("black"); nt = k.node_tree; nt.nodes.clear(); o = nt.nodes.new("ShaderNodeOutputMaterial"); d = nt.nodes.new("ShaderNodeBsdfDiffuse"); d.inputs[0].default_value = (0, 0, 0, 1); nt.links.new(d.outputs[0], o.inputs[0])
    for me in bpy.data.meshes:
        for i in range(len(me.materials)): me.materials[i] = k
    v = bpy.data.materials.new("fog"); nt = v.node_tree; nt.nodes.clear(); o = nt.nodes.new("ShaderNodeOutputMaterial"); sc = nt.nodes.new("ShaderNodeVolumeScatter"); sc.inputs["Color"].default_value = (*albedo, 1); sc.inputs["Density"].default_value = density; sc.inputs["Anisotropy"].default_value = g; nt.links.new(sc.outputs[0], o.inputs["Volume"])
    me = bpy.data.meshes.new("fogbox"); c = [(x, y, z) for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)]; me.from_pydata(c, [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]); me.materials.append(v)
    if mesh: mesh.materials.clear(); mesh.materials.append(v); b = obj("fogbox", mesh)
    else: b = obj("fogbox", me, T(*centre) @ S(*size))
    c = s.cycles; c.samples = spp; c.max_bounces = 0; c.diffuse_bounces = c.glossy_bounces = c.transmission_bounces = 0; c.volume_bounces = 0; c.transparent_max_bounces = 4
    c.use_denoising = True; c.denoising_input_passes = "RGB"; s.render.resolution_x, s.render.resolution_y = res; s.render.use_motion_blur = False
    s.world.node_tree.nodes["Background"].inputs[1].default_value = 0
    return b, sc
