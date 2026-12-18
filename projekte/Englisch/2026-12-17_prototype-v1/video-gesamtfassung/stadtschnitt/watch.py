"""Macro of Vance's watch, matching the original cream dial, gold bracelet and purple sleeve."""

import sys
from math import cos, pi, sin
from pathlib import Path

from city import ease
from PIL import Image, ImageDraw, ImageFont
from plates import encode


def face(n):
    im = Image.new("RGB", (2400, 1600), "#271d3d")
    d = ImageDraw.Draw(im)
    d.rectangle((0, 172, 1400, 1490), "#b57255")
    d.rectangle((0, 269, 1400, 1490), "#dc9669")
    d.rectangle((1520, 118, 2400, 1500), "#322446")
    d.rectangle((1510, 172, 1684, 1490), "#fff4d8")
    for y in range(-100, 1800, 127):
        d.rounded_rectangle((887, y, 1513, y + 125), 20, fill="#af6e38")
        d.rounded_rectangle((897, y + 4, 1498, y + 109), 15, fill="#e8b665")
        d.rounded_rectangle((1080, y, 1320, y + 115), 9, fill="#f9d782")
        d.rectangle((1088, y + 8, 1312, y + 22), "#fff4bb")
    d.rounded_rectangle((1648, 737, 1731, 864), 18, fill="#bc7c3d")
    for y in range(748, 862, 14):
        d.rectangle((1660, y, 1727, y + 6), "#edc272")

    def disk(r, c, dy=0):
        d.ellipse((1200 - r, 800 - r + dy, 1200 + r, 800 + r + dy), fill=c)

    def pt(r, sec):
        return 1200 + r * sin(sec * pi / 30), 800 - r * cos(sec * pi / 30)

    for r, c, dy in [
        (489, "#9b6039", 19),
        (482, "#efbf63", 0),
        (461, "#ffe9a8", 0),
        (447, "#ba793d", 0),
        (432, "#fff6d8", 0),
        (409, "#fffbe8", 0),
    ]:
        disk(r, c, dy)
    ink = "#252038"
    for k in range(60):
        d.line(
            (pt(345 if k % 5 == 0 else 384, k), pt(400, k)),
            fill=ink if k % 5 == 0 else "#ae834f",
            width=15 if k % 5 == 0 else 5,
        )
    d.polygon([(1168, 479), (1232, 479), (1200, 526)], fill="#bc803e")
    d.rounded_rectangle((1408, 760, 1512, 840), 6, fill="#fbf0d7", outline="#bc803e", width=5)
    d.text(
        (1460, 797),
        "22",
        font=ImageFont.truetype("C:/Windows/Fonts/georgiab.ttf", 51),
        anchor="mm",
        fill=ink,
    )
    for length, sec, width in [(226, 36, 43), (336, 12, 28)]:
        d.line((pt(-35, sec), pt(length, sec)), fill=ink, width=width)
    sec = 53 + ease((n - 6) / 2) + ease((n - 36) / 2)
    d.line((pt(-103, sec), pt(381, sec)), fill="#b33e34", width=9)
    disk(31, ink)
    disk(15, "#edc26b")
    # Reflection on the glass follows a small change in wrist angle.
    glass = Image.new("L", im.size)
    ImageDraw.Draw(glass).ellipse((769, 369, 1631, 1231), fill=255)
    streak = Image.new("L", im.size)
    x = 720 + round(430 * ease(n / 53))
    ImageDraw.Draw(streak).polygon(
        [(x - 515, 1300), (x - 330, 1300), (x + 380, 300), (x + 195, 300)], 57
    )
    im.paste("#ffffff", (0, 0, *im.size), Image.composite(streak, Image.new("L", im.size), glass))
    im = im.rotate(-9 + 2 * ease(n / 53), Image.Resampling.BICUBIC)
    return im.crop((240, 260, 2160, 1340))


if __name__ == "__main__":
    encode(Path(sys.argv[1]) / "watch.mkv", (face(n) for n in range(54)), 54)
