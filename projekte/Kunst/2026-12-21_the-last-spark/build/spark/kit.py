"""kit.py - prozeduraler Modellierbaukasten (numpy -> Blender-Mesh).

Jedes Bauteil wird als Punkt-/Polygonliste erzeugt. Fasen werden analytisch gesetzt und als
Face-Attribut "edge" markiert; der Shader legt dort abgeplatzten Lack / blankes Metall an.
"""
import math
import numpy as np

TAU = 2 * math.pi


# ---------------------------------------------------------------- Matrizen
def T(x=0, y=0, z=0):
    m = np.eye(4); m[:3, 3] = (x, y, z); return m


def S(x, y=None, z=None):
    y = x if y is None else y; z = x if z is None else z
    return np.diag([x, y, z, 1.0])


def R(axis, a):
    """Rotation um Achse ('x','y','z' oder Vektor), Winkel in rad."""
    if isinstance(axis, str):
        axis = {"x": (1, 0, 0), "y": (0, 1, 0), "z": (0, 0, 1)}[axis]
    x, y, z = np.asarray(axis, float) / np.linalg.norm(axis)
    c, s = math.cos(a), math.sin(a); C = 1 - c
    m = np.eye(4)
    m[:3, :3] = [[c + x * x * C, x * y * C - z * s, x * z * C + y * s],
                 [y * x * C + z * s, c + y * y * C, y * z * C - x * s],
                 [z * x * C - y * s, z * y * C + x * s, c + z * z * C]]
    return m


def norm(v):
    v = np.asarray(v, float); n = np.linalg.norm(v)
    return v / n if n > 1e-12 else v


def frame(z, up=(0, 0, 1), pos=(0, 0, 0), aim="z"):
    """Orthonormale Basis, deren lokale z-Achse (oder 'y') entlang z zeigt."""
    z = norm(z); up = np.asarray(up, float)
    if abs(np.dot(z, norm(up))) > .999: up = np.array([1.0, 0, 0]) if abs(z[0]) < .9 else np.array([0, 1.0, 0])
    x = norm(np.cross(up, z)); y = np.cross(z, x)
    m = np.eye(4)
    if aim == "z": m[:3, 0], m[:3, 1], m[:3, 2] = x, y, z
    elif aim == "y": m[:3, 0], m[:3, 1], m[:3, 2] = -x, z, y
    elif aim == "-y": m[:3, 0], m[:3, 1], m[:3, 2] = x, -z, y
    m[:3, 3] = pos
    return m


# ---------------------------------------------------------------- Mesh-Sammler
class Mesh:
    def __init__(self):
        self.v, self.f, self.m, self.e, self.n = [], [], [], [], 0
        self.mats = []

    def mid(self, name):
        if name not in self.mats: self.mats.append(name)
        return self.mats.index(name)

    def add(self, v, f, mat, edge=None, M=None):
        v = np.asarray(v, float).reshape(-1, 3)
        if M is not None:
            v = v @ M[:3, :3].T + M[:3, 3]
            if np.linalg.det(M[:3, :3]) < 0: f = [tuple(reversed(q)) for q in f]
        o = self.n
        self.v.append(v); self.n += len(v)
        self.f.extend([tuple(int(i) + o for i in q) for q in f])
        k = self.mid(mat); self.m.extend([k] * len(f))
        self.e.extend(edge if edge is not None else [0.0] * len(f))
        return self

    def join(self, other, M=None, remap=None):
        v = np.concatenate(other.v) if other.v else np.zeros((0, 3))
        if M is not None: v = v @ M[:3, :3].T + M[:3, 3]
        flip = M is not None and np.linalg.det(M[:3, :3]) < 0
        o = self.n; self.v.append(v); self.n += len(v)
        self.f.extend([tuple(i + o for i in (reversed(q) if flip else q)) for q in other.f])
        ids = [self.mid((remap or {}).get(n, n)) for n in other.mats]
        self.m.extend([ids[k] for k in other.m]); self.e.extend(other.e)
        return self

    def verts(self): return np.concatenate(self.v)

    def to_mesh(self, name, matlib, angle=32):
        import bpy
        me = bpy.data.meshes.new(name)
        V = self.verts().astype(np.float32)
        ln = np.fromiter((len(q) for q in self.f), np.int32, len(self.f))
        li = np.fromiter((i for q in self.f for i in q), np.int32, int(ln.sum()))
        me.vertices.add(len(V)); me.vertices.foreach_set("co", V.ravel())
        me.loops.add(len(li)); me.loops.foreach_set("vertex_index", li)
        me.polygons.add(len(ln))
        me.polygons.foreach_set("loop_start", np.concatenate([[0], np.cumsum(ln)[:-1]]).astype(np.int32))
        me.polygons.foreach_set("material_index", np.asarray(self.m, np.int32))
        me.polygons.foreach_set("use_smooth", np.ones(len(ln), bool))
        a = me.attributes.new("edge", "FLOAT", "FACE"); a.data.foreach_set("value", np.asarray(self.e, np.float32))
        me.update(calc_edges=True)
        me.set_sharp_from_angle(angle=math.radians(angle))
        for n in self.mats: me.materials.append(matlib[n])
        return me


# ---------------------------------------------------------------- Profile
def bev(pts, c, closed=False, amin=18):
    """Fast Ecken eines Linienzugs; liefert (Punkte, Kantenflag je Segment)."""
    P = [np.asarray(p, float) for p in pts]; n = len(P); out = []; fl = []
    for i in range(n):
        if not closed and i in (0, n - 1): out.append(P[i]); fl.append(0); continue
        a, b, d = P[i - 1], P[i], P[(i + 1) % n]
        u, w = b - a, d - b; lu, lw = np.linalg.norm(u), np.linalg.norm(w)
        if lu < 1e-9 or lw < 1e-9: continue
        ang = math.degrees(math.acos(np.clip(np.dot(u, w) / lu / lw, -1, 1)))
        if ang < amin or c <= 0: out.append(b); fl.append(0); continue
        k = min(c, .35 * lu, .35 * lw)
        out.append(b - u / lu * k); fl.append(1)
        out.append(b + w / lw * k); fl.append(0)
    return np.array(out), fl


def circle(r, n, a0=0): 
    a = a0 + np.arange(n) * TAU / n
    return np.stack([r * np.cos(a), r * np.sin(a)], 1)


def lathe(ms, prof, mat, M=None, n=40, c=0.0, sx=1, sy=1, sq=2.0, arc=None, edge=True):
    """Drehkoerper um z. prof: [(r,z)...] von unten nach oben (aussen). sq>2: Superellipse."""
    p, fl = bev(prof, c)
    full = arc is None
    a = (np.arange(n) * TAU / n) if full else np.linspace(arc[0], arc[1], n)
    ca, sa = np.cos(a), np.sin(a)
    if sq != 2.0:
        k = (np.abs(ca) ** sq + np.abs(sa) ** sq) ** (-1 / sq); ca, sa = ca * k, sa * k
    v = np.stack([np.outer(p[:, 0], ca) * sx, np.outer(p[:, 0], sa) * sy, np.repeat(p[:, 1:2], n, 1)], -1).reshape(-1, 3)
    f, e = [], []
    for i in range(len(p) - 1):
        if np.allclose(p[i], p[i + 1]): continue
        r0, r1 = p[i, 0] < 1e-9, p[i + 1, 0] < 1e-9
        for j in range(n if full else n - 1):
            k = (j + 1) % n; A, B, C_, D = i * n + j, i * n + k, (i + 1) * n + k, (i + 1) * n + j
            if r0 and r1: continue
            f.append((A, C_, D) if r0 else (A, B, D) if r1 else (A, B, C_, D)); e.append(float(fl[i]) if edge else 0.0)
    return ms.add(v, f, mat, e, M)


def inset(poly, c):
    P = np.asarray(poly, float); a = np.roll(P, 1, 0); b = np.roll(P, -1, 0)
    u = P - a; w = b - P
    u /= np.linalg.norm(u, axis=1, keepdims=True) + 1e-12; w /= np.linalg.norm(w, axis=1, keepdims=True) + 1e-12
    nu, nw = np.stack([-u[:, 1], u[:, 0]], 1), np.stack([-w[:, 1], w[:, 0]], 1)
    b_ = nu + nw; d = (b_ * nu).sum(1, keepdims=True)
    return P + b_ / np.maximum(d, .35) * c


def prism(ms, poly, h, mat, M=None, c=.004, cc=None):
    """Extrudiertes Polygon (CCW) in z von -h/2..h/2 mit umlaufender Fase."""
    P = np.asarray(poly, float)
    if cc is None: cc = c
    pf = [0] * len(P)
    if cc > 0: P, pf = bev(P, cc, True)
    n = len(P); I = inset(P, c) if c > 0 else P
    z = h / 2
    rings = [(I, -z), (P, -z + c), (P, z - c), (I, z)] if c > 0 else [(P, -z), (P, z)]
    v = np.concatenate([np.column_stack([q, np.full(n, zz)]) for q, zz in rings])
    f = [tuple(range(n - 1, -1, -1))]; e = [0.0]
    for i in range(len(rings) - 1):
        ch = c > 0 and i in (0, 2)
        for j in range(n):
            k = (j + 1) % n
            f.append((i * n + j, i * n + k, (i + 1) * n + k, (i + 1) * n + j)); e.append(1.0 if ch or pf[j] else 0.0)
    o = (len(rings) - 1) * n
    f.append(tuple(range(o, o + n))); e.append(0.0)
    return ms.add(v, f, mat, e, M)


def box(ms, sx, sy, sz, mat, M=None, c=.004):
    x, y = sx / 2, sy / 2
    return prism(ms, [(-x, -y), (x, -y), (x, y), (-x, y)], sz, mat, M, c)


def cyl(ms, r, h, mat, M=None, n=24, c=.004, r2=None):
    r2 = r if r2 is None else r2
    return lathe(ms, [(0, -h / 2), (r, -h / 2), (r2, h / 2), (0, h / 2)], mat, M, n, c)


def ring(ms, ro, ri, h, mat, M=None, n=48, c=.004):
    z = h / 2
    return lathe(ms, [(ri, 0), (ri, -z), (ro, -z), (ro, z), (ri, z), (ri, 0)], mat, M, n, c)


def sphere(ms, r, mat, M=None, n=24, m=12, z0=-1, z1=1):
    t = np.linspace(math.asin(z0), math.asin(z1), m + 1)
    return lathe(ms, [(max(0, r * math.cos(x)) if abs(math.cos(x)) > 1e-6 else 0, r * math.sin(x)) for x in t], mat, M, n)


def torus(ms, R0, r, mat, M=None, n=48, m=12):
    t = np.linspace(0, TAU, m + 1)
    return lathe(ms, [(R0 + r * math.cos(x), r * math.sin(x)) for x in t], mat, M, n)


def dome_pts(r, h, k=6, z=0):
    t = np.linspace(0, math.pi / 2, k + 1)
    return [(r * math.cos(x) if x < 1.57 else 0, z + h * math.sin(x)) for x in t]


def bolt(ms, r, mat="steel", M=None):
    """Sechskantschraube mit Unterlegscheibe; z = nach aussen."""
    lathe(ms, [(1.45 * r, 0), (1.45 * r, .2 * r), (0, .2 * r)], mat, M, 14, .06 * r)
    lathe(ms, [(r, .15 * r), (r, .8 * r), (0, .8 * r)], mat, M, 6, .12 * r)
    return ms


def rivet(ms, r, mat, M=None, n=8):
    return lathe(ms, [(r, -.1 * r), (.92 * r, .3 * r), (.6 * r, .62 * r), (0, .75 * r)], mat, M, n)


# ---------------------------------------------------------------- Sweeps
def path_frames(P, closed=False, up=(0, 0, 1)):
    P = np.asarray(P, float); n = len(P)
    if closed: t = np.roll(P, -1, 0) - np.roll(P, 1, 0)
    else: t = np.gradient(P, axis=0)
    t /= np.linalg.norm(t, axis=1, keepdims=True) + 1e-12
    X = np.zeros((n, 3)); u = np.asarray(up, float)
    x = np.cross(u, t[0]); 
    if np.linalg.norm(x) < 1e-3: x = np.cross((1, 0.01, 0), t[0])
    X[0] = norm(x)
    for i in range(1, n): X[i] = norm(X[i - 1] - t[i] * np.dot(X[i - 1], t[i]))
    if closed:
        # Restverdrehung verteilen
        x = norm(X[-1] - t[0] * np.dot(X[-1], t[0])); y0 = np.cross(t[0], X[0])
        a = math.atan2(np.dot(x, y0), np.dot(x, X[0]))
        for i in range(n):
            r = R(t[i], -a * i / n)[:3, :3]; X[i] = r @ X[i]
    return P, t, X, np.cross(t, X)


def sweep(ms, prof, P, mat, M=None, closed=False, up=(0, 0, 1), c=0, scale=None, fixed_up=False, cap=True):
    """Profil (geschlossen, CCW) entlang Pfad."""
    q, fl = bev(prof, c, True) if c > 0 else (np.asarray(prof, float), [0] * len(prof))
    P, t, X, Y = path_frames(P, closed, up)
    if fixed_up:
        X = np.cross(np.asarray(up, float)[None], t); X /= np.linalg.norm(X, axis=1, keepdims=True) + 1e-12; Y = np.cross(t, X)
    n, k = len(P), len(q)
    s = np.ones(n) if scale is None else np.asarray(scale, float)
    v = (P[:, None] + s[:, None, None] * (q[None, :, :1] * X[:, None] + q[None, :, 1:2] * Y[:, None])).reshape(-1, 3)
    f, e = [], []
    for i in range(n if closed else n - 1):
        i2 = (i + 1) % n
        for j in range(k):
            j2 = (j + 1) % k
            f.append((i * k + j, i * k + j2, i2 * k + j2, i2 * k + j)); e.append(float(fl[j]))
    if not closed and cap:
        f.append(tuple(range(k - 1, -1, -1))); f.append(tuple(range((n - 1) * k, n * k))); e += [0.0, 0.0]
    return ms.add(v, f, mat, e, M)


def tube(ms, P, r, mat, M=None, n=10, closed=False, scale=None):
    return sweep(ms, circle(r, n), P, mat, M, closed, scale=scale)


def catmull(P, k=8, closed=False):
    P = np.asarray(P, float); n = len(P); out = []
    idx = lambda i: P[i % n] if closed else P[min(max(i, 0), n - 1)]
    for i in range(n if closed else n - 1):
        a, b, c, d = idx(i - 1), idx(i), idx(i + 1), idx(i + 2)
        for t in np.arange(k) / k:
            out.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    if not closed: out.append(P[-1])
    return np.array(out)


def spring(ms, r, wire, h, turns, mat, M=None, n=12):
    t = np.linspace(0, 1, int(turns * n) + 1); a = t * turns * TAU
    return tube(ms, np.stack([r * np.cos(a), r * np.sin(a), t * h], 1), wire, mat, M, 6)


def chainlink(ms, L, w, r, mat, M=None, seg=6, n=8):
    """Kettenglied: Innenteilung L (Mitte-Mitte), Laenge entlang z."""
    a = np.linspace(-math.pi / 2, math.pi / 2, seg + 1); hw = w / 2; hz = L / 2 + r * .0
    top = np.stack([hw * np.sin(a), 0 * a, hz + hw * np.cos(a) - hw * .35], 1)
    bot = np.stack([-hw * np.sin(a), 0 * a, -hz - hw * np.cos(a) + hw * .35], 1)
    return tube(ms, np.concatenate([top, bot]), r, mat, M, n, closed=True)


# ---------------------------------------------------------------- Zahnraeder
def gear_outline(r, N, k=.5):
    """Zahnprofil am Teilkreis r mit Modul m=2r/N (Kopf 1.0m, Fuss 1.2m, evolventenaehnlich)."""
    m = 2 * r / N; pts = []
    ra, rm, rf = r + .92 * m, r, r - 1.15 * m
    p = TAU / N
    prof = [(-.50, rf), (-.33, rf), (-.255, rm - .5 * m), (-.225, rm), (-.17, rm + .55 * m), (-.105, ra), (.105, ra),
            (.17, rm + .55 * m), (.225, rm), (.255, rm - .5 * m), (.33, rf)]
    for i in range(N):
        for a, rr in prof: pts.append((rr * math.cos((i + a) * p), rr * math.sin((i + a) * p)))
    return np.array(pts), rf


def gear(r, N, h, mat="iron", hub="brass", spokes=6, M=None, c=None, bore=.1, rim=.16, ms=None, dish=0, solid=False, bolts=True):
    """Speichenrad um z. Zahnkranz, Kranzrippe, konische Speichen, Nabe, Schrauben."""
    g = ms or Mesh(); M = np.eye(4) if M is None else M
    o, rf = gear_outline(r, N); c = c if c else min(.12 * h, .2 * 2 * r / N)
    n = len(o); ri = rf - rim * r; z = h / 2
    ang = np.arctan2(o[:, 1], o[:, 0]); inner = np.stack([ri * np.cos(ang), ri * np.sin(ang)], 1)
    io = inset(o, c); ii = np.stack([(ri + c) * np.cos(ang), (ri + c) * np.sin(ang)], 1)
    rings = [(ii, -z), (io, -z), (o, -z + c), (o, z - c), (io, z), (ii, z), (inner, z - c), (inner, -z + c)]
    v = np.concatenate([np.column_stack([q, np.full(n, zz)]) for q, zz in rings]); f, e = [], []
    for i in range(8):
        i2 = (i + 1) % 8
        for j in range(n):
            k = (j + 1) % n; f.append((i * n + j, i * n + k, i2 * n + k, i2 * n + j)); e.append(1.0 if i in (1, 3, 5, 7) else 0.0)
    g.add(v, f, mat, e, M)
    # Verstaerkungsring am Kranz
    ring(g, ri + .05 * r, ri - .03 * r, h * 1.25, mat, M, max(32, min(96, N * 2)), c)
    hr = max(bore * r * 2.1, .13 * r)
    if solid:
        lathe(g, [(hr, -.3 * h), (ri, -.3 * h), (ri, .3 * h), (hr, .3 * h)], mat, M, 48, 0)
    else:
        for i in range(spokes):
            a = i * TAU / spokes; w0, w1 = .115 * r, .075 * r; x0, x1 = hr * .7, ri + .01 * r
            prism(g, [(x0, -w0), (x1, -w1), (x1, w1), (x0, w0)], h * .52, mat, M @ R("z", a), c * .8)
            box(g, x1 - x0, .03 * r, h * .9, mat, M @ R("z", a) @ T((x0 + x1) / 2), c * .6)
    lathe(g, [(bore * r, -.78 * h), (hr, -.78 * h), (hr * 1.0, .78 * h), (bore * r, .78 * h)], hub, M, 40, c)
    lathe(g, [(0, -.95 * h), (bore * r * 1.02, -.95 * h), (bore * r * 1.02, .95 * h), (0, .95 * h)], "steel", M, 24, c)
    if bolts:
        rb = (hr + bore * r) / 2
        for i in range(6):
            for s in (1, -1):
                bolt(g, .03 * r, "steel", M @ R("z", (i + .5) * TAU / 6) @ T(rb, 0, s * .78 * h) @ (np.eye(4) if s > 0 else R("x", math.pi)))
    return g


def ratchet(r, N, h, mat="iron"):
    g = Mesh(); pts = []
    for i in range(N):
        a0, a1 = i * TAU / N, (i + .92) * TAU / N
        pts += [(r * math.cos(a0), r * math.sin(a0)), (.84 * r * math.cos(a0 + .02), .84 * r * math.sin(a0 + .02))][::-1] if 0 else \
               [(.84 * r * math.cos(a0), .84 * r * math.sin(a0)), (r * math.cos(a1), r * math.sin(a1))]
    prism(g, pts, h, mat, None, min(.1 * h, .02 * r), 0)
    lathe(g, [(0, -.8 * h), (.25 * r, -.8 * h), (.25 * r, .8 * h), (0, .8 * h)], "brass", None, 32, .1 * h)
    return g
