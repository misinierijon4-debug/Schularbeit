"""Schnelle Studio-Ansichten.  python studio.py <blend> <ausgabe.png> <pose> <gesicht> <ansicht> [spp] [breite]"""
import sys, bpy, numpy as np
from mathutils import Vector
import posen

def laden(blend):
    bpy.ops.wm.open_mainfile(filepath=blend); arm = bpy.data.objects["Roan"]; ob = {o.name: o for o in bpy.data.objects if o.type == "MESH" and o.parent == arm}; posen.vorbereiten(arm, ob); return arm, ob

def flaeche(ort, ziel, groesse, staerke, farbe=(1, 1, 1), name="Licht", form=None):
    l = bpy.data.lights.new(name, "AREA"); l.energy = staerke; l.size = groesse; l.color = farbe
    if form: l.shape = "RECTANGLE"; l.size_y = form
    o = bpy.data.objects.new(name, l); o.location = ort; o.rotation_euler = (Vector(ziel) - Vector(ort)).to_track_quat("-Z", "Y").to_euler(); bpy.context.scene.collection.objects.link(o); return o

def kamera(ort, ziel, mm, roll=0., blende=None, fokus=None):
    c = bpy.data.cameras.new("Kamera"); c.lens = mm; o = bpy.data.objects.new("Kamera", c); o.location = ort
    from mathutils import Matrix
    q = (Vector(ziel) - Vector(ort)).to_track_quat("-Z", "Y"); o.rotation_euler = (q.to_matrix() @ Matrix.Rotation(np.radians(roll), 3, "Z")).to_euler(); bpy.context.scene.collection.objects.link(o); bpy.context.scene.camera = o
    if blende: c.dof.use_dof = True; c.dof.aperture_fstop = blende; c.dof.focus_distance = (Vector(fokus or ziel) - Vector(ort)).length
    return o

def render(aus, b, h, spp, belichtung=0., look="AgX - High Contrast"):
    s = bpy.context.scene; s.render.engine = "CYCLES"; s.cycles.device = "CPU"; s.cycles.samples = spp; s.cycles.use_adaptive_sampling = True; s.cycles.adaptive_threshold = .02
    s.cycles.use_denoising = True; s.cycles.denoiser = "OPENIMAGEDENOISE"; s.cycles.max_bounces = 6; s.cycles.sample_clamp_indirect = 6; s.cycles.caustics_reflective = s.cycles.caustics_refractive = False
    s.render.resolution_x, s.render.resolution_y = b, h; s.view_settings.view_transform = "AgX"; s.view_settings.look = look; s.view_settings.exposure = belichtung; s.render.filepath = aus; s.render.image_settings.file_format = "PNG"; bpy.ops.render.render(write_still=True)

def welt(farbe, st):
    w = bpy.data.worlds.new("Welt"); bpy.context.scene.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (*farbe, 1); w.node_tree.nodes["Background"].inputs[1].default_value = st

ANS = {"vorn": ((0, -9, 1.95), (0, 0, 1.84), 78), "seite": ((9, 0, 1.95), (0, -.05, 1.84), 78), "hinten": ((0, 9, 1.95), (0, 0, 1.84), 78), "drei": ((-5.6, -7.0, 2.1), (0, 0, 1.84), 78), "links": ((5.6, -7.0, 2.1), (0, 0, 1.84), 78),
       "kopf": ((-.55, -2.9, 3.05), (0, -.25, 3.16), 85), "portrait": ((-.58, -2.9, 3.05), (-.03, -.25, 3.14), 73), "brust": ((-.35, -2.9, 2.45), (0.02, 0, 2.40), 75), "hand": ((-1.0, -1.9, 1.35), (-.36, -.24, 1.16), 75), "buch": ((.9, -2.4, 2.1), (.42, -.1, 2.02), 75), "schuh": ((-1.1, -1.7, .75), (0, -.08, .14), 62), "guertel": ((-.3, -1.8, 1.95), (-.03, 0, 1.93), 75), "jagd": ((-.10, -3.6, .62), (.02, -.35, 1.42), 26), "jseite": ((8, -4, 1.9), (0, -.3, 1.5), 75), "tisch": ((-.15, -2.95, 1.75), (.02, -.55, 1.95), 32), "kragen": ((-.10, -1.5, 2.35), (0, -.2, 2.72), 60), "oben": ((-1.2, -2.3, 4.1), (-.03, -.28, 3.5), 85)}
if __name__ == "__main__":
    bl, aus, pose, ges, an = sys.argv[1:6]; spp = int(sys.argv[6]) if len(sys.argv) > 6 else 32; b = int(sys.argv[7]) if len(sys.argv) > 7 else 700
    arm, ob = laden(bl); getattr(posen, pose)(arm); posen.gesicht(ob, ges, pose == "jagd"); welt((.30, .36, .42), .35)
    flaeche((-2.5, -4, 5), (0, 0, 2.2), 2, 420, (1, .93, .84)); flaeche((4, -2.5, 3), (0, 0, 2), 2.5, 130, (.7, .85, 1)); flaeche((1.5, 4, 4.5), (0, 0, 2.4), 1.5, 420, (.75, .87, 1)); flaeche((-3.5, 2.5, 2), (0, 0, 1.5), 1.5, 160, (1, .8, .6))
    for a in an.split(","):
        o, z, mm = ANS[a]; kamera(o, z, mm); gross = a in ("jagd", "tisch", "vorn", "seite", "hinten", "drei", "links"); render(aus.replace("%", a), b, int(b * 1.5) if gross else b, spp)
