"""titan.py - Aussenwelt: Der Titan ist dasselbe Robotermodell wie OHM im Massstab 170:1, seine Brust umschliesst die Innenwelt.
Dazu Bewuchs (Wald, Ranken, uralter Baum auf dem Kopf), Vogelschwarm und weitere Titanen im Dunst."""
import math
import bpy
import numpy as np
from . import bl, mats, robot, world, look
from .kit import *
from .layout import *
from .mats import new, img

XF = S(SCALE) @ T(0, 0, 0)
rs = np.random.RandomState(77)


# ==================================================================== Materialien
def skin(name, tex, tint=(1, 1, 1), sat=.8, val=1.0, metal=.1, rough=(.35, 1.0), rust=.6, moss=.6, plates=(14, 26), veins=True, detail=9.0, macro=1.7):
    m, n = new(name); co = n("TexCoord").outputs["Object"]; wp = n("NewGeometry").outputs["Position"]; P = {"projection": "BOX", "projection_blend": .3}
    sc = lambda v, s: n("VectorMath", {"operation": "SCALE"}, i0=v, Scale=s).outputs[0]
    d = n("TexImage", {**P, "image": img(tex, "diff")}, Vector=sc(co, detail)).outputs[0]; big = n("TexImage", {**P, "image": img(tex, "diff")}, Vector=sc(co, macro)).outputs[0]
    lum = n("RGBToBW", Color=d).outputs[0]; col = n.mix(.55, d, big); col = n("HueSaturation", Saturation=sat, Value=val, Color=col).outputs[0]; col = n.mix(1.0, col, tint, "MULTIPLY")
    xyz = n("SeparateXYZ", i0=co); u = n.math("MULTIPLY", n.math("ARCTAN2", xyz.outputs[1], xyz.outputs[0]), plates[0] / 6.2832); v = n.math("MULTIPLY", xyz.outputs[2], plates[1]); uv = n("CombineXYZ", X=u, Y=v, Z=0.0).outputs[0]
    br = n("TexBrick", {"offset": .5}, Vector=uv, Scale=1.0, Mortar_Size=.018, Mortar_Smooth=.1, Brick_Width=1.0, Row_Height=1.0, Color1=(0, 0, 0), Color2=(1, 1, 1), Mortar=(.5, .5, .5)); mort = br.outputs[1]; tone = n("RGBToBW", Color=br.outputs[0]).outputs[0]
    col = n.mix(1.0, col, n("CombineColor", i0=n.ramp(tone, 0, 1, .72, 1.12, False), i1=n.ramp(tone, 0, 1, .74, 1.10, False), i2=n.ramp(tone, 0, 1, .78, 1.08, False)).outputs[0], "MULTIPLY")
    st = n("TexNoise", Vector=n("VectorMath", {"operation": "MULTIPLY"}, i0=co, i1=(46, 46, 3.2)).outputs[0], Scale=1.0, Detail=4.0, Roughness=.6).outputs[0]; bn = n("TexNoise", Vector=sc(co, 5.5), Scale=1.0, Detail=4.0, Roughness=.62).outputs[0]
    k = n.math("MULTIPLY", n.ramp(n.math("ADD", n.math("MULTIPLY", st, .55), n.math("MULTIPLY", bn, .55)), .50, .72), rust); col = n.mix(k, col, n.mix(st, (.15, .052, .02), (.30, .12, .045)))
    col = n.mix(n.math("MULTIPLY", mort, .8), col, (.018, .015, .013)); r = n.mixf(k, n.ramp(lum, .1, .7, rough[0], rough[1], False), .92); mt = n.mixf(k, metal, .1)
    nz = n("SeparateXYZ", i0=n("NewGeometry").outputs["Normal"]).outputs[2]; wn = n("TexNoise", Vector=wp, Scale=.045, Detail=5.0, Roughness=.68).outputs[0]
    k2 = n.math("MULTIPLY", n.ramp(nz, .02, .62), n.ramp(n.math("ADD", wn, n.math("MULTIPLY", nz, .16)), .70 - .32 * moss, .78 - .32 * moss)); md = n("TexImage", {**P, "image": img("mossy_rock", "diff")}, Vector=sc(wp, .085)).outputs[0]
    col = n.mix(k2, col, n.mix(1.0, md, (.62, .82, .36), "MULTIPLY")); r = n.mixf(k2, r, 1.0); mt = n.mixf(k2, mt, 0.0)
    h = n.math("SUBTRACT", n.math("ADD", n.math("MULTIPLY", lum, .35), n.math("MULTIPLY", k2, .8)), n.math("MULTIPLY", mort, .9)); b = n("Bump", Strength=.7, Distance=.9, Height=h)
    p = n("BsdfPrincipled", Base_Color=col, Metallic=mt, Roughness=r, Specular_IOR_Level=.4); n.set(p, "Normal", b); out = p
    if veins:                                            # Energieadern in ausgewaehlten Plattenfugen
        b2 = n("TexBrick", {"offset": .5}, Vector=uv, Scale=.5, Mortar_Size=.011, Mortar_Smooth=.0, Brick_Width=1.0, Row_Height=1.0).outputs[1]; ms = n("TexNoise", Vector=sc(co, 7.0), Scale=1.0, Detail=1.0).outputs[0]
        msk = n.math("MULTIPLY", b2, n.ramp(ms, .47, .53)); dist = n("VectorMath", {"operation": "LENGTH"}, i0=wp).outputs["Value"]; x = n.math("SUBTRACT", n.glob("front", -10.0), dist)
        on = n.math("MULTIPLY", n.ramp(x, 0, 6.0), n.math("ADD", n.ramp(x, 4, 60, 2.2, 0.0), 1.0)); e = n("Emission", Color=(1.0, .40, .08), Strength=n.math("MULTIPLY", n.math("MULTIPLY", msk, on), 4.0)); out = n("AddShader", i0=p, i1=e); m.cycles.emission_sampling = "NONE"
    n.set(n.out, "Surface", out); return m


def glow_t(name, col, strength, soft=14.0):
    m, n = new(name); d = n("VectorMath", {"operation": "LENGTH"}, i0=n("NewGeometry").outputs["Position"]).outputs["Value"]; x = n.math("SUBTRACT", n.glob("front", -10.0), d)
    n.set(n.out, "Surface", n("Emission", Color=col, Strength=n.math("ADD", n.math("MULTIPLY", n.ramp(x, 0, soft), strength), .004))); m.cycles.emission_sampling = "NONE"; return m


def library(L):
    L["t_enamel"] = skin("t_enamel", "rusty_metal_02", (1.0, .97, .90), .75, 1.05, .05, moss=.66); L["t_enamel2"] = skin("t_enamel2", "rusty_metal_04", (.36, .62, .60), .7, 1.2, .05, moss=.62)
    L["t_copper"] = skin("t_copper", "metal_plate_02", (.42, .78, .68), .6, 1.2, .35, rust=.35, moss=.45, plates=(9, 30)); L["t_brass"] = skin("t_brass", "metal_plate_02", (.95, .70, .38), .5, 1.7, .7, rust=.4, moss=.4, plates=(18, 40))
    L["t_steel"] = skin("t_steel", "rusty_metal_05", (.75, .80, .84), .5, .8, .6, rust=.4, moss=.4, veins=False); L["t_dark"] = skin("t_dark", "rusty_metal_05", (.5, .54, .58), .4, .5, .4, rust=.4, moss=.35, plates=(16, 40))
    L["t_chrome"] = skin("t_chrome", "metal_plate_02", (.8, .8, .82), .3, 1.6, .9, (.2, .6), rust=.35, moss=.3, veins=False); L["t_eye"] = glow_t("t_eye", (1.0, .50, .15), 5.0); L["t_heart"] = glow_t("t_heart", (1.0, .48, .13), 6.0)
    L["t_leafA"] = mats.leaf("t_leafA", (.030, .085, .018), (.085, .16, .030), (.20, .34, .05)); L["t_leafB"] = mats.leaf("t_leafB", (.055, .10, .018), (.16, .19, .035), (.34, .38, .06)); L["t_blossom"] = mats.leaf("t_blossom", (.80, .40, .34), (.95, .68, .56), (1.0, .55, .42))
    L["t_bird"] = mats.simple("t_bird", (.05, .05, .055), 0, .7); return L


# ==================================================================== Pflanzen
def leaves(ms, P, size, mat, r, droop=0.0):
    """Viele kleine gefaltete Blattrauten (2 Dreiecke) um Punkte P."""
    n = len(P); d = r.normal(0, 1, (n, 3)); d[:, 2] -= droop; d /= np.linalg.norm(d, axis=1, keepdims=True); x = np.cross(d, r.normal(0, 1, (n, 3))); x /= np.linalg.norm(x, axis=1, keepdims=True); s = size * r.uniform(.6, 1.25, (n, 1)); nn = np.cross(d, x)
    V = np.stack([P - d * s * .5, P + x * s * .34 + nn * s * .12, P + d * s * .5, P - x * s * .34 + nn * s * .12], 1).reshape(-1, 3); i = 4 * np.arange(n)[:, None]; F_ = np.concatenate([i + [0, 1, 2], i + [0, 2, 3]]).tolist(); return ms.add(V, F_, mat)


def tree(seed, h=18.0, leaf="t_leafA", n_leaf=1600, spread=.62, size=.85, levels=3, lean=.12, crown=.42, bark="bark_t", gnarl=.16):
    """Verzweigter Baum; Blaetter sitzen in Polstern an den Astenden."""
    r = np.random.RandomState(seed); g = Mesh(); tips = []
    def grow(p, d, L, w, lv):
        k = 7 if lv == 0 else 5; P = [p.copy()]; q = d.copy()
        for i in range(k): q = norm(q + r.normal(0, gnarl, 3) + (0, 0, .10 if lv else .03)); P.append(P[-1] + q * L / k)
        P = np.array(P); tube(g, P, w, bark, None, 9 if lv == 0 else 6, scale=np.linspace(1, .52, len(P)) * (1 + (.55 * np.exp(-np.arange(len(P)) * 1.6) if lv == 0 else 0)))
        if lv >= levels - 1: tips.extend([P[-1], P[-2], P[-3]]) if lv == levels else tips.append(P[-1])
        if lv < levels:
            m = r.randint(3, 6) if lv else r.randint(4, 7)
            for j in range(m):
                t = r.uniform(.42 if lv == 0 else .3, 1.0) if j else 1.0; i = min(k, int(t * k)); a = r.rand() * TAU; e = norm(np.cross(q, (math.cos(a), math.sin(a), .3))); dd = norm(q * (1 - spread) + e * spread * r.uniform(.8, 1.3) + (0, 0, .15)); grow(P[i], dd, L * r.uniform(.50, .72), w * .52 * r.uniform(.8, 1.05), lv + 1)
    grow(np.zeros(3) - (0, 0, .03 * h), norm(np.array([r.normal(0, lean), r.normal(0, lean), 1])), h * crown, h * .035, 0); tips = np.array(tips)
    c = tips[r.randint(0, len(tips), n_leaf)]; o = r.normal(0, 1, (n_leaf, 3)); o /= np.linalg.norm(o, axis=1, keepdims=True); f0 = len(g.f); v0 = g.n
    leaves(g, c + o * (h * .085) * r.rand(n_leaf)[:, None] ** .4 * (1, 1, .72), size, leaf, r); g.leaf0 = v0; return g


def bush(seed, rad=2.6, n=420, leaf="t_leafA", size=.6):
    r = np.random.RandomState(seed); g = Mesh(); o = r.normal(0, 1, (n, 3)); o /= np.linalg.norm(o, axis=1, keepdims=True); o[:, 2] = np.abs(o[:, 2]) * .8 - .1; b = 1 + .3 * np.sin(o[:, 0] * 5 + seed) * np.sin(o[:, 1] * 4); return leaves(g, o * rad * (b * r.rand(n) ** .25)[:, None], size, leaf, r)


# ==================================================================== Aufbau
MATS = dict(A="t_enamel", B="t_enamel2", C="t_copper", BR="t_brass", ST="t_steel", RB="t_dark", DK="t_dark", EYE="t_eye", CORE="t_eye", CH="t_chrome")


def hand_m(s, w, fd, up):
    """Handmatrix: Finger entlang fd, Handflaeche (lokal -y) nach up."""
    z = -norm(fd); y = -norm(np.asarray(up, float) - z * np.dot(z, up)); x = np.cross(y, z); m = np.eye(4); m[:3, 0], m[:3, 1], m[:3, 2], m[:3, 3] = x, y, z, w; return m


def pose(wake=0.0, breathe=0.0, kind=0):
    """Titan steht; die Haende bilden unter der Brust eine Schale. wake: Kopf hebt sich, Lider oeffnen."""
    k = wake; p = dict(pos=(0, 0, -.235), hd_pitch=.40 - .50 * k, hd_roll=.09 * (1 - k), hd_yaw=-.10 * (1 - k) - .30 * k, iris=.25 + .40 * min(1, k * 1.5), lidU=.92 - 1.02 * min(1, k * 1.6), lidL=.45 - .45 * min(1, k * 1.6), earL=(.95 - .80 * k, 1.25 - .95 * k), earR=(1.0 - .85 * k, 1.20 - .85 * k), curlL=.34, curlR=.34, key=2.2 * k * k, footL=T(.10, -.01, -.525) @ R('z', .1), footR=T(-.10, .01, -.525) @ R('z', -.1))
    if kind == 0:
        for s, sd in ((1, "L"), (-1, "R")): p["hand" + sd] = hand_m(s, np.array([s * .092, -.212, -.150 + .004 * breathe]), (-s * .50, -.84, .10), (-s * .42, .10, .90)); p["pole" + sd] = (s * 1.0, .35, -.75)
    elif kind == 1: p.update(armL=(.1, .25, .35, 0), armR=(2.5 * k + .1, .25, .5, 0))
    else: p.update(armL=(.35, .2, .9, 0), armR=(.15, .22, .4, 0))
    return p


def far_frames():
    """Weltlagen der fernen Titanen, angeordnet um die Blickachse der Schlusskamera."""
    ca = np.array([-380., -425.]); base = math.atan2(.745, .67); out = []
    for d, a, z, yaw, sc in [(1330, 17.5, -8, .55, 1.0), (1900, -20.5, -20, -.45, 1.05), (2700, -9.5, 0, .75, 1.1), (3700, 27.0, -10, .2, 1.15), (4700, 8.5, 0, .7, 1.2)]:
        an = base + math.radians(a); out.append(T(ca[0] + d * math.cos(an), ca[1] + d * math.sin(an), z) @ R("z", an - math.pi / 2 + yaw) @ S(SCALE * sc))
    return out


class Titan:
    def __init__(self, SC):
        self.SC = SC; L = SC.L; library(L); L["bark_t"] = mats.pbr("bark_t", "bark_willow", .16, (1, .95, .9), .7, .9, 0.0, (.7, 1.0), .8, .08); s = SC.s
        P = robot.build(mats=MATS, titan=True); self.me = {k: m.to_mesh("t_" + k, L) for k, m in P.items()}; W = {k: XF @ M for k, M in robot.solve(pose()).items()}
        skip = ("petal", "pistil", "stem", "mossclump"); self.o = {k: bl.obj("titan_" + k, self.me[robot.mesh_of(k)], M) for k, M in W.items() if not k.startswith(skip)}
        self.kids = []; self.plant(P, W); self.birds_init(); self.far = []
        for i, (X, kd) in enumerate(zip(far_frames(), (1, 2, 1, 2, 0))):
            O = {k: bl.obj(f"far{i}_{k}", self.me[robot.mesh_of(k)], X @ M) for k, M in robot.solve(pose(kind=kd)).items() if not k.startswith(skip)}
            hd = Mesh(); cyl(hd, .088, .01, "t_heart", T(0, -.12, -.002) @ robot.F); ho = bl.obj(f"far{i}_heart", hd.to_mesh(f"fh{i}", L), X); tr = bl.obj(f"far{i}_tree", self.giant_me, X @ np.eye(4)); self.far.append((X, kd, O, ho, tr, float(np.linalg.norm(X[:3, 3]))))
        w = s.world.node_tree; n = w.nodes; bg = n["Background"]; g = n.new("ShaderNodeTexCoord"); sp = n.new("ShaderNodeSeparateXYZ"); mr = n.new("ShaderNodeValToRGB"); w.links.new(g.outputs["Generated"], sp.inputs[0]); mm = n.new("ShaderNodeMapRange"); mm.inputs["From Min"].default_value = -1; w.links.new(sp.outputs[2], mm.inputs["Value"]); w.links.new(mm.outputs[0], mr.inputs[0]); w.links.new(mr.outputs[0], bg.inputs[0])
        e = mr.color_ramp.elements; e[0].position = .30; e[0].color = (.95, .66, .50, 1); e[1].position = .95; e[1].color = (.24, .40, .74, 1); q = e.new(.52); q.color = (1.0, .74, .56, 1); q = e.new(.62); q.color = (.62, .62, .74, 1)
        s.render.film_transparent = True; SC.o["skyglow"].visible_camera = False
        for k in ("skyglow",): SC.o[k].hide_render = True

    # ---------------------------------------------------------------- Bewuchs
    def plant(self, P, W):
        L = self.SC.L; r = np.random.RandomState(4); TR = [tree(10 + i, h, lf, nl, sp, sz).to_mesh(f"tree{i}", L, 180) for i, (h, lf, nl, sp, sz) in enumerate([(19, "t_leafA", 2300, .62, .95), (15, "t_leafB", 1900, .7, .9), (22, "t_leafA", 2600, .5, 1.0), (12, "t_leafA", 1500, .75, .8)])]; BU = [bush(40 + i, *q).to_mesh(f"bush{i}", L, 180) for i, q in enumerate([(2.6, 420, "t_leafA", .6), (3.6, 640, "t_leafA", .75), (2.0, 300, "t_leafB", .5), (4.6, 900, "t_leafB", .8)])]
        G_ = tree(3, 60.0, "t_blossom", 34000, .66, .92, 4, .10, .40, "bark_t", .22); self.gv = G_.verts(); self.g0 = G_.leaf0; self.giant_me = tree(3, 58.0 / SCALE, "t_blossom", 9000, .66, 1.6 / SCALE, 4, .10, .40, "bark_t", .22); 
        self.giant_me.v = [self.giant_me.verts() + robot.HEAD0 * 0 + np.array(robot.SPROUT) + robot.HEAD0 + (0, 0, .172 + .03 - .012)]; self.giant_me = self.giant_me.to_mesh("giant_far", L, 180)
        self.giant = bl.obj("giant", G_.to_mesh("giant", L, 180)); self.kids.append(("head", self.giant, T(robot.SPROUT[0], robot.SPROUT[1], robot.SPROUT[2] - .004) @ S(1 / SCALE)))
        self.gc = self.gv[self.g0:].reshape(-1, 4, 3).mean(1, keepdims=True); self.gp = r.rand(len(self.gc))
        nz3 = lambda p: math.sin(p[0] * .11 + 1) * math.cos(p[1] * .13 + .4) + .6 * math.sin(p[2] * .19 + p[0] * .07)
        cnt = {"tree": 0, "bush": 0}; V_ = Mesh()
        for part, nt, nb, nv in (("torso", 90, 300, 90), ("head", 80, 260, 60), ("uarmL", 7, 40, 22), ("uarmR", 7, 40, 22), ("farmL", 7, 34, 34), ("farmR", 7, 34, 34), ("handL", 4, 20, 16), ("handR", 4, 20, 16), ("lidU", 0, 30, 22), ("f1aL", 0, 5, 4), ("f2aL", 0, 5, 4), ("f1aR", 0, 5, 4), ("f2aR", 0, 5, 4), ("pelvis", 6, 40, 14), ("earL", 0, 6, 8), ("earR", 0, 6, 8)):
            m = P[robot.mesh_of(part)]; v = m.verts(); M = W[part]; vw = v @ M[:3, :3].T + M[:3, 3]; tri = np.array([(q[0], q[k], q[k + 1]) for q in m.f for k in range(1, len(q) - 1)]); a, b, c = (vw[tri[:, i]] for i in range(3)); nr = np.cross(b - a, c - a); ar = np.linalg.norm(nr, axis=1); nr = nr / np.maximum(ar, 1e-9)[:, None]
            cen = (a + b + c) / 3; out_ = cen - M[:3, 3]; sg = np.sign((nr * (cen - np.array([M[0, 3], M[1, 3], cen[:, 2].mean()]))).sum(1)); inv = np.linalg.inv(M); ok_open = ~((cen[:, 1] < -14) & (np.hypot(cen[:, 0], cen[:, 2]) < 19.5)) if part == "torso" else np.ones(len(cen), bool)
            def pick(k, lo, hi, thr):
                w = ar * (nr[:, 2] > lo) * (nr[:, 2] < hi) * ok_open; got = []
                if w.sum() <= 0: return got
                for i in r.choice(len(w), k * 6, p=w / w.sum()):
                    u, x = r.rand(2); u, x = (1 - u, 1 - x) if u + x > 1 else (u, x); p = a[i] + u * (b[i] - a[i]) + x * (c[i] - a[i])
                    if nz3(p) > thr: got.append((p, nr[i]))
                    if len(got) >= k: break
                return got
            for p, n_ in pick(nt, .55, 2, -.2):
                if part == "head" and np.linalg.norm(p[:2] - (W["head"] @ np.array([*robot.SPROUT, 1]))[:2]) < 9: continue
                self.kids.append((part, bl.obj("tr", TR[r.randint(4)]), inv @ T(*(p - .3 * n_)) @ R("z", r.rand() * TAU) @ R("x", r.normal(0, .06)) @ S(r.uniform(.30, .74) ** 1.0))); cnt["tree"] += 1
            for p, n_ in pick(nb, .22, 2, -.5): self.kids.append((part, bl.obj("bu", BU[r.randint(4)]), inv @ frame(norm(n_ + (0, 0, .8)), (1, 0, 0), p) @ R("z", r.rand() * TAU) @ S(r.uniform(.22, .62)))); cnt["bush"] += 1
            vg = Mesh()                                       # Ranken
            for p, n_ in pick(nv, -.25, .45, -.6):
                Lh = r.uniform(4, 22) * (.5 if part.startswith(("f", "hand", "lid")) else 1); k = max(5, int(Lh / 1.6)); t = np.linspace(0, 1, k); Q = p + n_ * .25 + np.stack([.5 * np.sin(t * 5 + r.rand() * 6) * t * (1 + Lh * .02), .5 * np.cos(t * 4 + r.rand() * 6) * t, -Lh * t], 1) + n_ * (1, 1, 0) * np.minimum(t * 3, 1)[:, None] * .6
                tube(vg, Q, .085, "bark_t", None, 4, scale=np.linspace(1, .35, k)); m_ = int(Lh * 5); tt = r.rand(m_) ** .8; leaves(vg, np.stack([np.interp(tt, t, Q[:, j]) for j in range(3)], 1) + r.normal(0, .22, (m_, 3)), .46, "t_leafA" if r.rand() < .7 else "t_leafB", r, 1.2)
            if vg.n: self.kids.append((part, bl.obj("vines_" + part, vg.to_mesh("vines_" + part, L, 180)), inv))
        print("Bewuchs", cnt)

    def blossom(self, k):
        """Bluetenstand des Kopfbaums: Blaetter wachsen, sobald die Energie den Baum erreicht."""
        q = np.clip(k * 1.8 - self.gp * .8, .0, 1); q = (.22 + .78 * q * q * (3 - 2 * q))[:, None, None]; V = self.gv.copy(); V[self.g0:] = (self.gc + (self.gv[self.g0:].reshape(-1, 4, 3) - self.gc) * q).reshape(-1, 3); me = self.giant.data; me.vertices.foreach_set("co", V.astype(np.float32).ravel()); me.update()

    # ---------------------------------------------------------------- Voegel
    def birds_init(self, n=70):
        r = np.random.RandomState(9); self.nb = n; a = r.uniform(-.2, math.pi + .2, n); self.b0 = np.stack([17.5 * np.cos(a), np.full(n, -33.) - r.rand(n) * 2, 17.5 * np.sin(a)], 1) + r.normal(0, .6, (n, 3)); self.bv = np.stack([r.normal(-9, 7, n), -r.uniform(9, 22, n), r.uniform(5, 15, n)], 1); self.bp = r.rand(n) * TAU; self.bt = r.rand(n) * .7; self.bf = r.uniform(2.6, 3.6, n); self.bs = r.uniform(.75, 1.15, n)
        F_ = []
        for i in range(n): o = i * 9; F_ += [(o, o + 1, o + 2), (o, o + 2, o + 3), (o + 1, o + 4, o + 2), (o + 4, o + 5, o + 2), (o + 6, o + 1, o + 2), (o + 6, o + 2, o + 7), (o + 2, o + 3, o + 8)]
        g = Mesh(); g.add(np.zeros((9 * n, 3)) + np.arange(9 * n)[:, None] * 1e-4, F_, "t_bird"); self.bo = bl.obj("birds", g.to_mesh("birds", self.SC.L, 180))

    def birds(self, t, t0=0.0):
        """t = Sekunden seit dem Aufschrecken. Bahn = Integral einer gedaempften Fluchtgeschwindigkeit + Schwarmkurve."""
        x = np.maximum(t - t0 - self.bt, 0)[:, None]; e = 3.0 * (1 - np.exp(-x / 3.0)); W_ = lambda x: self.b0 + self.bv * e + np.concatenate([-2.2 * x * x * .5, -1.0 * x, np.sin(x * 1.3 + self.bp[:, None]) * np.minimum(x, 2) * 1.6], 1); p = W_(x); e2 = 3.0 * (1 - np.exp(-(x + .05) / 3.0)); x2 = x + .05; e = e2; q = W_(x2); d = q - p; sp = np.linalg.norm(d, axis=1, keepdims=True); d = np.where(sp > 1e-4, d / np.maximum(sp, 1e-6), np.array([[0, -1, 0]])); d /= np.linalg.norm(d, axis=1, keepdims=True)
        rt = np.cross(d, (0, 0, 1)); rt /= np.linalg.norm(rt, axis=1, keepdims=True); up = np.cross(rt, d); on = np.clip(x, 0, 1); fl = np.sin(TAU * self.bf[:, None] * (t + self.bp[:, None])) * (.35 + .65 * np.minimum(on * 3, 1)); tk = 1.0 * (x > 0) * np.minimum(x * 6, 1) + .15; s = self.bs[:, None] * 1.0
        w1 = (rt * np.cos(fl * .75) + up * np.sin(fl * .75)); w2 = (-rt * np.cos(fl * .75) + up * np.sin(fl * .75)); w1b = (rt * np.cos(fl * 1.15 - .25) + up * np.sin(fl * 1.15 - .25)); w2b = (-rt * np.cos(fl * 1.15 - .25) + up * np.sin(fl * 1.15 - .25))
        V = np.stack([p + d * .55 * s, p + d * .12 * s, p - d * .10 * s - up * .10 * s, p - d * .30 * s + up * .05 * s, p + w1 * .62 * s * tk + d * .10 * s, p + w1 * .62 * s * tk + w1b * .62 * s * tk - d * .16 * s, p + w2 * .62 * s * tk + d * .10 * s, p + w2 * .62 * s * tk + w2b * .62 * s * tk - d * .16 * s, p - d * .75 * s], 1).reshape(-1, 3); me = self.bo.data; me.vertices.foreach_set("co", V.astype(np.float32).ravel()); me.update()

    # ---------------------------------------------------------------- pro Bild
    def set(self, T_, front, t):
        k = lambda a, b: float(np.clip((T_ - a) / (b - a), 0, 1) ** 2 * (3 - 2 * np.clip((T_ - a) / (b - a), 0, 1)))
        w = k(8.75, 11.2); W = {q: XF @ M for q, M in robot.solve(pose(w, math.sin(T_ * 1.1))).items()}
        for q, o in self.o.items(): bl.set_m(o, W[q])
        for q, o, Q in self.kids: bl.set_m(o, W[q] @ Q)
        self.blossom(k(8.3, 10.6)); self.birds(t, 3.02)
        for i, (X, kd, O, ho, tr, d) in enumerate(self.far):
            a = float(np.clip((front - d) / 900 + .02, 0, 1)); a = a * a * (3 - 2 * a); M_ = robot.solve(pose(a, 0, kd))
            for q, o in O.items(): bl.set_m(o, X @ M_[q])
            H = M_["head"] @ np.linalg.inv(robot.solve(pose(0, 0, kd))["head"]) if False else M_["head"] @ np.linalg.inv(T(*(np.array(robot.HEAD0) + (0, 0, .172 + .03 - .0)))); bl.set_m(tr, X @ H)
