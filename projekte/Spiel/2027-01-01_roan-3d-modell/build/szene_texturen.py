"""Texturen fuer Klassenzimmer und Flur."""
import sys, os
import numpy as np, skia
from scipy import ndimage as nd
from PIL import Image
AUS = sys.argv[1]; _arg = sys.argv[2:]
import texturen as T
rau, sichern = T.rau, T.sichern
HAND = skia.Typeface.MakeFromFile(os.path.join(os.path.dirname(os.path.abspath(__file__)), "GochiHand.ttf"))      # Gochi Hand, SIL Open Font License
C = lambda *a: skia.Color(*[int(x) for x in a])


def flaeche(w, h): a = np.zeros((h, w, 4), np.uint8); s = skia.Surface(a); return a, s.getCanvas()


def boden():
    """Fischgratparkett, nass-glaenzend und abgetreten."""
    n = 2048; rng = np.random.default_rng(1); a, c = flaeche(n, n); k = 4; L = 512; B = 128
    hz = np.asarray(Image.open(f"{AUS}/holz_farbe.png")).astype(float) / 255
    y, x = np.mgrid[0:n, 0:n]
    # Kachel: waagerechte und senkrechte Staebe im Wechsel (4:1)
    i, j = x // B, y // B; d = (i - j) % 8; hor = d < 4
    lx = np.where(hor, (d * B + x % B), x % B); ly = np.where(hor, y % B, ((7 - d) * B + y % B) % (4 * B))
    idx = np.where(hor, ((i - d) % 16) * 31 + j * 7, i * 17 + ((j - (7 - d)) % 16) * 13 + 500).astype(int)
    u = np.where(hor, lx, ly); v = np.where(hor, ly, lx); r1 = rng.random(4096)[idx % 4096]; r2 = rng.integers(0, 1024, 4096)[idx % 4096]
    col = hz[(v * 2 + r2) % 1024, (u + r2 * 3) % 1024] * (.55 + .65 * r1)[..., None]
    fug = np.minimum(np.minimum(v, B - 1 - v), np.minimum(u, 4 * B - 1 - u)); f = np.clip(fug / 3., 0, 1)
    ab = np.clip(.5 + .5 * np.tanh(rau(3, 90, n) + .5 * rau(4, 30, n)), 0, 1)
    col = col * (.2 + .8 * f)[..., None] * (.8 + .4 * ab)[..., None]
    kr = np.clip(rau(5, 30, n, .8) - 1.9, 0, 1); col += kr[..., None] * .10
    sichern("boden", col * np.array([.92, .92, .95]), 2.2 * f + .3 * col.mean(-1) * 3 - kr + .05 * rau(6, 3, n) + .9 * rau(8, 120, n), 1.0, np.clip(.16 + .30 * ab + .3 * (1 - f) + .15 * kr, 0, 1))


def putz():
    n = 1024; a = rau(1, 60, n); b = rau(2, 8, n); k = np.clip(rau(3, 60, n) - 1.2, 0, 1); fl = np.clip(rau(4, 14, n, 90) - .8, 0, 1)
    col = np.array([.150, .152, .142]) * (1 + .22 * a + .07 * b)[..., None] * (1 - .35 * k - .3 * fl)[..., None]
    sichern("putz", col, .4 * b + .3 * rau(5, 2, n) - 2 * nd.gaussian_filter((k > .1).astype(float), 2), .8, .85 + 0 * a)


def spind():
    n = 1024; a = rau(1, 50, n); k = np.clip(rau(3, 9, n) * .6 + rau(4, 40, n) * .7 - 1.4, 0, 1); kr = np.clip(rau(5, 24, n, .8) - 1.9, 0, 1)
    col = np.array([.075, .115, .120]) * (1 + .18 * a)[..., None] * (1 - k)[..., None] + k[..., None] * np.array([.20, .095, .045]) + kr[..., None] * .1
    sichern("spind", col, .1 * rau(6, 5, n) - 1.2 * k, .8, np.clip(.38 + .1 * a + .4 * k, 0, 1))


def regen():
    """Nachthimmel hinter regennassem Glas, unscharfe Laternen."""
    n = 1024; h = 2048; rng = np.random.default_rng(2)
    y = np.linspace(0, 1, h)[:, None]; w = np.tile(rau(1, 90, n), (2, 1)); col = np.array([.10, .22, .34]) * (.55 + .5 * (1 - y))[..., None] * (1 + .35 * w)[..., None]
    a, c = flaeche(n, h)
    for _ in range(2600):
        x, y0 = rng.uniform(0, n), rng.uniform(-100, h); L = rng.exponential(110) + 20; k = rng.uniform(40, 200)
        c.drawLine(x, y0, x + rng.normal(0, 2), y0 + L, skia.Paint(AntiAlias=True, StrokeWidth=rng.uniform(.8, 2.6), Color=C(k, k, k)))
    for _ in range(2200):
        k = rng.uniform(90, 255); c.drawCircle(float(rng.uniform(0, n)), float(rng.uniform(0, h)), rng.exponential(1.8) + .8, skia.Paint(AntiAlias=True, Color=C(k, k, k)))
    s = a[..., 0] / 255.; col = col * (.72 + 1.2 * s)[..., None] + s[..., None] * np.array([.05, .10, .14])
    yy, xx = np.mgrid[0:h, 0:n]
    for cx, cy, r, st in ((330, 1640, 46, 1.1), (700, 1710, 30, .8), (820, 1580, 18, .6)):
        col += (st * np.exp(-((xx - cx) ** 2 + (yy - cy) ** 2) / (2 * r * r)))[..., None] * np.array([1., .52, .16]) * (.6 + s)[..., None]
    Image.fromarray((np.clip(col, 0, 1) * 255).astype(np.uint8)).save(f"{AUS}/regen_farbe.png")


def kreideschrift(w, h, malen, seed=1, staerke=1.):
    """malen(canvas, rng) in Weiss; gibt Tafelbild mit Kreidekorn und Wischspuren zurueck."""
    a, c = flaeche(w, h); rng = np.random.default_rng(seed); malen(c, rng); m = a[..., 0] / 255.
    n = max(w, h); k = .6 * rau(1, 1.2, n)[:h, :w] + .4 * rau(2, 3, n)[:h, :w]; m = m * np.clip(.62 + .5 * k, 0, 1) + .25 * nd.gaussian_filter(m, 6)
    w1 = nd.gaussian_filter1d(nd.gaussian_filter1d(np.random.default_rng(seed + 1).standard_normal((h, w)), 60, axis=1), 3, axis=0); w1 /= w1.std(); wo = np.clip(.5 + .5 * rau(5, 120, n)[:h, :w], 0, 1)
    col = np.array([.040, .062, .054]) * (1 + .15 * rau(6, 80, n)[:h, :w])[..., None] + (np.clip(.5 + .4 * w1, 0, 1) * wo * .065 * staerke)[..., None]
    return col + (np.array([.74, .74, .70]) - col) * np.clip(m, 0, 1)[..., None]


def figur(c, rng, x, y, s, arme=1, aus=0):
    """Blockige Spielfigur als erschrockene Kreidezeichnung."""
    p = skia.Paint(AntiAlias=True, Style=skia.Paint.kStroke_Style, StrokeWidth=5.5, Color=C(235, 235, 235), StrokeCap=skia.Paint.kRound_Cap)
    def li(pts, zu=True):
        for _ in range(2):
            pa = skia.Path(); q = [(x + s * a + rng.normal(0, 1.3), y + s * b + rng.normal(0, 1.3)) for a, b in pts]; pa.moveTo(*q[0]); [pa.lineTo(*t) for t in q[1:]]; (pa.close() if zu else 0); c.drawPath(pa, p)
    li([(-.26, -1.62), (.26, -1.62), (.30, -1.52), (.28, -1.14), (-.28, -1.14), (-.30, -1.52)])
    li([(-.45, -1.10), (.45, -1.10), (.42, -.12), (-.42, -.12)])
    for sg in (-1, 1):
        if arme: li([(sg * .47, -1.08), (sg * .80, -.80), (sg * .98, -.22), (sg * .74, -.14), (sg * .62, -.58), (sg * .47, -.70)])
        else: li([(sg * .47, -1.08), (sg * .84, -1.42), (sg * 1.02, -1.86), (sg * .80, -1.94), (sg * .64, -1.52), (sg * .47, -1.30)])
        li([(sg * .04, -.10), (sg * .42, -.10), (sg * .42, .74), (sg * .05, .74)])
        c.drawCircle(x + sg * .11 * s, y - 1.42 * s, .045 * s, skia.Paint(AntiAlias=True, Color=C(240, 240, 240)))
        li([(sg * .05, -1.57), (sg * .17, -1.52)], False)
    pa = skia.Path(); pa.addOval(skia.Rect(x - .07 * s, y - 1.32 * s, x + .07 * s, y - 1.20 * s)); c.drawPath(pa, p)
    for k in range(5):
        t = -np.pi / 2 + (k - 2) * .42; li([(.42 * np.cos(t), -1.5 + .42 * np.sin(t)), (.56 * np.cos(t), -1.5 + .56 * np.sin(t))], False)


def tafel():
    w, h = 3072, 1408
    def m(c, rng):
        p = skia.Paint(AntiAlias=True, Color=C(225, 225, 225)); f = lambda g: skia.Font(HAND, g)
        for i in range(7):
            c.save(); c.rotate(float(rng.normal(-.6, .5)), 200, 300); pp = skia.Paint(AntiAlias=True, Color=C(*(3 * [215 - 24 * i]))); c.drawString("Ich soll nicht reden.", 170 + float(rng.normal(0, 8)), 250 + i * 128, f(104), pp); c.restore()
        for k, (x, s, a) in enumerate(((1700, 250, 1), (2190, 335, 0), (2700, 240, 1))): figur(c, rng, x, 1230 - .74 * s, s, a)
        pl = skia.Paint(AntiAlias=True, Style=skia.Paint.kStroke_Style, StrokeWidth=7, Color=C(210, 210, 210)); c.drawLine(1380, 1236, 2990, 1230, pl)
        for g in range(4):
            for k in range(4): c.drawLine(1420 + g * 130 + k * 22 + float(rng.normal(0, 3)), 180, 1414 + g * 130 + k * 22, 290, pl)
            if g < 3: c.drawLine(1404 + g * 130, 270, 1506 + g * 130, 200, pl)
    Image.fromarray((np.clip(kreideschrift(w, h, m, 1, 1.3), 0, 1) * 255).astype(np.uint8)).save(f"{AUS}/tafel_farbe.png")


def uhr():
    n = 1024; a, c = flaeche(n, n); c.clear(C(206, 192, 160)); p = skia.Paint(AntiAlias=True, Color=C(28, 22, 18)); f = skia.Font(skia.Typeface("DejaVu Serif"), 96)
    for k in range(1, 13):
        t = k * np.pi / 6; s = str(k); w = f.measureText(s); c.drawString(s, 512 + 370 * np.sin(t) - w / 2, 512 - 370 * np.cos(t) + 34, f, p)
    for k in range(60):
        t = k * np.pi / 30; r = 440 if k % 5 else 428; c.drawLine(512 + r * np.sin(t), 512 - r * np.cos(t), 512 + 462 * np.sin(t), 512 - 462 * np.cos(t), skia.Paint(AntiAlias=True, StrokeWidth=4 if k % 5 else 10, Color=C(28, 22, 18)))
    b = a[..., :3][..., ::-1] / 255. if a[10, 10, 0] < a[10, 10, 2] else a[..., :3] / 255.
    fl = np.clip(.5 + .5 * np.tanh(rau(1, 90, n) + .5 * rau(2, 20, n)), 0, 1)[..., None]; Image.fromarray((np.clip(b * (1 - .32 * fl * np.array([.8, 1, 1.4])), 0, 1) * 255).astype(np.uint8)).save(f"{AUS}/uhr_farbe.png")


def heft():
    """Karierte Klassenbuchseite mit Namen, Haken und einem roten X."""
    w, h = 1448, 2048; rng = np.random.default_rng(4); a, c = flaeche(w, h); c.clear(C(255, 255, 255))
    li = skia.Paint(AntiAlias=True, StrokeWidth=2.2, Color=C(150, 150, 165))
    for i in range(0, h, 46): c.drawLine(0, i, w, i, li)
    for i in range(0, w, 46): c.drawLine(i, 0, i, h, li)
    a1 = a[..., :3].astype(float) / 255; b_, c = flaeche(w, h); t = skia.Paint(AntiAlias=True, Color=C(255, 255, 255))
    f = skia.Font(HAND, 66); namen = ["Finn", "Mila", "Jonas", "Lea", "Emil", "Nora", "Paul", "Ida", "Max", "Ella", "Till", "Romy"]
    for i, n_ in enumerate(namen):
        y = 300 + i * 138; c.drawString(n_, 110, y, f, t)
        for k in range(6):
            x = 520 + k * 138
            if rng.random() < .62: c.drawLine(x, y - 34, x + 16, y - 10, skia.Paint(AntiAlias=True, StrokeWidth=5, Color=C(255, 255, 255))); c.drawLine(x + 16, y - 10, x + 48, y - 62, skia.Paint(AntiAlias=True, StrokeWidth=5, Color=C(255, 255, 255)))
    c.drawString("Nachsitzen", 110, 160, skia.Font(HAND, 104), t); ti = b_[..., 0] / 255.
    r_, c = flaeche(w, h); pr = skia.Paint(AntiAlias=True, StrokeWidth=15, StrokeCap=skia.Paint.kRound_Cap, Color=C(255, 255, 255))
    for _ in range(3): o = rng.normal(0, 7, 4); c.drawLine(960 + o[0], 1080 + o[1], 1260 + o[2], 1330 + o[3], pr); c.drawLine(1250 + o[1], 1060 + o[0], 980 + o[3], 1345 + o[2], pr)
    ro = r_[..., 0] / 255.; n = 2048; fl = np.clip(.5 + .5 * np.tanh(.9 * rau(1, 160, n) + .5 * rau(2, 30, n)), 0, 1)[:h, :w, None]; pa = np.array([.66, .56, .40]) * (1 - .22 * fl) * (1 + .03 * rau(3, 2, n)[:h, :w, None])
    col = pa * (1 - .55 * (1 - a1)); col = col * (1 - .86 * ti[..., None]) + .86 * ti[..., None] * np.array([.05, .05, .09]); k = np.clip(ro * (.75 + .25 * rau(4, 3, n)[:h, :w]), 0, 1)[..., None]; col = col * (1 - k) + k * np.array([.52, .03, .03])
    sichern("heft", col, .3 * rau(5, 30, n)[:h, :w], 1, None)


def schoko():
    w, h = 1024, 512; a, c = flaeche(w, h); c.clear(C(0, 0, 0)); p = skia.Paint(AntiAlias=True, Color=C(255, 255, 255))
    for t, g, y in (("ALANS", 150, 215), ("Schokoladenfabrik", 78, 320), ("Vollmilch", 52, 410)):
        f = skia.Font(skia.Typeface("DejaVu Serif", skia.FontStyle.Bold()), g); c.drawString(t, (w - f.measureText(t)) / 2, y, f, p)
    c.drawRect(skia.Rect(24, 24, w - 24, h - 24), skia.Paint(AntiAlias=True, Style=skia.Paint.kStroke_Style, StrokeWidth=10, Color=C(255, 255, 255)))
    m = (a[..., 0] / 255. * np.clip(.8 + .25 * rau(1, 12, w)[:h], 0, 1))[..., None]; col = np.array([.34, .030, .035]) * (1 + .12 * rau(2, 60, w)[:h, :, None]) * (1 - m) + m * np.array([.80, .62, .25])
    Image.fromarray((np.clip(col, 0, 1) * 255).astype(np.uint8)).save(f"{AUS}/schoko_farbe.png")


def blatt():
    w, h = 724, 1024; a, c = flaeche(w, h); c.clear(C(255, 255, 255)); li = skia.Paint(AntiAlias=True, StrokeWidth=1.6, Color=C(160, 165, 185)); rng = np.random.default_rng(5)
    for i in range(0, h, 30): c.drawLine(0, i, w, i, li)
    for i in range(0, w, 30): c.drawLine(i, 0, i, h, li)
    for y in range(110, 900, 60):
        x = 70.
        while x < rng.uniform(420, 660): q = rng.uniform(20, 90); pa = skia.Path(); pa.moveTo(x, y); [pa.lineTo(x + q * k / 8, y - float(rng.uniform(0, 20))) for k in range(1, 9)]; c.drawPath(pa, skia.Paint(AntiAlias=True, Style=skia.Paint.kStroke_Style, StrokeWidth=3, Color=C(40, 42, 70))); x += q + 18
    fl = np.clip(.5 + .5 * np.tanh(rau(1, 90, 1024)), 0, 1)[:h, :w, None]; Image.fromarray((np.clip(a[..., :3] / 255. * np.array([.80, .73, .60]) * (1 - .15 * fl), 0, 1) * 255).astype(np.uint8)).save(f"{AUS}/blatt_farbe.png")


if __name__ == "__main__":
    for f in _arg or ("boden", "putz", "spind", "regen", "tafel", "uhr", "heft", "schoko", "blatt"): globals()[f]()
