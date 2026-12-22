"""sky.py - eigener Volumenrenderer fuer die Aussenwelt (numba, CPU): Himmel, Hoehendunst und Wolkenmeer.
Strahlmarsch durch ein Dichtefeld aus kachelbarem 3D-Rauschen, Sonnenschatten per Sekundaerstrahl, Titanenschatten ueber Ellipsoide,
Tiefenverdeckung ueber die Cycles-Tiefe. Die Energiewelle (front) laeuft als Lichtring durch die Wolken."""
import math
import numpy as np
import numba as nb
from .look import SUN_DIR

N = 96


def _noise(seed=3):
    """Kachelbares 3D-Rauschen (Fourier-Synthese, 1/f^p) in zwei Kanaelen: weiche Ballen und feine Fetzen."""
    r = np.random.RandomState(seed); k = np.fft.fftfreq(N) * N; K = np.sqrt(k[:, None, None] ** 2 + k[None, :, None] ** 2 + k[None, None, :] ** 2); K[0, 0, 0] = 1; out = []
    for p, lo in ((2.6, 1.5), (2.0, 5.0)):
        a = np.fft.fftn(r.normal(0, 1, (N, N, N))) * K ** (-p) * (K > lo); x = np.real(np.fft.ifftn(a)); x /= x.std(); out.append(.5 + .5 * np.tanh(x * .75))
    x = 1 - np.abs(out[0] * 2 - 1); out[0] = .55 * out[0] + .45 * x; return np.stack(out, -1).astype(np.float32)


_nz = None


def noise():
    global _nz
    if _nz is None: _nz = _noise()
    return _nz


@nb.njit(fastmath=True, cache=True, inline="always")
def smp(V, x, y, z, c):
    x = x % N; y = y % N; z = z % N; i = int(x); j = int(y); k = int(z); fx = x - i; fy = y - j; fz = z - k; i %= N; j %= N; k %= N; a = (i + 1) % N; b = (j + 1) % N; d = (k + 1) % N
    fx = fx * fx * (3 - 2 * fx); fy = fy * fy * (3 - 2 * fy); fz = fz * fz * (3 - 2 * fz)
    return ((V[i, j, k, c] * (1 - fx) + V[a, j, k, c] * fx) * (1 - fy) + (V[i, b, k, c] * (1 - fx) + V[a, b, k, c] * fx) * fy) * (1 - fz) + ((V[i, j, d, c] * (1 - fx) + V[a, j, d, c] * fx) * (1 - fy) + (V[i, b, d, c] * (1 - fx) + V[a, b, d, c] * fx) * fy) * fz


@nb.njit(fastmath=True, cache=True, inline="always")
def dens(V, P, x, y, z, t, far):
    """Wolkendichte; Oberkante = grosse Duenung + Ballen, erodiert durch feines Rauschen."""
    if z > 24.0: return 0.0
    q = smp(V, x * .0042 + t * .006, y * .0042, 3.7, 0); q2 = smp(V, x * .0135 + t * .012, y * .0135, z * .012 + 9.1, 0); q3 = smp(V, x * .034 + t * .02, y * .034, z * .034 + 21.3, 0)
    b2 = abs(2 * q2 - 1); b3 = abs(2 * q3 - 1); top = -88.0 + 62.0 * q * q + 62.0 * b2 ** .7 * (.35 + q) + 24.0 * (b3 ** .7 - .5); w = 0.0
    for i in range(P.shape[0]):                                  # um die Beine der Titanen liegt die Wolkendecke ruhig und weich auf Schienbeinhoehe
        r2 = ((x - P[i, 0]) ** 2 + (y - P[i, 1]) ** 2) / 14400.0
        if r2 < 4.0: w = math.exp(-r2 * r2 * 1.3); top = top * (1 - w) + (P[i, 2] + 9.0 * (q2 - .5)) * w; break
    s = top - z
    if s < -9.0: return 0.0
    if far < 2600.0: s += (1 - .72 * w) * (13.0 * (abs(2 * smp(V, x * .075 + t * .04, y * .075, z * .075 - t * .02, 0) - 1) ** .7 - .60) + 6.0 * (smp(V, x * .19, y * .19 + t * .06, z * .19, 1) - .5))
    if s <= 0: return 0.0
    s = s / (6.5 + 3.5 * w)
    return (s if s < 1 else 1.0) * .11


@nb.njit(fastmath=True, cache=True, inline="always")
def shadow(E, x, y, z, sx, sy, sz):
    """Weicher Schatten der Titanen (Ellipsoide)."""
    o = 1.0
    for i in range(E.shape[0]):
        ax = (x - E[i, 0]) / E[i, 3]; ay = (y - E[i, 1]) / E[i, 4]; az = (z - E[i, 2]) / E[i, 5]; bx = sx / E[i, 3]; by = sy / E[i, 4]; bz = sz / E[i, 5]; L = math.sqrt(bx * bx + by * by + bz * bz); bx /= L; by /= L; bz /= L
        b = -(ax * bx + ay * by + az * bz)
        if b <= 0: continue
        d2 = ax * ax + ay * ay + az * az - b * b; w = (math.sqrt(max(d2, 0)) - .80) / .45; w = 0.0 if w < 0 else (1.0 if w > 1 else w); w = w * w * (3 - 2 * w); o = min(o, w)
    return o


@nb.njit(fastmath=True, cache=True, inline="always")
def sky(dx, dy, dz, S, V, t):
    """Morgenhimmel: Verlauf nach Hoehe und Sonnenabstand, Mie-Hof, Sonnenscheibe, hohe Cirren."""
    c = dx * S[0] + dy * S[1] + dz * S[2]; h = max(dz, 0.0); az = .5 + .5 * c; e = math.exp(-h * 5.2); e2 = math.exp(-h * 17.0)
    r = .030 + e * (.26 + .50 * az * az) + e2 * (.34 + .75 * az ** 4); g = .115 + e * (.20 + .17 * az * az) + e2 * (.11 + .30 * az ** 4); b = .36 + e * (.20 - .18 * az * az) + e2 * (.05 - .14 * az)
    m = max(c, 0.0); gl = .55 * m ** 24 + 2.2 * m ** 220 + 9.0 * m ** 2600; r += gl * 1.0; g += gl * .70; b += gl * .40
    if c > .99975: r += 160.; g += 118.; b += 72.
    if dz > .015:
        u = dx / (dz + .10); v = dy / (dz + .10); q = smp(V, u * 5.0 + t * .02, v * 1.6 + u * .8, 40.5, 0); q2 = smp(V, u * 23., v * 9. + u * 5., 11.5, 1); k = (q * .80 + q2 * .40 - .70) * 3.2; k = 0.0 if k < 0 else (1.0 if k > 1 else k); k *= .62 * min(1.0, (dz - .015) * 9); r += k * (.62 + .7 * az - r); g += k * (.36 + .34 * az - g); b += k * (.36 + .06 * az - b)
    return r, g, b


@nb.njit(fastmath=True, parallel=True, cache=True)
def march(V, P, D, A, M, fx, S, E, t, front, sun, jit, zmin):
    h, w = D.shape; out = np.zeros((h, w, 7), np.float32); cx, cy, cz = M[0, 3], M[1, 3], M[2, 3]
    for j in nb.prange(h):
        for i in range(w):
            u = (i + .5 - w / 2) / (w / 2) * fx; v = -(j + .5 - h / 2) / (w / 2) * fx; dx = M[0, 0] * u + M[0, 1] * v - M[0, 2]; dy = M[1, 0] * u + M[1, 1] * v - M[1, 2]; dz = M[2, 0] * u + M[2, 1] * v - M[2, 2]; L = math.sqrt(dx * dx + dy * dy + dz * dz); dx /= L; dy /= L; dz /= L
            dS = float(D[j, i]); full = A[j, i] < .999; tmax = 9000.0 if full else min(dS, 9000.0); s0 = 0.0; done = False; Rs = Gs = Bs = 0.0; Ts = 1.0; tS = 1.0
            # Start erst ausserhalb der Brust (Kugel r=36 um das Herz)
            b = cx * dx + cy * dy + cz * dz; c0 = cx * cx + cy * cy + cz * cz - 36.0 ** 2; q = b * b - c0
            inside = c0 < 0
            if inside: s0 = -b + math.sqrt(max(q, 0.0))
            T_ = 1.0; R_ = G_ = B_ = 0.0; cs = dx * S[0] + dy * S[1] + dz * S[2]; g1 = .62; ph = .32 + .85 * (1 - g1 * g1) / (1 + g1 * g1 - 2 * g1 * cs) ** 1.5 * .30; az = .5 + .5 * cs
            hr, hg, hb = sky(dx, dy, .012, S, V, t)
            # Wolkenschicht z < 24
            a = s0; bb = tmax
            if cz > 24.0:
                if dz >= -1e-5: bb = 0.0
                else: a = max(a, (24.0 - cz) / dz)
            elif dz > 1e-5: bb = min(bb, (24.0 - cz) / dz)
            x = a + jit[j % 64, i % 64] * (1.2 + a * .010)
            while x < bb and T_ > .012:
                if (not done) and x >= dS: Rs, Gs, Bs, tS, done = R_, G_, B_, T_, True
                st = 1.4 + x * .0105; px = cx + dx * x; py = cy + dy * x; pz = cz + dz * x
                if pz < zmin: break
                de = dens(V, P, px, py, pz, t, x)
                if px * px + py * py + pz * pz < 1500.0: de = 0.0
                if de > 1e-4:
                    od = 0.0; ls = 4.0; lx = 0.0
                    for k in range(5): lx += ls; od += dens(V, P, px + S[0] * lx, py + S[1] * lx, pz + S[2] * lx + 0.0, t, x) * ls; ls *= 1.75
                    sh = shadow(E, px, py, pz, S[0], S[1], S[2]); be = math.exp(-od * .75) * .84 + math.exp(-od * .16) * .16; pw = 1 - .55 * math.exp(-de * 42.); li = sun * sh * be * ph * pw; up = min(1.0, max(0.0, (pz + 105.0) / 75.0)); ao = math.exp(-1.6 * max(0.0, min(1.0, (dens(V, P, px, py, pz + 9.0, t, x) + dens(V, P, px, py, pz + 20.0, t, x)) * 8.0))); am = .12 + .88 * up * ao
                    cr = li * 1.0 + am * (.060 + .09 * az); cg = li * .58 + am * (.098 + .03 * az); cb = li * .27 + am * (.225 - .05 * az)
                    rr = math.sqrt(px * px + py * py); f = (rr - front) / (26.0 + .10 * front); f = math.exp(-f * f) * (1.0 if front > 60 else 0.0) * min(1.0, 260.0 / (front + 1)) ** .5 * 2.6; behind = .11 * math.exp(-max(front - rr, 0) / 700.0) if (rr < front and front > 60) else 0.0; f = (f + behind * math.exp(-rr / 260.)) * (1 - .55 * up); cr += f * 1.0; cg += f * .46; cb += f * .12
                    hz = 1 - math.exp(-x / 2600.0); cr = cr * (1 - hz) + hr * hz; cg = cg * (1 - hz) + hg * hz; cb = cb * (1 - hz) + hb * hz
                    e = math.exp(-de * st); k = T_ * (1 - e); R_ += k * cr; G_ += k * cg; B_ += k * cb; T_ *= e
                x += st
            if not done: Rs, Gs, Bs, tS = R_, G_, B_, T_
            # Hoehendunst analytisch: einmal bis zur Oberflaeche, einmal bis zum Himmel
            for q in range(2):
                tm = min(dS, 9000.0) if q == 0 else 9000.0; r, g, b2, T2 = (Rs, Gs, Bs, tS) if q == 0 else (R_, G_, B_, T_)
                if tm > s0: y0 = cz + dz * s0; H = 130.0; s1 = tm - s0; kz = dz / H; ex = math.exp(-(y0 + 60.) / H); od = .00034 * ex * (s1 if abs(kz * s1) < 1e-3 else (1 - math.exp(-kz * s1)) / kz); od = min(od, 6.0); e = math.exp(-od); r += T2 * (1 - e) * hr; g += T2 * (1 - e) * hg; b2 += T2 * (1 - e) * hb; T2 *= e
                if q == 0: out[j, i, 0] = r; out[j, i, 1] = g; out[j, i, 2] = b2; out[j, i, 3] = T2
                else:
                    if full: r2, g2, b3 = sky(dx, dy, dz, S, V, t); r += T2 * r2; g += T2 * g2; b2 += T2 * b3
                    out[j, i, 4] = r; out[j, i, 5] = g; out[j, i, 6] = b2
    return out


def ellipsoids(far=()):
    s = 170.0; b = [(0, 0, 0, 34, 31, 31), (0, 0, 52, 27, 25, 23), (0, 0, 31, 13, 13, 12), (27, -20, -10, 10, 18, 16), (-27, -20, -10, 10, 18, 16), (0, -36, -25, 24, 12, 7), (0, 0, -40, 16, 15, 12), (8, 8, 118, 26, 26, 20)]; o = list(b)
    for X in far:
        for q in b[:3] + b[6:]:
            p = X @ np.array([q[0] / s, q[1] / s, q[2] / s, 1]); k = np.linalg.norm(X[:3, 0]) / s; o.append((*p[:3], q[3] * k, q[4] * k, q[5] * k))
    return np.array(o, np.float64)


def render(D, A, M, lens, t, front, far=(), sun=3.4, seed=0):
    """D Tiefe (h,w), A Deckkraft; -> (Licht RGB, Transmission). t in Sekunden."""
    J = (np.random.RandomState(seed).permutation(4096).reshape(64, 64) / 4096.).astype(np.float32)
    P = np.array([(0, 0, -71.0)] + [(X[0, 3], X[1, 3], X[2, 3] - 68.0 * np.linalg.norm(X[:3, 0]) / 170) for X in far], np.float64)
    return march(noise(), P, D.astype(np.float32), A.astype(np.float32), np.asarray(M, np.float64), 18.0 / lens, np.asarray(SUN_DIR, np.float64), ellipsoids(far), float(t), float(front), float(sun), J, -210.0)
