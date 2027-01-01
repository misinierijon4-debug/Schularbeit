"""Malt die flachen Bilder der Schule: Kinderbilder mit Wachsstift, Kritzeleien, Aufkleber, Aushänge und Lehrtafeln.

Start: python zeichnungen.py <Zielordner>
Alles entsteht Strich für Strich aus Rechnung und Zufall, ohne Fotos und ohne fremde Vorlagen.
"""
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from scipy.ndimage import gaussian_filter

ZIEL = sys.argv[1]
os.makedirs(ZIEL, exist_ok=True)
PI = math.pi
SCHRIFT = next((p for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf") if os.path.exists(p)), None)


def schrift(px):
    return ImageFont.truetype(SCHRIFT, px) if SCHRIFT else ImageFont.load_default(px)


class Blatt:
    """Papier, auf das mit körnigem Stift gemalt wird. Maße 0..1, y nach unten."""

    def __init__(self, b, h, saat, grund=(0.8, 0.76, 0.64)):
        self.r = np.random.default_rng(saat)
        self.b, self.h = b, h
        korn = self.r.standard_normal((h, b))
        self.korn = gaussian_filter(korn, 0.9)
        self.korn /= self.korn.std()
        wolke = gaussian_filter(self.r.standard_normal((h, b)), 60)
        wolke /= wolke.std()
        self.a = np.ones((h, b, 3)) * grund * (1 + 0.03 * wolke + 0.02 * self.korn)[..., None]

    def auftrag(self, maske, farbe, kraft=1.0):
        k = (maske * kraft)[..., None]
        self.a += (np.array(farbe) - self.a) * np.clip(k, 0, 1)

    def strich(self, punkte, farbe, dick=0.008, kraft=0.9, wackeln=0.004, trocken=0.35):
        px = [(x + self.r.normal(0, wackeln) * 0.5, y + self.r.normal(0, wackeln) * 0.5) for x, y in punkte]
        if len(px) > 2:  # Ecken runden
            glatt = [px[0]]
            for p, q in zip(px, px[1:]):
                glatt += [(p[0] * 0.75 + q[0] * 0.25, p[1] * 0.75 + q[1] * 0.25), (p[0] * 0.25 + q[0] * 0.75, p[1] * 0.25 + q[1] * 0.75)]
            px = glatt + [px[-1]]
        im = Image.new("L", (self.b, self.h), 0)
        ImageDraw.Draw(im).line([(x * self.b, y * self.h) for x, y in px], fill=255, width=max(2, int(dick * self.b)), joint="curve")
        m = np.asarray(im.filter(ImageFilter.GaussianBlur(1.1)), float) / 255
        self.auftrag(m * np.clip(0.9 + trocken * self.korn, 0, 1), farbe, kraft)

    def kreis(self, x, y, r, farbe, dick=0.008, ry=None, **k):
        ry = ry or r * self.b / self.h
        a0 = self.r.uniform(0, 6)
        self.strich([(x + math.cos(a0 + i / 14 * 2 * PI) * r, y + math.sin(a0 + i / 14 * 2 * PI) * ry) for i in range(16)], farbe, dick, wackeln=r * 0.06, **k)

    def fuelle(self, ecken, farbe, dick=0.016, kraft=0.75, winkel=0.7, luecke=1.0):
        """Kinder malen aus: viele schräge Striche hin und her, ein bisschen über den Rand."""
        im = Image.new("L", (self.b, self.h), 0)
        ImageDraw.Draw(im).polygon([(x * self.b, y * self.h) for x, y in ecken], fill=255)
        rand = np.asarray(im.filter(ImageFilter.GaussianBlur(3)), float) / 255
        yy, xx = np.mgrid[0 : self.h, 0 : self.b]
        welle = gaussian_filter(self.r.standard_normal((self.h, self.b)), 25)
        welle = welle / welle.std()
        q = (xx * math.sin(winkel) + yy * math.cos(winkel)) / (dick * self.b) + welle * 0.5
        striche = np.clip(1.25 - luecke * np.abs((q % 1) - 0.5) * 2 + 0.2 * self.korn, 0, 1)
        self.auftrag(np.clip(rand * 1.3 - 0.1, 0, 1) * striche, farbe, kraft)

    def text(self, t, x, y, px, farbe, kraft=0.85):
        im = Image.new("L", (self.b, self.h), 0)
        ImageDraw.Draw(im).text((x * self.b, y * self.h), t, fill=255, font=schrift(px), anchor="mm")
        self.auftrag(np.asarray(im, float) / 255 * np.clip(0.95 + 0.15 * self.korn, 0, 1), farbe, kraft)

    def altern(self, kraft=1.0):
        yy, xx = np.mgrid[0 : self.h, 0 : self.b]
        rand = np.minimum(np.minimum(xx, self.b - xx), np.minimum(yy, self.h - yy)) / self.b
        self.a *= (1 - 0.3 * kraft * np.exp(-rand / 0.035))[..., None]
        for _ in range(3):
            x, y, r = self.r.uniform(0, self.b), self.r.uniform(0, self.h), self.r.uniform(0.08, 0.22) * self.b
            d = np.hypot(xx - x, yy - y) + 12 * gaussian_filter(self.korn, 12) * 12
            ring = np.exp(-(((d - r) / (0.01 * self.b)) ** 2)) * 0.22 + (d < r) * 0.06
            self.a *= 1 - kraft * ring[..., None] * np.array((0.6, 0.8, 1.0))
        for p in (0.5,):  # Knick in der Mitte
            self.a *= (1 - 0.16 * kraft * np.exp(-(((yy / self.h - p) * self.h / 1.6) ** 2)))[..., None]

    def speichern(self, name, q=88):
        Image.fromarray((np.clip(self.a, 0, 1) * 255).astype("uint8")).save(f"{ZIEL}/{name}.jpg", quality=q)


SCHWARZ, BRAUN, ROT, BLAU = (0.1, 0.1, 0.12), (0.34, 0.18, 0.08), (0.7, 0.13, 0.1), (0.12, 0.26, 0.6)
GRUEN, GELB, LILA, ORANGE = (0.16, 0.42, 0.18), (0.93, 0.72, 0.12), (0.42, 0.2, 0.5), (0.85, 0.42, 0.1)


def kind(z, x, y, g, farbe, winkt=False, ranzen=True):
    z.kreis(x, y - g * 0.82, g * 0.13, SCHWARZ, 0.006)
    z.strich([(x - g * 0.06, y - g * 0.79), (x, y - g * 0.75), (x + g * 0.06, y - g * 0.79)], ROT, 0.005)
    z.fuelle([(x - g * 0.06, y - g * 0.68), (x + g * 0.06, y - g * 0.68), (x + g * 0.16, y - g * 0.3), (x - g * 0.16, y - g * 0.3)], farbe, 0.01)
    z.strich([(x - g * 0.06, y - g * 0.3), (x - g * 0.12, y)], SCHWARZ, 0.006)
    z.strich([(x + g * 0.06, y - g * 0.3), (x + g * 0.13, y)], SCHWARZ, 0.006)
    z.strich([(x + g * 0.06, y - g * 0.6), (x + g * 0.26, y - g * (0.88 if winkt else 0.42))], SCHWARZ, 0.006)
    z.strich([(x - g * 0.06, y - g * 0.6), (x - g * 0.25, y - g * 0.42)], SCHWARZ, 0.006)
    if ranzen:
        z.fuelle([(x - g * 0.24, y - g * 0.64), (x - g * 0.08, y - g * 0.64), (x - g * 0.08, y - g * 0.38), (x - g * 0.24, y - g * 0.38)], BRAUN, 0.008, 0.95)


def lehrer(z, x, y, g, mund=1):
    """Langer Mann mit einer Tafel als Kopf, so wie ihn Kinder malen."""
    z.strich([(x - g * 0.05, y - g * 0.45), (x - g * 0.07, y)], BRAUN, 0.014)
    z.strich([(x + g * 0.05, y - g * 0.45), (x + g * 0.07, y)], BRAUN, 0.014)
    z.fuelle([(x - g * 0.09, y - g * 0.75), (x + g * 0.09, y - g * 0.75), (x + g * 0.08, y - g * 0.42), (x - g * 0.08, y - g * 0.42)], BRAUN, 0.01, 0.95)
    z.strich([(x, y - g * 0.74), (x + g * 0.01, y - g * 0.55)], ROT, 0.01)
    z.strich([(x - g * 0.08, y - g * 0.72), (x - g * 0.19, y - g * 0.5)], BRAUN, 0.01)
    z.strich([(x + g * 0.08, y - g * 0.72), (x + g * 0.2, y - g * (0.9 if mund > 0 else 0.5))], BRAUN, 0.01)
    k = [(x - g * 0.1, y - g * 1.02), (x + g * 0.1, y - g * 1.02), (x + g * 0.1, y - g * 0.78), (x - g * 0.1, y - g * 0.78)]
    z.fuelle(k, SCHWARZ, 0.006, 1.0, luecke=0.3)
    z.fuelle(k, SCHWARZ, 0.007, 1.0, winkel=2.2, luecke=0.3)
    weiss = (0.92, 0.92, 0.86)
    z.strich([(x - g * 0.05, y - g * 0.94), (x - g * 0.045, y - g * 0.925)], weiss, 0.009, 1)
    z.strich([(x + g * 0.05, y - g * 0.94), (x + g * 0.045, y - g * 0.925)], weiss, 0.009, 1)
    z.strich([(x - g * 0.05, y - g * 0.85), (x, y - g * (0.85 - 0.025 * mund)), (x + g * 0.05, y - g * 0.85)], weiss, 0.006, 1)


def kinderbild(nr):
    """Fünfmal dasselbe Schulhaus: Die Klasse geht fröhlich nach Hause, der Lehrer bleibt allein zurück."""
    z = Blatt(768, 576, 40 + nr)
    himmel = [(0.35, 0.6, 0.85), (0.5, 0.62, 0.78), (0.85, 0.5, 0.22), (0.25, 0.25, 0.5), (0.1, 0.11, 0.24)][nr - 1]
    z.fuelle([(0, 0), (1, 0), (1, 0.3), (0, 0.34)], himmel, 0.02, 0.6 + 0.08 * nr, 1.2, 1.0 - 0.1 * nr)
    if nr == 5:
        z.fuelle([(0, 0.25), (1, 0.25), (1, 0.8), (0, 0.8)], himmel, 0.02, 0.75, 0.5, 0.7)
    wiese = GRUEN if nr < 5 else (0.75, 0.78, 0.82)
    z.fuelle([(0, 0.82), (1, 0.8), (1, 1), (0, 1)], wiese, 0.014, 0.8, 0.2)
    if nr < 4:  # Sonne sinkt
        x, y = 0.86, [0.15, 0.3, 0.62][nr - 1]
        z.kreis(x, y, 0.07, GELB, 0.02)
        z.fuelle([(x + math.cos(a) * 0.065, y + math.sin(a) * 0.085) for a in np.linspace(0, 6.28, 12)], GELB if nr < 3 else ORANGE, 0.01, 0.95)
        for i in range(9):
            a = i * 0.7
            z.strich([(x + math.cos(a) * 0.09, y + math.sin(a) * 0.12), (x + math.cos(a) * 0.14, y + math.sin(a) * 0.18)], GELB, 0.008)
    else:
        z.kreis(0.84, 0.16, 0.05, (0.9, 0.88, 0.7), 0.012)
        z.fuelle([(0.84 + math.cos(a) * 0.045, 0.16 + math.sin(a) * 0.06) for a in np.linspace(0, 6.28, 12)], (0.9, 0.88, 0.7), 0.01, 0.9)
    # Schule
    wand = [(0.06, 0.42), (0.52, 0.42), (0.52, 0.86), (0.06, 0.86)]
    z.fuelle(wand, (0.62, 0.28, 0.18), 0.012, 0.85, 0.1)
    z.strich(wand + wand[:1], SCHWARZ, 0.007)
    z.fuelle([(0.02, 0.42), (0.29, 0.2), (0.56, 0.42)], (0.3, 0.16, 0.14), 0.012, 0.9, 1.4)
    z.strich([(0.02, 0.42), (0.29, 0.2), (0.56, 0.42), (0.02, 0.42)], SCHWARZ, 0.007)
    dunkel = (0.16, 0.18, 0.24)
    for i, (x, y) in enumerate([(0.1, 0.5), (0.24, 0.5), (0.4, 0.5), (0.1, 0.68)]):
        f = GELB if nr < 4 or (nr == 5 and i == 2) or (nr == 4 and i != 0) else dunkel
        e = [(x, y), (x + 0.09, y), (x + 0.09, y + 0.11), (x, y + 0.11)]
        z.fuelle(e, f, 0.008, 1, 0.4, 0.5)
        z.strich(e + e[:1], SCHWARZ, 0.006)
    z.fuelle([(0.26, 0.66), (0.37, 0.66), (0.37, 0.86), (0.26, 0.86)], BRAUN if nr < 5 else (0.16, 0.08, 0.05), 0.008, 1, 1.5, 0.5)
    farben = [ROT, BLAU, LILA, GRUEN, ORANGE]
    if nr == 1:
        for i in range(5):
            kind(z, 0.48 + i * 0.1, 0.93 + 0.015 * (i % 2), 0.2, farben[i], i % 2 == 0, False)
        lehrer(z, 0.32, 0.9, 0.44)
    elif nr == 2:
        for i, x in enumerate((0.64, 0.77, 0.9)):
            kind(z, x, 0.92 + 0.02 * (i % 2), 0.19, farben[i], i == 0)
        lehrer(z, 0.32, 0.9, 0.44)
    elif nr == 3:
        kind(z, 0.92, 0.9, 0.16, BLAU, True)
        lehrer(z, 0.32, 0.9, 0.44, 0)
    elif nr == 4:
        lehrer(z, 0.32, 0.9, 0.44, -1)
    else:
        x, y = 0.445, 0.61
        z.fuelle([(x - 0.02, y - 0.07), (x + 0.02, y - 0.07), (x + 0.02, y - 0.02), (x - 0.02, y - 0.02)], SCHWARZ, 0.005, 1, luecke=0.2)
        z.strich([(x, y - 0.02), (x, y)], BRAUN, 0.02)
        for _ in range(70):
            a, b = z.r.uniform(0, 1), z.r.uniform(0, 0.95)
            z.strich([(a, b), (a + 0.006, b + 0.006)], (0.9, 0.92, 0.95), 0.01, 1)
    z.altern()
    z.speichern(f"kind{nr}")


def kunst(nr):
    """Übungsblätter aus dem Kunstunterricht: immer derselbe leere Hocker, von Blatt zu Blatt dunkler."""
    z = Blatt(480, 640, 80 + nr, (0.8, 0.77, 0.68))
    tief = [(0.72, 0.62, 0.4), (0.4, 0.5, 0.6), (0.55, 0.3, 0.26), (0.16, 0.16, 0.2)][nr - 1]
    z.fuelle([(0.05, 0.04), (0.95, 0.05), (0.94, 0.66), (0.06, 0.64)], tief, 0.05, 0.75, 0.3 + nr, 0.5)
    z.fuelle([(0.06, 0.64), (0.94, 0.66), (0.95, 0.96), (0.05, 0.95)], tuple(c * 0.55 for c in tief), 0.04, 0.8, 0.05, 0.5)
    sitz = [(0.3, 0.5), (0.7, 0.5), (0.74, 0.55), (0.26, 0.55)]
    z.fuelle(sitz, BRAUN, 0.014, 1, 0.1, 0.4)
    z.strich(sitz + sitz[:1], SCHWARZ, 0.01)
    for x1, x2 in ((0.32, 0.25), (0.68, 0.76), (0.44, 0.42), (0.57, 0.6)):
        z.strich([(x1, 0.55), (x2, 0.86)], SCHWARZ, 0.016)
    z.strich([(0.29, 0.72), (0.72, 0.72)], SCHWARZ, 0.01)
    if nr == 2:
        z.strich([(0.5, 0.5), (0.52, 0.3), (0.49, 0.18)], (0.75, 0.16, 0.12), 0.03)  # nur die Krawatte sitzt da
    if nr == 3:
        for s in (-1, 1):
            z.strich([(0.5 + s * 0.06, 0.5), (0.5 + s * 0.13, 0.26), (0.5 + s * 0.03, 0.2)], SCHWARZ, 0.012)
        z.strich([(0.47, 0.2), (0.42, 0.13), (0.58, 0.13), (0.53, 0.2)], SCHWARZ, 0.012)
    if nr == 4:
        for s in (-1, 1):
            z.kreis(0.5 + s * 0.12, 0.28, 0.05, (0.9, 0.9, 0.85), 0.012)
        z.strich([(0.3, 0.39), (0.4, 0.44), (0.5, 0.455), (0.6, 0.44), (0.7, 0.39)], (0.9, 0.9, 0.85), 0.012)
    z.altern(0.7)
    z.speichern(f"kunst{nr}")


def kritzel(nr):
    """Ritzer und Stiftspuren auf Tischplatten. Weiß = Spur, Schwarz = nichts."""
    z = Blatt(1024, 512, 120 + nr, (0, 0, 0))
    z.a[:] = 0
    w, r = (1, 1, 1), z.r
    for _ in range(46):  # Kratzer
        x, y, a, l = r.uniform(0, 1), r.uniform(0, 1), r.normal(0.3, 0.5), r.uniform(0.03, 0.22)
        z.strich([(x, y), (x + math.cos(a) * l, y + math.sin(a) * l * 2)], w, 0.003, r.uniform(0.25, 0.7))
    for k in range(3):  # Strichliste: wie viele Tage schon
        x, y = r.uniform(0.05, 0.8), r.uniform(0.15, 0.85)
        for i in range(5 + 5 * k):
            g, j = divmod(i, 5)
            x0 = x + g * 0.05
            z.strich([(x0 + j * 0.008, y), (x0 + j * 0.008 + 0.002, y + 0.09)] if j < 4 else [(x0 - 0.008, y + 0.07), (x0 + 0.034, y + 0.02)], w, 0.004, 1)
    x, y = (0.25, 0.3) if nr % 2 else (0.7, 0.65)
    z.kreis(x, y, 0.035, w, 0.005)
    z.strich([(x - 0.014, y - 0.02), (x - 0.013, y)], w, 0.006)
    z.strich([(x + 0.014, y - 0.02), (x + 0.013, y)], w, 0.006)
    z.strich([(x - 0.018, y + 0.02), (x, y + 0.035), (x + 0.018, y + 0.02)], w, 0.005)
    x, y = (0.72, 0.25) if nr % 2 else (0.2, 0.7)  # Käsekästchen
    for i in (-1, 1):
        z.strich([(x - 0.05, y + i * 0.035), (x + 0.05, y + i * 0.035)], w, 0.004)
        z.strich([(x + i * 0.017, y - 0.1), (x + i * 0.017, y + 0.1)], w, 0.004)
    for i in range(5):
        cx, cy = x + (i % 3 - 1) * 0.034, y + (i // 2 - 1) * 0.07
        if i % 2:
            z.kreis(cx, cy, 0.01, w, 0.004)
        else:
            z.strich([(cx - 0.009, cy - 0.018), (cx + 0.009, cy + 0.018)], w, 0.004)
            z.strich([(cx + 0.009, cy - 0.018), (cx - 0.009, cy + 0.018)], w, 0.004)
    x = 0.46 + 0.03 * nr  # Kiste mit Beinen: der Lehrer
    z.strich([(x, 0.3), (x + 0.05, 0.3), (x + 0.05, 0.45), (x, 0.45), (x, 0.3)], w, 0.005)
    z.strich([(x + 0.025, 0.45), (x + 0.025, 0.66), (x, 0.8)], w, 0.005)
    z.strich([(x + 0.025, 0.66), (x + 0.05, 0.8)], w, 0.005)
    z.strich([(x - 0.01, 0.57), (x + 0.06, 0.57)], w, 0.005)
    z.speichern(f"kritzel{nr}")


def aufkleber(nr):
    """Spindtür mit Aufklebern als PNG mit Deckkraft."""
    b, h = 512, 1632
    im = Image.new("RGBA", (b, h), (0, 0, 0, 0))
    r = np.random.default_rng(nr * 7)

    def kleber(x, y, g, art, farbe, dreh):
        k = Image.new("RGBA", (400, 400), (0, 0, 0, 0))
        d = ImageDraw.Draw(k)
        weiss = (226, 220, 200, 255)
        if art == "stern":
            def st(f):
                return [(200 + math.cos(-PI / 2 + i * PI / 5) * (f if i % 2 == 0 else f * 0.5), 205 + math.sin(-PI / 2 + i * PI / 5) * (f if i % 2 == 0 else f * 0.5)) for i in range(10)]
            d.polygon(st(190), fill=weiss)
            d.polygon(st(155), fill=farbe)
        elif art == "blitz":
            p = [(230, 20), (90, 220), (190, 215), (150, 380), (310, 160), (205, 165)]
            d.line(p + p[:2], fill=weiss, width=44, joint="curve")
            d.polygon(p, fill=farbe)
        elif art == "gesicht":  # lachendes Gesicht, jemand hat es ausgekratzt
            d.ellipse((30, 30, 370, 370), fill=weiss)
            d.ellipse((48, 48, 352, 352), fill=farbe)
            d.ellipse((130, 130, 160, 185), fill=(30, 26, 24, 255))
            d.ellipse((240, 130, 270, 185), fill=(30, 26, 24, 255))
            d.arc((110, 120, 290, 300), 20, 160, fill=(30, 26, 24, 255), width=16)
        elif art == "blume":
            for i in range(7):
                a = i * 2 * PI / 7
                d.ellipse((200 + math.cos(a) * 105 - 72, 200 + math.sin(a) * 105 - 72, 200 + math.cos(a) * 105 + 72, 200 + math.sin(a) * 105 + 72), fill=farbe)
            d.ellipse((140, 140, 260, 260), fill=(208, 168, 52, 255))
        elif art == "rakete":
            d.ellipse((130, 20, 270, 330), fill=weiss)
            d.polygon([(135, 220), (60, 340), (150, 310)], fill=farbe)
            d.polygon([(265, 220), (340, 340), (250, 310)], fill=farbe)
            d.ellipse((165, 110, 235, 180), fill=(46, 78, 120, 255))
            d.polygon([(165, 320), (200, 395), (235, 320)], fill=(210, 120, 40, 255))
        elif art == "zettel":
            d.rectangle((60, 40, 340, 360), fill=(206, 190, 96, 255))
            for i in range(6):
                d.line([(90, 90 + i * 40), (r.integers(220, 310), 92 + i * 40)], fill=(60, 50, 90, 255), width=9)
        k = k.resize((g, g), Image.LANCZOS).rotate(dreh, expand=True, resample=Image.BICUBIC)
        im.alpha_composite(k, (int(x * b), int(y * h)))

    SAETZE = {
        1: [(0.1, 0.34, 190, "gesicht", (202, 160, 44, 255), 14), (0.5, 0.42, 150, "stern", (166, 44, 36, 255), -18), (0.16, 0.56, 130, "blitz", (196, 150, 40, 255), 8), (0.2, 0.68, 170, "rakete", (160, 50, 40, 255), 24)],
        2: [(0.12, 0.38, 210, "blume", (176, 88, 120, 255), 0), (0.52, 0.55, 130, "blume", (96, 110, 170, 255), 30), (0.1, 0.58, 150, "zettel", None, -6), (0.55, 0.72, 140, "stern", (70, 120, 90, 255), 12)],
    }
    for s in SAETZE[nr]:
        kleber(*s)
    a = np.asarray(im, float).copy()
    korn = gaussian_filter(r.standard_normal((h, b)), 3)
    korn2 = gaussian_filter(r.standard_normal((h, b)), (14, 2))
    a[..., 3] *= ((korn / korn.std() < 1.25) & (korn2 / korn2.std() < 1.5)).astype(float)  # abgekratzt
    a[..., :3] *= (0.78 + 0.05 * korn / korn.std())[..., None]
    Image.fromarray(np.clip(a, 0, 255).astype("uint8"), "RGBA").save(f"{ZIEL}/aufkleber{nr}.png")


def mischtafel():
    """Welche zwei Farben ergeben was? Ganz ohne Worte."""
    z = Blatt(640, 768, 300, (0.75, 0.71, 0.58))
    f = {"r": (0.72, 0.14, 0.1), "b": (0.13, 0.3, 0.66), "g": (0.9, 0.68, 0.1)}

    def glas(x, y, farbe):
        e = [(x - 0.022, y - 0.085), (x - 0.022, y - 0.03), (x - 0.075, y + 0.06), (x + 0.075, y + 0.06), (x + 0.022, y - 0.03), (x + 0.022, y - 0.085)]
        z.fuelle([(x - 0.045, y + 0.005), (x + 0.045, y + 0.005), (x + 0.07, y + 0.055), (x - 0.07, y + 0.055)], farbe, 0.01, 1, 0.3, 0.3)
        z.strich(e, SCHWARZ, 0.009)

    for i, (a, b) in enumerate((("b", "g"), ("g", "r"), ("r", "b"))):
        y = 0.19 + i * 0.31
        glas(0.14, y, f[a])
        z.strich([(0.25, y), (0.31, y)], SCHWARZ, 0.01)
        z.strich([(0.28, y - 0.025), (0.28, y + 0.025)], SCHWARZ, 0.01)
        glas(0.42, y, f[b])
        z.strich([(0.53, y), (0.63, y)], SCHWARZ, 0.01)
        z.strich([(0.6, y - 0.02), (0.63, y), (0.6, y + 0.02)], SCHWARZ, 0.01)
        x = 0.8
        if i == 0:  # Licht
            z.fuelle([(x + math.cos(t) * 0.06, y + math.sin(t) * 0.05) for t in np.linspace(0, 6.28, 12)], (0.5, 0.8, 0.2), 0.01, 1, 0.3, 0.3)
            for k in range(10):
                t = k * PI / 5
                z.strich([(x + math.cos(t) * 0.08, y + math.sin(t) * 0.066), (x + math.cos(t) * 0.125, y + math.sin(t) * 0.104)], (0.35, 0.6, 0.1), 0.012)
        elif i == 1:  # Nebel, jemand steht darin
            for k in range(9):
                z.kreis(x + z.r.uniform(-0.08, 0.08), y + z.r.uniform(-0.05, 0.05), z.r.uniform(0.03, 0.055), (0.3, 0.46, 0.34), 0.012)
            z.kreis(x, y - 0.035, 0.018, SCHWARZ, 0.008)
            z.strich([(x, y - 0.015), (x, y + 0.03), (x - 0.02, y + 0.06)], SCHWARZ, 0.008)
            z.strich([(x, y + 0.03), (x + 0.02, y + 0.06)], SCHWARZ, 0.008)
        else:  # Knall
            p = [(x + math.cos(k * PI / 9) * (0.13 if k % 2 else 0.065), y + math.sin(k * PI / 9) * (0.108 if k % 2 else 0.054)) for k in range(18)]
            z.fuelle(p, ORANGE, 0.01, 1, 0.3, 0.4)
            z.strich(p + p[:1], ROT, 0.01, wackeln=0.0)
        if i < 2:
            z.strich([(0.06, y + 0.15), (0.94, y + 0.15)], BRAUN, 0.005, 0.6)
    z.altern(1.2)
    z.speichern("mischtafel")


def elemente():
    """Periodensystem bis Krypton, alt und vergilbt. In einem Feld ist ein Loch gebrannt."""
    z = Blatt(1024, 640, 301, (0.72, 0.69, 0.57))
    E = "H:1 He:18 / Li:1 Be:2 B:13 C:14 N:15 O:16 F:17 Ne:18 / Na:1 Mg:2 Al:13 Si:14 P:15 S:16 Cl:17 Ar:18 / K:1 Ca:2 Sc:3 Ti:4 V:5 Cr:6 Mn:7 Fe:8 Co:9 Ni:10 Cu:11 Zn:12 Ga:13 Ge:14 As:15 Se:16 Br:17 Kr:18"
    zahl = 0
    im = Image.new("RGB", (1024, 640))
    for zeile, reihe in enumerate(E.split("/")):
        for e in reihe.split():
            zahl += 1
            s, sp = e.split(":")
            sp = int(sp)
            x, y = 0.045 + (sp - 1) * 0.0515, 0.2 + zeile * 0.165
            f = (0.66, 0.32, 0.24) if sp == 1 else (0.7, 0.5, 0.26) if sp == 2 else (0.5, 0.52, 0.4) if sp < 13 else (0.36, 0.5, 0.56) if sp < 18 else (0.5, 0.4, 0.54)
            m = np.zeros((640, 1024))
            m[int(y * 640) : int((y + 0.15) * 640), int(x * 1024) : int((x + 0.047) * 1024)] = 1
            z.auftrag(m * np.clip(0.8 + 0.1 * z.korn, 0, 1), f, 0.8)
            z.text(s, x + 0.0235, y + 0.085, 27, (0.1, 0.1, 0.1))
            z.text(str(zahl), x + 0.0235, y + 0.025, 12, (0.15, 0.13, 0.12))
    del im
    z.strich([(0.25, 0.1), (0.75, 0.1)], SCHWARZ, 0.012)
    yy, xx = np.mgrid[0:640, 0:1024]
    d = np.hypot(xx - 560, yy - 215) + 14 * gaussian_filter(z.korn, 9) * 10
    z.a *= np.clip((d - 40) / 75, 0.04, 1)[..., None] ** np.array((0.7, 1.0, 1.25))
    z.altern(1.3)
    z.speichern("elemente")


def handtafel():
    """Alte Lehrtafel: Knochen der Hand. Sie hält ein Stück Kreide und malt am eigenen Rahmen weiter."""
    z = Blatt(640, 832, 302, (0.72, 0.68, 0.54))
    kn, li = (0.9, 0.87, 0.74), (0.2, 0.16, 0.12)

    def knochen(x1, y1, x2, y2, d):
        z.strich([(x1, y1), (x2, y2)], li, d + 0.012, 1, 0, 0.1)
        z.strich([(x1, y1), (x2, y2)], kn, d, 1, 0, 0.1)
        for x, y in ((x1, y1), (x2, y2)):
            z.kreis(x, y, d * 0.62, li, 0.006)
            z.kreis(x, y, d * 0.35, kn, d * 0.7)

    for s in (-1, 1):
        knochen(0.5 + s * 0.055, 0.98, 0.5 + s * 0.05, 0.74, 0.05)
    for i in range(8):
        x, y = 0.4 + (i % 4) * 0.066, 0.645 + (i // 4) * 0.05
        z.kreis(x, y, 0.03, li, 0.008)
        z.kreis(x, y, 0.014, kn, 0.03)
    for (x, y), a, l in zip([(0.4, 0.6), (0.47, 0.585), (0.54, 0.59), (0.6, 0.615)], (-0.24, -0.06, 0.1, 0.3), (1.0, 1.1, 1.0, 0.82)):
        for t in (0.16, 0.1, 0.075, 0.055):
            n = (x + math.sin(a) * t * l, y - math.cos(a) * t * l)
            knochen(x, y, *n, 0.03 * (0.7 + t * 2))
            x, y = n[0] + math.sin(a) * 0.012, n[1] - math.cos(a) * 0.012
            a *= 1.25
    knochen(0.37, 0.66, 0.27, 0.56, 0.034)
    knochen(0.255, 0.54, 0.235, 0.45, 0.028)
    z.strich([(0.2, 0.47), (0.31, 0.4)], (0.95, 0.95, 0.92), 0.035, 1)
    z.strich([(0.31, 0.4), (0.3, 0.25), (0.18, 0.18), (0.07, 0.25), (0.04, 0.5), (0.05, 0.8), (0.15, 0.93)], (0.95, 0.95, 0.92), 0.012, 0.9)
    for x, y in ((0.75, 0.3), (0.8, 0.5), (0.78, 0.68)):
        z.strich([(x - 0.1, y), (x, y)], li, 0.004)
        for k in range(3):
            z.strich([(x + 0.02, y - 0.015 + k * 0.015), (x + z.r.uniform(0.08, 0.15), y - 0.015 + k * 0.015)], li, 0.005, 0.8)
    z.altern(1.4)
    z.speichern("handtafel")


def pinnwand():
    """Korkwand mit Zetteln. Ein Blatt ist mit Rotstift bis zum Rand durchgestrichen."""
    z = Blatt(1024, 768, 303, (0.42, 0.27, 0.14))
    punkte = gaussian_filter(z.r.standard_normal((768, 1024)), 2.2)
    z.a *= (1 + 0.28 * np.clip(punkte / punkte.std(), -1.5, 1.5) * 0.6)[..., None]
    basis = Image.fromarray((np.clip(z.a, 0, 1) * 255).astype("uint8")).convert("RGBA")

    def blatt(x, y, b, h, dreh, art, grund):
        p = Blatt(b, h, int(x + y), grund)
        if art == "liste":
            for i in range(9):
                p.strich([(0.12, 0.2 + i * 0.08), (p.r.uniform(0.5, 0.88), 0.2 + i * 0.08)], (0.16, 0.16, 0.3), 0.012, 0.8, 0.006)
            p.strich([(0.12, 0.09), (0.7, 0.09)], SCHWARZ, 0.03, 0.9)
        elif art == "plan":
            for i in range(6):
                p.strich([(0.08 + i * 0.168, 0.15), (0.08 + i * 0.168, 0.94)], SCHWARZ, 0.008)
                p.strich([(0.08, 0.15 + i * 0.158), (0.92, 0.15 + i * 0.158)], SCHWARZ, 0.008)
            for i in range(5):
                for j in range(5):  # in jedem Feld steht dasselbe Zeichen: die Tafel mit Gesicht
                    x0, y0 = 0.165 + i * 0.168, 0.23 + j * 0.158
                    p.fuelle([(x0 - 0.035, y0 - 0.05), (x0 + 0.035, y0 - 0.05), (x0 + 0.035, y0 + 0.04), (x0 - 0.035, y0 + 0.04)], SCHWARZ, 0.01, 0.95, luecke=0.2)
                    p.strich([(x0 - 0.018, y0 + 0.005), (x0, y0 + 0.02), (x0 + 0.018, y0 + 0.005)], (0.9, 0.9, 0.85), 0.01, 1, 0.002)
            p.strich([(0.3, 0.08), (0.7, 0.08)], ROT, 0.03)
        elif art == "rot":
            for i in range(8):
                p.strich([(0.12, 0.14 + i * 0.1), (p.r.uniform(0.6, 0.88), 0.14 + i * 0.1)], (0.16, 0.16, 0.3), 0.014, 0.8, 0.008)
            for i in range(12):
                p.strich([(0.02, 0.08 + i * 0.07), (0.5, 0.12 + i * 0.06), (0.98, 0.04 + i * 0.08)], ROT, 0.02, 0.95, 0.03)
        elif art == "schluessel":
            p.kreis(0.3, 0.4, 0.14, SCHWARZ, 0.04)
            p.strich([(0.44, 0.42), (0.85, 0.46), (0.84, 0.6)], SCHWARZ, 0.04)
            p.strich([(0.72, 0.45), (0.71, 0.57)], SCHWARZ, 0.04)
            p.kreis(0.5, 0.8, 0.07, ROT, 0.03)
        p.altern(0.9)
        k = Image.fromarray((np.clip(p.a, 0, 1) * 255).astype("uint8")).convert("RGBA").rotate(dreh, expand=True, resample=Image.BICUBIC)
        schatten = Image.new("RGBA", k.size, (0, 0, 0, 0))
        schatten.putalpha(k.getchannel("A").point(lambda v: v * 0.55))
        basis.alpha_composite(schatten.filter(ImageFilter.GaussianBlur(5)), (x + 7, y + 9))
        basis.alpha_composite(k, (x, y))
        d = ImageDraw.Draw(basis)
        cx, cy = x + k.width // 2, y + 20
        d.ellipse((cx - 9, cy - 9, cx + 9, cy + 9), fill=(150, 36, 28, 255))
        d.ellipse((cx - 5, cy - 6, cx, cy - 1), fill=(228, 150, 140, 255))

    papier = (0.76, 0.72, 0.6)
    blatt(50, 60, 250, 330, 4, "liste", papier)
    blatt(345, 40, 330, 400, -2, "plan", papier)
    blatt(730, 70, 230, 290, -7, "rot", papier)
    blatt(90, 440, 230, 250, -5, "schluessel", (0.72, 0.64, 0.34))
    blatt(400, 480, 260, 230, 3, "liste", (0.6, 0.66, 0.66))
    blatt(700, 410, 250, 310, 6, "liste", papier)
    basis.convert("RGB").save(f"{ZIEL}/pinnwand.jpg", quality=88)


def klassenfoto(nr):
    """Vergilbtes Klassenfoto, ganz gemalt: drei Reihen Kinder, hinten Roan. Gesichter sind blass oder ausgekratzt."""
    b, h, g = 900, 640, 2
    r = np.random.default_rng(900 + nr)
    im = Image.new("L", (b * g, h * g), 118)
    d = ImageDraw.Draw(im)

    def ei(x, y, rx, ry, ton):
        d.ellipse([(x - rx) * g, (y - ry) * g, (x + rx) * g, (y + ry) * g], fill=ton)

    def eck(x1, y1, x2, y2, ton, rund=8):
        d.rounded_rectangle([x1 * g, y1 * g, x2 * g, y2 * g], rund * g, fill=ton)

    for k in range(0, b, 62):  # Backsteinwand mit zwei Fenstern
        eck(k, 0, k + 58, 380, 112 + int(r.integers(-9, 9)), 1)
    for x in (70, 640):
        eck(x, 20, x + 190, 210, 60, 3)
        d.line([((x + 95) * g, 20 * g), ((x + 95) * g, 210 * g)], fill=130, width=6 * g)
    eck(0, 560, b, h, 92, 1)

    def figur(x, y, s, ton, gesicht):
        haar = int(r.integers(30, 105))
        eck(x - 30 * s, y + 34 * s, x + 30 * s, y + 200 * s, ton, 16)
        d.polygon([(x * g + q * s * g, y * g + z * s * g) for q, z in ((-16, 34), (16, 34), (0, 62))], fill=215)
        eck(x - 7 * s, y + 20 * s, x + 7 * s, y + 42 * s, 165, 3)
        zopf = r.random() < 0.45
        if zopf:
            for q in (-1, 1):
                ei(x + q * 27 * s, y + 16 * s, 9 * s, 19 * s, haar)
        ei(x, y - 5 * s, 27 * s, 30 * s, haar)
        ei(x, y + 4 * s, 22 * s, 27 * s, 188 + int(r.integers(-10, 12)))
        d.pieslice([(x - 24 * s) * g, (y - 30 * s) * g, (x + 24 * s) * g, (y + 14 * s) * g], 180, 360, fill=haar)
        if gesicht:
            for q in (-1, 1):
                ei(x + q * 8 * s, y + 4 * s, 2.6 * s, 3.2 * s, 40)
            d.arc([(x - 8 * s) * g, (y + 8 * s) * g, (x + 8 * s) * g, (y + 18 * s) * g], 20, 160, fill=70, width=int(2 * g))
        else:  # ausgekratzt
            for _ in range(13):
                w = r.uniform(-0.9, 0.9)
                px, py = x + r.uniform(-9, 9) * s, y + 4 * s + r.uniform(-12, 12) * s
                lx, ly = math.cos(w) * 19 * s, math.sin(w) * 19 * s
                d.line([((px - lx) * g, (py - ly) * g), ((px + lx) * g, (py + ly) * g)], fill=int(r.integers(205, 245)), width=int(2.4 * g))

    # Roan: eineinhalbmal so groß wie alle anderen, Brille, zu lange Arme
    rx = 520 if nr == 1 else 380
    eck(rx - 62, 150, rx + 62, 520, 38, 26)
    for q in (-1, 1):
        d.line([((rx + q * 58) * g, 185 * g), ((rx + q * 96) * g, 350 * g), ((rx + q * 112) * g, 452 * g)], fill=36, width=24 * g, joint="curve")
    d.polygon([((rx + q) * g, z * g) for q, z in ((-22, 150), (22, 150), (0, 215))], fill=205)
    d.polygon([((rx + q) * g, z * g) for q, z in ((-7, 158), (7, 158), (9, 232), (0, 246), (-9, 232))], fill=50)
    ei(rx, 92, 42, 56, 168)
    d.pieslice([(rx - 45) * g, 28 * g, (rx + 45) * g, 124 * g], 185, 355, fill=28)
    for q in (-1, 1):
        ei(rx + q * 18, 92, 15, 15, 24)
        ei(rx + q * 18, 92, 11.5, 11.5, 232)
    d.arc([(rx - 24) * g, 104 * g, (rx + 24) * g, 134 * g], 10, 170, fill=30, width=4 * g)

    reihen = ((8, 250, 0.84), (9, 330, 0.95), (7, 425, 1.05))
    heil = int(r.integers(0, 7))
    for z, (n, y, s) in enumerate(reihen):
        for i in range(n):
            x = b / 2 + (i - (n - 1) / 2) * (86 + 8 * z) + r.uniform(-5, 5)
            figur(x, y + r.uniform(-7, 7), s * r.uniform(0.93, 1.05), int(r.integers(45, 150)), z == 2 and i == heil)
    a = np.asarray(im.resize((b, h), Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.2)), float) / 255
    korn = gaussian_filter(r.standard_normal((h, b)), 0.8)
    a = np.clip(a * 0.9 + 0.05 + korn / korn.std() * 0.035, 0, 1)
    yy, xx = np.mgrid[0:h, 0:b]
    a *= 1 - 0.45 * np.clip(np.hypot((xx - b / 2) / b, (yy - h / 2) / h) * 1.5 - 0.35, 0, 1)
    fleck = gaussian_filter(r.standard_normal((h, b)), 45)
    alt = np.clip(fleck / fleck.std() * 0.5 - 0.3, 0, 0.5)[..., None]
    bild = a[..., None] ** 1.15 * (0.93, 0.8, 0.58) + (0.06, 0.04, 0.02)
    bild = bild * (1 - alt) + np.array((0.52, 0.42, 0.27)) * alt
    rand = np.minimum.reduce([xx, yy, b - 1 - xx, h - 1 - yy]) < 20
    bild[rand] = np.array((0.78, 0.72, 0.56)) * (1 + 0.04 * korn[rand] / korn.std())[:, None]
    Image.fromarray((np.clip(bild, 0, 1) * 255).astype("uint8")).save(f"{ZIEL}/klassenfoto{nr}.jpg", quality=88)


def schmierblatt(nr):
    """Einzelne Blätter, die am Boden liegen."""
    z = Blatt(384, 512, 500 + nr, (0.76, 0.73, 0.62))
    for i in range(14):
        z.strich([(0, 0.1 + i * 0.062), (1, 0.1 + i * 0.062)], (0.5, 0.6, 0.72), 0.005, 0.6, 0)
        if nr == 2 or i < 9:
            x = 0.12
            while x < 0.9:
                n = x + z.r.uniform(0.05, 0.13)
                z.strich([(x + (n - x) * k / 5, 0.085 + i * 0.062 + (0.012 if k % 2 else -0.01)) for k in range(6)], (0.14, 0.16, 0.36), 0.007, 0.85, 0.003)
                x = n + 0.03
    z.strich([(0.1, 0), (0.1, 1)], (0.72, 0.3, 0.26), 0.006, 0.7, 0)
    if nr == 1:
        z.kreis(0.66, 0.78, 0.15, ROT, 0.02)
        z.strich([(0.6, 0.74), (0.7, 0.72), (0.71, 0.77), (0.62, 0.8), (0.72, 0.84), (0.6, 0.85)], ROT, 0.02)
    z.altern(1.2)
    z.speichern(f"blatt{nr}")


if __name__ == "__main__":
    for i in range(1, 6):
        kinderbild(i)
    for i in range(1, 5):
        kunst(i)
    for i in (1, 2, 3):
        kritzel(i)
    for i in (1, 2):
        aufkleber(i)
        schmierblatt(i)
    mischtafel()
    elemente()
    handtafel()
    pinnwand()
    for i in (1, 2):
        klassenfoto(i)
