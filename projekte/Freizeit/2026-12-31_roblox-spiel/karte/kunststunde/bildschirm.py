"""Malt den Bildschirm aus tests/kunststunde als Bild (Näherung, kein Bild aus Roblox).

Start: python bildschirm.py <schirm.json> <Ausgabe.png> [Hintergrund.png]
"""
import json
import sys

from PIL import Image, ImageDraw, ImageFont

K = 2
d = json.load(open(sys.argv[1]))
groesse = (int(d["breit"] * K), int(d["hoch"] * K))
bild = Image.open(sys.argv[3]).convert("RGBA").resize(groesse) if len(sys.argv) > 3 else Image.new("RGBA", groesse, (26, 42, 34, 255))
SCHRIFT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"


def farbe(c, durch):
    return tuple(round(x * 255) for x in c) + (round(255 * (1 - durch)),)


for t in d["teile"]:
    b, h = max(t["b"] * K, 1), max(t["h"] * K, 1)
    mitte = ((t["x"] * K + b / 2), (t["y"] * K + h / 2))
    if t["durch"] < 1 or t.get("rand"):
        r = 0
        if t.get("ecke"):
            r = min(t["ecke"][0] * min(b, h) + t["ecke"][1] * K, min(b, h) / 2)
        pad = 8
        teil = Image.new("RGBA", (int(b) + 2 * pad, int(h) + 2 * pad), farbe(t["farbe"], 1)[:3] + (0,))
        g = ImageDraw.Draw(teil)
        g.rounded_rectangle((pad, pad, pad + b, pad + h), r, fill=farbe(t["farbe"], t["durch"]))
        if t.get("rand"):
            g.rounded_rectangle((pad, pad, pad + b, pad + h), r, outline=farbe(t["rand"]["farbe"], 0), width=int(t["rand"]["dick"] * K))
        if t["dreh"]:
            teil = teil.rotate(-t["dreh"], expand=True, resample=Image.BICUBIC)
        lage = Image.new("RGBA", groesse, (0, 0, 0, 0))
        lage.paste(teil, (round(mitte[0] - teil.width / 2), round(mitte[1] - teil.height / 2)))
        bild = Image.alpha_composite(bild, lage)
    if t.get("text") and t["textdurch"] < 1:
        lage = Image.new("RGBA", groesse, (0, 0, 0, 0))
        g = ImageDraw.Draw(lage)
        f = ImageFont.truetype(SCHRIFT, int(t["schrift"] * K * 0.88))
        g.text(mitte, t["text"], font=f, anchor="mm", fill=farbe(t["textfarbe"], t["textdurch"]), stroke_width=2, stroke_fill=(0, 0, 0, 120))
        bild = Image.alpha_composite(bild, lage)
bild.convert("RGB").save(sys.argv[2])
