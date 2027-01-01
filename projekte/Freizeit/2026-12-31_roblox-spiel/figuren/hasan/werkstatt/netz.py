"""Geometrie-Werkzeug. Maße in Studs, y zeigt nach oben, z nach vorn (wie glTF).

Jedes Stück entsteht doppelt: `hi` ist die Skulptur, `lo` das Mesh fürs Spiel.
`backen.py` überträgt die Details von hi als Textur auf lo.
"""
from contextlib import contextmanager
from math import cos, radians, sin

import numpy as np
from scipy.interpolate import PchipInterpolator
from skimage import measure

STUECKE = []
zustand = dict(teil=None, atlas="Koerper", ort=np.zeros(3), dreh=np.eye(3), nr=0)


def V(*a):
    return np.array(a, float)


def eins(a):
    a = np.asarray(a, float)
    return a / np.maximum(np.linalg.norm(a, axis=-1, keepdims=True), 1e-9)


def R(x=0, y=0, z=0):
    a, b, c = map(radians, (x, y, z))
    rx = np.array([[1, 0, 0], [0, cos(a), -sin(a)], [0, sin(a), cos(a)]])
    ry = np.array([[cos(b), 0, sin(b)], [0, 1, 0], [-sin(b), 0, cos(b)]])
    rz = np.array([[cos(c), -sin(c), 0], [sin(c), cos(c), 0], [0, 0, 1]])
    return rx @ ry @ rz


def achse(a, b, vorn=(0, 0, 1)):
    """Drehung, deren y-Achse von a nach b zeigt und deren z-Achse möglichst nach vorn."""
    y = eins(np.subtract(b, a))
    if abs(y @ np.array(vorn)) > 0.98:
        vorn = (0, 1, 0)
    x = eins(np.cross(y, vorn))
    return np.stack([x, y, np.cross(x, y)], 1)


@contextmanager
def teil(name, atlas="Koerper"):
    alt = zustand["teil"], zustand["atlas"]
    zustand.update(teil=name, atlas=atlas)
    yield
    zustand.update(teil=alt[0], atlas=alt[1])


@contextmanager
def bei(ort, dreh=np.eye(3)):
    a, b = zustand["ort"], zustand["dreh"]
    zustand.update(ort=a + b @ np.array(ort, float), dreh=b @ dreh)
    yield
    zustand.update(ort=a, dreh=b)


_gitter = np.random.default_rng(7).random((32, 32, 32))


def rauschen(p, f=1.0, saat=0, oktaven=3):
    """Weiches 3D-Rauschen zwischen -1 und 1."""
    p = np.asarray(p, float) * f + saat * 7.31
    summe, staerke, gesamt = 0, 1.0, 0
    for _ in range(oktaven):
        i = np.floor(p).astype(int)
        t = p - i
        t = t * t * (3 - 2 * t)
        wert = 0
        for ecke in range(8):
            d = np.array([ecke & 1, ecke >> 1 & 1, ecke >> 2 & 1])
            g = np.prod(np.where(d, t, 1 - t), axis=-1)
            k = (i + d) % 32
            wert = wert + g * _gitter[k[..., 0], k[..., 1], k[..., 2]]
        summe = summe + staerke * (wert * 2 - 1)
        gesamt += staerke
        p = p * 2.03 + 5.1
        staerke *= 0.5
    return summe / gesamt


def weich(a, b, x):
    t = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def verlauf(x, y):
    """Weicher Verlauf durch Stützpunkte, ohne überzuschwingen."""
    f = PchipInterpolator(np.array(x, float), np.array(y, float), axis=0, extrapolate=True)
    lo, hi = min(x), max(x)
    return lambda t: f(np.clip(t, lo, hi))


def ablegen(mat, hi, lo, dichte=1.0, kante=50, muster=None):
    """hi/lo = (Punkte, Dreiecke, Muster je Ecke, UV je Ecke oder None) bzw. lo = Zahl der Dreiecke."""
    o, d = zustand["ort"], zustand["dreh"]
    P, F, M, U = hi
    zustand["nr"] += 1
    eintrag = dict(name=f"{zustand['teil']}_{zustand['nr']:03d}", teil=zustand["teil"], atlas=zustand["atlas"], mat=mat, dichte=dichte, kante=kante)
    eintrag["hi"] = (P @ d.T + o, F, M, U)
    eintrag["lo"] = lo if np.isscalar(lo) else (lo[0] @ d.T + o, lo[1], lo[2], lo[3])
    STUECKE.append(eintrag)


def _gitternetz(f, us, vs, zu, deckel):
    nu, nv = len(us), len(vs)
    A, B = np.meshgrid(us, vs)
    P = np.asarray(f(A, B), float).reshape(-1, 3)
    G = P.reshape(nv, nu, 3)
    su = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(G, axis=1), axis=2).max(0))])
    sv = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(G, axis=0), axis=2).mean(1))])
    MU, MV = np.meshgrid(su, sv)
    M = np.stack([MU, MV, 0 * MU], -1).reshape(-1, 3)
    i = (np.arange(nv - 1)[:, None] * nu + np.arange(nu - 1)[None]).ravel()
    F = np.concatenate([np.stack([i, i + 1, i + nu + 1], 1), np.stack([i, i + nu + 1, i + nu], 1)])
    MF = M[F]
    UF = MF[:, :, :2].copy()
    punkte = [P]
    FF, MM, UU = [F], [MF], [UF]
    versatz = len(P)
    breite = su[-1]
    for nr, an in enumerate(deckel):
        if not an:
            continue
        ring = np.arange(nu) + (0 if nr == 0 else (nv - 1) * nu)
        m = P[ring[:-1]].mean(0)
        if not np.isscalar(an) or isinstance(an, tuple):
            m = m + np.array(an, float)
        punkte.append(m[None])
        mitte = versatz
        versatz += 1
        a, b = ring[:-1], ring[1:]
        ff = np.stack([np.full(nu - 1, mitte), b, a] if nr == 0 else [np.full(nu - 1, mitte), a, b], 1)
        r = np.linalg.norm(P[ring] - m, axis=1).mean()
        w = np.linspace(0, 2 * np.pi, nu)
        k = np.stack([r * np.cos(w) + breite + r * 1.2 + nr * 2.4 * r, r * np.sin(w) + r, 0 * w], 1)
        mz = np.array([breite + r * 1.2 + nr * 2.4 * r, r, 0])
        mf = np.stack([np.repeat(mz[None], nu - 1, 0), k[1:] if nr == 0 else k[:-1], k[:-1] if nr == 0 else k[1:]], 1)
        FF.append(ff)
        MM.append(mf)
        UU.append(mf[:, :, :2])
    return np.concatenate(punkte), np.concatenate(FF), np.concatenate(MM), np.concatenate(UU)


def flaeche(f, nu, nv, mat, fein=4, zu=False, deckel=(0, 0), von=None, us=None, vs=None, dichte=1.0, kante=50, lo=None):
    """Fläche aus f(u, v). lo bekommt nu x nv Felder, hi das `fein`-Fache davon."""
    us = np.linspace(0, 1, nu + 1) if us is None else np.array(us, float)
    vs = np.linspace(0, 1, nv + 1) if vs is None else np.array(vs, float)

    def feiner(x):
        return np.concatenate([np.linspace(a, b, fein, endpoint=False) for a, b in zip(x, x[1:])] + [x[-1:]])

    hi = _gitternetz(f, feiner(us), feiner(vs), zu, deckel)
    grob = _gitternetz(f, us, vs, zu, deckel)
    P, F = hi[0], hi[1]
    a, b, c = P[F[:, 0]], P[F[:, 1]], P[F[:, 2]]
    n = np.cross(b - a, c - a)
    if von is None:
        aussen = np.sum(n * ((a + b + c) / 3 - P.mean(0))) if not zu else np.sum(a * np.cross(b, c)) + (0 if all(deckel) else np.sum(n * ((a + b + c) / 3 - P.mean(0))))
    else:
        aussen = np.sum(n * ((a + b + c) / 3 - np.array(von, float)))
    if aussen < 0:
        hi = (hi[0], hi[1][:, ::-1], hi[2][:, ::-1], hi[3][:, ::-1])
        grob = (grob[0], grob[1][:, ::-1], grob[2][:, ::-1], grob[3][:, ::-1])
    ablegen(mat, hi, grob if lo is None else lo, dichte, kante)


def tuch(f, nu, nv, mat, futter, von, dicke=0.02, fein=4, rand="uv", nu_innen=None, **k):
    """Stoffbahn mit Außen- und Innenseite. An offenen Rändern laufen beide zusammen."""
    flaeche(f, nu, nv, mat, fein, von=von, **k)
    e = 1e-3

    def innen(u, v):
        p = f(u, v)
        n = eins(np.cross(f(np.minimum(u + e, 1), v) - f(np.maximum(u - e, 0), v), f(u, np.minimum(v + e, 1)) - f(u, np.maximum(v - e, 0))))
        if np.sum(n * (p - np.array(von, float))) < 0:
            n = -n
        r = np.ones_like(u)
        if "u" in rand:
            r = r * np.clip(np.minimum(u, 1 - u) / 0.03, 0, 1)
        if "v" in rand:
            r = r * np.clip((1 - v) / 0.03, 0, 1)
        return p - n * (dicke * r + 0.001)[..., None]

    k = dict(k)
    k["dichte"] = k.get("dichte", 1.0) * 0.55
    STELLE = len(STUECKE)
    flaeche(innen, nu_innen or nu, nv, futter, max(1, fein // 2), von=von, **k)
    s = STUECKE[STELLE]
    for art in ("hi", "lo"):
        q = s[art]
        s[art] = (q[0], q[1][:, ::-1], q[2][:, ::-1], q[3][:, ::-1])


class Rohr:
    """Rohr entlang einer Kurve. radien: Zahl oder (quer, tief) je Stützpunkt.
    extra(winkel, t, laenge) legt Falten oder Schnitzerei auf den Radius."""

    def __init__(self, pfad, radien, vorn=(0, 0, 1), extra=None, kantig=1.0, gerade=False):
        P = np.array(pfad, float)
        t = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))])
        self.L = t[-1]
        t = t / t[-1]
        r = np.array([(x, x) if np.isscalar(x) else x for x in ([radien] * len(P) if np.isscalar(radien) else radien)], float)
        tr = t if len(r) == len(P) else np.linspace(0, 1, len(r))
        self.mitte = (lambda s: np.stack([np.interp(s, t, P[:, i]) for i in range(3)], -1)) if gerade or len(P) < 3 else verlauf_kurve(t, P)
        self.r = verlauf(tr, r)
        self.extra, self.kantig = extra, kantig
        s = np.linspace(0, 1, 97)
        M = self.mitte(s)
        T = eins(np.gradient(M, axis=0))
        v = np.array(vorn, float)
        if abs(T[0] @ v) > 0.95:
            v = np.array([0, 1.0, 0]) if abs(T[0][1]) < 0.9 else np.array([1.0, 0, 0])
        Z = []
        for tt in T:
            v = eins(v - (v @ tt) * tt)
            Z.append(v)
        Z = np.array(Z)
        X = np.cross(T, Z)
        self._s, self._T, self._Z, self._X = s, T, Z, X

    def _ein(self, A, s):
        return np.stack([np.interp(s, self._s, A[:, i]) for i in range(3)], -1)

    def achsen(self, s):
        """x quer, y entlang, z nach vorn"""
        return np.stack([eins(self._ein(self._X, s)), eins(self._ein(self._T, s)), eins(self._ein(self._Z, s))], -1)

    def punkt(self, w, s, mehr=0.0):
        w, s = np.broadcast_arrays(np.asarray(w, float), np.asarray(s, float))
        r = self.r(s)
        e = 0 if self.extra is None else self.extra(w, s, s * self.L)
        k = self.kantig
        sx, cz = np.sin(w), np.cos(w)
        sx, cz = np.sign(sx) * np.abs(sx) ** k, np.sign(cz) * np.abs(cz) ** k
        return self.mitte(s) + self._ein(self._X, s) * ((r[..., 0] + e + mehr) * sx)[..., None] + self._ein(self._Z, s) * ((r[..., 1] + e + mehr) * cz)[..., None]

    def f(self, u, v):
        return self.punkt((u - 0.5) * 2 * np.pi, v)

    def netz(self, n, m, mat, fein=4, deckel=(1, 1), **k):
        flaeche(self.f, n, m, mat, fein, zu=True, deckel=deckel, **k)
        return self


def verlauf_kurve(t, P):
    from scipy.interpolate import CubicSpline

    return CubicSpline(t, P, axis=0, bc_type="natural")


def rohr(pfad, radien, mat, n=8, m=None, fein=4, deckel=(1, 1), vorn=(0, 0, 1), extra=None, kantig=1.0, gerade=False, **k):
    r = Rohr(pfad, radien, vorn, extra, kantig, gerade)
    return r.netz(n, m or max(1, (len(pfad) - 1) * (1 if gerade else 2)), mat, fein, deckel, **k)


def kugel(ort, r, mat, n=10, m=6, dreh=np.eye(3), fein=3, extra=None, **k):
    r = V(*([r] * 3 if np.isscalar(r) else r))

    def f(u, v):
        a, b = (u - 0.5) * 2 * np.pi, (v - 0.5) * np.pi * 0.995
        p = np.stack([np.cos(b) * np.sin(a), np.sin(b), np.cos(b) * np.cos(a)], -1)
        if extra is not None:
            p = p * (1 + extra(p))[..., None]
        return p * r

    with bei(ort, dreh):
        flaeche(f, n, m, mat, fein, zu=True, deckel=(1, 1), **k)


def drehteil(zeilen, mat, n=16, m=None, fein=4, deckel=(1, 1), extra=None, **k):
    """Gedrechseltes Teil um die y-Achse aus (y, r) oder (y, rx, rz)."""
    Z = np.array([(z[0], z[1], z[2] if len(z) > 2 else z[1]) for z in zeilen], float)
    t = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(Z[:, :2], axis=0), axis=1))])
    t /= t[-1]

    def f(u, v):
        a = (u - 0.5) * 2 * np.pi
        y, rx, rz = (np.interp(v, t, Z[:, i]) for i in range(3))
        p = np.stack([rx * np.sin(a), y, rz * np.cos(a)], -1)
        return p if extra is None else extra(a, v, p)

    vs = t if m is None else None
    flaeche(f, n, m or 1, mat, fein, zu=True, deckel=deckel, vs=vs, **k)


def platte(umriss, dicke, mat, fase=0.25, **k):
    """Plättchen mit Fase, Umriss in der xy-Ebene gegen den Uhrzeigersinn, Vorderseite +z."""
    p = np.array(umriss, float)
    if np.sum(p[:, 0] * np.roll(p[:, 1], -1) - np.roll(p[:, 0], -1) * p[:, 1]) < 0:
        p = p[::-1]
    n = len(p)
    m = p.mean(0)
    innen = m + (p - m) * (1 - fase * 0.35)
    d = dicke / 2
    P = np.concatenate([np.c_[p, np.full(n, -d)], np.c_[p, np.full(n, d * (1 - fase))], np.c_[innen, np.full(n, d)], [[*m, d]], [[*m, -d]]])
    F = []
    for i in range(n):
        j = (i + 1) % n
        for a in (0, n):
            F += [(a + i, a + j, a + n + j), (a + i, a + n + j, a + n + i)]
        F += [(3 * n, 2 * n + i, 2 * n + j), (3 * n + 1, j, i)]
    F = np.array(F)
    Q = np.concatenate([p * 1.0, p, innen, [m], [m]])
    M = np.c_[Q, np.zeros(len(Q))][F]
    netz = (P, F, M, None)
    ablegen(mat, netz, netz, kante=35, **k)


def ring(ort, dreh, r, d, mat, n=10, k=5, fein=2, bogen=2 * np.pi, **kk):
    zu = bogen > 6.28

    def f(u, v):
        a, b = v * bogen, (u - 0.5) * 2 * np.pi
        q = r + d * np.cos(b)
        return np.stack([q * np.cos(a), q * np.sin(a), d * np.sin(b)], -1)

    with bei(ort, dreh):
        flaeche(f, k, n, mat, fein, zu=True, deckel=(0, 0) if zu else (1, 1), von=None, **kk)


def kette(punkte, d, mat, glied=0.07, **k):
    """Kette aus abwechselnd gedrehten Gliedern."""
    kurve = Rohr(punkte, 0.01)
    anzahl = max(2, round(kurve.L / (glied * 1.25)))
    for i in range(anzahl):
        s = (i + 0.5) / anzahl
        A = kurve.achsen(np.array(s)) @ R(0, 90 * (i % 2) + 20, 0)
        a = np.linspace(0, 2 * np.pi, 7)[:-1]

        def f(u, v, A=A):
            w, b = v * 2 * np.pi, (u - 0.5) * 2 * np.pi
            q = 1 + d / (glied * 0.5) * np.cos(b)
            return np.stack([glied * 0.42 * q * np.cos(w), glied * 0.8 * q * np.sin(w), d * np.sin(b)], -1)

        with bei(kurve.mitte(s), A):
            flaeche(f, 4, 7, mat, 2, zu=True, **k)


# --- Skulptur aus Abstandsfunktionen ---
def kapsel(P, a, b, ra, rb=None):
    rb = ra if rb is None else rb
    a, b = np.array(a, float), np.array(b, float)
    ab = b - a
    t = np.clip(((P - a) @ ab) / (ab @ ab), 0, 1)
    return np.linalg.norm(P - a - t[..., None] * ab, axis=-1) - (ra + (rb - ra) * t)


def ellipsoid(P, m, r):
    q = (P - np.array(m, float)) / np.array(r, float)
    k = np.linalg.norm(q, axis=-1)
    return (k - 1) * min(np.atleast_1d(r))


def kasten(P, m, h, rund=0.0, dreh=np.eye(3)):
    q = np.abs((P - np.array(m, float)) @ dreh) - (np.array(h, float) - rund)
    return np.linalg.norm(np.maximum(q, 0), axis=-1) + np.minimum(q.max(-1), 0) - rund


def vereint(a, b, k=0.03):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b + (a - b) * h - k * h * (1 - h)


def ohne(a, b, k=0.01):
    return -vereint(-a, b, k)


def skulptur(f, lo_, hi_, schritt, mat, dreiecke, muster=None, **k):
    lo_, hi_ = np.array(lo_, float), np.array(hi_, float)
    n = np.ceil((hi_ - lo_) / schritt).astype(int) + 1
    G = np.stack(np.meshgrid(*[lo_[i] + schritt * np.arange(n[i]) for i in range(3)], indexing="ij"), -1)
    D = np.stack([f(ebene) for ebene in G])
    p, t, _, _ = measure.marching_cubes(D, 0.0, spacing=(schritt,) * 3)
    p = p + lo_
    t = t[:, ::-1]
    a, b, c = p[t[:, 0]], p[t[:, 1]], p[t[:, 2]]
    if np.sum(a * np.cross(b, c)) < 0:
        t = t[:, ::-1]
    ablegen(mat, (p, t, (p if muster is None else muster(p))[t], None), int(dreiecke), **k)
