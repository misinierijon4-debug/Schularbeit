"""Zeichnet symbole2.png: links die Dose, rechts die Lunge. Weiß auf durchsichtig, je 256 Pixel."""
from pathlib import Path

from PIL import Image, ImageDraw

F = 4  # vierfach zeichnen, dann verkleinern: glatte Kanten
bild = Image.new("L", (512 * F, 256 * F), 0)
d = ImageDraw.Draw(bild)


def p(*werte):
    return [w * F for w in werte]


def linie(punkte, breite, farbe=255):
    punkte = [(x * F, y * F) for x, y in punkte]
    d.line(punkte, fill=farbe, width=breite * F, joint="curve")
    r = breite * F / 2
    for x, y in (punkte[0], punkte[-1]):
        d.ellipse((x - r, y - r, x + r, y + r), fill=farbe)


# Dose, schräg im Flug, mit drei Strichen dahinter
dose = Image.new("L", bild.size, 0)
e = ImageDraw.Draw(dose)
e.rounded_rectangle(p(88, 62, 188, 206), 16 * F, fill=255)
e.ellipse(p(88, 48, 188, 88), fill=255)
e.ellipse(p(100, 55, 176, 81), fill=0)
e.ellipse(p(108, 59, 168, 77), fill=255)
e.rectangle(p(88, 108, 188, 116), fill=0)
e.rectangle(p(88, 172, 188, 180), fill=0)
dose = dose.rotate(-24, center=(138 * F, 128 * F), resample=Image.BICUBIC)
bild.paste(dose, (0, 0))
for x, y, l in ((22, 118, 34), (30, 156, 30), (46, 194, 26)):
    linie([(x, y), (x + l, y - l * 0.42)], 13)

# Lunge: Luftröhre und zwei Flügel
linie([(384, 34), (384, 104)], 15)
linie([(384, 100), (356, 126)], 13)
linie([(384, 100), (412, 126)], 13)


def fluegel(s):
    # Kurve aus Stützpunkten, s = Seite
    from math import comb

    def bezier(k, n=40):
        g = len(k) - 1
        for i in range(n + 1):
            t = i / n
            yield tuple(sum(comb(g, j) * t**j * (1 - t) ** (g - j) * k[j][a] for j in range(g + 1)) for a in (0, 1))

    rand = list(bezier([(30, 72), (62, 40), (104, 130), (104, 206)]))
    rand += list(bezier([(104, 206), (104, 232), (60, 214), (24, 196)]))
    rand += list(bezier([(24, 196), (14, 188), (22, 120), (30, 72)]))
    return [((384 + s * x) * F, y * F) for x, y in rand]


fl = Image.new("L", bild.size, 0)
g = ImageDraw.Draw(fl)
for s in (-1, 1):
    g.polygon(fluegel(s), fill=255)
# Bronchien als Aussparung
g.line([(384 * F, 100 * F), (344 * F, 138 * F), (330 * F, 172 * F)], fill=0, width=9 * F, joint="curve")
g.line([(384 * F, 100 * F), (424 * F, 138 * F), (438 * F, 172 * F)], fill=0, width=9 * F, joint="curve")
bild2 = Image.new("L", bild.size, 0)
bild2.paste(fl)
ImageDraw.Draw(bild2).rounded_rectangle(p(376, 30, 392, 106), 8 * F, fill=255)
bild.paste(bild2.crop((256 * F, 0, 512 * F, 256 * F)), (256 * F, 0))

klein = bild.resize((512, 256), Image.LANCZOS)
fertig = Image.new("RGBA", klein.size, (255, 255, 255, 0))
fertig.putalpha(klein)
fertig.save(Path(__file__).with_name("symbole2.png"))
