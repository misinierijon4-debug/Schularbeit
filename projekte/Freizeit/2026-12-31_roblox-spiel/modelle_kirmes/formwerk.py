"""Digitales Schnitzen: Körper als Abstandsfeld, das man wie Holz zusammenleimt, abträgt und belegt.

Ohne Blender, nur numpy/scipy/scikit-image. Achsen wie in Blender: X seitlich, Y nach hinten (vorne ist -Y), Z oben.
Jeder Körper ist eine Funktion f(P) -> Abstand und dazu ein Kasten (lo, hi), in dem er liegt.
"""
import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.ndimage import gaussian_filter, map_coordinates
from scipy.spatial import cKDTree

F = np.float32


def einheit(v):
    v = np.asarray(v, float)
    return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)


def dreh(achse, winkel):
    """Drehmatrix um eine Achse (Bogenmaß)."""
    x, y, z = einheit({"x": (1, 0, 0), "y": (0, 1, 0), "z": (0, 0, 1)}[achse] if isinstance(achse, str) else achse)
    k = np.array([[0, -z, y], [z, 0, -x], [-y, x, 0]])
    return np.eye(3) + np.sin(winkel) * k + (1 - np.cos(winkel)) * k @ k


# ---------- Körper: geben (Funktion, lo, hi) zurück ----------
def ellipsoid(mitte, radien, m=None):
    mitte, radien = np.asarray(mitte, F), np.asarray(radien, F)
    m = np.eye(3) if m is None else m
    weit = np.sqrt(((m * radien) ** 2).sum(1))
    m = m.astype(F)

    def f(p):
        q = (p - mitte) @ m
        a = np.sqrt(((q / radien) ** 2).sum(-1))
        b = np.sqrt(((q / radien**2) ** 2).sum(-1))
        return np.where(a < 1e-4, -radien.min(), a * (a - 1) / np.maximum(b, 1e-6))

    return f, mitte - weit, mitte + weit


def quader(mitte, halb, m=None, rund=0.0):
    mitte, halb = np.asarray(mitte, F), np.asarray(halb, F)
    m = np.eye(3) if m is None else m
    weit = (np.abs(m) * halb).sum(1)
    m = m.astype(F)

    def f(p):
        q = np.abs((p - mitte) @ m) - (halb - rund)
        return np.sqrt((np.maximum(q, 0) ** 2).sum(-1)) + np.minimum(q.max(-1), 0) - rund

    return f, mitte - weit, mitte + weit


def scheibe(mitte, rad, halb, m=None, rund=0.0):
    """Zylinder, Achse ist die dritte Spalte von m."""
    mitte = np.asarray(mitte, F)
    m = (np.eye(3) if m is None else m).astype(F)
    weit = np.full(3, np.hypot(rad, halb))

    def f(p):
        q = (p - mitte) @ m
        a, b = np.hypot(q[..., 0], q[..., 1]) - rad + rund, np.abs(q[..., 2]) - halb + rund
        return np.hypot(np.maximum(a, 0), np.maximum(b, 0)) + np.minimum(np.maximum(a, b), 0) - rund

    return f, mitte - weit, mitte + weit


def reif(mitte, gross, klein, m=None, streck=(1, 1)):
    """Ring um die dritte Spalte von m, mit `streck` oval."""
    mitte = np.asarray(mitte, F)
    m = (np.eye(3) if m is None else m).astype(F)
    weit = np.full(3, (gross + klein) * max(streck))

    def f(p):
        q = (p - mitte) @ m
        return np.hypot(np.hypot(q[..., 0] / streck[0], q[..., 1] / streck[1]) - gross, q[..., 2]) - klein

    return f, mitte - weit, mitte + weit


def drehteil(profil, lo_z=None, mitte=(0, 0)):
    """Gedrechseltes Teil um die Z-Achse. profil: Liste (z, Radius)."""
    z, r = np.array(profil, float).T
    mx, my = mitte

    def f(p):
        a = np.hypot(p[..., 0] - mx, p[..., 1] - my) - np.interp(p[..., 2], z, r).astype(F)
        b = np.maximum(z[0] - p[..., 2], p[..., 2] - z[-1])
        return np.maximum(a * 0.8, b).astype(F)

    return f, np.array([mx - r.max(), my - r.max(), z[0]]), np.array([mx + r.max(), my + r.max(), z[-1]])


class Kurve:
    """Glatte Kurve durch Punkte mit mitlaufendem Querschnitt (rx quer, ry hoch)."""

    def __init__(self, punkte, rx, ry=None, quer=(1, 0, 0), n=90):
        p = np.asarray(punkte, float)
        ry = rx if ry is None else ry
        t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]
        t /= t[-1]
        self.p = PchipInterpolator(t, p)
        self.rx = PchipInterpolator(t, np.broadcast_to(rx, len(p)).astype(float))
        self.ry = PchipInterpolator(t, np.broadcast_to(ry, len(p)).astype(float))
        if np.ndim(quer) == 1:
            quer = np.broadcast_to(quer, (len(p), 3))
        self.q = PchipInterpolator(t, np.asarray(quer, float))
        self.n = n

    def rahmen(self, t):
        """Ort, Richtung, quer, hoch an der Stelle t."""
        t = np.clip(t, 0, 1)
        r = einheit(self.p(np.clip(t + 0.01, 0, 1)) - self.p(np.clip(t - 0.01, 0, 1)))
        q = self.q(t)
        q = einheit(q - (q * r).sum(-1, keepdims=True) * r)
        return self.p(t), r, q, np.cross(r, q)


def zug(kurve, kappe=(1.0, 1.0), rillen=0, tief=0.0, muster=None):
    """Körper entlang einer Kurve. `rillen` schnitzt Längsrillen auf die Oberfläche."""
    n = kurve.n
    t = np.linspace(0, 1, n)
    o, r, q, h = (a.astype(F) for a in kurve.rahmen(t))
    rx, ry = kurve.rx(t).astype(F), kurve.ry(t).astype(F)
    baum = cKDTree(o)
    weit = np.maximum(rx, ry).max() * 1.05

    def f(p):
        form = p.shape[:-1]
        p = p.reshape(-1, 3)
        _, i = baum.query(p, workers=-1)
        v = p - o[i]
        w = (v * r[i]).sum(-1)
        # zwischen den Stützstellen weiterlaufen, damit keine Stufen entstehen
        schritt = np.linalg.norm(o[1] - o[0]) if n > 1 else 1
        j = np.clip(i + np.sign(w).astype(int), 0, n - 1)
        teil = np.clip(np.abs(w) / np.maximum(np.linalg.norm(o[j] - o[i], axis=-1), 1e-6), 0, 1) * (i != j)
        teil = teil[:, None].astype(F)
        c = o[i] * (1 - teil) + o[j] * teil
        qq = q[i] * (1 - teil) + q[j] * teil
        hh = h[i] * (1 - teil) + h[j] * teil
        a = rx[i] * (1 - teil[:, 0]) + rx[j] * teil[:, 0]
        b = ry[i] * (1 - teil[:, 0]) + ry[j] * teil[:, 0]
        v = p - c
        u, s = (v * qq).sum(-1), (v * hh).sum(-1)
        vorn = np.where((i == 0) & (w < 0), -w / max(kappe[0], 1e-3), 0) + np.where(
            (i == n - 1) & (w > 0), w / max(kappe[1], 1e-3), 0
        )
        m = np.minimum(a, b)
        k0 = np.sqrt((u / a) ** 2 + (s / b) ** 2 + (vorn / m) ** 2)
        k1 = np.sqrt((u / a**2) ** 2 + (s / b**2) ** 2 + (vorn / m**2) ** 2)
        d = np.where(k0 < 1e-3, -m, k0 * (k0 - 1) / np.maximum(k1, 1e-6))
        if rillen:
            d = d + tief * (0.5 - 0.5 * np.cos(np.pi * rillen * np.clip(u / a, -1, 1))) * np.clip(a / rx.max(), 0, 1)
        if muster:
            d = d + muster((i + teil[:, 0]) / (n - 1), u / a, s / b)
        return d.reshape(form).astype(F)

    return f, o.min(0) - weit, o.max(0) + weit


# ---------- Rauschen ----------
def rauschfeld(saat, n=64):
    w = np.random.default_rng(saat).standard_normal((n, n, n)).astype(F)
    w = gaussian_filter(w, 1.6, mode="wrap")
    return w / w.std()


_FELDER = {}


def rauschen(p, skala, saat=0):
    """Weiches Zufallsfeld, ungefähr -2..2. `skala` = Flecken je Stud (ungefähr)."""
    feld = _FELDER.get(saat)
    if feld is None:
        feld = _FELDER[saat] = rauschfeld(saat)
    q = np.moveaxis(np.asarray(p, F) * np.asarray(skala, F) * 5, -1, 0)
    return map_coordinates(feld, q, order=1, mode="grid-wrap")


# ---------- Skulptur ----------
class Skulptur:
    def __init__(self, lo, hi, fein):
        self.h = fein
        self.lo = np.asarray(lo, float)
        self.form = tuple(int(np.ceil(a / fein)) + 1 for a in np.asarray(hi, float) - self.lo)
        self.d = np.full(self.form, 1.0, F)
        self.art = np.zeros(self.form, np.uint8)
        self.grund = None

    def _ort(self, lo, hi, rand):
        a = np.clip(np.floor((np.asarray(lo) - rand - self.lo) / self.h).astype(int), 0, np.array(self.form) - 1)
        b = np.clip(np.ceil((np.asarray(hi) + rand - self.lo) / self.h).astype(int) + 1, a + 1, self.form)
        s = tuple(slice(i, j) for i, j in zip(a, b))
        g = np.stack(
            np.meshgrid(*[(np.arange(i, j) * self.h + o).astype(F) for i, j, o in zip(a, b, self.lo)], indexing="ij"), -1
        )
        return s, g

    def plus(self, koerper, art=0, k=0.0):
        """Anleimen; k macht den Übergang weich."""
        f, lo, hi = koerper
        s, p = self._ort(lo, hi, k + 3 * self.h)
        n, d = f(p), self.d[s]
        self.art[s] = np.where(n < d, art, self.art[s])
        if k:
            m = np.maximum(k - np.abs(d - n), 0) / k
            self.d[s] = np.minimum(d, n) - m * m * k * 0.25
        else:
            self.d[s] = np.minimum(d, n)

    def minus(self, koerper, art=None, k=0.0):
        """Wegschnitzen."""
        f, lo, hi = koerper
        s, p = self._ort(lo, hi, k + 3 * self.h)
        n, d = -f(p), self.d[s]
        if art is not None:
            self.art[s] = np.where(n > d, art, self.art[s])
        m = np.maximum(k - np.abs(d - n), 0) / k if k else 0
        self.d[s] = np.maximum(d, n) + m * m * k * 0.25

    def bemale(self, f, lo=None, hi=None):
        """Material nach Ort vergeben: f(P) gibt eine Nummer, -1 lässt es, wie es ist."""
        s, p = self._ort(self.lo if lo is None else lo, (self.lo + np.array(self.form) * self.h) if hi is None else hi, 0)
        n = f(p)
        self.art[s] = np.where(n >= 0, n, self.art[s]).astype(np.uint8)

    def merke(self):
        """Den jetzigen Körper als Unterlage für Riemen und Decken festhalten."""
        self.grund = self.d.copy()

    def belag(self, flaeche, lo, hi, dicke, art, rund=0.012, abstand=0.0):
        """Schicht, die sich an den gemerkten Körper schmiegt. flaeche(P) < 0 ist belegt (Abstand zum Rand)."""
        s, p = self._ort(lo, hi, 3 * self.h)
        a = self.grund[s] - dicke
        b = flaeche(p).astype(F)
        # runde Außenkante
        n = np.minimum(np.maximum(a, b), 0) if not rund else None
        if rund:
            a1, b1 = a + rund, b + rund
            n = np.hypot(np.maximum(a1, 0), np.maximum(b1, 0)) + np.minimum(np.maximum(a1, b1), 0) - rund
        else:
            n = np.maximum(a, b)
        n = np.maximum(n, -(self.grund[s] + 0.05))
        self.art[s] = np.where(n < self.d[s], art, self.art[s])
        self.d[s] = np.minimum(self.d[s], n)

    def verschieben(self, f, lo=None, hi=None, nur=None):
        """Oberfläche um f(P) nach innen (+) oder außen (-) versetzen."""
        s, p = self._ort(self.lo if lo is None else lo, (self.lo + np.array(self.form) * self.h) if hi is None else hi, 0)
        nah = np.abs(self.d[s]) < 0.12
        if nur is not None:
            nah &= np.isin(self.art[s], nur)
        d = self.d[s]
        d[nah] += f(p[nah]).astype(F)
        self.d[s] = d

    def netz(self, kleinste=0.02):
        """Gibt Punkte, Dreiecke und das Material je Punkt zurück. Lose Krümel werden entfernt."""
        from skimage.measure import label, marching_cubes

        d = np.pad(self.d, 1, constant_values=1)
        innen, zahl = label(d < 0, return_num=True, connectivity=1)
        if zahl > 1:
            gross = np.bincount(innen.ravel())
            weg = np.flatnonzero(gross < kleinste * gross[1:].max())
            d[np.isin(innen, weg[weg > 0])] = self.h
        v, f, _, _ = marching_cubes(d, 0)
        i = tuple(np.clip(np.round(v - 1).astype(int), 0, np.array(self.form) - 1).T)
        return (v - 1) * self.h + self.lo, f[:, ::-1], beruhigt(f, self.art[i])

    def glatt(self, weich=0.7):
        """Dieselbe Form mit leicht gebrochenen Kanten, nur Punkte und Dreiecke."""
        from skimage.measure import marching_cubes

        d = gaussian_filter(np.pad(np.clip(self.d / self.h, -1.5, 1.5), 1, constant_values=1.5), weich)
        v, f, _, _ = marching_cubes(d, 0)
        return (v - 1) * self.h + self.lo, f[:, ::-1]

    def offenheit(self, v, mass=1.0):
        """Wie frei liegt jeder Punkt? 1 = offen, 0 = tief in einer Ecke. Direkt aus dem Abstandsfeld, ohne Strahlen."""
        q = ((v - self.lo) / self.h).T
        d = gaussian_filter(self.d, 0.7)
        les = lambda x: map_coordinates(d, x, order=1, mode="nearest")
        n = np.stack([les(q + e[:, None]) - les(q - e[:, None]) for e in np.eye(3)])
        n /= np.maximum(np.linalg.norm(n, axis=0), 1e-6)
        zu = np.zeros(len(v))
        weiten = np.array([0.03, 0.07, 0.13, 0.22]) * mass
        for t in weiten:
            zu += np.clip((t - les(q + n * t / self.h)) / t, 0, 1)
        return 1 - np.clip(zu / len(weiten), 0, 1)

    def treffer(self, start, richtung, weit=2.0):
        """Wo trifft ein Strahl von außen die Oberfläche? Zum Auflegen von Nägeln und Zierrat."""
        r = einheit(richtung)
        p = np.asarray(start, float) + np.arange(0, weit, self.h * 0.5)[:, None] * r
        d = map_coordinates(self.d, ((p - self.lo) / self.h).T, order=1, mode="nearest")
        i = np.flatnonzero(d < 0)
        return p[i[0]] if len(i) else None


def beruhigt(f, art, mal=6):
    """Ausgefranste Farbgrenzen glätten: Jeder Punkt nimmt das häufigste Material seiner Nachbarn an."""
    from scipy.sparse import coo_matrix, eye

    n, arten = len(art), int(art.max()) + 1
    i, j = np.r_[f[:, 0], f[:, 1], f[:, 2]], np.r_[f[:, 1], f[:, 2], f[:, 0]]
    nachbar = coo_matrix((np.ones(len(i), F), (i, j)), (n, n)).tocsr()
    nachbar = nachbar + nachbar.T + 2 * eye(n, format="csr", dtype=F)
    w = np.eye(arten, dtype=F)[art]
    for _ in range(mal):
        w = nachbar @ w
        w /= w.sum(1, keepdims=True)
    return w.argmax(1).astype(np.uint8)
