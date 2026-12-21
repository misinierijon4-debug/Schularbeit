"""anim.py - Schauspiel von OHM: Schluesselkurven, Schrittgenerator mit fest verankerten Fuessen, Blicksteuerung,
Sekundaerbewegung (Ohren, Spross, Aufziehschluessel) aus gemessener Kopf-/Rumpfbeschleunigung."""
import math
import numpy as np
from scipy.interpolate import PchipInterpolator, CubicSpline
from .kit import *
from .layout import *
from . import robot, sim

D = math.radians


def K(t, *keys, smooth=False):
    """Schluesselkurve: keys=(zeit, wert|tupel)...; monotone C1-Interpolation (kein Ueberschwingen)."""
    k = np.array([q[0] for q in keys], float); v = np.array([q[1] for q in keys], float); t = np.asarray(t, float)
    if len(k) == 1: return np.broadcast_to(v[0], t.shape + v[0].shape).copy()
    return (CubicSpline(k, v, bc_type="clamped") if smooth else PchipInterpolator(k, v))(np.clip(t, k[0], k[-1]))


def sstep(x, a, b):
    u = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1); return u * u * (3 - 2 * u)


def fwd(yaw): return np.array([math.sin(yaw), -math.cos(yaw), 0.0])
def left(yaw): return np.array([math.cos(yaw), math.sin(yaw), 0.0])


def hand(pos, fingers, palm):
    """Handmatrix: Finger zeigen entlang 'fingers' (lokal -z), Handflaeche nach 'palm' (lokal -y)."""
    z = -norm(fingers); y = -np.asarray(palm, float); y = norm(y - z * np.dot(y, z)); x = np.cross(y, z); m = np.eye(4); m[:3, 0], m[:3, 1], m[:3, 2], m[:3, 3] = x, y, z, pos; return m


class Steps:
    """Erzeugt Fussaufsaetze aus einem Wurzelpfad. Fuesse stehen waehrend der Standphase exakt still."""
    def __init__(self, path, yawf, intervals, width=.075, seed=0):
        # intervals: [(t0,t1,freq,duty,lift)] - Gangarten; ausserhalb: Fuesse bleiben stehen
        self.path, self.yawf, self.w = path, yawf, width; self.ev = {1: [], -1: []}; self.iv = intervals

    def plant(self, t, s, extra=0.0):
        p = self.path(t); y = float(self.yawf(t)); q = p + left(y) * s * self.w + fwd(y) * extra; return np.array([q[0], q[1], y])

    def build(self, start, stop=None):
        """start={1:(x,y,yaw),-1:...}: Anfangsaufstellung."""
        st = {s: [(-1e9, None, np.array(start[s], float))] for s in (1, -1)}      # Liste [land, liftoff, pose]
        for (t0, t1, f, duty, lift, first, *rest) in self.iv:
            t = t0; s = first; T_ = 1 / f
            while t < t1 - 1e-6:
                stance = duty * 2 * T_; swing = 2 * T_ - stance; land = t + swing; tm = land + stance / 2
                P = self.plant(min(tm, t1 + stance * .3), s); L = st[s][-1]; L = (L[0], t, *L[2:]); st[s][-1] = L; st[s].append((land, None, P, lift)); t += T_; s = -s
        for s in (1, -1):                                       # Aufsatzpunkt = Mitte des Wurzelwegs waehrend der tatsaechlichen Standphase (bremsen/antreten ohne Nachziehen)
            for i, (la, li, P, *q) in enumerate(st[s]):
                if i and li is not None: st[s][i] = (la, li, .5 * (self.plant(la, s) + self.plant(li, s)) * (1, 1, 0) + (0, 0, .5 * (float(self.yawf(la)) + float(self.yawf(li)))), *q)
        self.st = st; return self

    def foot(self, t, s, z=FLOOR):
        """-> (4x4 Knoechel, Zehenbeugung, Standgewicht)."""
        L = self.st[s]; i = max(k for k in range(len(L)) if L[k][0] <= t); a = L[i]
        if a[1] is None or t < a[1] or i + 1 >= len(L):
            x, y, yaw = a[2]; # Abrollen kurz vor dem Abheben
            r = 0.0
            if a[1] is not None: r = sstep(t, a[1] - .07, a[1])
            M = T(x, y, z + robot.ANK); 
            if r > 0: M = roll_toe(M @ R("z", yaw), .55 * r); return M, .55 * r, 1.0
            return M @ R("z", yaw), 0.0, 1.0
        b = L[i + 1]; u = (t - a[1]) / (b[0] - a[1]); e = u * u * (3 - 2 * u); e = .5 * e + .5 * u; p = a[2] * (1 - e) + b[2] * e; lift = b[3]
        h = lift * math.sin(math.pi * u ** .8) ; pitch = .55 * (1 - sstep(u, 0, .22)) + .55 * math.sin(math.pi * min(1, u * 1.5)) * (lift / .16) - .32 * math.sin(math.pi * sstep(u, .55, 1.0)) * (lift / .16)
        M0 = roll_toe(T(a[2][0], a[2][1], z + robot.ANK) @ R("z", a[2][2]), .55); dz = (M0[2, 3] - z - robot.ANK) * (1 - sstep(u, 0, .3)); off = (M0[:2, 3] - a[2][:2]) * (1 - sstep(u, 0, .3))
        return T(p[0] + off[0], p[1] + off[1], z + robot.ANK + h + dz) @ R("z", p[2]) @ R("x", pitch), .45 * (1 - u) ** 2, 0.0


def roll_toe(M, a):
    """Fuss rollt ueber das Zehengelenk ab (Drehpunkt bleibt am Boden)."""
    piv = np.array([0, -.050, -robot.ANK]); return M @ T(*piv) @ R("x", a) @ T(*-piv)


class Actor:
    """Sammelt Kanaele (F Frames) und loest sie zu Posen auf."""
    def __init__(self, t):
        self.t = np.asarray(t, float); n = len(self.t); self.n = n; z = lambda *s: np.zeros((n,) + s)
        self.pos = z(3); self.yaw = z(); self.pitch = z(); self.roll = z(); self.sp = z(3); self.hd = z(3); self.up = z()
        self.look = None; self.lookw = z() + 1; self.iris = z() + .55; self.lidU = z(); self.lidL = z(); self.lidr = z(); self.earL = z(2) + (.3, .5); self.earR = z(2) + (.3, .5)
        self.key = np.cumsum(z() + .06); self.armL = z(4) + (.1, .18, .35, 0); self.armR = z(4) + (.1, .18, .35, 0); self.tgt = {"L": [None] * n, "R": [None] * n}; self.tw = {"L": z(), "R": z()}
        self.curl = {"L": z() + .35, "R": z() + .35}; self.foot = {1: [None] * n, -1: [None] * n}; self.toe = {1: z(), -1: z()}; self.pole = {"L": z(3) + (.55, 1, -.35), "R": z(3) + (-.55, 1, -.35)}; self.knee = {1: z(3) + (.12, -1, 0), -1: z(3) + (-.12, -1, 0)}
        self.wind = z(3); self.lean_l = z(2); self.bloom = z(); self.hdmin = -.75

    def frame_pose(self, i):
        p = dict(pos=self.pos[i], yaw=self.yaw[i], pitch=self.pitch[i], roll=self.roll[i], sp_pitch=self.sp[i, 0], sp_roll=self.sp[i, 1], sp_yaw=self.sp[i, 2], hd_yaw=self.hd[i, 0], hd_pitch=self.hd[i, 1], hd_roll=self.hd[i, 2], hd_up=self.up[i],
                 iris=self.iris[i], lidU=self.lidU[i], lidL=self.lidL[i], lid_roll=self.lidr[i], earL=self.earL[i], earR=self.earR[i], key=self.key[i], armL=self.armL[i], armR=self.armR[i], curlL=self.curl["L"][i], curlR=self.curl["R"][i],
                 footL=self.foot[1][i], footR=self.foot[-1][i], toeL=self.toe[1][i], toeR=self.toe[-1][i], poleL=self.pole["L"][i], poleR=self.pole["R"][i], kneeL=self.knee[1][i], kneeR=self.knee[-1][i], bloom=self.bloom[i])
        return p

    def finish(self, sec=True):
        n = self.n; lk = self.look
        # Blick: Kopfwinkel relativ zum Rumpf
        if lk is not None:
            for i in range(n):
                O = robot.solve(self.frame_pose(i)); Ts = O["torso"]; nk = (Ts @ np.array([*robot.NECK, 1]))[:3] + Ts[:3, 2] * .15
                d = Ts[:3, :3].T @ norm(lk[i] - nk); y = math.atan2(d[0], -d[1]); q = math.asin(np.clip(-d[2], -1, 1)); w = self.lookw[i]
                self.hd[i, 0] += np.clip(y, -1.25, 1.25) * w; self.hd[i, 1] += np.clip(q, self.hdmin if lk[i][0] > -3.2 else -.75, .8) * w
            self.hd[:, :2] = smooth(self.hd[:, :2], 1.1)
        # Haende: FK/IK ueberblenden
        self.poses = []
        for i in range(n):
            p = self.frame_pose(i); fk = robot.solve(p)
            for sd in "LR":
                w = self.tw[sd][i]
                if w > 1e-3 and self.tgt[sd][i] is not None: p["hand" + sd] = robot.lerpm(fk["hand" + sd], self.tgt[sd][i], w) if w < .999 else self.tgt[sd][i]
            self.poses.append(p)
        if sec: self.secondary()
        return self

    def secondary(self):
        """Ohren/Spross: gedaempfte Federn, angetrieben von der Kopfbeschleunigung im Kopfsystem."""
        H = np.array([robot.solve(p)["head"] for p in self.poses]); e = H[:, :3, 3] + H[:, :3, 2] * .1; v = np.gradient(e, 1 / FPS, axis=0); a = np.gradient(v, 1 / FPS, axis=0)
        air = v * .9 - self.wind; loc = np.einsum("fij,fi->fj", H[:, :3, :3], a * .055 + air * .16); loc = np.clip(loc, -1.6, 1.6)
        st = [];
        tgt = np.stack([-loc[:, 1] * .38, loc[:, 0] * .38], 1)                       # (nicken, seitlich)
        for k, (kk, c) in enumerate(((260, 11), (190, 8.5), (150, 7), (120, 6), (100, 5.5))): st.append(sim.spring2(tgt * (.55 + .16 * k), kk, c))
        ea = sim.spring2(np.stack([loc[:, 1] * .75, loc[:, 0] * .55], 1), 210, 10)
        L = sim.spring2(self.earL, 300, 22) + np.stack([ea[:, 0], -ea[:, 1]], 1); Rr = sim.spring2(self.earR, 280, 21) + np.stack([ea[:, 0], ea[:, 1]], 1)
        rest = np.array([.04, .05]) + self.lean_l
        for i, p in enumerate(self.poses):
            p["stem"] = [np.clip(st[k][i], -.55, .55) + rest[i] * (.6 + .2 * k) for k in range(5)]; p["earL"] = (np.clip(L[i, 0], -.5, 1.7), np.clip(L[i, 1], -.1, 2.0)); p["earR"] = (np.clip(Rr[i, 0], -.5, 1.7), np.clip(Rr[i, 1], -.1, 2.0))


def smooth(x, s):
    from scipy.ndimage import gaussian_filter1d
    return gaussian_filter1d(np.asarray(x, float), s, axis=0, mode="nearest") if s > 0 else x


def grip(orbp, yaw, side, spread=1.0, up=.0, tilt=0.0):
    """Hand seitlich-unten an der Kugel: Handflaeche zeigt zum Mittelpunkt, Finger nach vorn."""
    l = left(yaw) * side; f = fwd(yaw); d = norm(l * .80 - np.array([0, 0, .42 - up]) - f * .28); c = np.asarray(orbp) + d * (ORB_R + .025 + .10 * (spread - 1))
    fing = norm(f * .85 - np.array([0, 0, .15]) - d * .25); return hand(c - fing * .036, fing, -d)
