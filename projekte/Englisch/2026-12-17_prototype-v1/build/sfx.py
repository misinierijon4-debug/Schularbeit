"""Selbst erzeugte Soundeffekte für die Testszene (keine fremden Dateien, keine Lizenzfragen).

Alle Klänge entstehen hier rechnerisch mit numpy (Sinus, Rauschen, Hüllkurven) und landen als
WAV (48 kHz, mono) in video/public/sfx/. Im Abspann steht deshalb: „Soundeffekte: selbst
erzeugt“.

Aufruf:  python3 build/sfx.py
"""

from __future__ import annotations

import wave
from pathlib import Path

import numpy as np

RATE = 48000
ZIEL = Path(__file__).resolve().parent.parent / "video" / "public" / "sfx"
rng = np.random.default_rng(7)


def t(sek: float) -> np.ndarray:
    return np.arange(int(sek * RATE)) / RATE


def tiefpass(x: np.ndarray, hz: float) -> np.ndarray:
    a = np.exp(-2 * np.pi * hz / RATE)
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc = (1 - a) * v + a * acc
        y[i] = acc
    return y


def hochpass(x: np.ndarray, hz: float) -> np.ndarray:
    return x - tiefpass(x, hz)


def normal(x: np.ndarray, spitze_db: float) -> np.ndarray:
    return x / (np.max(np.abs(x)) or 1) * 10 ** (spitze_db / 20)


def blende(x: np.ndarray, rein: float = 0.005, raus: float = 0.02) -> np.ndarray:
    n_rein, n_raus = int(rein * RATE), int(raus * RATE)
    h = np.ones_like(x)
    if n_rein:
        h[:n_rein] = np.linspace(0, 1, n_rein)
    if n_raus:
        h[-n_raus:] *= np.linspace(1, 0, n_raus)
    return x * h


def speichern(name: str, x: np.ndarray) -> None:
    ZIEL.mkdir(parents=True, exist_ok=True)
    daten = (np.clip(x, -1, 1) * 32767).astype(np.int16)
    with wave.open(str(ZIEL / f"{name}.wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(daten.tobytes())
    print(f"{name:16} {len(x) / RATE:5.2f} s")


def klick(laenge=0.035, hell=3500.0, tief=0.35) -> np.ndarray:
    """Eine Taste: kurzes helles Rauschen plus ein leiser, tiefer „Tock“."""
    z = t(laenge)
    rauschen = hochpass(rng.standard_normal(len(z)), hell) * np.exp(-z * 260)
    tock = np.sin(2 * np.pi * 180 * z) * np.exp(-z * 120) * tief
    return rauschen + tock


def raum_brummen() -> np.ndarray:
    """Leises Netzbrummen mit Lüfterrauschen, 40 s (länger als die Testszene)."""
    z = t(40)
    brumm = (
        0.5 * np.sin(2 * np.pi * 50 * z)
        + 0.3 * np.sin(2 * np.pi * 100 * z)
        + 0.12 * np.sin(2 * np.pi * 150 * z)
    )
    luefter = tiefpass(rng.standard_normal(len(z)), 500) * 6
    schwank = 1 + 0.08 * np.sin(2 * np.pi * 0.13 * z)
    return blende(normal((brumm + luefter) * schwank, -24), 0.3, 0.3)


def tippen() -> np.ndarray:
    """Schnelles Tippen auf einer Laptoptastatur, 8 s."""
    x = np.zeros(int(8 * RATE))
    pos = 0.05
    while pos < 7.8:
        k = klick(hell=rng.uniform(2800, 4500), tief=rng.uniform(0.2, 0.5))
        k *= rng.uniform(0.45, 1.0)
        i = int(pos * RATE)
        x[i : i + len(k)] += k[: len(x) - i]
        pos += rng.uniform(0.055, 0.15) + (0.3 if rng.random() < 0.06 else 0)
    return normal(x, -14)


def taste() -> np.ndarray:
    """Kräftiger Druck auf die Eingabetaste."""
    z = t(0.16)
    k = klick(0.16, 2500, 0.9)
    k += np.sin(2 * np.pi * 95 * z) * np.exp(-z * 45) * 0.6
    return blende(normal(k, -6), 0.0005, 0.03)


def led_tick() -> np.ndarray:
    z = t(0.03)
    return blende(normal(np.sin(2 * np.pi * 3100 * z) * np.exp(-z * 220), -20), 0.0005, 0.008)


def zeichen_tick() -> np.ndarray:
    """Ein Zeichen erscheint auf dem Bildschirm: kurzer, trockener Elektronik-Tick."""
    z = t(0.025)
    ton = np.sign(np.sin(2 * np.pi * 1900 * z)) * np.exp(-z * 300)
    return blende(normal(tiefpass(ton, 6000), -16), 0.0005, 0.006)


def boot_chime() -> np.ndarray:
    """Heller, elektronischer Startklang: drei aufsteigende Töne und ein Schlussakkord (FM-Glocke)."""
    x = np.zeros(int(2.4 * RATE))

    def glocke(freq: float, start: float, laenge: float, lautst: float) -> None:
        z = t(laenge)
        modulator = np.sin(2 * np.pi * freq * 2.0 * z) * 1.6 * np.exp(-z * 6)
        ton = np.sin(2 * np.pi * freq * z + modulator) * np.exp(-z * 3.2) * lautst
        ton = blende(ton, 0.002, 0.05)
        i = int(start * RATE)
        x[i : i + len(ton)] += ton[: len(x) - i]

    for n, f in enumerate([1046.5, 1318.5, 1568.0]):
        glocke(f, n * 0.085, 0.5, 0.55)
    for f in [2093.0, 1568.0, 1046.5, 523.25]:
        glocke(f, 0.27, 2.1, 0.45)
    return normal(x, -5)


def glitch() -> np.ndarray:
    """Digitales Knistern: gestottertes, grob abgetastetes Rauschen mit Brummton, 0,35 s."""
    z = t(0.35)
    halten = np.repeat(rng.standard_normal(len(z) // 40 + 1), 40)[: len(z)]
    summ = np.sign(np.sin(2 * np.pi * 820 * z)) * 0.5
    stotter = (np.sin(2 * np.pi * 23 * z) > -0.2).astype(float)
    x = (halten + summ) * stotter * np.exp(-z * 5)
    return blende(normal(x, -12), 0.001, 0.03)


def summen() -> np.ndarray:
    """Weiches Summen, das langsam einsetzt (V-1s System fährt hoch), 5 s."""
    z = t(5)
    vib = 1 + 0.004 * np.sin(2 * np.pi * 4.5 * z)
    x = sum(
        a * np.sin(2 * np.pi * f * vib * z)
        for f, a in [(110, 0.6), (220, 0.3), (330, 0.18), (440, 0.08)]
    )
    huelle = np.clip(z / 2.2, 0, 1) ** 2 * np.clip((5 - z) / 1.2, 0, 1)
    return normal(x * huelle, -16)


def servo() -> np.ndarray:
    """Kurzes Ruck-Geräusch beim Aufwachen: Motor fährt schnell hoch, 0,22 s."""
    z = t(0.22)
    freq = 300 + 1700 * (z / 0.22) ** 0.6
    phase = 2 * np.pi * np.cumsum(freq) / RATE
    x = np.sign(np.sin(phase)) * 0.4 + np.sin(phase * 2) * 0.3
    x = tiefpass(x, 4000) * np.exp(-z * 6)
    return blende(normal(x, -18), 0.003, 0.04)


def bump() -> np.ndarray:
    """Weicher, dumpfer Aufprall (Körper auf Boden), 0,45 s."""
    z = t(0.45)
    freq = 45 + 75 * np.exp(-z * 25)
    phase = 2 * np.pi * np.cumsum(freq) / RATE
    x = np.sin(phase) * np.exp(-z * 11)
    x += tiefpass(rng.standard_normal(len(z)), 300) * np.exp(-z * 30) * 4
    return blende(normal(x, -4), 0.001, 0.05)


def main() -> None:
    for name, fn in [
        ("raum_brummen", raum_brummen),
        ("tippen", tippen),
        ("taste", taste),
        ("led_tick", led_tick),
        ("zeichen_tick", zeichen_tick),
        ("boot_chime", boot_chime),
        ("glitch", glitch),
        ("summen", summen),
        ("servo", servo),
        ("bump", bump),
    ]:
        speichern(name, fn())


if __name__ == "__main__":
    main()
