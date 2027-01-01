"""Zerlegt Roans Tafelgesicht in Felder, die man einzeln wegwischen und neu malen kann.

Start: python gesicht_teile.py <Texturordner> <Zielordner>
Der Texturordner kommt aus projekte/Spiel/2027-01-01_roan-3d-modell/build/gesicht.py.
Ergebnis: striche_{farbe,normal}.png (drei Gesichter im Bogen) und felder.npz (Hoehen auf einem gemeinsamen Raster).
"""
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as nd

W, H = 0.46, 0.69
# Rechteck, in dem sich das Gesicht aendert (Meter auf der Tafel), und seine Felder
X0, X1, Y0, Y1 = -0.125, 0.125, 0.085, 0.402
AUGE, BRAUE, NASE = 0.232, 0.302, 0.180
BOGEN = ["strich", "runde_augen", "wisch"]  # Plaetze im Bilderbogen
PX = 1024 / W
RB, RH = 512, 648  # ein Gesicht im Bogen


def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def laden(tex, art, name):
    im = Image.open(f"{tex}/gesicht_{art}_{name}.png").convert("RGB").resize((1024, 1536), Image.LANCZOS)
    return np.asarray(im).astype(np.float32) / 255


def mit_glut(tex, art):
    return np.clip(laden(tex, art, "farbe") + 0.8 * laden(tex, art, "glut"), 0, 1)


def achsen(nx, ny):
    return np.meshgrid((np.arange(nx) + 0.5) / nx * W - W / 2, H - (np.arange(ny) + 0.5) / ny * H)


def maske(X, Y):
    """1 im Gesicht, faellt zum Rand des Rechtecks auf 0, damit keine Naht zu sehen ist."""
    r = 0.014
    return ss(X0, X0 + r, X) * ss(X1, X1 - r, X) * ss(Y0, Y0 + r * 0.6, Y) * ss(Y1, Y1 - r, Y)


def wischen(a, laenge, grad, quer):
    """Verschmiert ein Bild in Richtung des Aermels."""
    d = nd.rotate(a, grad, axes=(1, 0), reshape=False, order=1, mode="nearest")
    d = nd.gaussian_filter1d(nd.gaussian_filter1d(d, laenge, axis=1), quer, axis=0)
    return nd.rotate(d, -grad, axes=(1, 0), reshape=False, order=1, mode="nearest")


def main(tex, aus):
    os.makedirs(aus, exist_ok=True)
    X, Y = achsen(1024, 1536)
    m = maske(X, Y)[..., None]
    grund = mit_glut(tex, "laecheln")
    farbe, normal = {}, {}
    for art in ("strich", "runde_augen"):
        farbe[art] = grund * (1 - m) + mit_glut(tex, art) * m
        normal[art] = laden(tex, "laecheln", "normal") * (1 - m) + laden(tex, art, "normal") * m
    # Runde Augen: zu oft und zu hastig uebereinander gemalt
    rng = np.random.default_rng(4)
    kr = np.zeros((1536, 1024), np.float32)
    korn = nd.gaussian_filter(rng.standard_normal(kr.shape).astype(np.float32), 1.1)
    korn = korn / korn.std()
    for s in (-1, 1):
        for k in range(5):
            cx, cy = s * 0.0665 + rng.normal(0, 0.0035), 0.276 + rng.normal(0, 0.0035)
            rx, ry, dreh = 0.0445 + rng.uniform(-0.002, 0.007), 0.0445 + rng.uniform(-0.002, 0.006), rng.uniform(0, 3)
            dx, dy = X - cx, Y - cy
            u, v = np.cos(dreh) * dx + np.sin(dreh) * dy, -np.sin(dreh) * dx + np.cos(dreh) * dy
            ab = np.abs(np.hypot(u / rx, v / ry) - 1) * rx
            kr = np.maximum(kr, ss(0.0021, 0.0009, ab) * rng.uniform(0.7, 1))
    kr *= np.clip(0.75 + 0.45 * korn, 0, 1)
    farbe["runde_augen"] = farbe["runde_augen"] * (1 - kr[..., None] * m) + np.array([0.86, 0.85, 0.80]) * kr[..., None] * m
    # Gewischt: das Laecheln, mit dem Aermel verschmiert. Ein Rest schimmert durch.
    dunkel = np.minimum(grund, 0.62)
    stark = wischen(dunkel, 46, 24, 7)
    faser = wischen(rng.standard_normal((1536, 1024)).astype(np.float32), 60, 24, 1.3)
    faser = np.clip(0.5 + 0.36 * faser / faser.std(), 0, 1)[..., None]
    breit = wischen(rng.standard_normal((1536, 1024)).astype(np.float32), 110, 24, 13)
    breit = ss(-0.2, 1.3, breit / breit.std())[..., None]
    w = stark * 0.75 + grund * 0.08 + np.array([0.30, 0.31, 0.29]) * (0.22 + 0.95 * breit) * (0.45 + 0.75 * faser)
    farbe["wisch"] = np.clip(grund * (1 - m) + w * m, 0, 1)
    n0 = laden(tex, "laecheln", "normal")
    normal["wisch"] = n0 * (1 - m) + (np.array([0.5, 0.5, 1.0]) * 0.85 + n0 * 0.15) * m

    for name, quelle in (("farbe", farbe), ("normal", normal)):
        bogen = np.zeros((RH * 2, RB * 2, 3), np.float32) + (0.5, 0.5, 1.0) if name == "normal" else np.zeros((RH * 2, RB * 2, 3), np.float32)
        for i, art in enumerate(BOGEN):
            x, y = np.meshgrid(X0 + (np.arange(RB) + 0.5) / RB * (X1 - X0), Y1 - (np.arange(RH) + 0.5) / RH * (Y1 - Y0))
            ko = [(H - y) * PX - 0.5, (x + W / 2) * PX - 0.5]
            bild = np.stack([nd.map_coordinates(quelle[art][..., c], ko, order=1) for c in range(3)], -1)
            r, s = divmod(i, 2)
            bogen[r * RH : (r + 1) * RH, s * RB : (s + 1) * RB] = bild
        Image.fromarray((np.clip(bogen, 0, 1) * 255 + 0.5).astype(np.uint8)).save(f"{aus}/striche_{name}.png")
    Image.fromarray((grund * 255 + 0.5).astype(np.uint8)).save(f"{aus}/grund_farbe.png")
    Image.fromarray((n0 * 255 + 0.5).astype(np.uint8)).save(f"{aus}/grund_normal.png")
    Image.fromarray((mit_glut(tex, "jagd") * 255 + 0.5).astype(np.uint8)).save(f"{aus}/jagd_farbe.png")
    Image.fromarray((laden(tex, "jagd", "normal") * 255 + 0.5).astype(np.uint8)).save(f"{aus}/jagd_normal.png")

    # Hoehen
    h = {a: np.load(f"{tex}/gesicht_{a}_hoehe.npy") for a in ("laecheln", "strich", "runde_augen", "jagd")}
    ny, nx = h["laecheln"].shape
    X, Y = achsen(nx, ny)
    m = maske(X, Y)
    for art in ("strich", "runde_augen"):
        h[art] = h["laecheln"] * (1 - m) + h[art] * m
    glatt = nd.gaussian_filter(h["laecheln"], 0.013 / W * nx)
    h["wisch"] = h["laecheln"] * (1 - m) + (glatt * 0.9 + h["laecheln"] * 0.1) * m
    glut = {a: np.asarray(Image.open(f"{tex}/gesicht_{a}_glut.png").convert("RGB").resize((nx * 2, ny * 2), Image.LANCZOS)).max(-1) / 255.0 for a in ("laecheln", "strich", "runde_augen", "jagd")}
    np.savez_compressed(f"{aus}/felder.npz", **{f"h_{k}": v.astype(np.float32) for k, v in h.items()}, **{f"g_{k}": v.astype(np.float32) for k, v in glut.items()})


if __name__ == "__main__":
    main(*sys.argv[1:3])
