"""Geometrie-Werkzeug: Gitterflaechen, Rohre, Volumenmodelle -> Blender-Objekte."""
import numpy as np
from scipy import ndimage as nd
from scipy.interpolate import PchipInterpolator, CubicSpline

V = lambda *a: np.array(a, float)
norm = lambda v: np.asarray(v, float) / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-12)
pch = lambda x, y: PchipInterpolator(np.array(x, float), np.array(y, float), axis=0, extrapolate=True)


def ss(a, b, x):
    t = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


_vol = {}
def rausch3(p, seed=0, sig=1.6):
    """Weiches periodisches 3D-Rauschen (~N(0,1)); Eingabe in Gitterzellen."""
    k = (seed, sig)
    if k not in _vol:
        v = np.random.default_rng(seed).standard_normal((48,) * 3)
        v = nd.gaussian_filter(v, sig, mode="wrap"); _vol[k] = (v / v.std()).astype(np.float32)
    p = np.asarray(p, float)
    if p.ndim == 1: return rausch3(p[None], seed, sig)[0]
    return nd.map_coordinates(_vol[k], np.moveaxis(p, -1, 0), order=1 if p.size > 3e6 else 3, mode="grid-wrap")


class Teil:
    def __init__(s, name, mat):
        s.name, s.mat = name, mat
        s.v, s.f, s.uv, s.w = [], [], [], []      # Ecken, Flaechen, Schleifen-UV, Gewichte
        s.n = 0

    def dazu(s, v, f, uv, w):
        """w: dict Knochen -> Array(len(v)) oder Name."""
        v = np.asarray(v, float).reshape(-1, 3)
        if isinstance(w, str): w = {w: np.ones(len(v))}
        s.f.append(np.asarray(f) + s.n); s.v.append(v); s.uv.append(np.asarray(uv, float)); s.w.append((s.n, len(v), w))
        s.n += len(v)
        return s


def gradn(P, zu):
    """Normalen eines Gitters [nv,nu,3]."""
    if zu:
        du = np.roll(P, -1, 1) - np.roll(P, 1, 1)
    else:
        du = np.gradient(P, axis=1)
    dv = np.gradient(P, axis=0)
    return norm(np.cross(du, dv))


def gitter(P, UV, zu=False, dicke=0., aussen=None):
    """Gitter -> (v, f, uv). UV [nv, nu(+1 wenn zu), 2]. dicke>0: Schale nach innen mit Rand.
    aussen: Array [nv,nu,3] oder Punktliste der Mittellinie fuer die Ausrichtung."""
    P = np.asarray(P, float); nv, nu = P.shape[:2]
    N = gradn(P, zu)
    dreh = False
    if aussen is not None:
        if np.sum(N * (P - aussen)) < 0:
            N = -N; dreh = True        # nur die Umlaufrichtung drehen, Eckenreihenfolge (und Gewichte) bleiben
    m = nu if zu else nu - 1
    i, j = np.meshgrid(np.arange(nv - 1), np.arange(m), indexing="ij")
    i, j = i.ravel(), j.ravel(); j2 = (j + 1) % nu
    F = np.stack([i * nu + j, i * nu + j2, (i + 1) * nu + j2, (i + 1) * nu + j], 1)
    def u(a, b): return UV[a, b]
    U = np.stack([u(i, j), u(i, j + 1), u(i + 1, j + 1), u(i + 1, j)], 1)
    v = P.reshape(-1, 3)
    if dicke:
        k = nv * nu
        v = np.concatenate([v, (P - N * dicke).reshape(-1, 3)])
        F2 = F[:, ::-1] + k; U2 = U[:, ::-1]
        fl, ul = [F, F2], [U, U2]
        def rand(a, b, ua, ub):
            fl.append(np.stack([b, a, a + k, b + k], 1)); ul.append(np.stack([ub, ua, ua + .004, ub + .004], 1))
        jj = np.arange(m); j3 = (jj + 1) % nu
        rand(jj, j3, UV[0, jj], UV[0, jj + 1]); z = (nv - 1) * nu
        rand(z + j3, z + jj, UV[-1, jj + 1], UV[-1, jj])
        if not zu:
            ii = np.arange(nv - 1)
            rand((ii + 1) * nu, ii * nu, UV[ii + 1, 0], UV[ii, 0]); rand(ii * nu + nu - 1, (ii + 1) * nu + nu - 1, UV[ii, -1], UV[ii + 1, -1])
        F, U = np.concatenate(fl), np.concatenate(ul)
    return (v, F[:, ::-1], U[:, ::-1]) if dreh else (v, F, U)


def verdoppeln(w, dicke):
    """Gewichte [nv,nu] passend zur Schale."""
    return {k: np.tile(np.asarray(a).ravel(), 2 if dicke else 1) for k, a in w.items()}


def rahmen(C, vorn):
    """Mitgefuehrte Achsen laengs einer Kurve. Gibt Tangente, Vorn, Seite."""
    C = np.asarray(C, float); T = norm(np.gradient(C, axis=0))
    f = np.asarray(vorn, float); A = np.zeros_like(C)
    for i, t in enumerate(T):
        f = f - t * (f @ t); f = f / np.linalg.norm(f); A[i] = f
    return T, A, np.cross(T, A)


def laenge(C):
    return np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]


def rohr(C, rx, ry, vorn, nu=48, disp=None, uvs=1., n=2., kappe=False, twist=0.):
    """Rohr um Kurve C: rx quer, ry in 'vorn'-Richtung. disp(theta[1,nu], s[nv,1]) in m nach aussen.
    Gibt P, UV(nu+1), Achse, s."""
    C = np.asarray(C, float); nv = len(C)
    T, A, B = rahmen(C, vorn)
    th = np.linspace(0, 2 * np.pi, nu, endpoint=False)[None] + twist
    s = laenge(C)[:, None]
    rx = np.broadcast_to(np.asarray(rx, float).reshape(-1, 1), (nv, 1)); ry = np.broadcast_to(np.asarray(ry, float).reshape(-1, 1), (nv, 1))
    c, d = np.cos(th), np.sin(th)
    e = 2. / n
    cc, dd = np.sign(c) * np.abs(c) ** e, np.sign(d) * np.abs(d) ** e
    o = disp(th, s) if disp is not None else 0
    P = C[:, None] + A[:, None] * (cc * ry + c * o)[..., None] + B[:, None] * (dd * rx + d * o)[..., None]
    um = float(np.median(2 * np.pi * (rx + ry) / 2))
    k = max(1, round(um / uvs * 2)) / 2             # ganze Karos rundherum -> keine sichtbare Naht
    UV = np.stack(np.broadcast_arrays(np.linspace(0, k, nu + 1)[None], s / uvs), -1).copy()
    return P, UV, C[:, None], s


def drehkoerper(prof, nu=64, uvs=.1):
    """prof: [(r, z), ...] um die z-Achse."""
    p = np.array(prof, float); th = np.linspace(0, 2 * np.pi, nu, endpoint=False)
    P = np.stack([p[:, :1] * np.sin(th), -p[:, :1] * np.cos(th), np.broadcast_to(p[:, 1:], (len(p), nu))], -1)
    L = laenge(np.c_[p, 0 * p[:, :1]])
    UV = np.stack(np.broadcast_arrays(np.linspace(0, 2 * np.pi * p[:, 0].max() / uvs, nu + 1)[None], L[:, None] / uvs), -1).copy()
    return P, UV


def dichte_linie(p, n):
    p = np.array(p, float); t = laenge(p); return np.stack([np.interp(np.linspace(0, t[-1], n), t, p[:, k]) for k in range(p.shape[1])], 1)


def spline(p, n):
    p = np.array(p, float); t = laenge(p); return CubicSpline(t, p)(np.linspace(0, t[-1], n))


def draht(C, r, vorn=(0, -1, 0.01), nu=8, uvs=.1, spitz=(1, 1)):
    C = np.asarray(C, float); u = np.linspace(0, 1, len(C))
    rr = r * np.interp(u, [0, .1, .9, 1], [spitz[0], 1, 1, spitz[1]])
    P, UV, ax, _ = rohr(C, rr, rr, vorn, nu, uvs=uvs)
    return gitter(P, UV, True, aussen=ax)


def ring(R, r, M, nu=40, nv=12, rx=1., ry=1.):
    """Torus in der xy-Ebene, mit 4x4-Matrix M platziert."""
    a = np.linspace(0, 2 * np.pi, nu, endpoint=False); b = np.linspace(0, 2 * np.pi, nv, endpoint=False)
    A, B = np.meshgrid(a, b)
    P = np.stack([(R + r * np.cos(B)) * np.cos(A) * rx, (R + r * np.cos(B)) * np.sin(A) * ry, r * np.sin(B)], -1)
    P = np.concatenate([P, P[:1]], 0)
    UV = np.stack(np.broadcast_arrays(np.linspace(0, 4, nu + 1)[None], np.linspace(0, .5, nv + 1)[:, None]), -1).copy()
    c = np.stack([R * np.cos(A) * rx, R * np.sin(A) * ry, 0 * A], -1); c = np.concatenate([c, c[:1]])
    v, f, u = gitter(P, UV, True, aussen=c)
    return v @ M[:3, :3].T + M[:3, 3], f, u


def matrix(o, x, y, z):
    M = np.eye(4); M[:3, 0], M[:3, 1], M[:3, 2], M[:3, 3] = x, y, z, o; return M


def achsen(nrm, oben=(0, 0, 1)):
    z = norm(nrm); x = np.cross(oben, z)
    if np.linalg.norm(x) < 1e-3: x = np.cross((0, 1, 0), z)
    x = norm(x); return x, np.cross(z, x), z


def knopf(o, nrm, r, oben=(0, 0, 1)):
    x, y, z = achsen(nrm, oben)
    P, UV = drehkoerper([(1e-4, .28 * r), (.45 * r, .28 * r), (.62 * r, .32 * r), (.72 * r, .44 * r), (.9 * r, .42 * r), (r, .25 * r), (.95 * r, 0), (1e-4, 0)], 24, .05)
    v, f, u = gitter(P, UV, True, aussen=V(0, 0, .14 * r))
    return v @ np.stack([x, y, z]) + o, f, u


def rundbox(mi, ma, r=.004, n=(8, 8, 8), wob=0., seed=0):
    """Box mit abgerundeten Kanten, unterteilt; lokale Achsen."""
    mi, ma = np.array(mi, float), np.array(ma, float); c = (mi + ma) / 2; h = (ma - mi) / 2
    vs, fs, us, k = [], [], [], 0
    for ax in range(3):
        for sg in (-1, 1):
            a, b = (ax + 1) % 3, (ax + 2) % 3
            def lin(m, hh):
                q = np.linspace(-1, 1, m + 1) * (hh - r); return np.r_[-hh, -hh + r * .3, q, hh - r * .3, hh]
            A, B = np.meshgrid(lin(n[a], h[a]), lin(n[b], h[b]))
            p = np.zeros(A.shape + (3,)); p[..., ax] = sg * h[ax]; p[..., a] = A; p[..., b] = B
            q = np.clip(p, -(h - r), h - r); d = p - q; l = np.linalg.norm(d, axis=-1, keepdims=True)
            p = q + d / np.maximum(l, 1e-9) * np.minimum(l, r)
            if sg < 0: p = p[:, ::-1]; A = A[:, ::-1]; B = B[:, ::-1]
            lang = np.argmax(h)
            uv = np.stack([A, B], -1) if a == lang or ax == lang else np.stack([B, A], -1)
            v, f, u = gitter(p + c, uv)
            vs.append(v); fs.append(f + k); us.append(u); k += len(v)
    v, f, u = np.concatenate(vs), np.concatenate(fs), np.concatenate(us)
    if wob: v = v + wob * np.stack([rausch3(v * 22 + 7 * i, seed + i) for i in range(3)], -1)
    return v, f, u


def verschmelzen(v, f, uv, tol=1e-5):
    k = np.round(v / tol).astype(np.int64)
    _, ix, inv = np.unique(k, axis=0, return_index=True, return_inverse=True)
    return v[ix], inv.reshape(-1)[f], uv


# ------------------------------------------------ Volumenmodell (SDF)
def smin(a, b, k):
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1); return b * (1 - h) + a * h - k * h * (1 - h)


def kapsel(p, a, b, ra, rb):
    a, b = np.asarray(a, np.float32), np.asarray(b, np.float32); ab = b - a
    t = np.clip(((p - a) @ ab) / (ab @ ab), 0, 1)
    return np.linalg.norm(p - a - t[..., None] * ab, axis=-1) - (ra + (rb - ra) * t)


def marschieren(sdf, mi, ma, h):
    from skimage.measure import marching_cubes
    ax = [np.arange(mi[i], ma[i] + h, h, dtype=np.float32) for i in range(3)]
    p = np.stack(np.meshgrid(*ax, indexing="ij"), -1)
    v, f, n, _ = marching_cubes(sdf(p), 0., spacing=(h,) * 3)
    v = v + np.array([a[0] for a in ax])
    fn = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    c = v[f].mean(1); g = c + norm(fn) * h * .5
    if np.median(sdf(g[:3000].astype(np.float32)) - sdf(c[:3000].astype(np.float32))) < 0: f = f[:, ::-1]
    return v, f


def wuerfel_uv(v, f, uvs):
    fn = np.abs(np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])); ax = np.argmax(fn, 1)
    p = v[f] / uvs; r = np.zeros(f.shape + (2,))
    for k, (a, b) in enumerate(((1, 2), (0, 2), (0, 1))):
        m = ax == k; r[m] = p[m][..., [a, b]]
    return r


def stapel(l, axis=0):
    """np.stack mit automatischem Angleichen der Formen."""
    return np.stack(np.broadcast_arrays(*l), axis)
