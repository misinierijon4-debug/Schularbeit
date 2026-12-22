"""shots.py - Regie: sechs Einstellungen. Jede Funktion liefert ein Shot-Objekt mit gebackenen Spuren fuer alle beweglichen Objekte."""
import math
import numpy as np
from .kit import *
from .layout import *
from .anim import *
from . import robot, sim, world, bl

SHOTS = [("s1", 48), ("s2", 75), ("s3", 257), ("s4", 76), ("s5", 90), ("s6", 168)]
START = {}; _a = 0
for _n, _l in SHOTS: START[_n] = _a; _a += _l
TOTAL = _a
S3T0 = .60


class Shot:
    def __init__(self, name):
        self.name = name; self.n = dict(SHOTS)[name]; self.f0 = START[name]; self.t = np.arange(-1, self.n + 1) / FPS      # je 1 Randbild fuer Bewegungsunschaerfe
        self.m = len(self.t); self.tr = {}; self.cam = None; self.lens = np.full(self.m, 30.0); self.focus = None; self.fstop = np.full(self.m, 4.0); self.g = {}; self.robot = None; self.sibs = None; self.light = {}; self.parts = None; self.orb = None; self.orbr = None; self.orbl = np.ones(self.m); self.spin = None; self.log = []


def ry(c, ang, base): return [T(*c) @ R("y", -a) @ base for a in ang]


def mech_tracks(sh, r, t, wt=True):
    """Bewegte Teile der Kettenreaktion aus dem Simulationsergebnis (t = Simulationszeit je Bild)."""
    f = lambda k: np.interp(t, r["t"], r[k]); Y = R("x", math.pi / 2); tr = sh.tr
    phi, trip, pawl, hook, th, post = (f(k) for k in ("phi", "trip", "pawl", "hook", "th", "post")); G_ = GEAR
    aA = phi; aB = phase_mesh(0, aA, 32, 14, math.radians(-20)); aD = phase_mesh(0, aB, 44, 18, math.radians(50)); aA0 = 0
    tr["gearA"] = [T(*G_["A"]["c"]) @ Y @ R("z", a) for a in aA]; tr["gearB"] = [T(*G_["B"]["c"]) @ Y @ R("z", a) for a in aB]; tr["gearC"] = [T(*G_["C"]["c"]) @ Y @ R("z", a) for a in aB]; tr["gearD"] = [T(*G_["D"]["c"]) @ Y @ R("z", a) for a in aD]
    tr["cam"] = [T(G_["D"]["c"][0], -3.46, G_["D"]["c"][2]) @ Y @ R("z", a) for a in aD]; tr["drum"] = [T(G_["A"]["c"][0], DRUM_Y, G_["A"]["c"][2]) @ Y @ R("z", a) for a in aA]
    zt = orb_z(TRIP_X) - DROP; tr["trip"] = [T(TRIP_X, RAIL_Y, zt - .02) @ R("y", 1.25 * a) for a in trip]
    pv = np.array([G_["A"]["c"][0] + 1.30, RATCH["y"] - .06, G_["A"]["c"][2] + .42]); tr["pawl"] = [T(*pv) @ R("y", .42 * a) for a in pawl]
    tr["linkV"] = [T(0, 0, -.13 * a) for a in pawl]; tr["linkS"] = [T(pv[0] + .14, RAIL_Y, FLOOR - .55) @ R("y", .5 * a) for a in pawl]; tr["linkH"] = [T(-.14 * a, 0, 0) for a in trip]
    drop = phi * DRUM_R; zw = .1 - drop; x = G_["A"]["c"][0] - DRUM_R; zc = G_["A"]["c"][2]; sw = .012 * np.sin(t * 5.2) * sstep(t, 3, 4)
    tr["weight"] = [T(x + s * 1.5, DRUM_Y, z) @ R("y", s) for s, z in zip(sw, zw)]
    s_ = .20; k = 78
    for i in range(k):
        Ms = []
        for z0 in zw:
            z = z0 + .72 + (i + .5) * s_
            if z < zc: Ms.append(T(x, DRUM_Y, z) @ R("z", (i % 2) * math.pi / 2) @ S(1.72))
            else:
                a = (z - zc) / (DRUM_R + .02); a_ = min(a, 5.2); Ms.append(T(zc * 0 + G_["A"]["c"][0], DRUM_Y + .10 * (a_ / 5), zc) @ R("y", a_) @ T(-DRUM_R - .02) @ R("z", (i % 2) * math.pi / 2) @ S(1.72 if a < 5.2 else 1e-3))
        tr[f"wl{i}"] = np.array(Ms)
    hk = np.array([PEND["x"], -7.35, 3.25]); tr["hook"] = [T(*hk) @ R("x", -.62 * a * a * (3 - 2 * a)) for a in hook]; tr["pushrod"] = [T(0, -.20 * a, 0) for a in hook]
    tr["pendulum"] = [T(PEND["x"], 0, PEND["pz"]) @ R("x", a) for a in th]
    hit = r["hit_t"]; Ms = []
    for i, a in enumerate(post):
        tt = t[i] - hit; q = min(a, 1.15); M = T(POST[0], POST[1], FLOOR - .30) @ R("x", -q)
        if a >= 1.15:                                        # Bolzen weg: freier Fall mit Restdrall
            tb = np.interp(1.15, r["post"], r["t"]); dt = t[i] - tb; M = T(0, 1.5 * dt, .4 * dt - .5 * G * dt * dt) @ T(POST[0], POST[1], FLOOR - .30) @ R("x", -(1.15 + 2.2 * dt))
        Ms.append(M)
    tr["post"] = Ms


def swing_sim(r, t_imp, t_grab, take, t_end, land_x=-5.08, kick=3.75, pump=1.8):
    """Kette ueber der Luecke: freie Schwingung -> OHM greift zu (Masse 1:80) -> Loslassen -> Wurfparabel."""
    dt = 1 / 480; n = 39; rope = sim.Rope((SWING["x"], SWING["y"], SWING["pz"]), SWING["L"], n, damp=.12); t = 0.0; P = []; B = []; state = 0; rel = None; pel = None; T_ = []
    for i in range(int(t_end / dt) + 1):
        t = i * dt
        if t >= t_imp and state == 0:                        # Ruck der stuerzenden Platte
            k = np.arange(n + 1) / n; rope.q[:, 0] += (kick * k + .5 * k ** 6) * dt; state = 1
        if t >= t_grab and state == 1:
            state = 2; g = rope.p[-1].copy(); p0, v0, tk = take(g); rope.attach(p0, v0, dt)
        if state == 2 and t > t_grab + .5:
            v = (rope.p[-1] - rope.q[-1]) / dt; p = rope.p[-1]; zl = FLOOR + .27; dsc = v[2] ** 2 + 2 * G * (p[2] - zl)
            if dsc > 0:
                tf = (v[2] + math.sqrt(dsc)) / G
                if p[0] + v[0] * tf >= land_x: rel = (t, *rope.detach(dt)); rel = (rel[0], rel[1], rel[2], tf); state = 3
        fx_ = None
        if state == 2: fx_ = np.zeros((rope.n + 1, 3)); fx_[-1, 0] = pump      # OHM holt mit den Beinen Schwung
        rope.step(dt, 30 if state != 2 else 60, fx_)
        if i % 20 == 0: P.append(rope.p[:n + 1].copy()); B.append(rope.p[-1].copy() if state == 2 else np.full(3, np.nan)); T_.append(t)
    return np.array(T_), np.array(P), np.array(B), rel


def s3(Ofix=None, it=0):
    sh = Shot("s3"); t = sh.t + S3T0; r = sim.chain_reaction(12.0); n = sh.m; A = Actor(t); sh.simr = r
    mech_tracks(sh, r, t); sh.log += list(r["log"])
    # --- Platten
    hit = r["hit_t"]; pl, lg = sim.plates(hit, 12.0, int(12.0 * FPS) + 1); sh.log += list(lg)
    for k in range(NP):
        i = np.clip(np.round(t * FPS).astype(int), 0, len(pl[k]) - 1); sh.tr[f"plate{k}"] = pl[k][i]
    # --- Zeitmarken
    tJ, tG = 7.76, 8.02; tC = 10.455
    # --- Wurzelpfad bis zum Absprung
    kx = [(0, -23.35), (1.10, -23.33), (1.42, -23.16), (1.8, -22.5), (2.2, -21.55), (2.7, -20.27), (3.2, -18.90), (3.7, -17.50), (4.2, -16.08), (4.7, -14.66), (5.1, -13.55), (5.4, -12.80), (5.65, -12.32), (5.85, -12.14), (6.1, -12.20), (6.50, -12.18), (6.75, -11.90), (7.0, -11.12), (7.22, -10.42), (7.38, -10.20), (7.6, -10.24), (tJ, -10.12)]
    ky = [(0, .30), (1.10, .28), (1.8, .10), (2.6, .0), (5.4, -.05), (6.45, .02), (6.85, .34), (7.2, .22), (tJ, -.02)]
    fx = PchipInterpolator(*zip(*kx)); fy = PchipInterpolator(*zip(*ky))
    HG = np.array([-.205, -.02, .045])          # Becken haengt hinter der Kette, damit sie vor dem Gesicht laeuft
    p_edge = np.array([-10.12, -.02, FLOOR + .235])
    def take(g):
        nd = g + np.array([-.235, .0, -.40]); p1 = nd + HG; T_ = tG - tJ; v = (p1 - p_edge) / T_; v[2] = (p1[2] - p_edge[2]) / T_ + .5 * G * T_; take.v0 = v.copy(); v1 = v.copy(); v1[2] -= G * T_; return nd, v1, None
    Ts, Pc, Bd, rel = swing_sim(r, hit + 1.06, tG, take, 12.0, kick=3.5); tR, pR, vR, tf = rel; pR = pR + HG; tL = tR + tf; pL = pR + vR * tf; pL[2] = FLOOR + .27
    sh.info = dict(tJ=tJ, tG=tG, tR=tR, tL=tL, xL=pL[0], tS=10.28, xS=-2.95, hit=hit, leave=r["free_t"], v0=take.v0, vR=vR)
    print({k: np.round(v, 2) for k, v in sh.info.items()})
    links = np.array([sim.rope_links(np.array([np.interp(tt, Ts, Pc[:, i, k]) for i in range(Pc.shape[1]) for k in range(3)]).reshape(-1, 3)) for tt in t])
    for i in range(links.shape[1]): sh.tr[f"sl{i}"] = links[:, i]
    # --- nach der Landung: Sprint, Hechtsprung, Rutschen
    tD, tS = 10.00, 10.28; xD = -3.72
    kx2 = [(tL, pL[0]), (tL + .12, pL[0] + .10), (tL + .29, pL[0] + .30), (tL + .50, pL[0] + .70), (9.80, -4.14), (tD, xD)]
    fx2 = PchipInterpolator(*zip(*kx2)); fy2 = PchipInterpolator(*zip(*[(tL, pL[1]), (9.75, .12), (tD, .22)]))
    slide = lambda tt: K(tt, (tS, (-2.95, .46)), (tC, (-2.60, .565)), (tC + .20, (-2.46, .65)), (tC + .45, (-2.42, .72)), (12.5, (-2.42, .72)))
    pos = np.zeros((n, 3))
    for i, tt in enumerate(t):
        if tt <= tJ: pos[i] = (fx(tt), fy(tt), 0)
        elif tt < tG: d = tt - tJ; pos[i] = p_edge + take.v0 * d - np.array([0, 0, .5 * G * d * d])
        elif tt < tR: pos[i] = [np.interp(tt, Ts[~np.isnan(Bd[:, 0])], Bd[~np.isnan(Bd[:, 0]), k]) + HG[k] for k in range(3)]
        elif tt < tL: d = tt - tR; pos[i] = pR + vR * d - np.array([0, 0, .5 * G * d * d])
        elif tt < tD: pos[i] = (fx2(tt), fy2(tt), 0)
        elif tt < tS:
            u = (tt - tD) / (tS - tD); a, b = np.array([xD, .22, FLOOR + .27]), np.array([-2.95, .46, FLOOR + .19]); d = tt - tD; T_ = tS - tD; vz = (b[2] - a[2]) / T_ + .5 * G * T_; pos[i] = a + (b - a) * u; pos[i, 2] = a[2] + vz * d - .5 * G * d * d
        else: q = slide(tt); pos[i] = (q[0], q[1], FLOOR + .19 - .035 * sstep(tt, 10.78, 11.15))
    # --- Schritte
    yaw_k = [(0, math.pi / 2 + .75), (.7, math.pi / 2 + .72), (1.15, math.pi / 2 + .35), (1.6, math.pi / 2), (5.4, math.pi / 2), (6.3, math.pi / 2 + .08), (6.9, math.pi / 2 - .12), (7.3, math.pi / 2), (9.6, math.pi / 2), (tD, math.pi / 2 + .22), (tS, math.pi / 2 + .62), (tS + .3, math.pi / 2 + .98), (12.5, math.pi / 2 + 1.0)]
    fyaw = PchipInterpolator(*zip(*yaw_k))
    path = lambda tt: np.array([fx(min(tt, tJ)), fy(min(tt, tJ))]) if tt < 9 else np.array([fx2(np.clip(tt, tL, tD)), fy2(np.clip(tt, tL, tD))])
    path3 = lambda tt: np.array([*path(tt), 0.0])
    f_run, f_run2 = 4.7, 4.9
    w1 = Steps(path3, fyaw, [(1.12, 5.36, f_run, .34, .135, 1), (5.40, 5.86, 5.0, .52, .06, 1), (6.46, 7.30, 5.1, .36, .12, -1), (7.36, 7.66, 5.0, .5, .04, 1)])
    w1.build({1: (-23.37, .39, math.pi / 2 + .75), -1: (-23.31, .20, math.pi / 2 + .6)})
    w2 = Steps(path3, fyaw, [(tL + .10, tD - .02, 5.3, .36, .12, -1)]); w2.build({1: (pL[0] + .10, pL[1] + .085, math.pi / 2), -1: (pL[0] - .03, pL[1] - .085, math.pi / 2)})
    run = sstep(t, 1.15, 1.7) * (1 - sstep(t, 5.25, 5.6)) + sstep(t, 6.5, 6.7) * (1 - sstep(t, 7.15, 7.35)) + sstep(t, tL + .1, tL + .3) * (1 - sstep(t, tD - .1, tD)); swg = np.zeros((n, 2)); bob = np.zeros(n); sway = np.zeros(n)
    for i, tt in enumerate(t):                              # Phase aus den tatsaechlichen Standphasen
        W = w1 if tt < 9 else w2
        for s in (1, -1):
            mids = [(a[0] + (a[1] if a[1] else a[0] + .15)) / 2 for a in W.st[s] if a[0] > 0]
            if not mids: continue
            T2 = 2 / (f_run if tt < 9 else f_run2); j = int(np.argmin(np.abs(np.array(mids) - tt))); ph = np.clip((tt - mids[j]) / T2, -.5, .5); swg[i, 0 if s > 0 else 1] = math.sin(TAU * ph); c = math.cos(TAU * ph)
            bob[i] += -max(0, c) ** 1.5; sway[i] += s * max(0, c)
        if tt < tJ or tL <= tt < tD:
            crouch = 0
            pos[i, 2] = FLOOR + .325 + run[i] * (.010 + .042 * (bob[i] + .5)); pos[i, :2] += left(float(fyaw(tt)))[:2] * sway[i] * .018 * run[i]
    z_ = K(t, (0, 0), (.62, .008), (.80, .012), (1.0, 0), (1.16, -.055), (1.36, -.01), (1.6, 0), (5.35, 0), (5.55, -.035), (5.74, -.06), (5.95, -.035), (6.3, 0), (6.44, -.04), (6.6, 0), (7.2, 0), (7.34, -.03), (7.5, .012), (7.62, -.04), (7.72, -.105), (tJ, -.09), (tJ + .01, 0), (tL - .001, 0), (tL, -.055), (tL + .07, -.125), (tL + .22, -.03), (tL + .34, 0), (tD - .12, -.02), (tD, -.055), (tD + .01, 0), (12.5, 0)); pos[:, 2] += z_
    A.pos = pos; A.yaw = fyaw(t)
    v = np.gradient(pos, 1 / FPS, axis=0); a = smooth(np.gradient(smooth(v, 1.5), 1 / FPS, axis=0), 1.5); gr = ((t < tJ) | ((t > tL) & (t < tD))).astype(float)
    A.pitch = smooth(gr * (np.clip(np.arctan(a[:, 0] / G) * .75, -.42, .34) + .21 * np.clip(v[:, 0] / 2.7, 0, 1.2)), .8)
    _g = np.array([np.interp(tG, Ts, Pc[:, -1, k]) for k in range(3)]); _b = np.array([np.interp(tG + .02, Ts[~np.isnan(Bd[:, 0])], Bd[~np.isnan(Bd[:, 0]), k]) for k in range(3)]); _a = norm(_g - _b); PG = math.atan2(_a[0], _a[2]) * .9 - .10
    A.pitch += K(t, (0, .05), (.62, -.12), (.85, -.10), (1.12, .22), (1.4, .10), (1.7, 0), (5.45, 0), (5.70, -.30), (5.86, -.36), (6.05, -.20), (6.35, .02), (6.5, .14), (6.8, 0), (7.20, 0), (7.36, .24), (7.53, -.15), (7.71, .30), (tJ, .24), (tJ + .10, .10), (tG, PG), (12.5, PG)) * (t < tG)
    # Haengen an der Kette: Koerperachse folgt dem Doppelpendel
    for i, tt in enumerate(t):
        if tG <= tt < tR:
            g = np.array([np.interp(tt, Ts, Pc[:, -1, k]) for k in range(3)]); ax = norm(g - (pos[i] - HG)); A.pitch[i] = math.atan2(ax[0], ax[2]) * .9 - .10
        elif tR <= tt < tL: u = (tt - tR) / (tL - tR); A.pitch[i] = -.45 * (1 - u) + .10 * u
    A.pitch += K(t, (tL - .001, 0), (tL + .08, .30), (tL + .26, .16), (tL + .4, 0), (tD - .18, .05), (tD, .42), (tD + .14, 1.02), (tS, 1.42), (tS + .2, 1.60), (tS + .48, 1.55), (11.12, 1.12), (11.3, 1.06), (12.5, 1.04)) * (t >= tL)
    A.sp[:, 0] = K(t, (0, .05), (.7, -.10), (1.12, .24), (1.5, .08), (5.4, .05), (5.72, -.16), (6.0, .10), (6.3, .0), (7.36, .20), (7.5, -.1), (7.72, .30), (tG, -.05), (8.6, .06), (tR, .22), (tL + .08, .25), (tL + .3, .06), (tD, .1), (tS, .02), (10.40, -.02), (10.48, .02), (10.64, .20), (10.8, .15), (11.2, -.12), (12.5, -.12))
    A.sp[:, 2] = run * (swg[:, 0] - swg[:, 1]) * .17 + K(t, (tD, 0), (tC, .40), (12.5, .34)); A.roll = -sway * run * .035 + K(t, (7.24, 0), (7.38, .09), (7.54, -.10), (7.72, 0)); A.sp[:, 1] = K(t, (tG, 0), (8.35, .12), (8.7, -.08), (tR + .1, 0), (tS, 0), (tS + .3, -.10), (12.5, -.10))
    # --- Fuesse
    last = {}
    for i, tt in enumerate(t):
        for s in (1, -1):
            y_ = A.yaw[i]; hp = pos[i] + left(y_) * s * robot.HIP[0]
            if tt < tJ: A.foot[s][i], A.toe[s][i], _ = w1.foot(tt, s)
            elif tL <= tt < tD: A.foot[s][i], A.toe[s][i], _ = w2.foot(tt, s); last[s] = A.foot[s][i][:3, 3] - hp
            else:
                f_ = fwd(y_); up = np.array([0, 0, 1.0])
                if tt < tG: u = (tt - tJ) / (tG - tJ); off = (-f_ * (.17 - .02 * u) - up * (.24 - .02 * u)) if s > 0 else (f_ * (.10 * u - .06) - up * (.20 - .04 * u)); pt = .75 - .3 * u
                elif tt < tR:
                    w = (tt - tG) / (tR - tG); k = math.sin(w * math.pi * 1.0); kick = math.sin(tt * 7.5 + (0 if s > 0 else 2.2)) * .05 * (1 - w); ph = K(np.array([w]), (0, -.17), (.30, -.14), (.60, .10), (.82, .25), (1, .25))[0]
                    off = f_ * (ph + kick + (.05 if s > 0 else -.03)) - up * (.255 - .05 * k - (.04 * w if s > 0 else 0)); pt = .5 - .7 * w
                    e = sstep(tt, tG - .02, tG + .20); off = off * e + ((-f_ * .15 - up * .22) if s > 0 else (f_ * .04 - up * .16)) * (1 - e); pt = pt * e + .45 * (1 - e)        # Beine schwingen aus der Flughaltung weiter, kein Sprung beim Zugreifen
                elif tt < tL: u = (tt - tR) / (tL - tR); tg = np.array([pL[0] + (.10 if s > 0 else -.03), pL[1] + s * .085, FLOOR + robot.ANK]); off = (f_ * .20 - up * .20) * (1 - sstep(u, .1, .95)) + (tg - hp) * sstep(u, .1, .95); off = norm(off) * min(np.linalg.norm(off), .30); pt = -.2 * (1 - u)
                elif tt < tS: u = (tt - tD) / (tS - tD); off = -f_ * (.12 + .16 * u) - up * (.22 * (1 - u) - .03 * u) + (0, 0, .03 * s * u); pt = .5 + .9 * u; e = sstep(tt, tD - .05, tD + .19); off = off * e + last[s] * (1 - e)        # Absprung: Fuesse loesen sich weich aus dem letzten Schritt
                else: u = min(1, (tt - tS) / .35); w = math.exp(-(tt - tS) * 3.2); off = -f_ * .285 + left(y_) * s * .035 + up * (-.095 + (.13 + .04 * s) * w * abs(math.sin((tt - tS) * 9 + s))); pt = 1.45
                fp = hp + off; fp[2] = max(fp[2], FLOOR + (robot.ANK if tt < tS else .045)); A.foot[s][i] = T(*fp) @ R("z", y_) @ R("x", pt); A.toe[s][i] = .2 if tt < tS else -.15
            if tt >= tD: A.knee[s][i] = (.12 * s, -.35, -1)
            if tG <= tt < tR: A.knee[s][i] = (.12 * s, -1, .1)
    # --- Kugel
    f = lambda k: np.interp(t, r["t"], r[k]); O = np.stack([f("x"), np.full(n, RAIL_Y), f("z")], 1); roll = f("roll")
    ic = np.array([np.interp(tC, r["t"], r[k]) for k in ("x", "z")]); pc = np.array([ic[0], RAIL_Y, ic[1]]); vc = np.array([2.0, 0, -(tC - r["free_t"]) * G])
    # nach dem Fang: gedaempfte Feder (Arm gibt nach, holt zurueck)
    rest = np.array([-1.83, 1.10, FLOOR + .03]); x_, v_ = pc.copy(), vc.copy() * .42; Oc = {}; dt = 1 / 480; tt = tC; hist = [(tC, x_.copy())]
    lift = lambda q: float(sstep(q, 10.68, 11.02)) * np.array([-.13, .05, .27])
    while tt < 12.6: v_ += ((rest + lift(tt) - x_) * 210 - v_ * 15) * dt; x_ = x_ + v_ * dt; tt += dt; hist.append((tt, x_.copy()))
    ht = np.array([h[0] for h in hist]); hp_ = np.array([h[1] for h in hist])
    for i, tt in enumerate(t):
        if tt >= tC: O[i] = [np.interp(tt, ht, hp_[:, k]) for k in range(3)]; roll[i] = np.interp(tC, r["t"], r["roll"]) + .35 * (1 - math.exp(-(tt - tC) * 5))
    if Ofix is not None: O = Ofix
    sh.orb = O; sh.orbr = np.array([R("y", a + .4) @ R("x", .5) for a in roll]); sh.spin = np.array([R("y", a * .35) @ R("z", .5) for a in roll]); sh.log.append(dict(t=tC, kind="catch", pos=pc.tolist(), power=1.0))
    # --- Arme: Lauf-Gegenschwung (FK) + Greifen
    A.armL = np.stack([.25 + .85 * swg[:, 0] * run, np.full(n, .22), .45 + .95 * run, 0 * t], 1); A.armR = np.stack([.25 + .85 * swg[:, 1] * run, np.full(n, .22), .45 + .95 * run, 0 * t], 1)
    wm = K(t, (7.2, 0), (7.34, 1), (7.6, 1), (7.72, 0)); wa = (t - 7.3) * 11                      # Rudern an der Kante
    brk = K(t, (5.35, 0), (5.62, 1), (6.0, .8), (6.4, 0))
    for arm, s in ((A.armL, 1), (A.armR, -1)):
        arm[:, 0] += wm * (.9 + 1.15 * np.sin(wa + (0 if s > 0 else 2.6))) - brk * .55 - K(t, (7.48, 0), (7.68, 1.0), (tJ, .9), (tJ + .20, 0)); arm[:, 1] += wm * (.75 + .35 * np.cos(wa)) + brk * .85 + K(t, (.55, 0), (.68, .55), (.95, .35), (1.2, 0)); arm[:, 2] += -wm * .2 - brk * .1
        arm += (smooth(arm, 1.35) - arm) * K(t, (6.85, 0), (7.05, 1), (8.0, 1), (8.2, 0), (9.45, 0), (9.65, 1), (10.2, 1), (10.4, 0))[:, None]      # Traegheit der Arme an der Kante
    H = {"L": A.tgt["L"], "R": A.tgt["R"]}
    wl = np.maximum(K(t, (.55, 0), (.62, .8), (.80, 1.0), (1.05, 1.0), (1.3, 0)), K(t, (3.95, 0), (4.2, .85), (4.62, .85), (4.85, 0))); wr = K(t, (.55, 0), (.62, .7), (.85, .75), (1.0, 0))
    for i, tt in enumerate(t):
        y_ = A.yaw[i]; f_, l_ = fwd(y_), left(y_); o = O[i]
        if tt < tJ:
            sh_ = pos[i] + np.array([0, 0, .31]) + l_ * .19; d = norm(o + (0, 0, .02) - sh_); H["L"][i] = hand(sh_ + d * .335, norm(d + np.array([0, 0, .15])), norm(np.array([0, 0, -1.0]) + d * .2 + l_ * .0)); A.tw["L"][i] = wl[i]
            sh2 = pos[i] + np.array([0, 0, .31]) - l_ * .19; d2 = norm(o - sh2); H["R"][i] = hand(sh2 + d2 * .30, d2, norm(np.array([0, 0, -1.0]) + l_ * .5)); A.tw["R"][i] = wr[i]
        elif tt < tR + .06:                                 # beide Haende an der Kette
            g = np.array([np.interp(tt, Ts, Pc[:, -1, k]) for k in range(3)]); g2 = np.array([np.interp(tt, Ts, Pc[:, -2, k]) for k in range(3)]); ax = norm(g2 - g); w = sstep(tt, tJ + .02, tG - .03) * (1 - sstep(tt, tR - .02, tR + .06))
            H["L"][i] = hand(g + ax * .035 - l_ * -.022, norm(ax * .75 - l_ * .5 + f_ * .25), norm(f_ * .3 - l_)); H["R"][i] = hand(g - ax * .055 - l_ * .022, norm(ax * .75 + l_ * .5 + f_ * .25), norm(f_ * .3 + l_)); A.tw["L"][i] = A.tw["R"][i] = w
        elif tt >= tD - .16:
            w = sstep(tt, tD - .16, tD + .20)
            Ow = O[i] if tt >= 10.26 else np.array([-2.2, 1.14, FLOOR + .1]); app = sstep(tt, 10.24, tC); aimp = (1 - app) * (pos[i] + f_ * .62 + l_ * .12 + np.array([0, 0, .02])) + app * Ow
            sR = pos[i] + f_ * .30 - l_ * .17; aimp = (1 - app) * (pos[i] + f_ * .60 - l_ * .20 + np.array([0, 0, .02])) + app * Ow; d = norm(aimp - sR)
            under = norm(np.array([-.36, -.52, -.78])); palmv = norm(np.array([.80, .45, -.05]))
            c = (1 - app) * (aimp - d * .04) + app * (O[i] + under * (ORB_R + .018) - palmv * .036)
            H["R"][i] = hand(c, norm((1 - app) * d + app * palmv), norm((1 - app) * np.array([.2, .2, -1.0]) + app * -under)); A.tw["R"][i] = w
            ed = np.array([-2.62, .885, FLOOR + .014]); H["L"][i] = hand(ed + (.0, -.045, .024), norm(np.array([-.10, 1, -.12])), np.array([0, 0, -1.0])); A.tw["L"][i] = sstep(tt, tS + .02, tS + .24); w2 = float(sstep(tt, 10.76, 11.04))
            if w2 > 0:                                          # linke Hand loest sich vom Rand und umfasst die Kugel von aussen
                u = norm(np.array([-.90, .30, .16])); fg = np.array([.45, .85, -.25]); fg = norm(fg - u * np.dot(fg, u)); H2 = hand(O[i] + u * (ORB_R + .025 + .10 * (1 - w2)) - fg * .036, fg, -u); H["L"][i] = robot.lerpm(H["L"][i], H2, w2)
    # --- Gesicht
    lookp = np.zeros((n, 3)); W3 = lambda *q: np.array(q, float); bobp = np.array([[PEND["x"], PEND["L"] * math.sin(a), PEND["pz"] - PEND["L"] * math.cos(a)] for a in f("th")]); ch = np.array([[np.interp(tt, Ts, Pc[:, -1, k]) for k in range(3)] for tt in t])
    seq = [(0, "o"), (3.02, "g"), (3.62, "o"), (4.95, "b"), (5.98, "p"), (6.18, "d"), (6.60, "o"), (7.28, "a"), (7.44, "o"), (7.58, "c"), (8.10, "o"), (10.98, "h"), (12.9, "h")]
    src = {"o": O, "g": np.tile(W3(-16.2, -2.3, 1.7), (n, 1)), "b": bobp, "p": np.tile(W3(-11.3, 1.5, -.3), (n, 1)), "d": np.tile(W3(-9.3, 0, -1.4), (n, 1)), "a": np.tile(W3(-9.5, .2, -3), (n, 1)), "c": ch, "h": .55 * O + .45 * np.array([-1.0, 2.2, .1])}
    for i, tt in enumerate(t): j = max(k for k in range(len(seq)) if seq[k][0] <= tt); lookp[i] = src[seq[j][1]][i]
    A.look = smooth(lookp, 1.4); A.hdmin = -1.15; A.lookw = K(t, (0, 1), (10.18, 1), (10.36, .22), (10.56, .25), (10.76, .60), (11.05, .95), (13, 1)); A.hd[:, 1] += K(t, (0, 0), (10.16, 0), (10.34, -1.05), (10.58, -.88), (10.90, -.12), (11.1, 0), (13, 0))
    A.iris = K(t, (0, .75), (.65, .95), (1.1, .6), (3.0, .55), (3.1, .8), (3.6, .55), (4.72, .6), (4.85, .95), (5.75, 1.0), (6.1, .75), (7.25, .9), (7.5, .6), (8.0, .85), (9.4, .6), (10.2, .9), (10.5, .95), (11.0, .55), (12, .5))
    A.lidU = K(t, (0, -.15), (.62, -.32), (1.05, 0), (1.3, .22), (3.0, .2), (3.12, -.2), (3.6, .22), (4.75, -.28), (5.66, -.3), (5.74, .75), (5.92, .6), (6.02, -.3), (6.5, .25), (7.24, -.3), (7.52, .1), (7.7, .30), (8.0, -.1), (9.3, .25), (tD, .3), (10.42, -.28), (10.85, -.1), (10.98, .85), (11.08, .85), (11.22, .10), (12, .1))
    A.lidL = K(t, (0, 0), (1.3, .15), (3.0, .15), (3.1, 0), (4.7, .1), (5.68, .0), (5.76, .5), (5.95, .1), (6.5, .2), (7.3, 0), (7.6, .25), (9.4, .2), (10.20, .05), (10.36, -.25), (10.50, -.20), (10.62, 0), (11.05, .45), (11.2, .2), (12, .2))
    e1 = K(t, (0, (.15, .25)), (.65, (.05, .10)), (1.1, (.55, .5)), (1.8, (.95, .55)), (3.05, (.3, .3)), (3.7, (.95, .55)), (4.75, (.1, .15)), (5.4, (.4, .3)), (5.74, (1.25, .7)), (6.0, (.2, .5)), (6.5, (.7, .5)), (7.3, (.1, .9)), (7.7, (.8, .5)), (8.4, (.7, .5)), (9.4, (.9, .5)), (tS, (1.2, .5)), (10.7, (.3, .4)), (11.3, (.7, .9)), (12, (.7, .9))); A.earL = e1.copy(); A.earR = e1 * (1.0, 1.05) + (.05, .03)
    wd = np.exp(-((bobp[:, 1] - 0) / 1.1) ** 2) * (t < 6.2) * np.exp(-((pos[:, 0] + 11.4) / 1.2) ** 2); A.wind[:, 0] = -7.0 * wd; A.key = np.cumsum(.05 + .11 * run + .05 * (t > tG))
    A.curl["L"] = K(t, (0, .2), (.7, .05), (1.1, .4), (3.9, .4), (4.2, .05), (4.7, .1), (5, .4), (7.3, .1), (7.7, .3), (tG - .05, .1), (tG + .02, .95), (tR - .04, .95), (tR + .05, .2), (9.6, .5), (tD, .1), (tS, .05), (tS + .22, .70), (10.72, .70), (10.82, .05), (11.05, .35), (12, .35)); A.curl["R"] = K(t, (0, .2), (.7, .05), (1.1, .4), (5.3, .4), (5.6, .05), (6.4, .4), (7.3, .1), (7.7, .3), (tG - .05, .1), (tG + .02, .95), (tR - .04, .95), (tR + .05, .2), (9.6, .5), (tD, .1), (tC - .04, .05), (tC + .05, .52), (12, .52))
    A.finish()
    if it < 3: return s3(push_out(A.poses, O, t > 10.62, tol=.008), it + 1)      # Kugel liegt an Gesicht und Bauch an, statt einzudringen
    hang(A.poses, np.where((t >= tG - .02) & (t < tR))[0]); fit_fingers(A.poses, O); sh.robot = A.poses; sh.act = A
    # --- Kamera: eine Fahrt
    mid = smooth(pos * .56 + O * .44, 9); mid[:, 1] = K(t, (0, .75), (1.6, .45), (5, .4), (9.5, .5), (10.4, .85), (12, .95)); mid[:, 2] = K(t, (0, -.02), (1.6, -.12), (2.5, -.10), (3.1, .34), (3.8, .40), (4.6, .02), (5.6, .02), (6.4, -.30), (7.3, -.22), (8.1, -.02), (9.0, -.22), (9.8, -.36), (10.45, -.62), (10.85, -.58), (11.25, -.38), (12, -.34))
    off = K(t, (0, (2.15, 1.75, .16)), (.95, (2.1, 1.95, .20)), (1.8, (1.75, 2.6, .30)), (2.7, (1.2, 3.1, .10)), (3.3, (1.05, 3.5, -.15)), (3.9, (1.2, 3.4, -.10)), (4.7, (1.75, 2.95, .20)), (5.55, (2.35, 2.45, .16)), (6.2, (2.25, 2.7, .75)), (7.2, (1.5, 3.15, 1.0)), (8.1, (1.1, 3.35, .35)), (9.0, (1.35, 3.1, .20)), (9.75, (1.75, 2.30, .10)), (10.35, (1.25, 1.95, -.02)), (10.95, (1.02, 1.86, .10)), (12, (.95, 1.80, .10)))
    tgt = mid; cam = mid + off
    cam, tgt = smooth(cam, 5), smooth(tgt, 4); kick = sum(np.exp(-np.maximum(t - q, 0) * 7) * (t >= q) * p * np.sin((t - q) * 62)[:] for q, p in ((hit, .022), (tL, .008), (tS, .010)))
    cam[:, 2] += kick; tgt[:, 2] -= kick * .6
    sh.cam = np.array([bl.look(c, g, .012 * math.sin(tt * .9)) for c, g, tt in zip(cam, tgt, t)]); sh.lens = K(t, (0, 38), (1.6, 35), (3.0, 28), (4.0, 28), (4.9, 32), (5.75, 31), (6.5, 29), (7.4, 29), (8.4, 31), (9.4, 33), (10.2, 33), (10.7, 36), (12, 38))
    sh.focus = np.array([np.linalg.norm(c - p) for c, p in zip(cam, .5 * (pos + (0, 0, .3)) + .5 * O)]); sh.fstop = K(t, (0, 14), (1.5, 20), (9.8, 20), (10.6, 15), (12, 14))
    sh.tsim = t; return sh


# ==================================================================== gemeinsame Helfer
_V = None
def rverts():
    """Eckpunkte der Figurenteile (einmal je Prozess) fuer Kontaktberechnungen."""
    global _V
    if _V is None: _V = {k: (lambda v: v[np.random.RandomState(0).permutation(len(v))[:1400]])(g.verts()) for k, g in robot.build().items()}
    return _V


def depth(W, k, o): v = rverts()[robot.mesh_of(k)] @ W[k][:3, :3].T + W[k][:3, 3] - o; d = np.linalg.norm(v, axis=1); j = int(np.argmin(d)); return ORB_R - d[j], v[j] / max(d[j], 1e-6)


def fit_fingers(poses, O, tol=.002):
    """Finger legen sich an: Kruemmung wird je Bild so weit geoeffnet, dass Finger und Daumen die Kugel beruehren, aber nicht durchdringen."""
    n = len(poses); ch = {k: np.full(n, np.nan) for k in ("curlL", "curlR", "thumbL", "thumbR")}
    for i, p in enumerate(poses):
        W = robot.solve(p)
        for sd in "LR":
            if np.linalg.norm(W["hand" + sd][:3, 3] - O[i]) > ORB_R + .16: continue
            for key, parts in (("curl", ("f1a", "f2a", "f1b", "f2b")), ("thumb", ("tha", "thb"))):
                c0 = float(p["curl" + sd]); bad = lambda c: max(depth(robot.solve({**p, key + sd: c, **({"thumb" + sd: 0.0} if key == "curl" else {})}), k + sd, O[i])[0] for k in parts) > tol
                if not bad(c0): continue
                a, b = -.75, c0
                for _ in range(6): m = .5 * (a + b); a, b = (a, m) if bad(m) else (m, b)
                ch[key + sd][i] = a
    for key, c in ch.items():
        base = np.array([float(p["curl" + key[-1]]) for p in poses]); on = ~np.isnan(c)
        if on.any(): x = np.where(on, c, base); q = smooth(x, 1.0); x = np.where(on, np.minimum(x, q), q); [p.__setitem__(key, float(v)) for p, v in zip(poses, x)]
        elif key.startswith("thumb"): [p.__setitem__(key, float(v)) for p, v in zip(poses, base)]


def hang(poses, idx, lead=5):
    """Haengt die Figur an ihren Haenden auf: Koerper (samt Fuessen) so verschieben, dass beide Haende ihr Ziel erreichen; davor weich eingeblendet."""
    D = np.zeros((len(poses), 3)); mv = lambda p, d: {**p, "pos": np.asarray(p["pos"]) + d, **{k: T(*d) @ p[k] for k in ("footL", "footR") if p.get(k) is not None}}
    for i in idx:
        for _ in range(12):
            W = robot.solve(mv(poses[i], D[i])); r = [poses[i][k][:3, 3] - W[k][:3, 3] for k in ("handL", "handR")]; r = max(r, key=np.linalg.norm)
            if np.linalg.norm(r) < .002: break
            D[i] += r
    a = idx[0]; Q = D.copy(); Q[a:] = smooth(D[a:], .8); Q[a:a + 2] = np.where(np.linalg.norm(Q[a:a + 2], axis=1, keepdims=True) < np.linalg.norm(D[a:a + 2], axis=1, keepdims=True), D[a:a + 2], Q[a:a + 2])
    for j in range(1, lead + 1): u = 1 - j / (lead + 1); Q[a - j] = Q[a] * u * u * (3 - 2 * u)
    for i in range(a - lead, len(poses)):
        if np.linalg.norm(Q[i]) > 1e-5: poses[i] = mv(poses[i], Q[i])


def push_out(poses, O, mask, keys=("torso", "head", "lidL", "lidU", "lens"), tol=.004):
    """Kugel aus dem Koerper schieben, bis sie nur noch anliegt; Verschiebung zeitlich geglaettet."""
    D = np.zeros_like(O)
    for i, p in enumerate(poses):
        if not mask[i]: continue
        W = robot.solve(p); o = O[i].copy()
        for _ in range(25):
            d, nrm = max((depth(W, k, o) for k in keys), key=lambda e: e[0])
            if d < -tol: break
            o -= nrm * (d + tol + .002)
        D[i] = o - O[i]
    return O + smooth(D, 2.0)


def blend_pose(p, q, w):
    o = dict(p)
    p = dict(p)
    for sd in "LR":                                             # IK-Ziel nur auf einer Seite vorhanden: andere Seite aus der geloesten Pose
        k = "hand" + sd
        if p.get(k) is None and q.get(k) is not None: p[k] = robot.solve(p)[k]
        elif q.get(k) is None and p.get(k) is not None: q = {**q, k: robot.solve(q)[k]}
    for k, v in p.items():
        a, b = v, q.get(k)
        if k.startswith("foot") or a is None or b is None or k == "key": continue
        if k.startswith("hand"): o[k] = robot.lerpm(np.asarray(a), np.asarray(b), w)
        elif k == "stem": o[k] = [tuple(np.asarray(x) * (1 - w) + np.asarray(y) * w) for x, y in zip(a, b)]
        else: o[k] = np.asarray(a, float) * (1 - w) + np.asarray(b, float) * w
    return o


def idle_mech(sh, t_sim):
    """Mechanik in Ruhe bzw. im Zustand der Simulationszeit t_sim (Konstante oder Feld)."""
    r = sim.chain_reaction(12.0 if np.max(t_sim) < 12 else float(np.max(t_sim)) + .5); mech_tracks(sh, r, np.broadcast_to(np.asarray(t_sim, float), (sh.m,)).copy()); return r


def static_swing(sh):
    P = np.array([[SWING["x"], SWING["y"], SWING["pz"] - SWING["L"] * i / 39] for i in range(40)]); L = sim.rope_links(P)
    for i, M in enumerate(L): sh.tr[f"sl{i}"] = np.array([M] * sh.m)


def after_state(sh, t0):
    """Zustand nach der Plansequenz: Platten fehlen, Stuetze weg, Pendel und Kette schwingen aus."""
    r = idle_mech(sh, t0 + sh.t)
    for k in range(NP): sh.tr[f"plate{k}"] = np.array([T(0, 0, -200)] * sh.m)
    a = .10 * np.exp(-(t0 + sh.t - 9) * .12); P = []
    for tt, q in zip(sh.t, a * np.sin((t0 + sh.t) * 1.9)): P.append(sim.rope_links(np.array([[SWING["x"] + math.sin(q) * SWING["L"] * i / 39, SWING["y"], SWING["pz"] - math.cos(q) * SWING["L"] * i / 39] for i in range(40)])))
    P = np.array(P)
    for i in range(39): sh.tr[f"sl{i}"] = P[:, i]
    sh.tr["post"] = np.array([T(0, 0, -200)] * sh.m); return r


def two_hands(A, O, t, w, yaw, spread=1.0, up=0.0):
    sp = np.broadcast_to(np.asarray(spread, float), t.shape)
    for i in range(len(t)):
        for s, sd in ((1, "L"), (-1, "R")): A.tgt[sd][i] = grip(O[i], yaw[i], s, sp[i], up); A.tw[sd][i] = np.broadcast_to(w, t.shape)[i]


NEST_ORB = np.array([-23.86, .62, FLOOR + .665])
_s3 = None


def get_s3():
    global _s3
    if _s3 is None: _s3 = s3()
    return _s3


def nest_actor(t, lean=0.0):
    A = Actor(t); n = len(t); A.pos[:] = (-23.36, .305, FLOOR + .315); A.yaw[:] = 4.15; return A


# ==================================================================== S1 - Makro: das Auge erwacht
def s1():
    sh = Shot("s1"); t = sh.t; n = sh.m; A = nest_actor(t); idle_mech(sh, 0.0); static_swing(sh)
    A.pos[:, 2] = FLOOR + .285 + .004 * np.sin(t * 2.1); A.pitch[:] = .08; A.sp[:, 0] = .10 + .012 * np.sin(t * 2.1)
    O = np.tile(NEST_ORB, (n, 1)); sh.orb = O; sh.orbr = np.array([R("x", .4) @ R("y", .2)] * n); sh.spin = np.array([R("y", .1 * x) for x in t]); sh.orbl = K(t, (0, .02), (.28, .03), (.36, .42), (.44, .10), (.58, .16), (.72, .75), (.84, .38), (1.15, .95), (2.1, 1.0))
    A.look = np.tile(NEST_ORB + (0, 0, .02), (n, 1)); A.lookw = K(t, (0, .72), (.7, .80), (1.3, 1.0), (3, 1.0)); A.hd[:, 2] = K(t, (0, .10), (.8, .06), (1.5, -.07), (2.2, -.09))
    A.iris = K(t, (0, .10), (.36, .12), (.50, .34), (.72, .30), (.86, .62), (1.12, .90), (1.40, .52), (1.62, .60), (2.2, .56)); A.lidU = K(t, (0, .92), (.36, .88), (.52, .62), (.70, .66), (.95, .20), (1.25, -.06), (2.2, -.14)); A.lidL = K(t, (0, .55), (.4, .5), (.95, .12), (1.3, 0), (2.2, 0))
    A.earL[:] = K(t, (0, (1.1, 1.2)), (.7, (.9, 1.0)), (1.5, (.2, .3)), (3, (.2, .3))); A.earR[:] = A.earL + .05
    for i in range(n):
        for s in (1, -1): A.foot[s][i] = T(*(np.array([-23.36, .305, FLOOR + robot.ANK]) + left(4.15) * s * .09)) @ R("z", 4.15 + .12 * s)
    A.finish(); sh.robot = A.poses; H = np.array([robot.solve(p)["head"] for p in A.poses]); E = np.array([(h @ np.array([*(robot.EYE + (0, -.05, 0)), 1]))[:3] for h in H]); F_ = -H[:, :3, 1]; X = H[:, :3, 0]; Z = H[:, :3, 2]
    e0 = smooth(E, 5); f0 = smooth(F_, 5); x0 = smooth(X, 5); z0 = smooth(Z, 5); d = K(t, (0, .330), (2.1, .255)); sd = K(t, (0, -.215), (2.1, -.120)); hz = K(t, (0, .070), (2.1, .045))
    cam = e0 + f0 * d[:, None] + x0 * sd[:, None] + z0 * hz[:, None]; sh.cam = np.array([bl.look(c, e, -.05, up=(0, 0, 1)) for c, e in zip(cam, e0 - f0 * .02)]); sh.lens = K(t, (0, 46), (2.1, 47)); sh.focus = np.linalg.norm(cam - (e0 - f0 * .005), axis=1); sh.fstop[:] = 22.0
    sh.g["eye"] = K(t, (0, .006), (.36, .01), (.55, .03), (.9, .075), (2.2, .11)); sh.log += [dict(t=.36, kind="flicker", pos=NEST_ORB.tolist(), power=.4), dict(t=.72, kind="flicker", pos=NEST_ORB.tolist(), power=.8), dict(t=.9, kind="iris", pos=NEST_ORB.tolist(), power=1)]
    return sh


# ==================================================================== S2 - Fund: aufheben, staunen, die Kugel springt davon
def s2():
    sh = Shot("s2"); t = sh.t; n = sh.m; A = nest_actor(t); r = idle_mech(sh, np.maximum(0, t - 2.525)); static_swing(sh); t0 = 2.525; tp = 2.10; tl = 2.155
    # Kugel: Mulde -> Haende -> Sprung -> Schiene
    held = np.array([-23.535, .635, FLOOR + .648]); O = K(t, (0, NEST_ORB), (.74, NEST_ORB), (.98, NEST_ORB + (.02, -.01, .045)), (1.36, held + (-.03, .0, .015)), (1.62, held), (4, held + (0, 0, .012))); O += (.004 * np.sin(t * 27) * sstep(t, 1.7, 2.0))[:, None] * np.array([1, .6, .3])
    p0 = held + (0, 0, .01); p1 = np.array([np.interp(0, r["t"], r["x"]), RAIL_Y, float(orb_z(-23.45))]); Tf = t0 - tl; v0 = (p1 - p0) / Tf; v0[2] += .5 * G * Tf; roll = np.zeros(n)
    for i, tt in enumerate(t):
        if tl <= tt < t0: d = tt - tl; O[i] = p0 + v0 * d - np.array([0, 0, .5 * G * d * d]); roll[i] = d * 2.2
        elif tt >= t0: O[i] = [np.interp(tt - t0, r["t"], r["x"]), RAIL_Y, np.interp(tt - t0, r["t"], r["z"]) + .035 * math.exp(-(tt - t0) * 9) * abs(math.sin((tt - t0) * 16))]; roll[i] = Tf * 2.2 + np.interp(tt - t0, r["t"], r["roll"])
    sh.orb = O; e = roll[-1]; r3 = np.interp(S3T0, r["t"], r["roll"]) + .4; sh.orbr = np.array([R("y", a - e + r3) @ R("x", .5) for a in roll]); sh.spin = np.array([R("y", (a - e) * .35 + .35 * (r3 - .4)) @ R("z", .5) for a in roll])
    sh.orbl = K(t, (0, 1.0), (1.3, 1.05), (1.85, 1.15), (tp - .05, 1.3), (tp + .04, 3.4), (tp + .2, 1.9), (2.6, 1.15), (3.2, 1.0)); sh.log += [dict(t=.72, kind="touch", pos=NEST_ORB.tolist(), power=.4), dict(t=tp, kind="pulse", pos=held.tolist(), power=1.0), dict(t=t0, kind="rail_land", pos=p1.tolist(), power=.8)]
    # Koerper
    bx = K(t, (0, (-23.365, .31)), (.9, (-23.37, .315)), (1.4, (-23.345, .30)), (tp, (-23.34, .295)), (tp + .16, (-23.285, .25)), (2.45, (-23.31, .28)), (3.2, (-23.35, .30))); A.pos[:, 0], A.pos[:, 1] = bx[:, 0], bx[:, 1]
    A.pos[:, 2] = FLOOR + .325 + K(t, (0, -.035), (.75, -.05), (1.2, .0), (1.6, .008), (tp, .004), (tp + .10, -.05), (2.5, .0), (2.85, .012), (3.2, .008))
    A.yaw = K(t, (0, 4.15), (.85, 4.15), (1.45, 3.70), (2.12, 3.66), (2.75, 2.75), (3.13, 2.32), (4, 2.30)); A.pitch = K(t, (0, .10), (.70, .22), (1.3, .03), (1.9, .0), (tp, -.01), (tp + .10, -.24), (2.42, -.06), (2.8, .06), (3.15, -.10)); A.sp[:, 0] = K(t, (0, .12), (.70, .24), (1.35, .05), (1.9, .02), (tp + .12, -.20), (2.5, .02), (3.2, -.06)); A.sp[:, 1] = K(t, (0, 0), (1.3, .03), (1.8, -.04), (2.2, 0))
    W = Steps(lambda x: np.array([*[np.interp(x, t, bx[:, k]) for k in (0, 1)], 0.0]), lambda x: np.interp(x, t, A.yaw), [(.88, 1.42, 3.8, .60, .03, 1), (2.16, 3.0, 4.4, .56, .05, -1)], .09)
    f0 = np.array([-23.36, .305]); W.build({1: (*(f0 + left(4.15)[:2] * .09), 4.27), -1: (*(f0 - left(4.15)[:2] * .09), 4.03)}); 
    for s, q in ((1, (-23.37, .39, math.pi / 2 + .75)), (-1, (-23.31, .20, math.pi / 2 + .6))): a = W.st[s][-1]; W.st[s][-1] = (a[0], a[1], np.array(q), *a[3:])
    for i, tt in enumerate(t):
        for s in (1, -1): A.foot[s][i], A.toe[s][i], _ = W.foot(tt, s)
    w = K(t, (0, .75), (.35, 1), (tl, 1), (tl + .16, .55), (2.42, 0)); two_hands(A, np.where((t < tl)[:, None], O, p0), t, w, A.yaw, K(t, (0, 2.3), (.4, 1.75), (.74, 1.0), (tl, 1.0), (tl + .12, 1.9), (4, 2.2)))
    A.armL[:] = K(t, (0, (.5, .3, .6, 0)), (tl, (.6, .5, .9, 0)), (2.35, (.95, .75, .5, 0)), (3.2, (1.2, .5, .25, 0))); A.armR[:] = A.armL * (.95, 1.1, 1.1, 1)
    c = K(t, (0, .10), (.6, .14), (.80, .38), (tl, .36), (tl + .08, .0), (2.6, .05), (3.2, .1)); A.curl["L"], A.curl["R"] = c, c * .95
    lk = O.copy(); A.look = smooth(lk, 1.0); A.hd[:, 2] = K(t, (0, -.09), (.8, -.05), (1.25, .10), (1.62, .20), (1.95, .16), (tp + .1, -.05), (2.6, -.1), (3.2, -.06)); A.up[:] = K(t, (0, 0), (1.3, .006), (1.7, .014), (tp, .012), (tp + .1, -.004), (2.5, .01), (3.2, .008))
    A.iris = K(t, (0, .56), (.8, .62), (1.3, .72), (1.8, .82), (tp, .80), (tp + .07, .22), (2.25, .45), (2.6, .9), (3.2, .95)); A.lidU = K(t, (0, -.14), (.8, .06), (1.3, -.10), (1.75, -.2), (tp + .02, -.2), (tp + .08, .8), (2.2, .45), (2.38, -.34), (3.2, -.32)); A.lidL = K(t, (0, 0), (1.2, .1), (1.7, .22), (tp, .2), (tp + .08, .5), (2.3, 0), (3.2, 0)); A.lidr = K(t, (0, 0), (1.4, .06), (1.9, .08), (2.2, 0))
    A.earL[:] = K(t, (0, (.25, .35)), (.75, (.45, .65)), (1.35, (.10, .20)), (1.8, (.0, .12)), (tp + .02, (.0, .1)), (tp + .14, (1.1, 1.1)), (2.5, (.15, .2)), (3.2, (.05, .10))); A.earR[:] = K(t, (0, (.3, .4)), (.75, (.5, .6)), (1.45, (.12, .45)), (1.85, (.05, .5)), (tp + .02, (.0, .4)), (tp + .16, (1.15, 1.0)), (2.5, (.2, .3)), (3.2, (.05, .13)))
    A.lean_l[:] = K(t, (0, (.0, 0)), (.9, (.06, 0)), (1.6, (.17, .02)), (2.0, (.18, .02)), (2.3, (0, 0)), (4, (0, 0))); A.key = np.cumsum(.03 + .10 * sstep(t, 2.0, 2.3)); A.finish(); fit_fingers(A.poses, O)
    e3 = get_s3(); q = e3.robot[1]; sh.robot = [blend_pose(p, q, float(sstep(tt, 2.72, 3.10))) if tt > 2.72 else p for p, tt in zip(A.poses, t)]
    cam = K(t, (0, (-24.50, 1.52, -.02)), (1.0, (-24.46, 1.50, .02)), (1.9, (-24.36, 1.46, .08)), (2.4, (-24.42, 1.62, .16)), (3.2, (-24.50, 1.80, .18))); tg = K(t, (0, (-23.62, .46, -.13)), (.9, (-23.60, .43, -.09)), (1.7, (-23.44, .42, -.01)), (tp, (-23.43, .44, .01)), (2.5, (-23.38, .60, .03)), (3.2, (-23.26, .64, -.02))); cam, tg = smooth(cam, 3), smooth(tg, 3)
    sh.cam = np.array([bl.look(a, b, .015) for a, b in zip(cam, tg)]); sh.lens = K(t, (0, 33), (1.8, 36), (2.4, 31), (3.2, 29)); hd = np.array([robot.solve(p)["head"][:3, 3] for p in sh.robot]); fw = K(t, (0, .7), (1.0, .4), (1.6, .12), (4, .12)); sh.focus = np.linalg.norm(cam - (O * fw[:, None] + hd * (1 - fw[:, None])), axis=1) * .98; sh.fstop[:] = 12.0
    sh.g["eye"] = K(t, (0, .20), (1.8, .32), (3.2, .5)); return sh


# ==================================================================== S4 - Die Gabe
def s4(O_=None, it=0):
    sh = Shot("s4"); t = sh.t; n = sh.m; A = Actor(t); after_state(sh, 14.0); y0 = math.pi / 2; tc = 1.93; tr_ = 2.05
    px = K(t, (0, -.93), (.95, -.92), (1.16, -.87), (1.5, -.62), (2.05, -.60), (2.35, -.67), (2.8, -.74), (3.3, -.74)); A.pos[:, 0] = px; A.pos[:, 2] = FLOOR + .325 + K(t, (0, -.012), (.6, .0), (1.1, -.015), (1.5, .004), (2.0, .012), (2.4, -.004), (3.2, .006)) ; A.yaw[:] = y0 + K(t, (0, .10), (1, .04), (1.6, 0), (3.2, .04))
    A.pitch = K(t, (0, .02), (.55, .08), (1.0, .06), (1.5, .30), (2.0, .34), (2.4, .06), (2.9, -.06), (3.2, -.07)); A.sp[:, 0] = K(t, (0, .05), (.55, .18), (1.0, .10), (1.5, .20), (2.0, .25), (2.45, .05), (3.0, -.10))
    hug = np.array([-.615, 0, FLOOR + .575]); O = K(t, (0, hug + (.03, 0, .02)), (.42, hug + (-.01, 0, .015)), (.85, hug + (-.012, 0, .012)), (1.12, hug + (.02, 0, .03)), (1.52, (-.20, 0, .035)), (1.80, (-.012, 0, .028)), (tc, (0, 0, 0)), (4, (0, 0, 0))); O[t > tc] = 0; O[:, 0] = np.where(t < 1.12, O[:, 0] + (px + .93) * 1.0, O[:, 0]); O = O if O_ is None else O_; sh.orb = O
    sh.orbr = np.array([R("y", .8 + .5 * float(sstep(x, 1.1, 1.9))) @ R("x", .5) for x in t]); sh.spin = np.array([R("z", x * .25 + 6 * max(0, x - 2.2) ** 2) for x in t]); sh.orbl = K(t, (0, .85), (.6, .72), (1.1, .85), (1.8, 1.1), (tc, 1.25), (2.2, .75), (2.42, .70), (2.55, 3.0), (2.8, 2.2), (3.2, 3.0))
    W = Steps(lambda x: np.array([np.interp(x, t, px), 0, 0.0]), lambda x: y0, [(1.02, 1.52, 3.9, .60, .035, 1), (2.22, 2.68, 4.2, .60, .03, -1)], .085); W.build({1: (-.93, .085, y0 + .14), -1: (-.96, -.085, y0 - .10)})
    for i, tt in enumerate(t):
        for s in (1, -1): A.foot[s][i], A.toe[s][i], _ = W.foot(tt, s)
    two_hands(A, O, t, K(t, (0, 1), (tr_, 1), (2.62, .15), (2.9, 0)), A.yaw, K(t, (0, 1), (tr_, 1), (2.25, 1.35), (2.6, 2.2), (4, 2.2)), K(t, (0, .1), (4, .1))[0]); A.armL[:] = K(t, (0, (.4, .2, .6, 0)), (2.3, (.6, .25, .7, 0)), (2.9, (.35, .30, .9, 0)), (3.2, (.42, .34, 1.1, 0))); A.armR[:] = A.armL * (.9, 1, 1.05, 1)
    c = K(t, (0, .40), (tr_, .38), (2.2, .1), (2.7, .3), (3.2, .5)); A.curl["L"], A.curl["R"] = c, c
    face = np.array([-.35, .55, .12]); hz = np.zeros(3); L = np.zeros((n, 3)); seq = [(-9, "o"), (.30, "h"), (.62, "o"), (1.10, "h"), (1.5, "o"), (2.62, "u"), (9, "u")]; src = {"o": O, "h": np.tile((.0, 0, -.02), (n, 1)), "u": np.tile((.3, -1.0, 1.1), (n, 1))}
    for i, tt in enumerate(t): L[i] = src[seq[max(k for k in range(len(seq)) if seq[k][0] <= tt)][1]][i]
    A.look = smooth(L, 1.8); A.hd[:, 2] = K(t, (0, 0), (.6, -.14), (1.0, -.10), (1.4, 0), (2.1, .08), (2.6, 0)); A.iris = K(t, (0, .6), (.6, .74), (1.1, .6), (2.0, .7), (2.5, .8), (2.58, .35), (3.2, .62)); A.lidU = K(t, (0, .0), (.55, .38), (.70, .8), (.82, .8), (1.0, .32), (1.4, .12), (2.0, .10), (2.45, .0), (2.62, -.3), (3.2, -.34)); A.lidL = K(t, (0, .1), (.6, .34), (1.0, .28), (1.5, .1), (2.5, .1), (2.7, 0)); A.lidr = K(t, (0, 0), (.6, -.1), (1.2, -.04), (2, 0))
    e = K(t, (0, (.35, .4)), (.35, (.15, .2)), (.7, (.75, 1.15)), (1.1, (.7, 1.05)), (1.6, (.4, .5)), (2.1, (.35, .55)), (2.5, (.3, .4)), (2.7, (.0, .08)), (3.2, (-.05, .05))); A.earL[:] = e; A.earR[:] = e * (1, 1.08) + .02; A.key = np.cumsum(np.full(n, .035)); A.lean_l[:, 0] = K(t, (0, .1), (2.2, .1), (2.6, 0), (4, 0)); A.finish()
    if it < 3: return s4(push_out(A.poses, O, t < 1.75, tol=.012), it + 1)
    fit_fingers(A.poses, O); sh.robot = A.poses
    op = K(t, (0, 1), (1.84, 1), (tc + .10, .06), (tc + .16, .0), (4, 0)); cl = np.array([Scene_claws(o) for o in op])
    for k in range(4): sh.tr[f"claw{k}"] = cl[:, k]
    cam = K(t, (0, (.62, 1.55, .20)), (1.6, (.70, 1.36, .12)), (2.4, (.74, 1.36, .02)), (3.2, (.70, 1.62, -.16))); tg = K(t, (0, (-.62, 0, -.07)), (1.1, (-.52, 0, -.06)), (1.8, (-.32, 0, -.03)), (2.5, (-.30, 0, -.02)), (3.2, (-.34, -.1, .16))); cam, tg = smooth(cam, 3), smooth(tg, 3); sh.cam = np.array([bl.look(a, b, -.012) for a, b in zip(cam, tg)]); sh.lens = K(t, (0, 40), (1.7, 38), (2.4, 34), (3.2, 26))
    hd = np.array([robot.solve(p)["head"][:3, 3] for p in A.poses]); fw = K(t, (0, .25), (1.2, .3), (1.8, .75), (2.5, .5), (4, .4)); sh.focus = np.linalg.norm(cam - (O * fw[:, None] + hd * (1 - fw[:, None])), axis=1); sh.fstop[:] = 11.0
    sh.g["front"] = K(t, (0, -5), (2.44, -1), (2.50, 0), (3.17, 3.4), (3.3, 4.2)); sh.g["eye"] = K(t, (0, .6), (.7, .45), (2.4, .4), (2.7, .8), (3.2, 1)); sh.log += [dict(t=tc, kind="claw", pos=[0, 0, 0], power=1), dict(t=2.48, kind="ignite", pos=[0, 0, 0], power=1)]; return sh


def Scene_claws(op, rot=0.0): return [R("z", i * TAU / 4 + TAU / 8 + rot) @ T(.10, 0, -.20) @ R("y", .62 * op) for i in range(4)]


# ==================================================================== Erwachen: gemeinsame Zeitfunktion fuer S5 und S6
def awake_tracks(sh, T0):
    """T0 = Sekunden seit Zuendung am Shotanfang. Drehzahlen laufen an, sobald die Energiefront das Bauteil erreicht."""
    T_ = sh.t + T0; fine = np.arange(-.5, 14, 1 / 96.); front = lambda x: K(np.asarray(x, float), (-1, -5), (0, 0), (.7, 3.4), (1.4, 10), (2.3, 26), (3.4, 40), (7.5, 47), (8.2, 62), (8.9, 130), (9.7, 480), (10.4, 1500), (11.3, 4600), (14, 9000)); sh.g["front"] = front(T_)
    ft = lambda d: float(np.interp(d, front(fine), fine))
    def spin(w, d, tau=1.6):                                   # Winkel = Integral einer sanft anlaufenden Drehzahl, mit kleinem Rueckruck beim Losreissen
        t0 = ft(d); x = np.maximum(T_ - t0, 0); return w * (x - tau * (1 - np.exp(-x / tau))) - .02 * np.sign(w) * np.exp(-x * 6) * (x > 0) * np.sin(x * 30) * .3
    for k, q in enumerate(world.RINGS): a = spin(q["w"] * 1.9, q["ro"], 1.0); sh.tr[f"ring{k}"] = np.array([T(0, q["y"], 0) @ R("x", math.pi / 2) @ R("z", x) for x in a])
    from .world import background
    if not hasattr(awake_tracks, "inst"): INST = []; background({}, INST); awake_tracks.inst = INST
    grp = None
    for i, (k, M, M0, w, a0, R_) in enumerate(awake_tracks.inst):
        if a0 == 0: grp = M0[:3, 3]; d0 = np.linalg.norm(grp)       # erstes Rad einer kaemmenden Gruppe bestimmt den Startzeitpunkt
        a = spin(w * 2.6, d0, 1.3); sh.tr[f"bg{i}"] = np.array([M0 @ R("z", a0 + x) @ S(R_) for x in a])
    op = K(T_, (0, 0), (1.95, 0), (2.10, .012), (2.3, .012), (3.0, .22), (4.2, .86), (4.9, 1.0), (20, 1.0)); sh.irisop = op
    jams = {1: .050, 2: .012, 6: .034, 9: .020}; base = T(0, world.IRIS_Y, 0) @ R("x", math.pi / 2)
    for i in range(world.IRIS_N): sh.tr[f"iris{i}"] = np.array([base @ R("z", i * TAU / world.IRIS_N + .13) @ T(world.IRIS_RP) @ R("z", -(.012 + jams.get(i, 0) * (1 - min(1, o * 12)) + (world.IRIS_OPEN - .012) * o)) for o in op])
    cl = Scene_claws(0.0)
    for k in range(4): sh.tr[f"claw{k}"] = np.array([cl[k]] * sh.m)
    sh.orb = np.zeros((sh.m, 3)); sh.orbr = np.array([R("z", .3) @ R("y", 1.3) @ R("x", .5)] * sh.m); sh.spin = np.array([R("z", x * .25 + 6 * min(max(0, x - 2.2), .92) ** 2 + 11.0 * max(0, x - 3.12)) for x in T_ + 2.48]); sh.orbl = K(T_, (0, .7), (.07, 3.0), (.32, 2.2), (.72, 3.0), (2, 3.6), (5, 3.2), (9, 3.2))
    wk = [K(T_, (0, 0), (ft(abs(q["x"])) + .15, 0), (ft(abs(q["x"])) + 1.1, 1), (20, 1)) for q in world.SIBS]; sh.sibs = [[world.sib_pose(q, float(w), float(x)) for w, x in zip(ws, T_)] for q, ws in zip(world.SIBS, wk)]; sh.g["eye_sib"] = K(T_, (0, 0), (ft(3.5), 0), (ft(3.5) + .5, .9), (20, 1.0)); sh.awake = T_; return T_


def stand_feet(A, x, y, yaw):
    for i in range(A.n):
        for s in (1, -1): p = np.array([x, y, FLOOR + robot.ANK]) + left(yaw) * s * .088; A.foot[s][i] = T(*p) @ R("z", yaw + .12 * s)


# ==================================================================== S5 - Erwachen
def s5():
    sh = Shot("s5"); t = sh.t; n = sh.m; after_state(sh, 17.2); T_ = awake_tracks(sh, .69); A = Actor(t); y0 = K(t, (0, math.pi / 2 + .02), (.5, math.pi / 2), (1.25, .45), (4, .30)); A.yaw = y0
    A.pos[:, 0] = K(t, (0, -.76), (.5, -.78), (1.2, -.84), (4, -.85)); A.pos[:, 1] = K(t, (0, 0), (1.2, -.05), (4, -.06)); A.pos[:, 2] = FLOOR + .325 + K(t, (0, .005), (.6, -.01), (1.1, .0), (2.4, .0), (2.62, -.03), (3.0, -.012), (4, .005))
    W = Steps(lambda x: np.array([*[np.interp(x, t, A.pos[:, k]) for k in (0, 1)], 0.0]), lambda x: np.interp(x, t, y0), [(.42, 1.22, 3.9, .60, .035, -1)], .088); W.build({1: (-.74, .085, math.pi / 2 + .1), -1: (-.77, -.085, math.pi / 2 - .1)})
    for i, tt in enumerate(t):
        for s in (1, -1): A.foot[s][i], A.toe[s][i], _ = W.foot(tt, s)
    A.pitch = K(t, (0, -.07), (.8, -.03), (2.4, -.02), (2.64, -.15), (3.2, -.08), (4, -.03)); A.sp[:, 0] = K(t, (0, -.12), (1, -.10), (2.4, -.12), (2.7, -.18), (4, -.10)); lk = K(t, (0, (.3, -1.0, 1.1)), (.6, (1.5, -3, 3.2)), (1.2, (-1.2, -8, 5)), (2.2, (-1, -14, 2.4)), (4, (-1, -20, 2.0))); A.look = lk
    A.armL[:] = K(t, (0, (.42, .34, 1.1, 0)), (1.0, (.2, .25, .5, 0)), (2.45, (.2, .25, .5, 0)), (2.8, (.3, .5, .7, 0)), (4, (.15, .3, .4, 0))); A.armR[:] = K(t, (0, (.4, .34, 1.1, 0)), (1.0, (.2, .25, .5, 0)), (2.45, (.25, .25, .6, 0)), (2.85, (2.25, .15, 1.25, 0)), (3.5, (2.2, .15, 1.2, 0)), (4, (1.5, .2, 1.0, 0)))
    A.earL[:] = K(t, (0, (.0, .05)), (1, (.1, .2)), (2.45, (.05, .15)), (2.75, (.8, .5)), (4, (.3, .3))); A.earR[:] = A.earL + (.04, .05); A.wind[:, 1] = K(t, (0, 0), (2.4, 0), (2.7, 5.5), (3.3, 3.0), (4, 1.6)); A.key = np.cumsum(K(t, (0, .04), (1, .18), (4, .22))); A.iris[:] = .5; A.finish(); sh.robot = A.poses
    cam = K(t, (0, (-1.05, 1.85, -.42)), (.55, (-1.15, 2.25, -.40)), (1.3, (-1.55, 3.9, -.10)), (2.3, (-2.1, 6.6, .55)), (3.2, (-2.45, 8.6, 1.0)), (4, (-2.6, 9.6, 1.15))); tg = K(t, (0, (-.42, 0, -.02)), (.55, (-.36, -.3, .28)), (1.3, (-.5, -3, 1.0)), (2.3, (-.8, -8, 1.3)), (4, (-1.0, -12, 1.2))); cam, tg = smooth(cam, 4), smooth(tg, 4)
    sh.cam = np.array([bl.look(a, b, .02 * math.sin(x)) for a, b, x in zip(cam, tg, t)]); sh.lens = K(t, (0, 26), (1.0, 22), (2.4, 19), (4, 19)); sh.focus = np.linalg.norm(cam - (-.5, 0, 0), axis=1); sh.fstop = K(t, (0, 11), (1.2, 18), (2.4, 26), (4, 26)); sh.g["eye"] = np.full(n, 1.0); sh.g["core"] = K(t, (0, .3), (1.2, 1.6), (4, 2.4))
    sh.log += [dict(t=1.26, kind="iris_unlock", pos=[0, -27, 0], power=1), dict(t=1.65, kind="iris_open", pos=[0, -27, 0], power=1)]; return sh


# ==================================================================== S6 - Enthuellung
def s6():
    sh = Shot("s6"); t = sh.t; n = sh.m; after_state(sh, 21.0); T_ = awake_tracks(sh, 4.44); A = Actor(t); A.yaw[:] = .10; A.pos[:] = (-.86, -.14, FLOOR + .325); A.pos[:, 2] += .006 * np.sin(t * 2.4); stand_feet(A, -.86, -.14, .10); A.pitch = K(t, (0, -.03), (1.2, -.07), (3, -.05)); A.sp[:, 0] = K(t, (0, -.06), (1.0, -.14), (3, -.12))
    A.look = K(t, (0, (-1.1, -10, 1.6)), (.7, (-1.0, -10, 2.0)), (1.6, (-.8, -12, 4.0)), (4, (-.8, -12, 6.0))); A.hd[:, 2] = K(t, (0, 0), (.9, .07), (1.8, -.03)); A.iris = K(t, (0, .28), (.5, .30), (1.2, .62), (3, .6)); A.lidU = K(t, (0, .52), (.45, .42), (.95, -.02), (1.3, -.18), (1.9, .0), (3, 0)); A.lidL = K(t, (0, .42), (.5, .36), (1.0, .22), (3, .18))
    A.earL[:] = K(t, (0, (.35, .35)), (.8, (.2, .25)), (1.4, (-.05, .10)), (4, (.0, .15))); A.earR[:] = K(t, (0, (.38, .38)), (.95, (.2, .3)), (1.6, (-.02, .16)), (4, (.05, .2))); A.wind[:, 1] = 1.5 + .7 * np.sin(t * 3.1) + .5 * np.sin(t * 5.3)
    A.armR[:] = K(t, (0, (1.5, .2, 1.0, 0)), (.6, (1.0, .2, .9, 0)), (1.3, (.12, .22, .35, 0)), (9, (.12, .22, .35, 0))); A.armL[:] = (.12, .22, .35, 0); A.key = np.cumsum(np.full(n, .20)); A.bloom = K(t, (0, .02), (.28, .12), (1.05, 1.0), (9, 1.0)); A.finish(); sh.robot = A.poses
    # Kamera: logarithmische Rueckfahrt ueber drei Groessenordnungen, ein einziger Schnittfreier Zug
    ld = K(t, (0, math.log(1.42)), (.7, math.log(1.62)), (1.5, math.log(3.2)), (2.4, math.log(11.5)), (3.2, math.log(34)), (4.2, math.log(120)), (5.3, math.log(265)), (6.3, math.log(355)), (7.2, math.log(382)), (8, math.log(386))); d = np.exp(smooth(ld, 5)); k = sstep(np.log(d), math.log(8), math.log(330))
    k2 = sstep(np.log(d), math.log(110), math.log(380)); tg = np.stack([-.80 * (1 - k) - 34 * k2, -.14 + 31 * k2, (FLOOR + .74 + K(t, (0, .075), (.7, .055), (1.7, 0), (9, 0))) * (1 - k) + 20.0 * k], 1); az = K(np.log(d), (0, -.06), (math.log(6), .0), (math.log(30), .03), (math.log(120), -.30), (math.log(290), -.60), (math.log(442), -.74)); el = K(np.log(d), (0, -.04), (math.log(6), .0), (math.log(30), .0), (math.log(120), -.03), (math.log(442), -.012))
    cam = tg + d[:, None] * np.stack([np.sin(az) * np.cos(el), -np.cos(az) * np.cos(el), np.sin(el)], 1); sh.cam = np.array([bl.look(a, b) for a, b in zip(cam, tg)]); sh.lens = K(t, (0, 38), (1.2, 30), (2.6, 24), (4.0, 25), (6, 27), (8, 27)); sh.focus = np.minimum(np.linalg.norm(cam - tg, axis=1), 1e4); sh.fstop = K(t, (0, 12.0), (1.6, 14), (3, 30), (9, 30)); sh.focus[:] = np.where(d < 20, np.linalg.norm(cam - np.array([-.86, -.26, FLOOR + .78]), axis=1), sh.focus); sh.g["eye"] = np.full(n, 1.0); sh.g["core"] = np.full(n, 2.4); sh.d = d; sh.title = K(t, (0, 0), (5.35, 0), (6.15, 1), (9, 1)); return sh
