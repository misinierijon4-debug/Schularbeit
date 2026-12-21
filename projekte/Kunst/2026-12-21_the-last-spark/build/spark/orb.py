"""orb.py - die Energiekugel: Glas mit Messingmeridian und Luftblasen, innen Leuchtspuren auf einem
Aizawa-Attraktor (echte numerische Integration) und wandernde Entladungen. Topologie konstant, Punkte pro Frame neu."""
import math
import numpy as np
from .kit import *
from .layout import ORB_R, FPS

NT, NP_, NS = 22, 30, 6       # Spuren, Punkte je Spur, Querschnitt
NA, NQ = 9, 14                 # Entladungen


def aizawa(p):
    a, b, c, d, e, f = .95, .7, .6, 3.5, .25, .1; x, y, z = p[..., 0], p[..., 1], p[..., 2]
    return np.stack([(z - b) * x - d * y, d * x + (z - b) * y, c + a * z - z ** 3 / 3 - (x * x + y * y) * (1 + e * z) + f * z * x ** 3], -1)


def trails(frames, speed=1.0, seed=4):
    """(F, NT, NP, 3) Leuchtspuren, normiert auf Radius ~0.8."""
    r = np.random.RandomState(seed); p = r.normal(0, .4, (NT, 3)) + (0, 0, .3); dt = .004; sub = 10
    sp = r.uniform(.75, 1.35, NT)[:, None] * speed
    def adv(p, n):
        for _ in range(n):
            k1 = aizawa(p); k2 = aizawa(p + .5 * dt * sp * k1); p = p + dt * sp * k2
        return p
    p = adv(p, 1500); hist = [];
    for i in range(NP_ * 2): p = adv(p, 5); hist.append(p)
    out = []
    for f in range(frames):
        for _ in range(sub // 5): p = adv(p, 5); hist.append(p)
        h = np.stack(hist[-(2 * NP_ - 1)::2][::-1], 1); out.append(h)
    return (np.array(out) - (0, 0, .62)) / 1.72


def noise1(t, seed, n=3):
    r = np.random.RandomState(seed); return np.sin(np.outer(t, r.uniform(1.5, 6, n)) + r.rand(n) * TAU).sum(1) / n ** .5


def tube_batch(P, rad):
    """P (K,M,3), rad (M,) -> Punkte (K*M*NS,3)."""
    t = np.gradient(P, axis=1); t /= np.linalg.norm(t, axis=2, keepdims=True) + 1e-9
    ref = np.where(np.abs(t[..., 2:3]) < .9, np.array([0, 0, 1.0]), np.array([1.0, 0, 0])); x = np.cross(ref, t); x /= np.linalg.norm(x, axis=2, keepdims=True) + 1e-9; y = np.cross(t, x)
    a = np.arange(NS) * TAU / NS
    return (P[:, :, None] + rad[None, :, None, None] * (np.cos(a)[None, None, :, None] * x[:, :, None] + np.sin(a)[None, None, :, None] * y[:, :, None])).reshape(-1, 3)


def topo(K, M, off=0):
    f = []; 
    for k in range(K):
        for i in range(M - 1):
            for j in range(NS):
                a = off + (k * M + i) * NS; f.append((a + j, a + (j + 1) % NS, a + NS + (j + 1) % NS, a + NS + j))
    return f


class Energy:
    def __init__(self, frames, seed=4):
        self.tr = trails(frames, 1.0, seed); t = np.arange(frames) / FPS; self.t = t
        r = np.random.RandomState(seed + 1); self.az = np.stack([noise1(t * .35, 10 + k, 2) * 2.2 + r.rand() * TAU for k in range(NA)], 1); self.el = np.stack([noise1(t * .3, 40 + k, 2) * .9 for k in range(NA)], 1)
        self.ph = r.rand((NA)) * 9; self.rt = np.linspace(1.0, .12, NP_) * .0036; self.ra = np.linspace(.0030, .0012, NQ)

    def verts(self, f, boost=1.0):
        f = min(f, len(self.tr) - 1); A = tube_batch(self.tr[f] * ORB_R * .80, self.rt * boost); t = self.t[f]; u = np.linspace(0, 1, NQ)
        d = np.stack([np.cos(self.el[f]) * np.cos(self.az[f]), np.cos(self.el[f]) * np.sin(self.az[f]), np.sin(self.el[f])], 1)
        q = np.floor(t * 12); P = []
        for k in range(NA):
            r = np.random.RandomState(int(q * 131 + k)); j = r.normal(0, 1, (NQ, 3)); j = np.cumsum(j, 0); j -= u[:, None] * j[-1]; P.append(d[k] * u[:, None] * ORB_R * .93 + j * .0042 * np.sin(np.pi * u)[:, None])
        return np.concatenate([A, tube_batch(np.array(P), self.ra * boost)])

    def mesh(self):
        g = Mesh(); f = topo(NT, NP_); e = [1 - i / (NP_ - 2) for k in range(NT) for i in range(NP_ - 1) for j in range(NS)]
        o = NT * NP_ * NS; f2 = topo(NA, NQ, o); e2 = [.9 - .5 * i / NQ for k in range(NA) for i in range(NQ - 1) for j in range(NS)]
        g.add(self.verts(0), f + f2, "plasma", e + e2); return g


def shell():
    """Glaskoerper, Meridianband, eingeschlossene Blasen."""
    g = Mesh(); sphere(g, ORB_R, "orbglass", None, 96, 48)
    b = Mesh(); ring(b, ORB_R + .0012, ORB_R - .004, .013, "brass", None, 96, .001)
    for i in range(24): cyl(b, .0022, .004, "steel", R("z", i * TAU / 24) @ T(ORB_R + .0005) @ R("y", math.pi / 2), 8, .0005)
    for s in (1, -1): lathe(b, [(0, ORB_R - .003), (.016, ORB_R - .003), (.013, ORB_R + .004), (0, ORB_R + .005)], "brass", np.eye(4) if s > 0 else R("x", math.pi), 24, .001)
    r = np.random.RandomState(2)
    for i in range(16):
        d = norm(r.normal(0, 1, 3)); sphere(b, r.uniform(.0015, .0045), "bubble", T(*(d * ORB_R * r.uniform(.72, .92))), 12, 6)
    core = Mesh(); sphere(core, .016, "plasmacore", None, 20, 10)
    return g, b, core
