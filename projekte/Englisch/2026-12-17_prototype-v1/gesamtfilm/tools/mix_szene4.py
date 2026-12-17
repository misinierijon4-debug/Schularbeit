#!/usr/bin/env python3
"""Szene 4 (The Reversal): tiefer Drone laut Drehbuch.

Drehbuch: "a low bass drone under the whole scene", Stopp bei 4.29 ("the drone stops. Dead
silence."), bei 4.46 läuft ein elektrisches Jaulen aus, die Schlusskarte bleibt still.
Ergebnis: gesamtfilm/build/szene4-drone.wav (gemischt wird in tonmischung.py)
"""
import json

import numpy as np

from audio import G, ROOT, SR, db, drone, envelope, load, loudness, place, s, write_wav

cues = json.loads((ROOT / "video-szene4/src/s4-cues.json").read_text())
t = lambda shot: cues["starts"][shot - 1] / cues["fps"]

base = load(ROOT / "video-szene4/out/Prototype-V1-Szene-4.mp4")
N = len(base)
L0 = loudness(base)

d1 = drone(t(29) - t(2) + 0.5, seed=7, root=49.0, bright=240.0)
d2 = drone(t(47) - t(31) + 0.5, seed=11, root=49.0, bright=300.0)
g1, g2 = L0 - 19 - loudness(d1), L0 - 19 - loudness(d2)

bus = np.zeros_like(base)
place(bus, d1, t(2))
place(bus, d2, t(31))

# Auslaufen bei 4.46: Tonhöhe sinkt auf ein Drittel, dabei leiser (wie ein Netzteil, das ausgeht)
a, b = s(t(46)), s(t(46) + 2.6)
seg = bus[a:b].copy()
speed = np.linspace(1.0, 0.3, len(seg))
idx = np.clip(np.cumsum(speed), 0, len(seg) - 1).astype(int)
bus[a:b] = seg[idx] * np.linspace(1, 0, len(seg))[:, None] ** 1.5
bus[b:] = 0

bus *= envelope(N, [
    (0, None), (t(2), None), (t(2) + 5, g1 - 2), (t(23), g1), (t(27), g1 + 3),
    (t(29) - 0.01, g1 + 3), (t(29), None),                  # harter Stopp: tote Stille
    (t(31), None), (t(31) + 7, g2 - 3), (t(43), g2), (t(45), g2 + 3),
    (t(46) + 2.6, g2 + 3), (t(46) + 2.61, None), (N / SR, None),
])

mix = base + bus
write_wav(G / "build/szene4-drone.wav", bus)
print(json.dumps({"base_lufs": round(L0, 2), "mix_lufs": round(loudness(mix), 2),
                  "peak_dbfs": round(float(20 * np.log10(np.abs(mix).max())), 2),
                  "drone_stop": round(t(29), 3), "drone_return": round(t(31), 3),
                  "power_down": round(t(46), 3), "seconds": round(N / SR, 3)}, indent=1))
