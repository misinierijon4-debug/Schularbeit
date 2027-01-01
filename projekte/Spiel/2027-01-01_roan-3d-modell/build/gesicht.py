"""Roans Tafelgesicht: vier Ausdruecke als Hoehenrelief + Kreidezeichnung.

Koordinaten in Metern auf der Schieferflaeche: x -0.23..0.23, y 0..0.69 (unten = 0).
Ergebnis je Ausdruck: Farbe, Rauheit/Normalen, Leuchtkarte (PNG) und Hoehe (NPY).
"""
import sys, os
import numpy as np, skia
from scipy import ndimage as nd
from scipy.interpolate import PchipInterpolator, CubicSpline
from PIL import Image

W, H = 0.46, 0.69
NX, NY = 2048, 3072
S = NX / W
xs = (np.arange(NX) + .5) / S - W / 2
ys = H - (np.arange(NY) + .5) / S
X, Y = np.meshgrid(xs, ys)
X = X.astype(np.float32); Y = Y.astype(np.float32)
AUSDRUECKE = ["laecheln", "strich", "runde_augen", "jagd"]


def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def g(x0, y0, sx, sy=None, rot=0.):
    sy = sy or sx
    dx, dy = X - x0, Y - y0
    if rot:
        c, s = np.cos(rot), np.sin(rot)
        dx, dy = c * dx + s * dy, -s * dx + c * dy
    return np.exp(-.5 * ((dx / sx) ** 2 + (dy / sy) ** 2))


def rauschen(seed, sig, shape=(NY, NX)):
    r = np.random.default_rng(seed)
    f = max(1, int(sig / 3))
    n = r.standard_normal((shape[0] // f + 3, shape[1] // f + 3)).astype(np.float32)
    n = nd.gaussian_filter(n, sig / f, mode="wrap")
    if f > 1:
        n = nd.zoom(n, f, order=1)
    n = n[:shape[0], :shape[1]]
    return (n - n.mean()) / n.std()


def px(x, y):
    return (np.asarray(x) + W / 2) * S, (H - np.asarray(y)) * S


class Leinwand:
    """Graustufen-Zeichenflaeche mit weichen Strichen."""
    def __init__(s, schwarz=True):
        s.a = np.zeros((NY, NX, 4), np.uint8)
        s.a[..., 3] = 255
        s.sf = skia.Surface(s.a)
        s.c = s.sf.getCanvas()

    def strich(s, pts, w, hell=1., alpha=1., spitz=(0., 0.)):
        """Strich als Polygon mit Verjuengung an Anfang/Ende (0 = spitz, 1 = voll)."""
        p = np.array(pts, float)
        x, y = px(p[:, 0], p[:, 1])
        q = np.stack([x, y], 1)
        t = np.gradient(q, axis=0)
        t /= np.linalg.norm(t, axis=1, keepdims=True) + 1e-9
        n = np.stack([-t[:, 1], t[:, 0]], 1)
        u = np.linspace(0, 1, len(q))
        br = np.interp(u, [0, .35, .65, 1], [spitz[0], 1, 1, spitz[1]]) * w * S / 2
        if np.ndim(w):
            pass
        a = q + n * br[:, None]; b = q - n * br[:, None]
        pa = skia.Path(); pa.addPoly([skia.Point(*v) for v in np.concatenate([a, b[::-1]])], True)
        k = int(np.clip(hell, 0, 1) * 255)
        s.c.drawPath(pa, skia.Paint(AntiAlias=True, Color=skia.Color(k, k, k, int(alpha * 255))))

    def poly(s, pts, hell=1., alpha=1.):
        x, y = px(*np.array(pts, float).T)
        pa = skia.Path(); pa.addPoly([skia.Point(float(a), float(b)) for a, b in zip(x, y)], True)
        k = int(hell * 255)
        s.c.drawPath(pa, skia.Paint(AntiAlias=True, Color=skia.Color(k, k, k, int(alpha * 255))))

    def feld(s):
        s.sf.flushAndSubmit() if hasattr(s.sf, "flushAndSubmit") else None
        return s.a[..., 0].astype(np.float32) / 255


def kurve(pts, n=60):
    p = np.array(pts, float)
    t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]
    return CubicSpline(t, p)(np.linspace(0, t[-1], n))


# ---------------------------------------------------------------- Kopfumriss
_HW = PchipInterpolator(
    [0.030, 0.034, 0.045, 0.065, 0.10, 0.15, 0.21, 0.28, 0.35, 0.41, 0.46, 0.49, 0.505],
    [0.000, 0.030, 0.056, 0.080, 0.106, 0.131, 0.149, 0.160, 0.163, 0.155, 0.128, 0.085, 0.0])


def umriss(n=400):
    t = np.linspace(0, np.pi, n)
    y = .2675 - .2375 * np.cos(t)
    hw = _HW(np.clip(y, .030, .505))
    return np.r_[np.c_[hw, y], np.c_[-hw[::-1], y[::-1]]]


def ohr_pts(s, sk=1.):
    o = kurve([(.158, .305), (.170, .322), (.188, .322), (.200, .302), (.198, .272), (.186, .246),
               (.176, .222), (.166, .212), (.156, .222)], 90)
    o[:, 0] = s * (o[:, 0] - .158) * sk + s * .158
    return o


def zeichne_haare(c, rng):
    """Kreidehaar: kurz, zerzaust, in Buescheln, in der Mitte hochgestellt."""
    bue = []
    for i in range(430):
        u = rng.uniform(-1, 1); r = rng.uniform(0, 1) ** .8
        oben = .466 - .078 * abs(u) ** 3.0
        unten = .424 - .060 * max(0, abs(u) - .5) / .5 - .10 * ss(.86, 1., abs(u))
        bue.append((u * .155, unten + (oben - unten) * r, u, r))
    for i in range(190):
        s = rng.choice([-1, 1]); y = rng.uniform(.305, .43)
        bue.append((s * (_HW(y) - rng.uniform(-.002, .017) * ss(.29, .36, y)), y, s * 1.02, .3))
    bue.sort(key=lambda w: -w[1] + rng.normal(0, .010))
    for ax, y, u, r in bue:
        seit = abs(u) > .97
        L = rng.uniform(.026, .046) if not seit else rng.uniform(.010, .018)
        L *= 1 + .5 * r * (abs(u - .1) < .5)
        if r < .30 and not seit:
            th = -np.pi / 2 + u * .8 + rng.normal(.15, .45); L *= .85
        else:
            th = np.pi / 2 - u * 1.2 + rng.normal(0, .33) + .25 * np.sin(ax * 80)
        sp = np.array([ax, y]) + L * np.array([np.cos(th), np.sin(th)])
        hb = rng.uniform(.35, 1.)
        br = .0065 if not seit else .0035
        for k in range(rng.integers(5, 10)):
            w0 = np.array([ax, y]) + rng.normal(0, br, 2)
            e = sp + rng.normal(0, .0028, 2)
            m = (w0 + e) / 2 + np.array([-np.sin(th), np.cos(th)]) * rng.normal(0, .0035)
            t = np.linspace(0, 1, 9)[:, None]
            p = (1 - t) ** 2 * w0 + 2 * t * (1 - t) * m + t * t * e
            c.strich(p, rng.uniform(.0008, .0017), .0 if k < 2 else np.clip(hb * rng.uniform(.5, 1.15), .1, 1), .9 if k > 1 else .75, (.5, .04))


def braue(c, rng, pts, dick, n=230, hell=1.):
    k = kurve(pts, 60)
    tg = np.gradient(k, axis=0); tg /= np.linalg.norm(tg, axis=1, keepdims=True)
    for i in range(n):
        u = rng.uniform(0, .97); j = int(u * 59)
        nrm = np.array([-tg[j, 1], tg[j, 0]])
        pr = dick * (.35 + 1.0 * np.sin(np.pi * min(1, u * .9 + .12)))
        p0 = k[j] + nrm * rng.uniform(-.5, .5) * pr
        w = rng.normal(.0, .22) + (1 - u) * .55 * np.sign(nrm[1])
        cs, sn = np.cos(w), np.sin(w)
        d = np.array([cs * tg[j, 0] - sn * tg[j, 1], sn * tg[j, 0] + cs * tg[j, 1]])
        L = rng.uniform(.010, .021)
        t = np.linspace(0, 1, 6)[:, None]
        c.strich(p0 + d * L * t - nrm * (t ** 2) * .002, rng.uniform(.0008, .0015),
                 rng.uniform(.45, 1) * hell, .8, (.8, .05))


def risse():
    """Hauptriss oben rechts + Aeste + Haarrisse. Gibt (Tiefe 0..1, Kante 0..1)."""
    rng = np.random.default_rng(5)
    c = Leinwand(); k = Leinwand(); f = Leinwand()
    def zack(p0, p1, n, amp, r=rng):
        t = np.linspace(0, 1, n)[:, None]
        p = np.array(p0) * (1 - t) + np.array(p1) * t
        d = np.array(p1) - np.array(p0); nn = np.array([-d[1], d[0]]) / np.linalg.norm(d)
        o = r.normal(0, amp, n); o[0] = o[-1] = 0
        return p + nn * o[:, None]
    def riss(pts, w, sp):
        pts = np.array(pts)
        t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(pts, axis=0), axis=1))]
        q = np.linspace(0, t[-1], 40)
        p = np.c_[np.interp(q, t, pts[:, 0]), np.interp(q, t, pts[:, 1])]
        p += rng.normal(0, .0005, p.shape)
        k.strich(p, w + .0032, .9, 1, sp); c.strich(p, w, 1, 1, sp)
    haupt = [(.070, .692), (.082, .668), (.094, .655), (.101, .636), (.118, .620), (.136, .610),
             (.147, .596), (.168, .586), (.184, .566), (.203, .556), (.232, .534)]
    riss(haupt, .0072, (.8, .5))
    c.poly([(.106, .633), (.121, .6225), (.1275, .6265), (.1385, .612), (.1495, .6015), (.1375, .6035), (.1255, .6075), (.1215, .6155)])
    k.poly([(.104, .634), (.121, .6245), (.1285, .6285), (.1405, .613), (.152, .6005), (.1375, .6015), (.1235, .6055), (.1195, .6145)], .8)
    for a, b, n, w in [((.138, .612), (.166, .668), 9, .0045), ((.122, .610), (.118, .566), 8, .004),
                       ((.100, .638), (.058, .612), 9, .0022), ((.150, .600), (.158, .572), 6, .003),
                       ((.083, .668), (.046, .672), 7, .002), ((.162, .588), (.205, .606), 8, .0022),
                       ((.118, .568), (.104, .548), 6, .0014), ((.060, .612), (.034, .588), 7, .0012),
                       ((.060, .612), (.040, .622), 5, .0011), ((.186, .566), (.190, .520), 8, .0018)]:
        riss(zack(a, b, n, .0032), w, (1, .08))
    for _ in range(26):       # feine Haarrisse ueberall
        x0, y0 = rng.uniform(-.21, .21), rng.uniform(.02, .67)
        th = rng.uniform(0, 6.28); L = rng.uniform(.02, .07)
        p = zack((x0, y0), (x0 + L * np.cos(th), y0 + L * np.sin(th)), 9, .0025)
        f.strich(p, .0009, rng.uniform(.3, .8), .9, (.2, .1))
        if rng.random() < .5:
            j = rng.integers(2, 7); th2 = th + rng.choice([-1, 1]) * rng.uniform(.5, 1.2)
            q = zack(p[j], p[j] + .5 * L * np.array([np.cos(th2), np.sin(th2)]), 6, .0015)
            f.strich(q, .0007, .5, .9, (.8, .1))
    return c.feld(), np.clip(k.feld() - c.feld(), 0, 1), f.feld()


# ---------------------------------------------------------------- Relief
def relief(art):
    u = Leinwand(); u.poly(umriss()); innen = u.feld() > .5
    d = nd.distance_transform_edt(innen).astype(np.float32) / S
    t = np.clip(d / .105, 0, 1)
    h = .040 * np.sqrt(np.clip(1 - (1 - t) ** 2, 0, 1))
    h = nd.gaussian_filter(h, 5)
    m = ss(0, .02, d)
    jagd, rund, lach = art == "jagd", art == "runde_augen", art == "laecheln"
    f = np.zeros_like(h)
    for s in (-1, 1):
        # Augenhoehlen, Jochbein, eingefallene Wangen, Schlaefen
        f -= .013 * g(s * .066, .286, .030, .022)
        f += .0085 * g(s * .098, .222, .030, .020, s * .35)
        f -= (.008 if not lach else .004) * g(s * .094, .150, .024, .040, s * .25)
        f -= .006 * g(s * .140, .345, .020, .035)
        f += .0055 * g(s * .060, .328, .034, .010, -s * (.15 if not jagd else -.28))   # Brauenwulst
        # Nase
        f += .0105 * g(s * .0195, .1885, .0085, .0095)
        f -= .0135 * g(s * .0110, .1795, .0052, .0036, s * .35)
        f -= .0040 * g(s * .0330, .1930, .0050, .0100, s * .3)
        # Nasolabialfalte
        f -= (.0035 if not lach else .005) * np.exp(-.5 * ((X * s - (.031 + .62 * (.192 - Y) - 3.2 * (.192 - Y) ** 2)) / .0048) ** 2) * ss(.105, .135, Y) * (1 - ss(.185, .200, Y)) * (X * s > 0)
        # Traenensack
        f += .0022 * g(s * .066, .252, .024, .0055, s * .1)
        f -= .0022 * g(s * .066, .243, .026, .0040, s * .15)
    br = np.interp(Y, [.18, .20, .25, .30, .34], [.0135, .0140, .0095, .0085, .013])
    nh = np.interp(Y, [.170, .182, .197, .215, .25, .295, .33, .36], [0, .010, .030, .026, .019, .010, .004, 0])
    f += nd.gaussian_filter((nh * np.exp(-.5 * (X / br) ** 2)).astype(np.float32), 8)
    f += .0055 * g(0, .1965, .0125, .0120)
    f += .010 * g(0, .058, .028, .020)              # Kinn
    f -= .005 * g(0, .086, .030, .008)
    if not jagd:
        f -= .0022 * g(0, .158, .0042, .012)        # Philtrum
    # Stirnfalten
    if art in ("strich", "runde_augen"):
        for k, yy in enumerate((.368, .383, .397)):
            w = Y - yy - .006 * np.cos(X * 30) * (1 if rund else .6) - .0015 * np.sin(X * 90 + k)
            f -= (.0017 if rund else .0011) * np.exp(-.5 * (w / .0019) ** 2) * ss(.115, .07, np.abs(X))
    if jagd:                                         # Zornesfalten
        for s in (-1, 1):
            f -= .0060 * g(s * .0130, .322, .0028, .0170, s * .18)
            f += .0055 * g(s * .0240, .308, .0085, .0130, -s * .5)
        f += .004 * g(0, .320, .005, .018)
        for yy in (.262, .272):
            f -= .0028 * g(0, yy, .016, .0016)
    # Augen
    augen = []
    for s in (-1, 1):
        ex, ey = s * .066, .284
        if rund:
            ex, ey = s * .0665, .276
            r = np.hypot(X - ex, (Y - ey) * .97); R = .0415
            f += .0055 * np.exp(-.5 * ((r - R - .004) / .0045) ** 2)
            f = np.where(r < R, f * ss(0, 1, r / R) - .020 * np.sqrt(np.clip(1 - (r / R) ** 2, 0, 1)) - .006, f)
            auge = ss(R, R - .0012, r)
            lin = np.exp(-.5 * ((r - R) / .0011) ** 2)
            pr = np.hypot(X - ex, Y - ey)
        else:
            tilt = {"laecheln": -.06, "strich": -.02, "jagd": .36}[art] * s
            c, sn = np.cos(tilt), np.sin(tilt)
            dx, dy = c * (X - ex) + sn * (Y - ey), -sn * (X - ex) + c * (Y - ey)
            hb = .0315
            q = np.clip(1 - (dx / hb) ** 2, 0, 1)
            oben = {"laecheln": .0150, "strich": .0095, "jagd": .0080}[art] * q ** .70
            unten = -{"laecheln": .0100, "strich": .0120, "jagd": .0125}[art] * q ** .85
            in_ = (np.abs(dx) < hb)
            auge = np.where(in_, ss(-.0006, .0010, np.minimum(oben - dy, dy - unten)), 0)
            kug = .0055 * np.sqrt(np.clip(1 - (dx / .034) ** 2 - (dy / .026) ** 2, 0, 1))
            f += .0045 * np.where(in_, np.exp(-.5 * ((dy - oben - .0035) / .0030) ** 2) * q ** .4, 0)
            f += .0032 * np.where(in_, np.exp(-.5 * ((dy - unten + .0030) / .0030) ** 2) * q ** .4, 0)
            f -= .0045 * np.where(in_, np.exp(-.5 * ((dy - oben - .0100) / .0020) ** 2) * q ** .5, 0) * (.4 if jagd else 1)
            f = f * (1 - auge * .25) + auge * (kug - .0075)
            lin = np.where(in_, np.maximum(np.exp(-.5 * ((dy - oben) / .0009) ** 2), .75 * np.exp(-.5 * ((dy - unten) / .0008) ** 2)) * (q > .002), 0)
            pr = np.hypot(X - ex, Y - ey - (.0012 if lach else -.001))
        augen.append((auge, lin, pr))
    # Mund
    yb = .124
    if lach:
        ym = yb - .006 + 5.2 * X ** 2
        b = ss(.076, .060, np.abs(X))
        f += .0062 * np.exp(-.5 * ((Y - ym + .0095) / .0062) ** 2) * b
        f += .0045 * np.exp(-.5 * ((Y - ym - .0065 + .002 * np.exp(-.5 * (X / .006) ** 2)) / .0045) ** 2) * b
        f -= .0100 * np.exp(-.5 * ((Y - ym) / .0017) ** 2) * ss(.080, .070, np.abs(X))
        for s in (-1, 1):
            f -= .006 * g(s * .0765, ym[0, 0] * 0 + yb - .006 + 5.2 * .0765 ** 2 + .001, .0042, .0060)
            f += .006 * g(s * .097, .170, .016, .020)
    elif not jagd:
        f += .0030 * g(0, yb - .011, .036, .0070) + .0022 * g(0, yb + .010, .036, .0055)
        f -= .0020 * g(0, yb, .050, .0022)
    else:                       # aufgerissene Mulde hinter dem Zackengrinsen
        ym = .098 + 5.0 * X ** 2
        f -= .0060 * np.exp(-.5 * ((Y - ym) / .020) ** 2) * ss(.150, .125, np.abs(X))
        f += .0045 * np.exp(-.5 * ((Y - ym - .040) / .008) ** 2) * ss(.140, .10, np.abs(X))
    f += .0004 * rauschen(3, 44) + .00010 * rauschen(4, 12)
    h = h + f * m
    # Ohren
    for s in (-1, 1):
        o = ohr_pts(s); L = Leinwand(); L.poly(o)
        d2 = nd.distance_transform_edt(L.feld() > .5) / S
        oh = .016 * ss(0, .003, d2) + .0060 * np.exp(-.5 * ((d2 - .0036) / .0019) ** 2) - .0075 * ss(.006, .011, d2)
        oh += .0055 * g(s * .179, .281, .0028, .020, s * -.22) * ss(.004, .007, d2) + .004 * g(s * .172, .262, .005, .006)
        h = np.maximum(h, nd.gaussian_filter(oh.astype(np.float32), 3))
    return h.astype(np.float32), innen, augen


def normalen(h, staerke=1.):
    gy, gx = np.gradient(h * S * staerke)
    n = np.stack([-gx, gy, np.ones_like(h)], -1)
    return n / np.linalg.norm(n, axis=-1, keepdims=True)


_RISS = None


def male(art, aus):
    global _RISS
    rng = np.random.default_rng(11)
    h, innen, augen = relief(art)
    jagd, rund, lach = art == "jagd", art == "runde_augen", art == "laecheln"
    hg = nd.gaussian_filter(h, 3)
    n = normalen(hg, 1.55)
    nz = n[..., 2]
    kopf = nd.gaussian_filter(innen.astype(np.float32), 4)
    ohr = np.zeros_like(h)
    for s in (-1, 1):
        L = Leinwand(); L.poly(ohr_pts(s)); ohr = np.maximum(ohr, L.feld())
    kopf = kopf * (1 - ss(-.022, .004, Y - (.440 - .085 * (np.abs(X) / .155) ** 3)))
    fig = np.maximum(kopf, nd.gaussian_filter(ohr, 2))
    li = np.array([.45, .50, .74]); li /= np.linalg.norm(li)
    lam = np.clip(n @ li, 0, 1)
    lam2 = np.clip(n @ (np.array([-.75, -.05, .55]) / .93), 0, 1)
    rand = np.clip(1 - nz, 0, 1) ** 1.15
    I = .035 + 1.15 * np.clip(lam - .60, 0, 1) ** 1.35 + .16 * lam2 ** 2 + .34 * rand
    # Kreidige Kontur
    K = Leinwand(); u = umriss(300)
    for _ in range(3):
        q = u + rng.normal(0, .0006, u.shape) + rng.normal(0, .0011, (1, 2))
        K.strich(np.r_[q, q[:2]], .0016, .8, .55, (1, 1))
    for s in (-1, 1):
        o = ohr_pts(s)
        for _ in range(3):
            K.strich(o + rng.normal(0, .0007, (1, 2)), .0019, .85, .6, (.3, .3))
        inn = (o - o.mean(0)) * np.array([.55, .66]) + o.mean(0) + np.array([s * .001, .003])
        K.strich(inn[8:62], .0016, .6, .7, (.1, .1))
    kont = nd.gaussian_filter(K.feld(), 1.2)
    I = I * fig + .50 * kont * (Y < .40 + .05 * (np.abs(X) > .15))
    # Wolkig verwischt
    wolke = .5 + .5 * np.tanh(.9 * rauschen(21, 60) + .5 * rauschen(22, 18))
    I *= .74 + .40 * wolke
    # Schmierspuren mit dem Aermel
    sm = Leinwand()
    for _ in range(26):
        x0, y0 = rng.uniform(-.2, .2), rng.uniform(.03, .66); th = rng.normal(.35, .5); L = rng.uniform(.05, .16)
        tt = np.linspace(0, 1, 20)
        sm.strich(np.c_[x0 + L * tt * np.cos(th), y0 + L * tt * np.sin(th) + .01 * np.sin(tt * 3)], rng.uniform(.008, .03), rng.uniform(.2, .6), .5, (.2, .2))
    faser = nd.gaussian_filter1d(nd.gaussian_filter1d(rng.standard_normal(h.shape).astype(np.float32), 30, axis=1), 1.5, axis=0)
    faser = np.clip(.5 + .3 * faser / faser.std(), 0, 1)
    I += .085 * nd.gaussian_filter(sm.feld(), 9) * faser * (1 + .6 * (1 - fig))
    # Haar: dunkler Grund, dann Striche
    haarzone = Leinwand()
    xx = np.linspace(-1, 1, 60)
    ob = [(a * .160, .455 - .080 * abs(a) ** 3) for a in xx]
    un = [(a * .157, .418 - .055 * max(0, abs(a) - .55) / .45 - .10 * ss(.86, 1, abs(a))) for a in xx[::-1]]
    haarzone.poly(ob + un)
    hz = nd.gaussian_filter(haarzone.feld(), 16)
    schatt = nd.gaussian_filter(np.roll(haarzone.feld(), 70, axis=0), 24)
    I *= (1 - .88 * hz) * (1 - .70 * schatt * (1 - hz))
    C = Leinwand(); zeichne_haare(C, rng); ha = C.feld()
    I = np.maximum(I, .92 * ha) if True else I
    # Augen
    glut = np.zeros_like(h); tief = np.zeros_like(h)
    for auge, lin, pr in augen:
        tief = np.maximum(tief, auge)
        if rund:
            stra = np.exp(-np.clip(pr - .0415, 0, 1) / .012) * (pr > .0415)
            I += stra * (.30 + .25 * np.clip(rauschen(33, 5), -1, 1)) * (1 - auge)
            I = I * (1 - auge) + auge * (.020 * (1 + np.sin(pr * 2600 + rauschen(34, 30)))) + .70 * lin * (.55 + .45 * np.clip(rauschen(35, 12) * .5 + .6, 0, 1))
            glut += 1.0 * ss(.0030, .0018, pr) * (.55 + .45 * ss(.0006, .0016, pr)) + .09 * np.exp(-pr / .0060) + .012 * np.exp(-pr / .018)
        elif jagd:
            I = I * (1 - auge) + .02 * auge + .55 * lin
            glut += auge * (1.0 * ss(.0060, .0034, pr) + .42 * np.exp(-pr / .0075) + .06) + .05 * np.exp(-pr / .016)
        else:
            iris = ss(.0118, .0108, pr)
            ring = np.exp(-.5 * ((pr - .0112) / .0008) ** 2)
            weiss = auge * (1 - iris)
            I = I * (1 - auge) + weiss * .17 + auge * (.26 * ring) + auge * iris * .03 * (1 + np.sin(np.arctan2(Y - .285, np.abs(X) - .066) * 40)) + .62 * lin
            glut += auge * (1.0 * ss(.0032, .0020, pr) + .22 * np.exp(-pr / .0035) + .035 * iris)
    # dunkle Augenringe
    for s in (-1, 1):
        I *= 1 - (.45 if not jagd else .7) * g(s * .066, .285, .040, .027) * (1 - tief) * (0.0 if rund else 1)
    # Nase nachgezogen
    N_ = Leinwand()
    for s in (-1, 1):
        for _ in range(2):
            o = rng.normal(0, .0005, (1, 2))
            N_.strich(kurve([(s * .0205, .2020), (s * .0285, .1950), (s * .0285, .1850), (s * .0215, .1800), (s * .0165, .1825)], 30) + o, .0017, .85, .6, (.1, .25))
            N_.strich(kurve([(s * .0150, .1770), (s * .0075, .1735), (0, .1725)], 16) + o, .0013, .6, .6, (.1, .6))
        I *= 1 - .85 * g(s * .0112, .1795, .0052, .0032, s * .35)
        I *= 1 - .40 * g(s * .0250, .245, .0090, .030, s * .18)
    I += .20 * g(.002, .2030, .0075, .0085) + .11 * g(.003, .245, .0042, .030) * (.6 + .5 * wolke)
    I = np.maximum(I, .8 * N_.feld())
    # Brauen
    B = Leinwand()
    for s in (-1, 1):
        if lach:
            p = [(s * .030, .318), (s * .050, .330), (s * .078, .335), (s * .106, .322)]; dk = .011
        elif art == "strich":
            p = [(s * .028, .320), (s * .050, .3245), (s * .078, .326), (s * .108, .314)]; dk = .012
        elif rund:
            a = .012 if s < 0 else .004
            p = [(s * .026, .334 + a), (s * .046, .352 + a), (s * .074, .358 + a), (s * .110, .334 + a)]; dk = .0115
        else:
            p = [(s * .016, .296), (s * .038, .311), (s * .070, .331), (s * .112, .345)]; dk = .019
        braue(B, rng, p, dk, 320 if jagd else 240)
    I = np.maximum(I, B.feld() * .95)
    # Mund
    M = Leinwand(); zahn = np.zeros_like(h)
    if lach:
        xx = np.linspace(-.078, .078, 70); q = np.c_[xx, .118 + 5.2 * xx ** 2]
        I *= 1 - .9 * np.exp(-.5 * ((Y - (.118 + 5.2 * X ** 2)) / .0016) ** 2) * (np.abs(X) < .078)
        M.strich(q + [0, .0030], .0014, .75, .8, (.1, .1)); M.strich(q + [0, .0034], .0012, .6, .8, (.1, .1))
        M.strich(q[12:-12] * [1, 1] + [0, -.0165], .0016, .55, .8, (.1, .1))
        for s in (-1, 1):
            M.strich(kurve([(s * .073, .158), (s * .081, .150), (s * .085, .138)], 20), .0016, .8, .9, (.1, .1))
    elif not jagd:
        for k in range(5):
            o = rng.normal(0, .0006, 2)
            M.strich(np.array([(-.066, .1245), (0, .1235), (.066, .1215)]) + o, .0040, .95, .55, (.25, .15))
    else:
        nz_ = 15
        def zack(seite, dy, amp, w, r):
            xx = np.linspace(-.142, .142, 2 * nz_ + 1)
            yy = .098 + 5.0 * xx ** 2 + dy * (1 - .55 * (np.abs(xx) / .142) ** 3)
            yy = yy + np.where(np.arange(len(xx)) % 2 == 0, 1, -1) * amp * (1 - .25 * np.abs(xx) / .142)
            yy += r.normal(0, .0022, len(xx)); xx = xx + r.normal(0, .0016, len(xx))
            return np.c_[xx, yy]
        for dy, sd in ((.024, 1), (-.024, 2)):
            p = zack(0, dy, .0145, 0, np.random.default_rng(sd))
            for lage in range(4):
                o = rng.normal(0, .0009, p.shape)
                for a, b in zip(p[:-1] + o[:-1], p[1:] + o[1:]):
                    dd = (b - a) * .05
                    M.strich(np.linspace(a - dd, b + dd, 6), rng.uniform(.0042, .0066), .98, .6, (.45, .5))
            zahn = M.feld()
        dunk = np.exp(-.5 * ((Y - (.098 + 5.0 * X ** 2)) / .024) ** 4) * ss(.158, .135, np.abs(X))
        I *= 1 - .88 * dunk
    mf = M.feld()
    I = np.maximum(I, mf)
    # feine Kratzer quer uebers Gesicht
    kr = Leinwand()
    for _ in range(170):
        x0, y0 = rng.uniform(-.21, .21), rng.uniform(.01, .68); th = rng.uniform(0, 3.14); L = rng.exponential(.014) + .004
        kr.strich(np.array([(0, 0), (.5 * np.cos(th), .5 * np.sin(th) + .06), (np.cos(th), np.sin(th))]) * L + [x0, y0], .0006, rng.uniform(.3, .9), .7, (.1, .1))
    I += .32 * kr.feld()
    # Kreidestaub: Punkte
    st = Leinwand()
    for _ in range(5200):
        x0, y0 = rng.uniform(-.23, .23), rng.uniform(0, .69)
        if rng.random() > .25 + .75 * np.exp(-((x0 / .15) ** 2 + ((y0 - .22) / .16) ** 2)): continue
        a, b = px(x0, y0)
        k = int(rng.uniform(80, 255)); st.c.drawCircle(float(a), float(b), rng.exponential(.9) + .5, skia.Paint(AntiAlias=True, Color=skia.Color(k, k, k)))
    I += .50 * st.feld()
    # Kreidekorn: Kreide haftet nur auf den Spitzen des rauen Schiefers
    korn = .85 * rauschen(41, 1.0) + .42 * rauschen(42, 2.2) + .10 * rauschen(43, 6)
    korn = nd.uniform_filter(korn, 1); korn = .5 + .5 * np.tanh(korn * .95)
    I = np.clip(I, 0, 1); I = np.clip(I * .55 + 1.25 * I ** 1.7, 0, 1)
    deck = ss(-.20, .20, I * 1.12 - korn * .95 + .015)
    strichig = np.maximum.reduce([ha, B.feld(), mf])
    T = I * .62 + deck * I ** .6 * .48
    T = np.where(strichig > .05, np.maximum(T, strichig * (.62 + .38 * (korn < strichig * 1.05))), T)
    T = np.clip(T, 0, 1) * (1 - tief * (.75 if not rund else .9) * (strichig < .05))
    if _RISS is None: _RISS = risse()
    spalt, kante, haar = _RISS
    # Farben (sRGB)
    gr = .5 + .5 * np.tanh(rauschen(51, 90)); gr2 = rauschen(52, 2.)
    schiefer = np.array([.078, .118, .098]) * (1 + .22 * (gr - .5) + .06 * gr2)[..., None]
    schiefer += np.array([.030, .034, .031]) * (nd.gaussian_filter(sm.feld(), 14))[..., None]
    grau = np.array([.100, .112, .106])
    kfl = (fig * .65)[..., None]
    bas = schiefer * (1 - kfl) + grau * (1 + .05 * gr2)[..., None] * kfl
    bas = bas * (1 - .82 * tief[..., None])
    weiss = np.array([.80, .79, .745])
    col = bas + (weiss - bas) * (T ** .92)[..., None]
    col = col * (1 - .35 * haar[..., None]) + np.array([.55, .55, .50]) * .30 * (haar * (korn < .6))[..., None]
    kk = (kante * (korn < .75) * .8)[..., None]
    col = col * (1 - kk) + np.array([.62, .61, .55]) * kk
    col = col * (1 - spalt[..., None]) + np.array([.006, .007, .006]) * spalt[..., None]
    col = np.clip(col, 0, 1)
    emi = np.clip(glut, 0, 1)[..., None] * np.array([1., .78, .18]) + (np.clip(glut - .75, 0, 1)[..., None]) * np.array([0, .6, 1.6])
    emi = np.clip(emi, 0, 1)
    # Relief fuer das Netz + Feindetail fuer Normalen
    hm = h - .016 * nd.gaussian_filter(spalt, 2) + .0006 * nd.gaussian_filter(kante, 3)
    fein = h + .0011 * nd.gaussian_filter(ha, 1.5) + .0010 * nd.gaussian_filter(B.feld(), 1.5) + .0009 * nd.gaussian_filter(mf, 2) \
        + .00016 * deck * (I > .05) + .00010 * rauschen(52, 2.) - .0005 * haar - .010 * nd.gaussian_filter(spalt, 1.5)
    np.save(f"{aus}/gesicht_{art}_hoehe.npy", nd.zoom(nd.gaussian_filter(hm, 2.5), .25, order=1).astype(np.float32))
    # Normalenkarte nur mit dem Detail, das dem Netz fehlt
    det = fein - nd.gaussian_filter(h, 3)
    N = normalen(nd.gaussian_filter(det, .7))
    def sp(a, name): Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)).save(f"{aus}/gesicht_{art}_{name}.png")
    sp(col, "farbe"); sp(emi, "glut"); sp(N * .5 + .5, "normal")
    return col, emi


if __name__ == "__main__":
    aus = sys.argv[1]; os.makedirs(aus, exist_ok=True)
    bl = []
    for a in (sys.argv[2:] or AUSDRUECKE):
        c, e = male(a, aus)
        bl.append(np.clip(c + e, 0, 1)[::3, ::3])
    Image.fromarray((np.concatenate(bl, 1) * 255).astype(np.uint8)).save(f"{aus}/_uebersicht.png")
