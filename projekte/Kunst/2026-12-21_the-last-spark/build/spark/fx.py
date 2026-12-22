"""fx.py - ereignisgetriebene Sekundaerpartikel. Nichts schwebt grundlos: Jeder Span, Funke und Staubstoss gehoert zu einem Ereignis
der Physiksimulation (Klinke, Haken, Pfostentreffer, Bolzen, Landung, Losreissen der Ringe). Flugbahnen mit Luftwiderstand und Bodenkontakt."""
import math
import numpy as np
import cv2
from .kit import *
from .layout import *
from .post import _guided as guided

NC, NS = 900, 560


def events(sh, info=None):
    """(t, Ort, Streuung, Richtung, Tempo, Spaene, Funken, Staubballen, Ballenradius, Dauer)"""
    E = []; a = lambda t, p, sp, d, v, c, s, q, r=.16, dur=.0: E.append((t, np.asarray(p, float), np.asarray(sp, float), np.asarray(d, float), v, c, s, q, r, dur))
    for e in sh.log:
        k, t, p = e["kind"], e["t"] - (S3T0 if sh.name == "s3" else 0), e.get("pos")
        if k == "trip": a(t, p, (.03,) * 3, (.5, 0, .6), .9, 8, 8, 3, .07)
        elif k == "pawl": a(t, p, (.10, .05, .10), (.3, .2, .5), 1.6, 34, 60, 9, .18)
        elif k == "hook": a(t, p, (.08, .08, .08), (0, .3, .3), 1.6, 26, 50, 7, .18)
        elif k == "post_hit": a(t, p, (.05, .05, .30), (0, 1.0, .35), 5.2, 70, 230, 12, .15)
        elif k == "bolt": a(t, p, (.05, .5, .03), (0, 0, .5), 1.5, 14, 30, 3, .10)
        elif k == "plate_free": a(t, p, (.4, .7, .04), (0, 0, -.2), .8, 46, 0, 9, .20)
        elif k == "catch": a(t, (p[0], p[1] - .1, FLOOR + .02), (.18, .05, .01), (.3, .3, .3), .7, 8, 0, 4, .08)
        elif k == "claw":
            for i in range(4): b = i * TAU / 4 + TAU / 8; a(t, (.17 * math.cos(b), .17 * math.sin(b), .02), (.01,) * 3, (math.cos(b), math.sin(b), .4), .6, 0, 7, 0)
        elif k == "ignite": a(t, (0, 0, -.30), (.16, .16, .02), (0, 0, .2), 1.4, 46, 0, 8, .10)
        elif k == "iris_unlock":
            for i in range(26): b = i * TAU / 26; a(t + .1 * (i % 5), (14.4 * math.cos(b), -26.4, 14.4 * math.sin(b)), (.8, .5, .8), (0, .6, -.4), 1.2, 9, 0, 2, 1.1, .8)
    if sh.name == "s3":
        g0 = next(e["t"] for e in sh.log if e["kind"] == "pawl") - S3T0
        for g, dt in (("A", .05), ("B", .10), ("C", .14), ("D", .2)):
            c, r = GEAR[g]["c"], GEAR[g]["r"]
            for i in range(9): b = i * TAU / 9 + .3; a(g0 + dt + .05 * (i % 4), (c[0] + r * math.cos(b), c[1], c[2] + r * math.sin(b)), (.08, .12, .08), (0, .1, -.3), .35, 9, 0, 1, .15, .5)
        a(info["tL"] - S3T0, (info["xL"], 0, FLOOR + .02), (.13, .10, .01), (.5, 0, .3), 1.0, 14, 0, 7, .09); a(info["tJ"] - S3T0, (-9.95, 0, FLOOR + .02), (.10, .10, .01), (-.7, 0, .3), .8, 8, 0, 4, .07); a(info["tS"] - S3T0, (info["xS"], .6, FLOOR + .02), (.22, .16, .01), (1.0, .2, .22), 1.3, 26, 10, 9, .09, .12)
    if sh.name == "s5":
        for i in range(60): b = (i * 2.399) % TAU; r = (2.6, 4.2, 6.6, 9.4)[i % 4]; a(-.35 + .12 * r + .02 * (i % 7), (r * math.cos(b), -1.5, r * math.sin(b)), (.15, .3, .15), (0, 0, -.2), .3, 8, 0, 1, .28, .5)
    return sorted(E, key=lambda e: e[0])


S3T0 = .60


def drag_path(p, v, t, k):
    """geschlossene Loesung mit linearem Widerstand k."""
    e = (1 - np.exp(-k * t)) / k; g = np.array([0, 0, -G]); return p + v * e + g / k * (t - e), v * np.exp(-k * t) + g / k * (1 - np.exp(-k * t))


class FX:
    def __init__(self, sh, info=None):
        r = np.random.RandomState(11); C, Q, P = [], [], []
        for (t, p, sp, d, v, c, s, q, rad, dur) in events(sh, info):
            for n, L in ((c, C), (s, Q)):
                for _ in range(n): u = norm(d + r.normal(0, .55, 3)) * v * r.uniform(.35, 1.25); L.append((t + r.rand() * dur, *(p + r.normal(0, 1, 3) * sp), *u, r.rand()))
            for _ in range(q): u = (d * .35 + r.normal(0, .35, 3)) * v * .30; P.append((t + r.rand() * dur, *(p + r.normal(0, 1, 3) * sp * 1.1), *u, r.uniform(.7, 1.3) * rad, r.rand()))
        f = lambda L, n, m: (np.array(L)[np.random.RandomState(5).permutation(len(L))[:m]] if L else np.zeros((0, n)))
        self.C, self.Q, self.P = f(C, 8, NC), f(Q, 8, NS), f(P, 9, 400); self.r = np.random.RandomState(3); self.ax = self.r.normal(0, 1, (NC, 3)); self.ax /= np.linalg.norm(self.ax, axis=1, keepdims=True); self.sz = self.r.uniform(.4, 1.0, (NC, 3)) * .014 * self.r.uniform(.4, 1.5, (NC, 1)) ** 1.5
        self.world = 1.0 if sh.name != "s5" else 1.6

    def floor(self, x, z0):
        on = (x[:, 0] > X0) & (x[:, 0] < X1) & ~((x[:, 0] > GAP[0] + .05) & (x[:, 0] < GAP[1] - .05)) & (np.abs(x[:, 1]) < HW) & (z0 > FLOOR); return on

    def chips(self, t):
        """(4N,3) Tetraeder-Spaene mit Drall und einem Aufprall auf dem Steg."""
        V = np.full((NC, 4, 3), (0., 0., -300.)); n = len(self.C)
        if n:
            C = self.C; a = np.maximum(t - C[:, :1], 0); p, v = drag_path(C[:, 1:4], C[:, 4:7], a, .9); on = self.floor(p, C[:, 3]) & (p[:, 2] < FLOOR + .004); p[on, 2] = FLOOR + .004; ro = np.where(on, .0, 1.)[:, None]; an = a[:, 0] * 14 * (C[:, 7] - .5) * 2; an = np.where(on, C[:, 7] * 6, an); x = self.ax[:n]; T0 = np.array([(1, 0, -.4), (-.6, .9, -.3), (-.5, -.8, -.3), (0, .1, .8)]); s = self.sz[:n, None, :] * T0[None] * self.world
            c, si = np.cos(an)[:, None, None], np.sin(an)[:, None, None]; k = x[:, None, :]; s = s * c + np.cross(np.broadcast_to(k, s.shape), s) * si + k * (s * k).sum(-1, keepdims=True) * (1 - c); act = (t >= C[:, 0]) & (a[:, 0] < 6); V[:n][act] = (p[:, None] + s)[act]
        return V.reshape(-1, 3)

    def sparks(self, t):
        V = np.full((NS, 6, 3), (0., 0., -300.)); n = len(self.Q)
        if n:
            Q = self.Q; a = t - Q[:, :1]; life = .16 + .42 * Q[:, 7:8] ** 2; act = ((a > 0) & (a < life))[:, 0]; p, v = drag_path(Q[:, 1:4], Q[:, 4:7] * 1.9, np.maximum(a, 0), 2.2); w = (1 - np.clip(a / life, 0, 1)) * .0017 + .0005; d = v / np.maximum(np.linalg.norm(v, axis=1, keepdims=True), 1e-6); L = np.linalg.norm(v, axis=1, keepdims=True) / 75 + .004; x = np.cross(d, (0.3, .2, 1)); x /= np.linalg.norm(x, axis=1, keepdims=True); y = np.cross(d, x)
            q = np.stack([p + d * L * .5, p + x * w, p + y * w, p - x * w, p - y * w, p - d * L * .5], 1); V[:n][act] = q[act]
        return V.reshape(-1, 3)

    def mesh_c(self): g = Mesh(); i = 4 * np.arange(NC)[:, None]; g.add(self.chips(-99) + np.tile(np.eye(4)[:, :3], (NC, 1)) * 1e-3, np.concatenate([i + f for f in ([0, 1, 2], [0, 3, 1], [1, 3, 2], [2, 3, 0])]).tolist(), "chip"); return g
    def mesh_s(self): g = Mesh(); i = 6 * np.arange(NS)[:, None]; F_ = [(0, 1, 2), (0, 2, 3), (0, 3, 4), (0, 4, 1), (5, 2, 1), (5, 3, 2), (5, 4, 3), (5, 1, 4)]; g.add(self.sparks(-99) + np.tile(np.random.RandomState(0).rand(6, 3), (NS, 1)) * 1e-3, np.concatenate([i + f for f in F_]).tolist(), "spark"); return g

    def puffs(self, t):
        """Staubballen: (Ort, Radius, Deckkraft, Zufall)."""
        out = []
        for q in self.P:
            a = t - q[0]
            if a <= 0 or a > 2.6: continue
            e = (1 - math.exp(-2.2 * a)) / 2.2; p = q[1:4] + q[4:7] * 2.4 * e + (0, 0, -.10 * a * (1 + q[7] * 2)); R_ = q[7] * (.45 + 1.7 * (1 - math.exp(-1.5 * a))); out.append((p, R_, .27 * min(a * 14, 1) * math.exp(-a * 1.35) * min(1, (2.6 - a) * 2), q[8]))
        return out


def splat(img, d, puffs, M, lens, light, amb, NZ, dof=(1e9, 1e9)):
    """Staubballen ins lineare Bild: weiche Kugeln mit Rauschstruktur, tiefengetestet mit weichem Uebergang, beleuchtet durch Kugel und Raum."""
    h, w = d.shape; fx = 18.0 / lens; f = (w / 2) / fx; I = np.linalg.inv(M); lp, lc = light; L_ = sorted(((I @ np.array([*p, 1]))[:3], p, r, a, q) for p, r, a, q in puffs) if False else sorted([((I @ np.array([*p, 1]))[:3], p, r, a, q) for p, r, a, q in puffs], key=lambda e: e[0][2]); s_ = 2
    for c, p, r, a, q in L_:
        z = -c[2]
        if z < r * .4 + .05: continue
        cx, cy, R_ = w / 2 + c[0] / z * f, h / 2 - c[1] / z * f, r / z * f
        x0, x1, y0, y1 = int(max(0, cx - R_ * 1.6)), int(min(w, cx + R_ * 1.6)), int(max(0, cy - R_ * 1.6)), int(min(h, cy + R_ * 1.6))
        if x1 - x0 < 2 or y1 - y0 < 2: continue
        st = max(1, int(R_ / 60)); X, Y = np.meshgrid(np.arange(x0, x1, st), np.arange(y0, y1, st)); u, v = (X - cx) / R_, (Y - cy) / R_; g = np.exp(-(u * u + v * v) * 2.2); g = np.clip(g - .06, 0, 1)
        n = NZ.shape[0]; nn = NZ[((u * 9 + q * 90) % n).astype(int), ((v * 9 + q * 55) % n).astype(int), int(q * n) % n, 0] * .6 + NZ[((u * 20 + q * 30) % n).astype(int), ((v * 20 + q * 70) % n).astype(int), int(q * 77) % n, 1] * .5; g = cv2.GaussianBlur((g * np.clip(nn * 1.9 - .30, 0, 1.4)).astype(np.float32), (0, 0), max(.6, 2.2)) * a
        if st > 1: g = cv2.resize(g, (x1 - x0, y1 - y0), interpolation=cv2.INTER_CUBIC)
        dd = d[y0:y1, x0:x1]; dist = np.linalg.norm(c); coc = f * lens * 5e-4 / dof[1] * abs(1 / dof[0] - 1 / dist); pad = int(min(coc * 2, 60)) + 1      # Verdeckung mit derselben Unschaerfe wie die Kante im Bild
        Y0, X0_ = max(0, y0 - pad), max(0, x0 - pad); mk = np.clip((d[Y0:y1 + pad, X0_:x1 + pad] - dist + r * .5) / r, 0, 1).astype(np.float32); G_ = np.log1p(np.clip(img[Y0:y1 + pad, X0_:x1 + pad].mean(-1), 0, None) * 4).astype(np.float32); mk = np.clip(guided(cv2.medianBlur(mk, 5), G_, 5, 1e-3), 0, 1); mk = cv2.GaussianBlur(mk, (0, 0), max(2.0, coc * .55))[y0 - Y0:y0 - Y0 + dd.shape[0], x0 - X0_:x0 - X0_ + dd.shape[1]]; g = np.clip(g * mk, 0, .9)[..., None]; D2 = float(((lp - p) ** 2).sum()) + .30; col = np.asarray(lc) / (4 * math.pi * D2) * .065 + np.asarray(amb); img[y0:y1, x0:x1] = img[y0:y1, x0:x1] * (1 - g) + g * col
    return img
