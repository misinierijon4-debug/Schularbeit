"""Reduzierte Spielversion mit Skelett und Animationen.  python spielversion.py <texturen> <ziel.glb>"""
import sys, os, bpy, numpy as np
from PIL import Image
import bauen, posen, modell as M

TEX, ZIEL = sys.argv[1:3]; KL = os.path.join(os.path.dirname(os.path.abspath(ZIEL)), "_klein"); os.makedirs(KL, exist_ok=True)
GROSS = {"tweed": 1024, "gesicht": 1024, "haut": 512, "einband": 512}
import shutil
for f in os.listdir(TEX):
    if f.endswith('.npy'): shutil.copy(f'{TEX}/{f}', KL)
    n = f.split(".")[0]; 
    if f.startswith("_") or not f.endswith(".png") or n.rsplit("_", 1)[0] in ("boden", "putz", "spind", "regen", "tafel", "uhr", "heft", "schoko", "blatt"): continue
    z = f"{KL}/{f}"
    if os.path.exists(z) and os.path.getmtime(z) > os.path.getmtime(f"{TEX}/{f}"): continue
    im = Image.open(f"{TEX}/{f}"); g = next((v for k, v in GROSS.items() if n.startswith(k)), 512); g = g // 2 if n.endswith("glut") else g; im.resize((g, round(g * im.height / im.width)), Image.LANCZOS).save(z)
bauen.STAUB = {}
# Hoechstzahl Dreiecke je Teil (Roblox: hoechstens 20 000 je MeshPart)
ZIELE = {"Jacke": 9000, "Aermel": 8000, "Hose": 7000, "Weste": 3500, "Hemd": 2600, "Haende": 12000, "Kreidefinger": 2400, "Haare": 15000, "Tafelrahmen": 5000, "Tafelrueckseite": 1200, "Beschlaege": 4500, "Nieten": 1500, "Schuhe": 4500, "Sohlen": 2200, "Schnuersenkel": 2600, "Oesen": 900, "Schuhnaht": 1200, "Guertel": 1600, "Schnalle": 1400, "Schulglocke": 2600, "Guertelnaht": 1200, "Hals": 500, "Flicken": 900, "Flickennaht": 900, "Manschetten": 1800, "Manschettenknoepfe": 300, "Aermelknoepfe": 600, "Jackenknoepfe": 500, "Fransen": 1800, "Krawatte": 1000, "Krawatte_ruhig": 700, "Krawatte_jagd": 1200, "Klassenbuch": 1800, "Klassenbuch_Deckel": 200, "Klassenbuch_Seiten": 900, "Lesebaendchen": 200}
arm, ob = bauen.bau(KL, False); ges = 0
for n, o in ob.items():
    z = 11000 if n.startswith("Gesicht_") else ZIELE[n]; t = sum(len(p.vertices) - 2 for p in o.data.polygons)
    if t > z:
        md = o.modifiers.new("weniger", "DECIMATE"); md.ratio = z / t; bpy.context.view_layer.objects.active = o
        while o.modifiers[0].name != "weniger": bpy.ops.object.modifier_move_up(modifier="weniger")
        bpy.ops.object.modifier_apply(modifier="weniger")
    e = sum(len(p.vertices) - 2 for p in o.data.polygons); ges += e; print(f"{n:22s}{t:8d} ->{e:7d}")
print("Dreiecke gesamt (mit vier Gesichtern):", ges)
posen.vorbereiten(arm, ob); FPS = 24; bpy.context.scene.render.fps = FPS; arm.animation_data_create()
for n, (f, d) in posen.ANIM.items():
    ak = bpy.data.actions.new(n); ak.use_fake_user = True; arm.animation_data.action = ak; N = max(12, int(round(d * FPS / (1 if d < 1.5 else 2)))); st = d * FPS / N
    for b in arm.pose.bones: b.rotation_mode = "QUATERNION"
    for k in range(N + 1): f(arm, (k / N) if n == "Fangen" else (k / N) % 1.).setzen(1 + k * st)
    tr = arm.animation_data.nla_tracks.new(); tr.name = n; s = tr.strips.new(n, 1, ak); s.name = n
    if arm.animation_data.action_slot and hasattr(s, "action_slot"): s.action_slot = arm.animation_data.action_slot
    arm.animation_data.action = None; print("Animation", n, N + 1, "Bilder")
bpy.ops.export_scene.gltf(filepath=ZIEL, export_format="GLB", export_image_format="JPEG", export_image_quality=86, export_animation_mode="NLA_TRACKS", export_force_sampling=False, export_yup=True, export_skins=True, export_all_influences=False, export_def_bones=False, export_apply=False)
bpy.ops.wm.save_as_mainfile(filepath=ZIEL.replace(".glb", ".blend")); print("GLB", os.path.getsize(ZIEL) / 1e6, "MB")
