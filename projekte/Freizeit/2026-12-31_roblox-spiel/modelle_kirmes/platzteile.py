"""Der Boden vor dem Karussell und was darauf liegt. Höhe 0 ist der begehbare Boden."""
import numpy as np
from formwerk import *
from karussellteile import W8, drehteil, frei, polar, zufall
from scipy.ndimage import map_coordinates
from scipy.spatial import cKDTree

STEINA, STEINB, STEINC, MATSCH, WASSER, MOOS = range(6)


def hoehenkoerper(s, hoehe, unten=-0.16):
    """Körper unter einer Höhenkarte h(x, y)."""

    def f(p):
        h = hoehe(p[..., 0, :2])
        return np.maximum((p[..., 2] - h[..., None]) * 0.72, unten - p[..., 2])

    hi = s.lo + np.array(s.form) * s.h
    s.plus(frei(f, s.lo, hi))


def zellen(punkte):
    """Abstand zum nächsten und zum Rand der Zelle, dazu die Nummer."""
    baum = cKDTree(punkte)

    def f(q):
        d, i = baum.query(q.reshape(-1, 2), k=2, workers=-1)
        a, b = punkte[i[:, 0]], punkte[i[:, 1]]
        rand = ((q.reshape(-1, 2) - (a + b) / 2) * (a - b)).sum(1) / np.linalg.norm(a - b, axis=1)
        return d[:, 0].reshape(q.shape[:-1]), rand.reshape(q.shape[:-1]), i[:, 0].reshape(q.shape[:-1])

    return f


def flach(q):
    return np.concatenate([q, np.zeros((*q.shape[:-1], 1), F)], -1)


def pflaster(nr):
    """Achtel des Rundwegs: altes Kopfsteinpflaster, in Bögen verlegt, mit Matsch und Pfützen."""
    s = Skulptur((-12.2, -31.4, -0.2), (12.2, -14.2, 0.34), 0.038)
    rnd = np.random.default_rng(nr + 70)
    pkt = []
    for j, r in enumerate(np.arange(15.2, 32.4, 0.78)):
        n = int(round(2 * W8 * r / 0.9))
        for i in range(-1, n + 1):
            w = -W8 + (i + 0.5 * (j % 2) + 0.25) * 2 * W8 / n
            rr = r + rnd.normal(0, 0.06)
            w += rnd.normal(0, 0.06) / r
            if (W8 - abs(w)) * rr > 1.25:
                pkt.append((np.sin(w) * rr, -np.cos(w) * rr))
    # Steine auf der Naht: an beiden Rändern und in beiden Sorten dieselben, damit man die Naht nicht sieht
    innen, gleich = len(pkt), np.random.default_rng(69)
    naht = [(rr + gleich.normal(0, 0.07), d + gleich.normal(0, 0.07) + 0.42 * (j % 2)) for j, rr in enumerate(np.arange(15.2, 32.4, 0.78)) for d in (-1.26, -0.42, 0.42)]
    for a in (-1, 1):
        pkt += [(np.sin(a * W8 + d / rr) * rr, -np.cos(a * W8 + d / rr) * rr) for rr, d in naht]
    pkt = np.array(pkt)
    zelle = zellen(pkt)
    hoch = rnd.normal(0.085, 0.028, len(pkt))
    kippx, kippy = rnd.normal(0, 0.05, (2, len(pkt)))
    weg = rnd.random(len(pkt)) < 0.035
    hoch[weg] = -0.09
    nummer = np.arange(len(pkt))
    for j in range(2):
        t = slice(innen + j * len(naht), innen + (j + 1) * len(naht))
        hoch[t] = np.random.default_rng(68).normal(0.085, 0.028, len(naht))
        kippx[t] = kippy[t] = 0
        nummer[t] = np.arange(len(naht))
    saat = 71 + nr

    def karten(q):
        _, rand, i = zelle(q)
        p3 = flach(q)
        r = np.hypot(q[..., 0], q[..., 1])
        w = np.arctan2(q[..., 0], -q[..., 1])
        d = (w - np.sign(w) * W8) * r  # Abstand zur Naht, läuft über die Naht hinweg stetig weiter
        pn = flach(np.stack([d, r], -1))
        rein = np.clip(np.abs(d) / 3, 0, 1) ** 2 * (3 - 2 * np.clip(np.abs(d) / 3, 0, 1))
        rausch = lambda skala, saat_: rein * rauschen(p3, skala, saat_) + (1 - rein) * rauschen(pn, skala, int(skala * 1000) % 89 + 7)
        sorte = nr * rein + 0.5 * (1 - rein)
        u = np.clip(rand / 0.2, 0, 1)
        kuppe = np.sqrt(np.clip(1 - (1 - u) ** 2.4, 0, 1))
        v = q - pkt[i]
        stein = -0.07 + (hoch[i] + 0.07 + kippx[i] * v[..., 0] + kippy[i] * v[..., 1]) * kuppe + 0.012 * rausch(1.6, 72)
        # Weg in der Mitte ausgetreten und zugeschlämmt
        mulde = 0.05 * np.exp(-(((r - 23 + 1.5 * sorte) / 3.4) ** 2))
        schlamm = -0.03 + 0.055 * rausch(0.075, saat) + 0.02 * rausch(0.5, 74) - 0.02
        stein = stein - mulde
        h = np.maximum(stein, schlamm)
        wasser = -0.012 - 0.02 * sorte
        senke = rausch(0.06, saat + 5)
        h = h - 0.09 * np.clip(senke - 0.55, 0, 1)
        nass = (h < wasser) & (senke > 0.25)
        art = np.where(schlamm > stein + 0.004, MATSCH, (zufall(nummer[i], 3) * 3).astype(int).clip(0, 2))
        fuge = (rand < 0.055) & (rausch(0.3, 75) > 0.1)
        art = np.where(fuge, MOOS, np.where(rand < 0.045, MATSCH, art))
        art = np.where(nass, WASSER, art)
        h = np.where(nass, wasser, h)
        rand8 = np.abs(np.arctan2(q[..., 0], -q[..., 1])) * r - r * W8
        aus = np.maximum(np.maximum(15.55 - r, rand8 + 0.005), r - 30.6 - 0.35 * rausch(0.35, 76))
        return np.where(aus > 0, -0.4, np.maximum(h, -0.085)), art  # nie bis unten durch

    speicher = {}

    def hoehe(q):
        h, a = karten(q)
        speicher["art"] = a
        return h.astype(F)

    hoehenkoerper(s, hoehe)
    sl, _ = s._ort(s.lo, s.lo + np.array(s.form) * s.h, 0)
    a = speicher["art"]
    gr = s.art[sl].shape
    s.art[sl] = np.broadcast_to(a[: gr[0], : gr[1], None], gr).astype(np.uint8)
    return s


def flecken(s, karten):
    sp = {}

    def hoehe(q):
        h, a = karten(q)
        sp["a"] = a
        return h.astype(F)

    hoehenkoerper(s, hoehe)
    gr = s.art.shape
    s.art[:] = np.broadcast_to(sp["a"][: gr[0], : gr[1], None], gr).astype(np.uint8)
    return s


def insel(q, rx, ry, saat):
    """Weicher, zufälliger Umriss: 0 am Rand, positiv innen."""
    return 1 - np.hypot(q[..., 0] / rx, q[..., 1] / ry) + 0.17 * rauschen(flach(q), 0.13, saat) + 0.05 * rauschen(flach(q), 0.6, saat + 1)


def matschspur():
    """Aufgeweichter Weg mit zwei Reifenspuren und einer Pfütze."""
    s = Skulptur((-4.6, -9.6, -0.2), (4.6, 9.6, 0.36), 0.034)

    def karten(q):
        x, y = q[..., 0], q[..., 1]
        p3 = flach(q)
        h = 0.085 + 0.045 * rauschen(p3, 0.14, 80) + 0.022 * rauschen(p3, 0.7, 81) + 0.008 * rauschen(p3, 3.0, 82)
        for m in (-1.55, 1.55):
            u = x - m - 0.5 * np.sin(y * 0.22) - 0.12 * rauschen(p3 * [0, 1, 0], 0.25, 83)
            tief = np.clip((0.5 - np.abs(u)) * 9, 0, 1)
            stollen = np.where(((y * 2.1 + np.abs(u) * 2.2) % 1) < 0.5, 0.045, 0.0) * (np.abs(u) < 0.42) * (np.abs(u) > 0.05)
            wulst = 0.07 * np.exp(-(((np.abs(u) - 0.62) / 0.13) ** 2))
            h = h * (1 - tief) + tief * (-0.055 + 0.3 * (h - 0.085) + stollen) + wulst * (0.7 + 0.4 * rauschen(p3, 0.6, 84))
        i = insel(q, 4.0, 9.0, 85)
        h = np.minimum(h, -0.15 + i * 0.9)
        nass = (h < 0.0) & (i > 0.13)
        kiesel = rauschen(p3, 2.6, 86) > 1.9
        h = h + np.where(kiesel & ~nass, 0.03, 0)
        return np.where(nass, 0.0, h), np.where(nass, WASSER, np.where(kiesel, STEINB, MATSCH))

    return flecken(s, karten)


def kiesfeld():
    """Nasser Kies mit zwei Pfützen."""
    s = Skulptur((-5.3, -4.5, -0.2), (5.3, 4.5, 0.34), 0.03)
    rnd = np.random.default_rng(90)
    lagen = []
    for n, r in ((2600, 0.15), (7000, 0.085)):
        pkt = rnd.uniform((-5.3, -4.5), (5.3, 4.5), (n, 2))
        rad = r * rnd.uniform(0.6, 1.35, n)
        lagen.append((cKDTree(pkt), rad, rnd.uniform(-0.03, 0.05, n), rnd.uniform(0.55, 0.9, n)))

    def karten(q):
        p3 = flach(q)
        boden = 0.02 + 0.035 * rauschen(p3, 0.2, 91)
        h, art = boden - 0.03, np.full(q.shape[:-1], MATSCH)
        for k, (baum, rad, z, flachheit) in enumerate(lagen):
            d, i = baum.query(q.reshape(-1, 2), workers=-1)
            d, i = d.reshape(q.shape[:-1]), i.reshape(q.shape[:-1])
            st = boden + z[i] + np.sqrt(np.clip(rad[i] ** 2 - d**2, 0, None)) * flachheit[i]
            st = np.where(d < rad[i], st, -1)
            art = np.where(st > h, (zufall(i, k) * 3).astype(int).clip(0, 2), art)
            h = np.maximum(h, st)
        i = insel(q, 4.7, 3.9, 92)
        h = np.minimum(h, -0.15 + i * 0.9)
        senke = rauschen(p3, 0.1, 93)
        h = h - 0.1 * np.clip(senke - 0.5, 0, 1.2)
        nass = (h < 0.012) & (senke > 0.5) & (i > 0.16)
        return np.where(nass, 0.012, h), np.where(nass, WASSER, art)

    return flecken(s, karten)


def laub():
    """Nasses, zusammengewehtes Herbstlaub."""
    s = Skulptur((-2.3, -2.3, -0.06), (2.3, 2.3, 0.5), 0.0135)
    rnd = np.random.default_rng(95)
    for j in range(48):
        r, w = 2.0 * rnd.random() ** 0.75, rnd.uniform(0, 2 * np.pi)
        g = rnd.uniform(0.2, 0.34)
        m = dreh("z", rnd.uniform(0, 6.3)) @ dreh("x", rnd.normal(0, 0.25)) @ dreh("y", rnd.normal(0, 0.25))
        o = np.array([np.cos(w) * r, np.sin(w) * r, 0.05 + 0.13 * np.exp(-r * r) * rnd.random()])
        ahorn, kruemm = rnd.random() < 0.5, rnd.uniform(-0.7, 1.1)

        def blatt(p, o=o, m=m, g=g, ahorn=ahorn, kruemm=kruemm):
            q = (p - o.astype(F)) @ m.astype(F)
            x, y, z = q[..., 0] / g, q[..., 1] / g, q[..., 2]
            if ahorn:
                t = np.arctan2(x, y)
                rand = np.hypot(x, y) - (0.62 + 0.3 * np.abs(np.cos(t * 2.5)) ** 0.7 + 0.05 * np.cos(t * 15)) * (1 - 0.35 * (np.abs(t) > 2.6))
            else:
                rand = np.abs(x) - 0.48 * np.clip(1 - y * y, 0, 1) ** 0.8 * (1 - 0.25 * y) + np.clip(np.abs(y) - 1, 0, 9)
            rippe = 0.006 * np.exp(-((x / 0.05) ** 2))
            hoch = kruemm * g * 0.22 * (x * x + 0.5 * y * y) + 0.012 * np.sin(x * 9 + y * 4)
            stiel = np.maximum(np.hypot(x, z / g) - 0.035, np.abs(y + 1.15) - 0.35) * g
            return np.minimum(np.maximum(rand * g * 0.7, np.abs(z - hoch) - 0.0145 - rippe), stiel)

        s.plus(frei(blatt, o - g * 1.55, o + g * 1.55), int(rnd.integers(0, 4)))
    return s


def kabelbruecke():
    """Gummirampe über zwei dicken Kabeln."""
    s = Skulptur((-3.6, -1.0, -0.05), (3.6, 1.0, 0.42), 0.016)

    def rampe(p):
        x, y = p[..., 0], p[..., 1]
        h = np.clip((0.78 - np.abs(y)) * 0.55, -0.05, 0.24)
        glied = np.abs((x / 1.05 + 0.5) % 1 - 0.5) * 1.05
        noppe = 0.018 * ((np.sin(x * 21 + y * 21) * np.sin(x * 21 - y * 21)) > 0.1) * (np.abs(y) > 0.2)
        d = np.maximum((p[..., 2] - h - noppe) * 0.85, np.abs(x) - 2.6)
        d = np.maximum(d, 0.012 - glied)
        return np.maximum(np.maximum(d, -p[..., 2] - 0.02), np.abs(y) - 0.8)

    s.plus(frei(rampe, (-2.7, -0.9, -0.05), (2.7, 0.9, 0.3)), 0)
    s.plus(frei(lambda p: np.maximum(np.maximum(np.abs(p[..., 1]) - 0.2, np.abs(p[..., 2] - 0.245) - 0.014), np.maximum(np.abs(p[..., 0]) - 2.58, 0.016 - np.abs((p[..., 0] / 1.05 + 0.5) % 1 - 0.5) * 1.05)), (-2.7, -0.3, 0.2), (2.7, 0.3, 0.3)), 1)
    for a in (-1, 1):
        for b in (-0.1, 0.09):
            s.plus(zug(Kurve([(a * 2.4, b, 0.1), (a * 2.8, b * 1.5, 0.09), (a * 3.2, b * 4 + 0.1 * a, 0.07), (a * 3.5, b * 6 - 0.15, 0.07)], 0.07, n=60)), 2)
    for j in range(5):
        for a in (-1, 1):
            s.plus(scheibe(((j - 2) * 1.05, a * 0.62, 0.095), 0.045, 0.03), 3)
    return s


def karten():
    """Zertretene Fahrscheine: gelocht, geknickt, ohne Schrift."""
    s = Skulptur((-1.4, -1.1, -0.03), (1.4, 1.1, 0.3), 0.0105)
    rnd = np.random.default_rng(99)
    for j in range(13):
        o = np.array([rnd.uniform(-1.05, 1.05), rnd.uniform(-0.75, 0.75), 0.022 + 0.004 * j])
        m = dreh("z", rnd.uniform(0, 6.3)) @ dreh("x", rnd.normal(0, 0.06))
        knick, kw = rnd.uniform(0.05, 0.9), rnd.uniform(-0.3, 0.3)

        def schein(p, o=o, m=m, knick=knick, kw=kw):
            q = (p - o.astype(F)) @ m.astype(F)
            x, y = q[..., 0], q[..., 1]
            hoch = knick * np.clip(x - 0.06 - kw * y, 0, 1) * 0.5
            d = np.maximum(np.abs(x) - 0.27, np.abs(y) - 0.14)
            zahn = np.hypot(np.abs(x) - 0.28, ((y * 18 + 0.5) % 1 - 0.5) / 18) - 0.014
            d = np.maximum(d, -zahn)
            d = np.maximum(d, 0.03 - np.hypot(x - 0.17, y))
            return np.maximum(d * 0.9, np.abs(q[..., 2] - hoch) - 0.0115)

        s.plus(frei(schein, o - 0.42, o + 0.42), j % 3)
        rahmen = lambda p, o=o, m=m: np.abs(np.maximum(np.abs(((p - o.astype(F)) @ m.astype(F))[..., 0] + 0.03) - 0.16, np.abs(((p - o.astype(F)) @ m.astype(F))[..., 1]) - 0.095)) - 0.011
        s.bemale(lambda p, j=j, f=schein, r=rahmen: np.where((f(p) < 0.012) & (r(p) < 0), 3, -1), o - 0.35, o + 0.35)
    return s


def ballon():
    """Ein einzelner, halb schlaffer Luftballon an der Schnur."""
    s = Skulptur((-0.85, -0.85, -3.5), (0.85, 0.85, 1.0), 0.0135)
    s.plus(ellipsoid((0, 0, 0.1), (0.6, 0.6, 0.66)), 0)
    s.plus(ellipsoid((0.02, 0, -0.35), (0.3, 0.3, 0.42)), 0, 0.35)
    for j in range(9):  # Falten am Hals
        w = j * 0.7
        s.minus(zug(Kurve([(np.cos(w) * 0.1, np.sin(w) * 0.1, -0.74), (np.cos(w) * 0.29, np.sin(w) * 0.29, -0.5), (np.cos(w) * 0.45, np.sin(w) * 0.45, -0.22)], [0.02, 0.016, 0.005])), None, 0.05)
    s.plus(drehteil([(-0.88, 0.1), (-0.84, 0.09), (-0.79, 0.035), (-0.74, 0.07)]), 0, 0.02)
    s.plus(zug(Kurve([(0, 0, -0.82), (0.06, 0.03, -1.3), (-0.05, 0, -1.9), (0.08, -0.04, -2.6), (0, 0, -3.35)], 0.02, n=120)), 1)
    return s


def laterne():
    """Gusseiserner Lichtmast mit Ausleger und verbeultem Schirm. Der Ausleger zeigt nach +X."""
    s = Skulptur((-0.9, -0.9, 0), (3.1, 0.9, 12.9), 0.027)
    s.plus(drehteil([(0, 0.72), (0.25, 0.7), (0.35, 0.5), (1.5, 0.4), (1.6, 0.5), (1.75, 0.5), (1.85, 0.3), (2.6, 0.24), (2.7, 0.32), (2.82, 0.32), (2.9, 0.22), (7.5, 0.19), (7.6, 0.27), (7.75, 0.27), (7.85, 0.18), (11.9, 0.15), (12.0, 0.25), (12.2, 0.27), (12.4, 0.12), (12.8, 0.03)]), 0)
    s.verschieben(lambda p: 0.035 * (np.cos(np.arctan2(p[:, 1], p[:, 0]) * 8) > 0.2) * ((p[:, 2] > 0.5) & (p[:, 2] < 1.45)))
    s.plus(zug(Kurve([(0.1, 0, 10.4), (0.7, 0, 11.6), (1.5, 0, 12.0), (2.1, 0, 11.9), (2.2, 0, 11.7)], 0.075, n=90)), 0, 0.03)
    for g, x, z in ((0.5, 0.62, 10.9), (0.3, 1.3, 11.55)):
        w = np.linspace(0, 2.4 * np.pi, 30)
        r = g * np.exp(-0.3 * w)
        s.plus(zug(Kurve([np.array([x + rr * np.sin(a) * 0.9, 0, z + rr * np.cos(a)]) for a, rr in zip(w, r)], 0.04, n=90)), 0, 0.015)
    f, lo, hi = drehteil([(11.1, 0.78), (11.14, 0.78), (11.3, 0.6), (11.55, 0.3), (11.75, 0.16), (11.8, 0.12)], mitte=(2.2, 0))
    s.plus((f, lo, hi), 1)
    f2, lo2, hi2 = drehteil([(11.0, 0.72), (11.14, 0.7), (11.28, 0.53), (11.5, 0.25), (11.6, 0.08)], mitte=(2.2, 0))
    s.minus((f2, lo2, hi2), 2)
    s.plus(drehteil([(11.25, 0.1), (11.6, 0.11)], mitte=(2.2, 0)), 0)
    return s


def pappfigur(art):
    """Lebensgroßer Aufsteller aus Sperrholz: bemalte Besucher ohne Gesicht, nur eine Maske mit leeren Augen."""
    HOLZP, ROTP, BLAUP, HAUTP, SCHWARZ, GELB, ROH = range(7)
    hoch = (5.4, 5.0, 3.7)[art]
    g = hoch / 5.4
    s = Skulptur((-1.5, -0.45, 0), (1.5, 1.35, hoch + 0.35), 0.019)
    flaechen = []  # (Umriss in Sperrholz, Farbe), später liegt oben

    def e(x, z, rx, rz, w=0.0):
        c, n = np.cos(w), np.sin(w)
        return lambda u, v: (np.hypot(((u - x) * c + (v - z) * n) / rx, (-(u - x) * n + (v - z) * c) / rz) - 1) * min(rx, rz)

    def k(a, b, r, r2=None):
        a, b, r2 = np.array(a), np.array(b), r if r2 is None else r2

        def f(u, v):
            d = b - a
            t = np.clip(((u - a[0]) * d[0] + (v - a[1]) * d[1]) / (d @ d), 0, 1)
            return np.hypot(u - a[0] - t * d[0], v - a[1] - t * d[1]) - (r + (r2 - r) * t)

        return f

    if art == 0:  # Mann mit Melone und Gehstock
        flaechen = [(k((-0.28, 0.25), (-0.25, 2.4), 0.22, 0.3), SCHWARZ), (k((0.3, 0.25), (0.25, 2.4), 0.22, 0.3), SCHWARZ), (k((0, 2.5), (0, 3.7), 0.56, 0.55), BLAUP),
                    (k((-0.5, 3.8), (-0.95, 2.6), 0.2, 0.15), BLAUP), (k((0.5, 3.8), (0.92, 2.65), 0.2, 0.15), BLAUP), (e(0, 3.5, 0.17, 0.65), HOLZP), (e(0, 3.95, 0.16, 0.1), ROTP),
                    (k((0.95, 2.5), (1.05, 0.2), 0.045), SCHWARZ), (e(0.95, 2.52, 0.13, 0.15), HAUTP), (e(-0.96, 2.5, 0.13, 0.15), HAUTP), (e(0, 4.62, 0.42, 0.52), HAUTP),
                    (e(0, 5.05, 0.5, 0.34), SCHWARZ), (k((-0.58, 4.95), (0.58, 4.95), 0.07), SCHWARZ)]  # fmt: skip
    elif art == 1:  # Frau im langen Kleid mit Schirm
        flaechen = [(k((0, 0.75), (0, 2.6), 0.95, 0.42), ROTP), (k((0, 0.3), (0, 0.4), 0.95), ROTP), (k((0, 2.7), (0, 3.5), 0.38, 0.47), ROTP), (k((-0.42, 3.6), (-0.8, 2.7), 0.17, 0.12), ROTP),
                    (k((0.42, 3.6), (0.95, 3.1), 0.17, 0.12), ROTP), (k((-0.9, 0.35), (0.9, 0.35), 0.1), GELB), (e(0, 3.2, 0.2, 0.4), HOLZP), (k((0.98, 3.15), (1.15, 1.2), 0.1, 0.03), SCHWARZ),
                    (e(-0.82, 2.62, 0.11, 0.13), HAUTP), (e(0.97, 3.12, 0.11, 0.12), HAUTP), (e(0, 4.5, 0.5, 0.5), SCHWARZ), (e(0, 4.32, 0.37, 0.47), HAUTP), (e(0, 4.8, 0.72, 0.15), GELB), (e(0.3, 4.95, 0.3, 0.2, 0.4), ROTP)]  # fmt: skip
    else:  # Kind mit Zuckerstange
        flaechen = [(k((-0.22, 0.25), (-0.2, 1.5), 0.19), HAUTP), (k((0.22, 0.25), (0.2, 1.5), 0.19), HAUTP), (e(-0.24, 0.2, 0.25, 0.2), SCHWARZ), (e(0.24, 0.2, 0.25, 0.2), SCHWARZ),
                    (k((0, 1.6), (0, 2.2), 0.55, 0.45), BLAUP), (k((0, 2.3), (0, 2.5), 0.45), HOLZP), (k((-0.4, 2.6), (-0.72, 1.8), 0.16, 0.12), HOLZP), (k((0.4, 2.6), (0.85, 2.3), 0.16, 0.12), HOLZP),
                    (k((-0.2, 1.8), (-0.2, 2.8), 0.06), BLAUP), (k((0.2, 1.8), (0.2, 2.8), 0.06), BLAUP), (k((0.88, 1.9), (0.9, 3.0), 0.05), ROTP), (e(0.9, 3.05, 0.2, 0.2), ROTP), (e(0.9, 3.05, 0.11, 0.11), HOLZP),
                    (e(0.86, 2.3, 0.1, 0.12), HAUTP), (e(-0.73, 1.75, 0.1, 0.12), HAUTP), (e(0, 3.2, 0.43, 0.48), HAUTP), (e(0, 3.5, 0.47, 0.24), ROTP), (e(0, 3.78, 0.1, 0.1), GELB)]  # fmt: skip
    for j, (f, farbe) in enumerate(flaechen):
        dick = 0.075 + 0.006 * (j % 4) + 0.004 * j
        s.plus(frei(lambda p, f=f, d=dick: np.maximum(f(p[..., 0], p[..., 2]), np.maximum(-d - p[..., 1], p[..., 1] - 0.07)), (-1.5, -0.3, 0), (1.5, 0.1, hoch + 0.35)), farbe)
    # Gesicht: leere Augen und ein zu breiter Strichmund
    zk = (4.62, 4.32, 3.2)[art]
    for a in (-1, 1):
        s.minus(ellipsoid((a * 0.15, -0.16, zk + 0.06), (0.075, 0.4, 0.1)), SCHWARZ)
    s.minus(zug(Kurve([(-0.23, -0.17, zk - 0.13), (-0.1, -0.17, zk - 0.24), (0.1, -0.17, zk - 0.24), (0.23, -0.17, zk - 0.13)], 0.022, 0.07, (0, 0, 1))), SCHWARZ)
    s.plus(ellipsoid((0, -0.13, zk - 0.06), (0.04, 0.05, 0.07)), HAUTP, 0.02)
    s.bemale(lambda p: np.where(p[..., 1] > 0.035, ROH, -1))
    # Fußbrett und Stütze, eine Ecke ausgebrochen
    s.plus(quader((0, 0.35, 0.07), (1.05, 0.72, 0.07), rund=0.02), ROH)
    for a in (-1, 1):
        s.plus(quader((a * 0.55, 0.52, 0.95 * g), (0.05, 0.05, 1.05 * g), dreh("x", 0.42)), ROH)
    s.minus(frei(lambda p: np.hypot(p[..., 0] + 1.15, p[..., 2] - 2.5 * g) - 0.3 + 0.07 * rauschen(p, 2.5, 66), (-1.5, -0.3, 1.5), (-0.6, 0.2, 3.5)), ROH)
    return s
