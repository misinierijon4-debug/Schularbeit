"""Small acting and prop beats within the existing shots."""

import sys
from functools import lru_cache
from math import cos, pi, sin
from pathlib import Path

from city import ease
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from plates import EDITS, encode, source_frames

FONTS = Path("C:/Windows/Fonts")


def live(im, n, clip):
    # Stay inside the original portrait frame and clear of the face and the chat.
    w, h = (294, 78) if clip else (84, 84)
    patch = Image.new("RGBA", (w * 2, h * 2))
    d = ImageDraw.Draw(patch)
    if clip:
        d.rounded_rectangle((1, 1, 584, 152), radius=37, fill=(9, 27, 42, 235))
        d.line([(39, 75), (60, 94), (98, 52)], fill="#70efcd", width=10)
        d.text(
            (126, 77),
            "Clip saved",
            font=ImageFont.truetype(str(FONTS / "segoeuib.ttf"), 82),
            anchor="lm",
            fill="white",
        )
        at = (813, round(680 + 16 * (1 - ease(n / 8))))
        a = ease(n / 6) * ease((57 - n) / 9)
    else:
        d.ellipse((0, 0, 167, 167), fill=(9, 27, 42, 179))
        for k in range(10):
            ang = (n / 24 - k / 10) * 2 * pi
            x, y = 84 + 51 * cos(ang), 84 + 51 * sin(ang)
            d.ellipse((x - 9, y - 9, x + 9, y + 9), fill=(255, 255, 255, 255 - 20 * k))
        at = (1127, 427)
        a = ease(n / 4) * ease((49 - n) / 7)
    patch = patch.resize((w, h), Image.Resampling.LANCZOS)
    im.paste(patch, at, patch.getchannel("A").point(lambda x: x * a))
    return im


@lru_cache(None)
def page():
    im = Image.new("RGB", (2130, 1260), "#e5c992")
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 230, 1260), "#f8eabd")
    d.rectangle((245, 0, 2072, 1260), "#fff3ca")
    for x, c in [
        (160, "#f1dfae"),
        (188, "#ebd6a2"),
        (210, "#d9b986"),
        (226, "#bf9868"),
        (240, "#d8b884"),
        (251, "#ebcf98"),
        (268, "#f6dfad"),
        (295, "#fbe9b9"),
    ]:
        d.rectangle((x, 0, x + 18, 1260), c)
    d.rectangle((2061, 0, 2080, 1260), "#c4a26c")
    d.rectangle((2081, 0, 2130, 1260), "#702e2c")
    ink = "#482c22"
    for y in range(0, 1250, 92):
        d.line((0, y, 99, y), fill="#b39865", width=6)
    d.text(
        (1125, 318),
        "B O O K   X",
        font=ImageFont.truetype(str(FONTS / "georgiab.ttf"), 40),
        anchor="mm",
        fill="#7c3929",
    )
    for sign in (-1, 1):
        d.line((1125 + sign * 50, 387, 1125 + sign * 272, 387), fill="#b07741", width=3)
    d.polygon([(1125, 373), (1141, 387), (1125, 401), (1109, 387)], fill="#97482b")
    font = ImageFont.truetype(str(FONTS / "georgia.ttf"), 80)
    for y, s in [(527, "Did I request thee, Maker, from my clay"), (650, "To mould me man?")]:
        d.text((377, y), s, font=font, fill=ink, anchor="lm")
    # Beyond the focus plane only bands of ink remain visible, like the drawn book.
    for i, w in enumerate([1380, 1250, 1410, 1180]):
        y = 808 + i * 100
        d.rounded_rectangle((377, y, 377 + w, y + 8), 4, fill="#d5bc8a")
    return im


def book(n):
    im = page().copy()
    # Keep both lines visible, then trace the question to its last word.
    x = 410 + 678 * ease((n - 30) / 56)
    y = 744 + 380 * (1 - ease((n + 5) / 35)) + 8 * sin(n * 0.11)
    finger = Image.new("RGBA", (600, 900))
    d = ImageDraw.Draw(finger)
    d.rounded_rectangle((172, 0, 356, 860), 91, fill="#bf7c61")
    d.rounded_rectangle((172, 0, 331, 860), 78, fill="#e4a483")
    d.rounded_rectangle((201, 29, 306, 151), 42, fill="#f2bd9e")
    d.arc((191, 186, 321, 236), 201, 325, fill="#b27158", width=5)
    finger = finger.rotate(-18, resample=Image.Resampling.BICUBIC)
    pos = (int(x - 400), int(y - 12))
    mask = finger.getchannel("A")
    im.paste(
        "#d5b684",
        (pos[0] + 22, pos[1] + 24, pos[0] + 622, pos[1] + 924),
        mask.filter(ImageFilter.GaussianBlur(10)),
    )
    im.paste(finger, pos, finger)
    im = im.rotate(2.2, resample=Image.Resampling.BICUBIC)
    left = round(80 + 54 * ease(n / 98))
    return im.crop((left, 90, left + 1920, 1170))


def leaf(im, x, y, s, phase):
    # A folded, tapering leaf. The two sides rotate around the midrib.
    tile = Image.new("RGBA", (216, 216))
    d = ImageDraw.Draw(tile)
    angle = 0.77 + 0.86 * sin(phase)
    tilt = cos(phase * 0.83)

    def xy(u, v):
        v *= tilt
        return (108 + u * cos(angle) - v * sin(angle), 108 + u * sin(angle) + v * cos(angle))

    for sign, color in [(1, "#a54423"), (-1, "#dd7429")]:
        d.polygon(
            [xy(u, v * sign) for u, v in [(-59, 0), (-38, 25), (-10, 30), (19, 23), (62, 0)]], color
        )
    d.line([xy(-80, 0), xy(51, 0)], "#8b4222", width=4)
    tile = tile.resize((s, s), Image.Resampling.LANCZOS)
    im.paste(tile, (round(x - s / 2), round(y - s / 2)), tile)


def reading(im, n):
    if 296 <= n < 394:
        return book(n - 296)
    for first, length, origin, drift, size in [
        (2, 133, 135, 308, 90),
        (27, 108, 1555, 286, 48),
        (86, 112, 1481, 291, 119),
        (393, 176, 112, 307, 115),
        (434, 158, 1421, 216, 62),
        (464, 126, 60, 189, 42),
    ]:
        u = (n - first) / length
        if 0 < u < 1:
            phase = u * 12 + size
            x = origin + drift * u + 93 * sin(phase)
            y = -94 + 1270 * u + 29 * cos(phase * 1.1)
            leaf(im, x, y, size, phase)
    return im


def details(source, folder):
    for name in ["connection", "clip", "autumn"]:
        a, b = EDITS[name]
        print(name, b - a, flush=True)
        images = (
            reading(im, n) if name == "autumn" else live(im, n, name == "clip")
            for n, im in enumerate(source_frames(source, a, b))
        )
        encode(folder / (name + ".mkv"), images, b - a)


if __name__ == "__main__":
    details(sys.argv[1], Path(sys.argv[2]))
