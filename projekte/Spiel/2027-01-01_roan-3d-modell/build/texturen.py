"""Kachelbare Stoff-, Leder-, Holz-, Metall- und Hauttexturen (Farbe + Normal + Rauheit)."""
import sys, os
import numpy as np, skia
from scipy import ndimage as nd
from PIL import Image
AUS = sys.argv[1]; os.makedirs(AUS, exist_ok=True)


def rau(seed, sig, n, sy=None):
    r = np.random.default_rng(seed).standard_normal((n, n)).astype(np.float32)
    a = nd.gaussian_filter(r, (sy or sig, sig), mode="wrap")
    return (a - a.mean()) / a.std()


def normal(h, k=1.):
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * k; gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * k
    n = np.stack([-gx, gy, np.ones_like(h)], -1)
    return n / np.linalg.norm(n, axis=-1, keepdims=True) * .5 + .5


def sichern(name, farbe, h=None, k=1., rauh=None):
    sp = lambda a, t: Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)).save(f"{AUS}/{name}_{t}.png")
    sp(farbe, "farbe")
    if h is not None: sp(normal(h, k), "normal")
    if rauh is not None:
        z = np.zeros_like(rauh); sp(np.stack([z, rauh, z], -1), "rauh")


def tweed():
    """Brauner Koeper-Tweed, doppeltes rostfarbenes Karo. Kachel = 2x2 Karos."""
    n = 2048
    y, x = np.mgrid[0:n, 0:n]
    f = 16                                                   # Fadenbreite in Pixeln
    i, j = x // f, y // f
    u, v = (x % f) / f - .5, (y % f) / f - .5
    nf = n // f
    fisch = np.where((i // 16) % 2 == 0, i, -i)             # Fischgrat
    kette = ((fisch + j) % 4) < 2
    r = np.random.default_rng(2)
    kf = r.normal(0, 1, nf); sf = r.normal(0, 1, nf)
    br = np.array([.165, .098, .062])
    def faden(idx, zufall, karo):
        c = br * (1 + .16 * zufall[idx])[..., None]
        k = idx % (nf // 2)
        rost = (k == 19) | (k == 20) | (k == 24) | (k == 25); dunkel = (k == 21) | (k == 22) | (k == 23) | (k == 18) | (k == 26)
        hell = (k == 51) | (k == 53)
        c = np.where(rost[..., None], np.array([.47, .225, .092]), c)
        c = np.where(dunkel[..., None], np.array([.085, .052, .038]), c)
        c = np.where(hell[..., None], np.array([.30, .20, .125]), c)
        return c
    far = np.where(kette[..., None], faden(i, kf, 0), faden(j, sf, 0) * .88)
    hoe = np.where(kette, np.sqrt(np.clip(1 - (2 * u) ** 2, 0, 1)) * (1 - .35 * (2 * v) ** 2),
                   np.sqrt(np.clip(1 - (2 * v) ** 2, 0, 1)) * (1 - .35 * (2 * u) ** 2) * .85)
    dreh = np.sin((u + v) * 14) * .09
    hoe = hoe + dreh + .20 * rau(3, 2.2, n)
    far = far * (.50 + .55 * np.clip(hoe, 0, 1.2))[..., None]
    # Noppen und Haerchen
    fl = rau(4, 1.4, n); nop = nd.gaussian_filter((np.random.default_rng(6).random((n, n)) > .99985).astype(np.float32), 4, mode="wrap")
    nop /= nop.max()
    far = far * (1 + .10 * fl)[..., None] + (nop * .5)[..., None] * np.array([.30, .20, .13])
    sf_ = skia.Surface(np.zeros((n, n, 4), np.uint8)); arr = np.zeros((n, n, 4), np.uint8); sf_ = skia.Surface(arr); c = sf_.getCanvas()
    for _ in range(9000):
        a, b = r.uniform(0, n, 2); th = r.uniform(0, 6.3); L = r.uniform(10, 42); k = int(r.uniform(90, 255))
        p = skia.Path(); p.moveTo(a, b); p.quadTo(a + L * np.cos(th) * .5 + r.normal(0, 6), b + L * np.sin(th) * .5 + r.normal(0, 6), a + L * np.cos(th), b + L * np.sin(th))
        c.drawPath(p, skia.Paint(AntiAlias=True, Style=skia.Paint.kStroke_Style, StrokeWidth=1.3, Color=skia.Color(k, k, k)))
    hae = arr[..., 0] / 255.
    far = far * (1 - .30 * hae[..., None]) + .30 * hae[..., None] * np.array([.36, .24, .16])
    far *= (1 + .10 * rau(7, 90, n))[..., None]
    sichern("tweed", np.clip(far, 0, 1) ** .88, hoe + .5 * hae, 1.6, .90 + .05 * fl * .3)


def strick():
    """Dunkelgruene Strickmaschen (rechts gestrickt)."""
    n = 1024; m = 32
    y, x = np.mgrid[0:n, 0:n]
    u = (x % m) / m; s = np.where(u < .5, 1, -1); uu = np.where(u < .5, u * 2, 2 - u * 2)      # halbe Masche
    v = ((y + (uu * .95) * m * .8) % (m * .75)) / (m * .75)
    hoe = np.sqrt(np.clip(1 - (2 * v - 1) ** 2, 0, 1)) * (np.sin(np.pi * np.clip(uu * .92 + .06, 0, 1)) ** .6)
    fas = np.sin((v * 2.2 + uu * 1.4) * 9) * .08
    hoe = hoe + fas + .14 * rau(2, 1.5, n)
    far = np.array([.072, .112, .078]) * (.22 + .95 * np.clip(hoe, 0, 1.2))[..., None] * (1 + .12 * rau(3, 40, n) + .09 * rau(5, 2, n))[..., None]
    fl = np.random.default_rng(1).random((n, n)) > .9975
    far += nd.gaussian_filter(fl.astype(float), 1, mode="wrap")[..., None] * .35
    sichern("strick", far, hoe, 2.6, .92 + 0 * hoe)


def leder(name, grund, seed, abr, korn=7):
    n = 1024
    r = np.random.default_rng(seed)
    p = r.integers(0, n, (int((n / korn) ** 2 / 2.2), 2))
    im = np.ones((n, n), bool); im[p[:, 0], p[:, 1]] = False
    im3 = np.tile(im, (3, 3))[n - 64:2 * n + 64, n - 64:2 * n + 64]
    d, ix = nd.distance_transform_edt(im3, return_indices=True)
    d = d[64:-64, 64:-64]; zel = (ix[0] * 7919 + ix[1] * 104729)[64:-64, 64:-64] % 97 / 97.
    hoe = 1 - (d / d.max()) ** 1.3 * 1.6 + .25 * rau(seed + 1, 30, n)
    kno = np.exp(-(rau(seed + 2, 26, n, 60) / .09) ** 2) * np.clip(rau(seed + 9, 90, n) - .6, 0, 1)
    hoe -= .7 * nd.gaussian_filter(kno, 1)
    ab = np.clip(.5 + .5 * np.tanh(1.3 * rau(seed + 3, 60, n) + .7 * rau(seed + 4, 12, n)), 0, 1)
    far = np.array(grund) * (.80 + .22 * zel + .18 * (hoe - .5) + .10 * rau(seed + 5, 50, n))[..., None]
    far = far * (1 - .5 * ab[..., None] * abr) + np.array(grund) * 2.3 * .5 * ab[..., None] * abr
    far = far * (1 - .45 * kno[..., None])
    sichern(name, far, hoe, 1.3, np.clip(.48 + .25 * ab + .1 * (1 - hoe), 0, 1))


def holz():
    """Altes, abgestossenes Rahmenholz; Maserung entlang u."""
    n = 1024
    y, x = np.mgrid[0:n, 0:n] / n
    w = rau(1, 120, n, 30) * .03
    yy = y + w
    ring = .5 + .5 * np.sin(2 * np.pi * (yy * 9 + .9 * rau(2, 220, n, 26) * .35))
    fas = rau(3, 60, n, 1.1); fas2 = rau(4, 140, n, 3.)
    risse = np.clip((-fas2 - 1.35) * 2.0, 0, 1) * (rau(5, 90, n, 40) > -.3)
    hoe = .55 * ring * .5 + .22 * fas - 1.6 * nd.gaussian_filter(risse, .8)
    far = np.array([.235, .125, .062]) * (.62 + .42 * ring + .16 * fas + .10 * rau(6, 80, n))[..., None]
    ab = (.6 * np.clip(rau(7, 130, n, 2.2) * .7 + rau(8, 70, n, 60) * .7 - .75, 0, 1))[..., None]
    far = far * (1 - ab) + ab * np.array([.46, .29, .165])
    far = far * (1 - .85 * risse[..., None])
    sichern("holz", far, hoe, 2.2, np.clip(.58 - .15 * ring + .25 * risse, 0, 1))


def haut():
    """Graue, trockene Haut mit Kreidestaub in den Poren."""
    n = 1024
    a, b = rau(1, 3.0, n), rau(2, 1.3, n); c = rau(3, 60, n)
    ad = np.exp(-(rau(4, 40, n) / .10) ** 2)
    lin = np.exp(-(rau(5, 9, n) / .16) ** 2) * .6
    hoe = .30 * a + .12 * b - .55 * lin
    far = np.array([.405, .385, .375]) * (1 + .10 * c + .045 * a + .05 * b)[..., None]
    far = far * (1 - .18 * lin[..., None]) + ad[..., None] * np.array([-.045, -.030, -.005])
    st = np.clip(rau(6, 2, n) * .5 + rau(7, 50, n) * .5 - .35, 0, 1)[..., None]
    far = far * (1 - st * .6) + st * .6 * np.array([.76, .74, .70])
    sichern("haut", far, hoe, .9, np.clip(.72 + .15 * st[..., 0], 0, 1))


def kreide():
    n = 1024
    a = rau(1, 1.2, n); b = rau(2, 5, n); c = rau(3, 40, n)
    lo = nd.gaussian_filter((np.random.default_rng(4).random((n, n)) > .9994).astype(float), 2.2, mode="wrap"); lo /= lo.max()
    kr = np.clip(rau(5, 40, n, 1.0) - 1.1, 0, 1)
    hoe = .22 * a + .25 * b - 1.3 * lo - .8 * kr
    far = np.array([.78, .745, .69]) * (1 + .030 * a + .045 * b + .05 * c - .30 * lo - .22 * kr)[..., None]
    sichern("kreide", far, hoe, .9, .95 + 0 * a)


def messing():
    n = 1024
    a = rau(1, 50, n); b = rau(2, 10, n); k = np.clip(rau(3, 26, n, .7) - 1.5, 0, 1)
    fl = np.clip(.5 + .5 * np.tanh(.7 * a + .45 * b - .35), 0, 1)[..., None]
    far = np.array([.56, .395, .175]) * (1 - fl * .7) + np.array([.10, .068, .034]) * fl * .7
    hoe = .2 * b - .5 * k + .05 * rau(4, 2, n)
    sichern("messing", far * (1 - .2 * k[..., None]), hoe, .9, np.clip(.24 + .34 * fl[..., 0] + .1 * k, 0, 1))


def hemd():
    n = 1024; f = 8
    y, x = np.mgrid[0:n, 0:n]; i, j = x // f, y // f
    u, v = (x % f) / f - .5, (y % f) / f - .5
    k = (i + j) % 2 == 0
    hoe = np.where(k, np.cos(u * 3), np.cos(v * 3)) + .1 * rau(1, 2, n)
    fl = np.clip(.5 + .5 * np.tanh(rau(2, 70, n) + .5 * rau(3, 20, n)), 0, 1)[..., None]
    far = np.array([.66, .60, .50]) * (.80 + .2 * hoe)[..., None] * (1 - .08 * fl * np.array([.7, 1, 1.35]))
    sichern("hemd", far, hoe, 1.1, .9 + 0 * hoe)


def krawatte():
    n = 1024
    y, x = np.mgrid[0:n, 0:n]
    rip = np.sin((x + y) * 2 * np.pi / 16); q = np.sin((x - y) * 2 * np.pi / 8) * .3
    fl = rau(1, 60, n)
    hoe = rip + q + .2 * rau(2, 2, n)
    far = np.array([.300, .030, .036]) * (1 + .16 * rip + .14 * fl)[..., None]
    st = np.clip(rau(3, 2, n) * .6 + rau(4, 60, n) * .5 - .9, 0, 1)[..., None]
    far = far * (1 - .4 * st) + .4 * st * np.array([.6, .5, .46])
    sichern("krawatte", far, hoe, .5, np.clip(.55 + .1 * fl, .4, .8))


def papier():
    n = 1024
    sch = np.random.default_rng(1).normal(0, 1, n); sch = nd.gaussian_filter1d(sch, .8, mode="wrap"); sch /= sch.std()
    far = np.array([.62, .50, .34]) * (1 + .24 * sch[:, None] + .08 * rau(2, 90, n, 3))[..., None]
    sichern("papier", far, np.repeat(sch[:, None], n, 1), .8, .9 + 0 * far[..., 0])


AL = dict(tweed=tweed, strick=strick, schuh=lambda: leder("schuh", (.135, .070, .040), 3, .9), flicken=lambda: leder("flicken", (.285, .150, .070), 13, .6, 5),
          buch=lambda: leder("buch", (.250, .022, .024), 23, .55, 5), guertel=lambda: leder("guertel", (.15, .078, .040), 33, .7),
          holz=holz, haut=haut, kreide=kreide, messing=messing, hemd=hemd, krawatte=krawatte, papier=papier)
def haar():
    """u = Straehne, v = Wurzel -> Spitze."""
    n = 512; r = np.random.default_rng(1)
    v = np.linspace(0, 1, n)[:, None]; t = r.random(n)[None]; st = (r.random(n)[None] > .80) * r.uniform(.3, 1, n)[None]
    far = np.array([.030, .017, .011]) * (1 - v[..., None]) + np.array([.235, .130, .075]) * v[..., None] ** 1.3
    far = far * (.55 + .9 * t[..., None])
    d = np.clip((.15 + .85 * v) * st * .62 + .05 * (r.random((n, n)) > .9), 0, 1)[..., None]
    far = far * (1 - d) + d * np.array([.66, .62, .56])
    sichern("haar", far[::-1])


def einband():
    """Deckel des Klassenbuchs: rotes Leder mit blasser Goldpraegung."""
    n = 1024
    b = np.asarray(Image.open(f"{AUS}/buch_farbe.png")).astype(float) / 255
    b = np.concatenate([b, b], 0)[:1448]
    a = np.zeros((1448, n, 4), np.uint8); sf = skia.Surface(a); c = sf.getCanvas()
    w = skia.Color(255, 255, 255)
    for o, d in ((46, 7), (62, 2.5)):
        c.drawRect(skia.Rect(o, o, n - o, 1448 - o), skia.Paint(AntiAlias=True, Style=skia.Paint.kStroke_Style, StrokeWidth=d, Color=w))
    f = lambda g: skia.Font(skia.Typeface("DejaVu Serif", skia.FontStyle.Bold()), g)
    for t, g, y in (("Klassenbuch", 112, 520), ("Herr Roan", 62, 690), ("Nachsitzen", 46, 1180)):
        ft = f(g); c.drawString(t, (n - ft.measureText(t)) / 2, y, ft, skia.Paint(AntiAlias=True, Color=w))
    c.drawLine(300, 570, 724, 570, skia.Paint(AntiAlias=True, StrokeWidth=4, Color=w))
    m = a[..., 0] / 255. * np.clip(.62 + .35 * np.tile(rau(77, 9, n), (2, 1))[:1448], 0, 1)
    far = b * (1 - m[..., None]) + m[..., None] * np.array([.62, .44, .17])
    sichern("einband", far)


AL.update(haar=haar, einband=einband)
if __name__ == "__main__":
    from concurrent.futures import ProcessPoolExecutor
    from multiprocessing import get_context
    for k in (sys.argv[2:] or AL): AL[k]()
