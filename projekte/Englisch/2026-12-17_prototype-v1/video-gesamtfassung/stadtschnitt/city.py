"""Original city plates and animation for Prototype V-1. Coordinates in 1080p."""

import math
import random
from functools import lru_cache
from pathlib import Path

import numpy as np
from PIL import Image, ImageColor, ImageDraw, ImageFont

W, H = 1920, 1080
PAD = 128
WIDTH = W + 2 * PAD
MONO = Path("C:/Windows/Fonts/consola.ttf")


def ease(x):
    x = max(0, min(1, x))
    return x * x * (3 - 2 * x)


class Plate:
    def __init__(self):
        self.im = Image.new("RGBA", (WIDTH * 2, H * 2))
        self.d = ImageDraw.Draw(self.im)

    def xy(self, p):
        return [(round((x + PAD) * 2), round(y * 2)) for x, y in p]

    def rect(self, x, y, w, h, c):
        self.d.rectangle(self.xy([(x, y), (x + w, y + h)]), c)

    def oval(self, x, y, w, h, c):
        self.d.ellipse(self.xy([(x, y), (x + w, y + h)]), c)

    def poly(self, c, *p):
        self.d.polygon(self.xy(p), c)

    def ln(self, c, w, *p):
        self.d.line(self.xy(p), c, max(1, round(2 * w)))

    def finish(self):
        return self.im.resize((WIDTH, H), Image.Resampling.LANCZOS)


def sky(night):
    stops = (
        [(0, "#081331"), (402, "#1c3e69"), (800, "#5d85a1"), (1080, "#203653")]
        if night
        else [
            (0, "#1c344f"),
            (315, "#425f80"),
            (497, "#d9958d"),
            (705, "#ffd092"),
            (1080, "#fff1c8"),
        ]
    )
    y, cols = zip(*stops)
    a = np.stack(
        [np.interp(np.arange(H), y, col) for col in zip(*map(ImageColor.getrgb, cols))], axis=1
    )
    im = Image.fromarray(a.astype("uint8")[:, None, :]).resize((W, H))
    d = ImageDraw.Draw(im)
    r = random.Random(18)
    if night:
        for _ in range(120):
            x, y = r.randrange(W), r.randrange(505)
            d.ellipse((x, y, x + 1, y + 1), r.choice(["#7390ac", "#456080"]))
        moon = Image.new("L", (140, 140))
        m = ImageDraw.Draw(moon)
        m.ellipse((20, 23, 135, 138), 255)
        m.ellipse((4, 2, 119, 117), 0)
        im.paste("#f4eed6", (986, 153, 1126, 293), moon)
    else:
        d.ellipse((775, 392, 1105, 722), "#fff4c4")
    return im


def wisps(night):
    p = Plate()
    r = random.Random(36)
    for x, y, w, h in [
        (-125, 445, 550, 33),
        (200, 484, 541, 23),
        (626, 539, 450, 12),
        (1370, 385, 755, 43),
        (1425, 443, 310, 15),
        (1664, 203, 590, 26),
        (66, 113, 366, 11),
        (776, 326, 195, 9),
        (644, 574, 538, 13),
    ]:
        c = "#344e73" if night else ("#ffc19a" if y > 360 else "#bb8d96")
        p.poly(
            c, (x, y), (x + w * 0.64, y - h * 0.42), (x + w, y + 2), (x + w * 0.28, y + h * 0.24)
        )
        for _ in range(12):
            xx = r.uniform(0.15, 0.83)
            hh = h * r.uniform(0.25, 1.1)
            p.oval(x + xx * w - hh * 2, y - hh, hh * 4, hh, c)
        p.poly(
            "#496287" if night else "#ffd6aa",
            (x + w * 0.12, y + 1),
            (x + w, y + 2),
            (x + w * 0.3, y + h * 0.3),
        )
    return p.finish()


def buildings(layer, night, lit):
    p = Plate()
    r = random.Random(54 + layer)
    # Glass, shadow side, edge facing the sun, unlit windows.
    colors = [
        ("#926774", "#825e73", "#ffc58d", "#ab7580"),
        ("#585774", "#474b68", "#ffb47d", "#716579"),
        ("#273e58", "#192f49", "#ffa06e", "#445772"),
    ]
    if night:
        colors = [
            ("#294462", "#243b60", "#3c5b7a", "#345477"),
            ("#172e4b", "#112442", "#274262", "#1d3654"),
            ("#0b1930", "#081429", "#1a3050", "#11243c"),
        ]
    base, shade, edge, glass = colors[layer]

    def light(color):
        return color if lit else glass

    def block(x, y, w, kind=""):
        side = int(w * 0.28)
        a, b = (x + side, x + w) if x < 900 else (x, x + w - side)
        f = x + w - 3 if x < 900 else x
        p.rect(x, y, w, 848 - y, shade)
        p.rect(a, y, b - a, 848 - y, base)
        p.rect(f, y, 3, 848 - y, edge)
        p.rect(x + w * 0.16, y - 10, w * 0.53, 10, base)
        p.rect(x + w * 0.16, y - 10, w * 0.16, 10, shade)
        ant = r.randrange(16, 87)
        if r.random() < 0.54:
            p.rect(x + w * 0.3, y - ant, 2, ant, shade)
            p.rect(x + w * 0.38, y - ant * 0.52, 3, ant * 0.52, base)
            p.oval(x + w * 0.3 - 1, y - ant - 2, 4, 4, light("#ff8873"))
        step = [9, 14, 20][layer]
        style = r.randrange(3)
        for j in range(y + 12, 833, step):
            if style == 0:
                p.rect(a + 4, j, b - a - 8, step * 0.44, glass)
            for k in range(a + 7, b - 5, step - 1):
                on = r.random() < (0.48 if night else 0.14)
                c = r.choice(["#ffe4a0", "#99dbdf", "#ffd697", "#96b6db"]) if night else "#ffd49e"
                p.rect(k, j, step * 0.55, step * 0.42, light(c) if on else glass)
        if style == 1:
            for k in range(a + 2, b - 2, step - 1):
                p.rect(k, y, 1, 840 - y, shade)
        if kind == "hospital":
            p.rect(x + 56, y - 69, 70, 69, base)
            p.rect(x + 81, y - 60, 20, 50, light("#83ffe9"))
            p.rect(x + 66, y - 45, 50, 20, light("#83ffe9"))
            p.rect(x, y, w, 5, light("#83ffe9"))

    if layer < 2:
        x = -145
        while x < 2080:
            w = r.randrange(36, 101) if layer == 0 else r.randrange(64, 154)
            y = r.randrange(515, 673) if layer == 0 else r.randrange(534, 734)
            if 668 < x < 1030:
                y += 69
            if (x < 180 or x > 1520) and layer == 1:
                y -= r.randrange(30, 172)
            block(x, y, w)
            x += w + r.randrange(-9, 22)
    else:
        for x, y, w in [
            (-109, 270, 198),
            (104, 514, 118),
            (235, 612, 146),
            (350, 683, 240),
            (595, 694, 119),
            (707, 763, 218),
            (1080, 655, 245),
            (1530, 442, 134),
            (1666, 593, 170),
            (1850, 292, 182),
        ]:
            block(x, y, w)
        block(452, 588, 197, "hospital")
        # Nexus has two stepped glass fins and a recessed black strip for the wordmark.
        x = 1262
        mint = light("#95f9e3")
        p.rect(x + 108, 68, 4, 268, base)
        p.rect(x + 102, 152, 16, 136, shade)
        p.oval(x + 106, 64, 8, 8, light("#ff7863"))
        p.poly(
            shade,
            (x, 839),
            (x, 303),
            (x + 69, 245),
            (x + 69, 202),
            (x + 159, 139),
            (x + 159, 289),
            (x + 232, 323),
            (x + 232, 839),
        )
        p.poly(base, (x, 839), (x, 303), (x + 150, 193), (x + 150, 839))
        p.poly(glass, (x + 6, 482), (x + 6, 306), (x + 142, 205), (x + 142, 277))
        p.poly(edge, (x + 3, 308), (x + 150, 200), (x + 150, 209), (x + 3, 316))
        p.rect(x, 303, 5, 530, edge)
        p.rect(x + 151, 205, 4, 625, mint)
        p.rect(x + 224, 323, 3, 512, glass)
        for j in range(398, 832, 16):
            p.rect(x + 7, j, 138, 7, glass)
            for k in range(14, 218, 14):
                if k in (140, 154):
                    continue
                if r.random() < 0.48:
                    p.rect(
                        x + k,
                        j,
                        9,
                        6,
                        light(r.choice(["#97c3d6", "#78ced5", "#ffdc99"]) if night else "#eeb490"),
                    )
        for k in range(12, 150, 28):
            p.rect(x + k, 388, 3, 450, base)
        p.rect(x + 6, 329, 139, 56, shade)
        p.d.text(
            ((x + 75 + PAD) * 2, 355 * 2),
            "NEXUS",
            font=ImageFont.truetype(str(MONO), 70),
            anchor="mm",
            fill=mint,
            stroke_width=1,
        )
        block(1128, 578, 165)
        block(1438, 663, 153)
        block(1772, 512, 105)
        p.rect(-PAD, 824, WIDTH, 15, shade)
        for j in range(-120, 2080, 31):
            p.rect(j, 824, 12, 3, light("#ffc489"))
    return p.finish()


def bridge(night, lit):
    p = Plate()
    dark = "#071127" if night else "#14283e"
    edge = "#25395a" if night else "#41546b"
    p.rect(-PAD, 944, WIDTH, 40, dark)
    p.rect(-PAD, 946, WIDTH, 5, edge)
    for x in range(-180, 2100, 396):
        p.poly(
            dark,
            (x, 980),
            (x + 152, 980),
            (x + 120, 994),
            (x + 104, 1018),
            (x + 97, 1080),
            (x + 53, 1080),
            (x + 46, 1018),
            (x + 31, 994),
        )
        p.ln(edge, 5, (x + 133, 988), (x + 115, 996), (x + 99, 1017), (x + 92, 1080))
        for k in range(x, x + 396, 22):
            p.ln(edge, 2, (k, 931), (k, 945))
        p.ln(dark, 5, (x + 58, 944), (x + 58, 828), (x + 74, 809), (x + 100, 809))
        p.ln("#ffdc94" if lit else edge, 5, (x + 80, 811), (x + 100, 811))
    p.rect(-PAD, 930, WIDTH, 3, edge)
    return p.finish()


@lru_cache(None)
def train(night, lit):
    p = Plate()
    shell = "#394c68" if night else "#dfd9c9"
    window = ("#ffe2a3" if night else "#b6e4e0") if lit else "#16273b"
    for k in range(4):
        x = k * 278
        p.rect(x - 8, 903, 12, 34, "#12273c")
        p.rect(x + 30, 882, 149, 10, "#1e2d45")
        p.poly(
            shell,
            (x, 944),
            (x, 897),
            (x + 7, 890),
            (x + 246 if k == 3 else x + 266, 890),
            (x + 272, 917 if k == 3 else 897),
            (x + 272, 944),
        )
        p.rect(x, 920, 270, 7, "#168e93" if lit else "#102839")
        p.rect(x, 930, 269, 10, "#18273c")
        p.rect(x + 8, 897, 234, 20, "#1b3241")
        for i in range(9):
            p.rect(x + 12 + i * 25, 900, 20, 14, window)
        for i in [40, 183]:
            p.rect(x + i, 895, 24, 35, "#253c52")
            p.rect(x + i + 4, 900, 16, 14, window)
        if k == 3:
            p.poly("#132734", (x + 244, 896), (x + 251, 896), (x + 271, 916), (x + 244, 916))
        else:
            p.rect(x + 240, 897, 21, 20, "#1b3241")
            p.rect(x + 240, 900, 18, 14, window)
        if k == 3 and lit:
            p.rect(x + 259, 920, 13, 5, "#fff7cb")
    return p.finish().crop((PAD - 10, 880, PAD + 1112, 946))


def sweep(width, front):
    # De-energise whole blocks, then their reflections. No full-screen flash.
    blocks = (np.arange(width) // 96 + 0.5) * 96
    return Image.fromarray(
        np.uint8(np.clip((blocks - front + 26) / 52, 0, 1) * 255)[None, :]
    ).resize((width, H))


class City:
    def __init__(self, night):
        self.night = night
        self.sky = sky(night)
        self.clouds = wisps(night)
        self.blocks = [
            (buildings(i, night, True), buildings(i, night, False) if night else None)
            for i in range(3)
        ]
        self.bridge = (bridge(night, True), bridge(night, False) if night else None)
        self.font = ImageFont.truetype(str(MONO), 72 if night else 88)
        self.water = Image.new("RGB", (W, 241), "#0c2940" if night else "#5b7690")

    def frame(self, n, outage=False):
        night = self.night
        t = n / 30
        pan = t - (1.4 if night else 3.6)
        im = self.sky.copy()

        def paste(pair, rate, delay):
            on, off = pair
            shift = PAD + round(pan * rate)
            layer = on.crop((shift, 0, shift + W, H))
            if outage and t > delay:
                front = 2000 * (t - delay) / 1.07
                unlit = off.crop((shift, 0, shift + W, H))
                layer = Image.composite(layer, unlit, sweep(W, front))
            im.paste(layer, (0, 0), layer)

        im.paste(self.clouds, (-PAD + round(pan * 5), 0), self.clouds)
        for i, pair in enumerate(self.blocks):
            paste(pair, [2, 6, 12][i], [0.22, 0.34, 0.45][i])
        # Uneven river ripples mirror the actual illuminated buildings.
        ref = im.crop((0, 598, W, 839)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
        ref = Image.blend(ref, self.water, 0.50)
        rr = np.asarray(ref)
        y = np.arange(241)
        drift = (np.sin(y * 0.57 + t * 3) * 6 + np.sin(y * 1.76 - t * 2) * 4) * (1 + y / 130)
        ref = Image.fromarray(rr[y[:, None], (np.arange(W) + drift.astype(int)[:, None]) % W])
        im.paste(ref, (0, 839))
        d = ImageDraw.Draw(im)
        r = random.Random(47)
        for i in range(121):
            x, y = r.randrange(W), r.randrange(841, H)
            x += int(math.sin(2 * t + i) * 12)
            c = "#284660" if night else "#8294a0"
            if not night and abs(x - 940) < 134:
                c = "#ffc183"
            d.line((x, y, x + r.randint(11, 104), y), c, 2)
        if not night:
            for j, (xx, yy, size) in enumerate(
                [(0, 0, 16), (-59, -12, 14), (-97, 10, 11), (-140, -35, 9), (-155, -11, 11)]
            ):
                x = 870 + xx + 46 * t
                y = 458 + yy - 14 * t + math.sin(1.7 * t + j) * 4
                flap = math.sin(6 * t + j) * size * 0.38
                d.line(
                    [
                        (x - size, y - flap),
                        (x - size * 0.4, y - 4),
                        (x, y),
                        (x + size * 0.4, y - 4),
                        (x + size, y - flap),
                    ],
                    "#374357",
                    3,
                )
        # Train coasts after losing power. Exterior lighting goes off with the bridge.
        tx = round(
            (-1020 + 435 * t)
            if not night
            else (-380 + 308 * t if not outage else 370 + 303 * t - 20 * t * t)
        )
        car = train(night, not outage or t < 0.96)
        im.paste(car, (tx, 880), car)
        paste(self.bridge, 31, 0.46)
        if not outage:
            label = "FOUR WEEKS LATER" if night else "22.09.2030"
            start = 4 if night else 21
            step = 2 if night else 4
            i = min(len(label), max(0, (n - start) // step + 1))
            alpha = ease((90 - n) / 9 if night else (170 - n) / 17)
            if n >= start - 3 and alpha > 0:
                text = Image.new("RGBA", (850, 120))
                draw = ImageDraw.Draw(text)
                draw.text(
                    (0, 0), label[:i], font=self.font, fill=(248, 252, 248, round(255 * alpha))
                )
                if i < len(label) or (n - start - len(label) * step) % 30 < 16:
                    x = round(self.font.getlength(label[:i])) + 4
                    h = 78 if night else 92
                    draw.rectangle((x, h, x + 37, h + 6), (138, 255, 225, round(255 * alpha)))
                im.paste(text, (186, 247), text)
        if not night and n < 30:
            im = Image.blend(Image.new("RGB", im.size, "#020813"), im, ease(n / 30))
        return im
