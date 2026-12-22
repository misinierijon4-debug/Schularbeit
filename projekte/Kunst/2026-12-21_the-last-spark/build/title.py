"""Titel und Abspannzeilen als durchsichtiges Bild (assets/titel.png, 1920 x 1080). Schrift: Inter Display (SIL Open Font License).
Der Querstrich im A von SPARK ist durch einen Funken ersetzt."""
import sys, os, glob, subprocess, math; import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont
def font(style):
    o = subprocess.run(["fc-match", "-f", "%{file}|%{index}|%{variable}", f"Inter Display:style={style}"], capture_output=True, text=True).stdout.split("|"); return o[0], int(o[1]) & 0xffff
q = 2; W, H = 1920 * q, 1080 * q; im = Image.new("L", (W, H), 0); d = ImageDraw.Draw(im); x0, y0 = 140 * q, 118 * q
def line(txt, x, y, size, track, style="Light"):
    p, i = font(style); f = ImageFont.truetype(p, int(size * q), index=i); pos = []
    for ch in txt: d.text((x, y), ch, font=f, fill=255); w = f.getlength(ch); pos.append((x, w)); x += w + track * size * q
    return pos, f
P1, f1 = line("THE LAST", x0, y0, 40, .62); P, f = line("SPΛRK", x0 - 4 * q, y0 + 62 * q, 118, .20)
ax = P[2][0] + P[2][1] / 2; b = f.getbbox("Λ"); ay = y0 + 62 * q + b[1] + (b[3] - b[1]) * .70
for k, t in enumerate(("Geometrie, Physik, Animation, Licht, Wolken und Ton: aus eigenem Programmcode erzeugt", "Gerendert mit Blender Cycles  ·  Oberflächenfotos: Poly Haven (CC0)  ·  Schrift: Inter (OFL)")): line(t, x0, (972 + 31 * k) * q, 18, .035, "Medium")
a = np.asarray(im, np.float32) / 255; Y, X = np.mgrid[0:H, 0:W]; r = np.hypot(X - ax, Y - ay) / q; spark = np.clip(6.4 - r, 0, 1); glow = np.exp(-(r / 15) ** 1.1) * .55
rgb = np.ones((H, W, 3), np.float32) * (1.0, .965, .90); al = np.maximum(a, np.maximum(spark, glow * (1 - a))); m = np.clip(np.maximum(spark, glow) * 1.5, 0, 1)[..., None]; hot = np.clip(spark, 0, 1)[..., None]; rgb = rgb * (1 - m) + np.array((1.0, .66, .20)) * m; rgb = rgb * (1 - hot) + np.array((1.0, .93, .72)) * hot
dk = (Y > 940 * q)[..., None]; rgb = np.where(dk, np.array((.09, .06, .16), np.float32), rgb)
# heller Dunst hinter den Nachweisen: lesbar auf Wolke und Wolkenschatten
t = np.where(dk[..., 0], a, 0).astype(np.float32); h = np.clip(cv2.GaussianBlur(cv2.dilate(t, np.ones((9 * q, 9 * q))), (0, 0), 11 * q) * 1.1, 0, 1) * .62; am = t + h * (1 - t); w = (t / np.maximum(am, 1e-5))[..., None]
rgb = np.where(dk, rgb * w + np.array((.93, .86, .84)) * (1 - w), rgb); al = np.where(dk[..., 0], am, al)
o = cv2.resize(np.dstack([rgb[..., ::-1], al]).astype(np.float32), (1920, 1080), interpolation=cv2.INTER_AREA); cv2.imwrite(os.path.join(os.path.dirname(os.path.abspath(__file__)), "assets", "titel.png"), (np.clip(o, 0, 1) * 255 + .5).astype(np.uint8), [16, 9])
