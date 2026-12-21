"""Making-of-Bild: Endbild, Geometrie und Drahtgitter derselben Einstellung (S3), dazu Bewegungsstudie der ganzen Plansequenz.
python makingof.py <bildnummer_in_s3> <endbild.png> <ziel.jpg> [draft]"""
import sys, os, math; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, cv2, bpy, subprocess
from PIL import Image, ImageDraw, ImageFont
from spark import bl, apply, shots, robot, final
from spark.kit import *
from spark.layout import *
F, FIN, OUT = int(sys.argv[1]), sys.argv[2], sys.argv[3]; Q = .5 if "draft" in sys.argv else 1.0
TMP = os.path.join(os.environ.get("TMPDIR", "/tmp"), "makingof"); os.makedirs(TMP, exist_ok=True)
sh = shots.s3(); A = apply.Applier(); A.load(sh); A.set(F); S = A.S; s = S.s; n_poly = sum(len(o.data.polygons) for o in s.objects if o.type == "MESH" and not o.hide_render)

def wire_mat(name, col, base, w=1.0, fade=26.0):
    m = bpy.data.materials.new(name); nt = m.node_tree; N = nt.nodes; N.clear(); lk = nt.links.new
    o = N.new("ShaderNodeOutputMaterial"); e = N.new("ShaderNodeEmission"); wi = N.new("ShaderNodeWireframe"); wi.use_pixel_size = True; wi.inputs[0].default_value = w; lw = N.new("ShaderNodeLayerWeight"); lw.inputs[0].default_value = .35
    cam = N.new("ShaderNodeCameraData"); f = N.new("ShaderNodeMath"); f.operation = "DIVIDE"; f.inputs[1].default_value = -fade; lk(cam.outputs["View Z Depth"], f.inputs[0]); ex = N.new("ShaderNodeMath"); ex.operation = "EXPONENT"; lk(f.outputs[0], ex.inputs[0])
    a = N.new("ShaderNodeMix"); a.data_type = "RGBA"; a.inputs["A"].default_value = (*[c * 1.0 for c in base], 1); a.inputs["B"].default_value = (*[c * .12 for c in base], 1); lk(lw.outputs["Facing"], a.inputs["Factor"])
    b = N.new("ShaderNodeMix"); b.data_type = "RGBA"; lk(wi.outputs[0], b.inputs["Factor"]); lk(a.outputs["Result"], b.inputs["A"]); b.inputs["B"].default_value = (*col, 1); lk(b.outputs["Result"], e.inputs[0]); lk(ex.outputs[0], e.inputs[1]); lk(e.outputs[0], o.inputs[0]); return m

def clay_mat():
    m = bpy.data.materials.new("ton"); nt = m.node_tree; N = nt.nodes; N.clear(); o = N.new("ShaderNodeOutputMaterial"); d = N.new("ShaderNodeBsdfDiffuse"); d.inputs[0].default_value = (.55, .55, .55, 1); nt.links.new(d.outputs[0], o.inputs[0]); return m

def shot(path, w, h, spp, dn=False): bl.render_setup(s, int(w * Q), int(h * Q), spp, denoise=dn, mblur=False); s.render.image_settings.media_type = "IMAGE"; s.cycles.max_bounces = 2; bl.shot(s, path); return cv2.imread(path)
keep = {me.name: list(me.materials) for me in bpy.data.meshes}
def assign(fn):
    for ob in s.objects:
        if ob.type == "MESH":
            m = fn(ob.name)
            for k in range(max(1, len(ob.material_slots))):
                if len(ob.material_slots): ob.material_slots[k].link = "OBJECT"; ob.material_slots[k].material = m
S.cam.data.dof.use_dof = False; s.view_settings.look = "AgX - Medium High Contrast"
# 1 Geometrie: graues Material, Licht der Szene
g = clay_mat(); em = {k: bpy.data.materials.get(k) for k in ("plasma",)}
plas = S.o["plasma"].data.materials[0]; assign(lambda n: g); S.o["plasma"].material_slots[0].material = plas; S.o["orb"].hide_render = True; s.view_settings.exposure = -1.5
clay = shot(f"{TMP}/ton.png", 2560, 1440, 24 if Q == 1 else 8, True); S.o["orb"].hide_render = False
# 2 Drahtgitter: Farbe nach Aufgabe (Figur, Kugel, bewegte Mechanik, feste Welt)
W = dict(ohm=wire_mat("w_ohm", (1.0, .45, .10), (.10, .040, .008), .62), orb=wire_mat("w_orb", (1.0, .80, .25), (.30, .17, .03)), mech=wire_mat("w_mech", (.18, .95, 1.0), (.006, .05, .06)), fest=wire_mat("w_fest", (.20, .36, .62), (.005, .009, .018)))
mv = {o.name for o, M in A.obs if np.abs(np.asarray(M)[1:] - np.asarray(M)[:-1]).max() > 1e-4}
kind = lambda n: "ohm" if n.startswith("ohm") else "orb" if n.startswith(("orb", "plasma")) else "mech" if n in mv or n in ("fxc", "fxs") else "fest"
assign(lambda n: W[kind(n)]); s.view_settings.exposure = 0.0; s.world.node_tree.nodes["Background"].inputs[1].default_value = 0; s.view_settings.view_transform = "Standard"; s.view_settings.look = "None"
S.o["skyglow"].hide_render = True; wire = shot(f"{TMP}/draht.png", 2560, 1440, 24 if Q == 1 else 6)
# 3 OHM allein, nah
j = F + 1; hd = robot.solve(sh.robot[j]); p = hd["torso"][:3, 3] + np.array([0, 0, .06]); others = [o for o in s.objects if o.type == "MESH" and not o.name.startswith("ohm")]; vis = {o.name: o.hide_render for o in others}
C0 = np.asarray(sh.cam[j]); L0 = S.cam.data.lens; dv = norm(C0[:3, 3] - p); dv = norm(dv * (1, 1, .5) + np.array([.30, 0, .12]))
for o in others: o.hide_render = True
bl.set_m(S.cam, bl.look(p + dv * 4.5, p + (0, 0, .03))); S.cam.data.lens = 92; ohm = shot(f"{TMP}/ohm.png", 1280, 720, 24 if Q == 1 else 6)
for o in others: o.hide_render = vis[o.name]
# 4 Uebersicht: Bewegungsstudie mit OHM und Kugel im Abstand von 0,75 s, Bahnen von Kugel, OHM und Kamera
for i in range(2, 256, 18):
    if abs(i - F) < 5: continue
    for k, M in robot.solve(sh.robot[i + 1]).items(): o = bl.obj(f"ohm_g{i}_{k}", S.rm[robot.mesh_of(k)], M); [setattr(q, "link", "OBJECT") or setattr(q, "material", W["ohm"]) for q in o.material_slots]
    o = bl.obj(f"orb_g{i}", S.o["orb"].data, T(*sh.orb[i + 1]) @ sh.orbr[i + 1]); [setattr(q, "link", "OBJECT") or setattr(q, "material", W["orb"]) for q in o.material_slots]
for o in s.objects:
    if o.name.startswith(("bg", "iris", "rib", "sib", "fore", "flora", "skyglow")): o.hide_render = True
E_ = np.array([-13.2, 25.0, 6.2]); C = bl.look(E_, (-13.2, 0, .15)); bl.set_m(S.cam, C); S.cam.data.lens = 34; S.cam.data.clip_end = 60
for m in W.values(): [setattr(n.inputs[1], "default_value", -160.0) for n in m.node_tree.nodes if n.type == "MATH" and n.operation == "DIVIDE"]
wo, ho = 3840, 720; over = shot(f"{TMP}/ueber.png", wo, ho, 24 if Q == 1 else 6)
def proj(P): q = (np.linalg.inv(C) @ np.c_[P, np.ones(len(P))].T).T; k = 34 / 36 * wo * Q; return np.stack([wo * Q / 2 + q[:, 0] / -q[:, 2] * k, ho * Q / 2 - q[:, 1] / -q[:, 2] * k], 1)
def line(im, P, c, w):
    q = np.round(proj(P) * 16).astype(np.int32); cv2.polylines(im, [q.reshape(-1, 1, 2)], False, c, max(1, int(w * Q)), cv2.LINE_AA, 4)
line(over, sh.orb[1:-1], (90, 210, 255), 3); line(over, np.array([r["pos"] for r in sh.robot[1:-1]]) + (0, 0, .1), (40, 130, 255), 3); camP = np.asarray(sh.cam)[1:-1, :3, 3]; line(over, camP, (230, 230, 120), 2)
for i in range(0, 257, 24):
    M = np.asarray(sh.cam[i + 1]); hw = 18 / float(sh.lens[i + 1]) * .5; Z = [(M @ np.array([a * hw, b * hw * .5625, -.5, 1]))[:3] for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; c = M[:3, 3]
    for a in range(4): line(over, np.array([c, Z[a], Z[(a + 1) % 4]]), (200, 200, 110), 1)
# 5 Montage
sc = lambda v: int(round(v * Q)); fin = cv2.resize(cv2.imread(FIN), (sc(2560), sc(1440)), interpolation=cv2.INTER_CUBIC); X, Y = np.meshgrid(np.arange(sc(2560)), np.arange(sc(1440))); sl = X + (Y - sc(720)) * .16; big = fin.copy(); a, b = sc(2560 * .38), sc(2560 * .635); big[sl > a] = clay[sl > a]; big[sl > b] = wire[sl > b]
for v in (a, b): big[np.abs(sl - v) < 1.6 * max(Q, .6)] = (235, 235, 235)
gear = wire[sc(0):sc(1440)]; can = np.zeros((sc(2160), sc(3840), 3), np.uint8); can[:sc(1440), :sc(2560)] = big; can[:sc(720), sc(2560):] = ohm
z = cv2.resize(wire, (sc(1280), sc(720)), interpolation=cv2.INTER_AREA); can[sc(720):sc(1440), sc(2560):] = z; can[sc(1440):] = over
for x0, y0, x1, y1 in ((2560, 0, 2560, 1440), (2560, 720, 3840, 720), (0, 1440, 3840, 1440)): cv2.line(can, (sc(x0), sc(y0)), (sc(x1), sc(y1)), (18, 14, 10), sc(8))
im = Image.fromarray(can[..., ::-1]); d = ImageDraw.Draw(im, "RGBA")
def font(sz, st="Medium"): o = subprocess.run(["fc-match", "-f", "%{file}|%{index}", f"Inter:style={st}"], capture_output=True, text=True).stdout.split("|"); return ImageFont.truetype(o[0], sc(sz), index=int(o[1]) & 0xffff)
def lab(x, y, t, sub=None):
    f, f2 = font(34), font(25, "Regular"); w = max(d.textlength(t, font=f), d.textlength(sub, font=f2) if sub else 0); d.rounded_rectangle((sc(x) - sc(16), sc(y) - sc(12), sc(x) + w + sc(16), sc(y) + sc(86 if sub else 50)), sc(10), fill=(8, 11, 16, 205)); d.text((sc(x), sc(y)), t, font=f, fill=(245, 240, 230)); sub and d.text((sc(x), sc(y + 44)), sub, font=f2, fill=(190, 196, 205))
de = lambda v: f"{v:,}".replace(",", ".")
lab(40, 1330, "Endbild", f"S3, Bild {F}, 1920 × 1080"); lab(960, 1330, "Geometrie", "ein graues Material, Licht der Szene"); lab(1650, 1330, "Drahtgitter", f"{de(n_poly)} Polygone in der Szene")
lab(2600, 40, "OHM", f"{len(hd)} einzeln bewegte Teile"); lab(2600, 760, "Drahtgitter, ganzes Bild", "orange: Figur · gelb: Kugel · türkis: bewegte Mechanik · blau: feste Welt")
lab(40, 1480, "Plansequenz S3 als Bewegungsstudie: 10,7 s ohne Schnitt", "OHM und Kugel alle 0,75 s · Linien: Kugel (gelb), OHM (orange), Kamera (hell, mit Bildausschnitt je Sekunde)")
im.save(OUT, quality=93, subsampling=0); print("Polygone", n_poly, "Teile", len(hd), OUT)
