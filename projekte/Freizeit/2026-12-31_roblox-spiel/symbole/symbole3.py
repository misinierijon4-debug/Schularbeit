"""Zeichnet symbole3.png: Hase, Ei, Mond / Schlüssel, Auge, Herz. Weiß wie Kreide auf durchsichtig, je 256 Pixel."""
import math
from pathlib import Path

from PIL import Image, ImageDraw

F = 4  # vierfach zeichnen, dann verkleinern: glatte Kanten


def feld():
    b = Image.new("L", (256 * F, 256 * F), 0)
    return b, ImageDraw.Draw(b)


def k(*werte):
    return [w * F for w in werte]


def hase():
    b, d = feld()
    for x, winkel in ((94, 9), (162, -9)):
        ohr, o = feld()
        o.ellipse(k(x - 23, 14, x + 23, 142), fill=255)
        o.ellipse(k(x - 10, 34, x + 10, 122), fill=0)
        ohr = ohr.rotate(winkel, center=(x * F, 130 * F), resample=Image.BICUBIC)
        b.paste(255, (0, 0), ohr)
    d.ellipse(k(54, 104, 202, 238), fill=255)
    for x in (98, 158):
        d.ellipse(k(x - 11, 146, x + 11, 174), fill=0)
    d.polygon(k(114, 184, 142, 184, 128, 199), fill=0)
    d.line(k(128, 196, 128, 214), fill=0, width=6 * F)
    return b


def ei():
    b, d = feld()
    punkte = []
    for i in range(200):
        a = 2 * math.pi * i / 200
        y = math.cos(a)
        breit = 76 * (1 - 0.2 * y)
        punkte.append(((128 + breit * math.sin(a)) * F, (134 - 104 * y) * F))
    d.polygon(punkte, fill=255)
    zacken = [(40, 146), (70, 122), (94, 150), (120, 120), (146, 152), (172, 122), (216, 148)]
    d.line([(x * F, y * F) for x, y in zacken], fill=0, width=13 * F, joint="curve")
    return b


def mond():
    b, d = feld()
    d.ellipse(k(34, 26, 236, 228), fill=255)
    d.ellipse(k(96, 4, 268, 176), fill=0)
    return b


def schluessel():
    b, d = feld()
    d.ellipse(k(82, 16, 174, 108), fill=255)
    d.ellipse(k(107, 41, 149, 83), fill=0)
    d.rounded_rectangle(k(117, 100, 139, 240), 6 * F, fill=255)
    d.rectangle(k(134, 178, 178, 196), fill=255)
    d.rectangle(k(134, 214, 168, 232), fill=255)
    return b


def auge():
    b, d = feld()
    bogen = [(20 + 216 * i / 60, 128 - 74 * math.sin(math.pi * i / 60)) for i in range(61)]
    unten = [(x, 256 - y) for x, y in reversed(bogen)]
    d.polygon([(x * F, y * F) for x, y in bogen + unten], fill=255)
    d.ellipse(k(82, 82, 174, 174), fill=0)
    d.ellipse(k(104, 104, 152, 152), fill=255)
    return b


def herz():
    b, d = feld()
    punkte = []
    for i in range(300):
        t = 2 * math.pi * i / 300
        x = 16 * math.sin(t) ** 3
        y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
        punkte.append(((128 + x * 6.3) * F, (118 - y * 6.3) * F))
    d.polygon(punkte, fill=255)
    return b


blatt = Image.new("L", (768, 512), 0)
for i, zeichne in enumerate((hase, ei, mond, schluessel, auge, herz)):
    blatt.paste(zeichne().resize((256, 256), Image.LANCZOS), (i % 3 * 256, i // 3 * 256))
fertig = Image.new("RGBA", blatt.size, (255, 255, 255, 0))
fertig.putalpha(blatt)
fertig.save(Path(__file__).with_name("symbole3.png"))
