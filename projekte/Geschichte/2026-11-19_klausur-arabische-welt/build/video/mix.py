# Baut Tonspur (Sprache + Soundeffekte + Musikteppich), Bildliste und Kapitelmarken.
import json, subprocess, wave, sys
import numpy as np
from drehbuch import SCENES
V = sys.argv[1]; SR = 44100
rng = np.random.default_rng(7)

def load(f):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", f, "-f", "f32le", "-ac", "1", "-ar", str(SR), "-"], capture_output=True).stdout
    return np.frombuffer(raw, np.float32).copy()

def onepole(x, a):  # zeitvariabler Tiefpass, a = Array oder Zahl
    y = np.zeros_like(x); s = 0.0; a = np.broadcast_to(a, x.shape)
    for i in range(len(x)): s += a[i] * (x[i] - s); y[i] = s
    return y

def t(d): return np.arange(int(d * SR)) / SR
# --- Soundeffekte (synthetisch erzeugt)
tt = t(2.6); f = 58 * np.exp(-tt * 1.3) + 34
boom = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-tt * 1.9)
boom += onepole(rng.standard_normal(len(tt)), 0.08) * np.exp(-tt * 18) * 0.9
boom += np.sin(2 * np.pi * 110 * tt) * np.exp(-tt * 6) * 0.25
boom *= 0.85 / np.abs(boom).max()
tt = t(1.0); env = np.sin(np.pi * tt / 1.0) ** 2
cut = 0.01 + 0.25 * np.sin(np.pi * np.clip(tt / 0.75, 0, 1)) ** 2
whoosh = onepole(rng.standard_normal(len(tt)), cut) * env
whoosh *= 0.45 / np.abs(whoosh).max()
tt = t(0.16); tick = (np.sin(2 * np.pi * 1760 * tt) + 0.5 * np.sin(2 * np.pi * 2640 * tt)) * np.exp(-tt * 55)
tick[:40] += rng.standard_normal(40) * 0.3; tick *= 0.22 / np.abs(tick).max()
tt = t(2.2); ding = sum(a * np.sin(2 * np.pi * 1046.5 * r * tt) * np.exp(-tt / d)
                     for r, a, d in [(1, 1, .9), (2, .45, .55), (2.76, .3, .4), (5.4, .12, .2)])
ding *= np.minimum(1, tt / 0.004); ding *= 0.3 / np.abs(ding).max()
SFX = {"boom": boom, "whoosh": whoosh, "tick": tick, "ding": ding}
LEAD = {"boom": 0.75, "whoosh": 0.35}

# --- Zeitplan
segs = []; cur = 0.0; chapters = []
for i, s in enumerate(SCENES):
    if s["layout"] in ("big", "title") or s["chapter"].startswith(("Schnellrunde", "Zusammenfassung", "Für die Klausur", "Überblick")):
        if not chapters or chapters[-1][1] != s["chapter"].split(" · ")[0]:
            chapters.append((cur, s["chapter"].split(" · ")[0] if s["layout"] != "big" else s["chapter"].replace(" · ", ": ")))
    for j, st in enumerate(s["steps"]):
        sp = load(f"{V}/audio/s{i:02d}_{j:02d}.mp3")
        lead = LEAD.get(st.get("sfx"), 0.3)
        tail = 0.5 + (0.6 if j == len(s["steps"]) - 1 else 0)
        dur = lead + len(sp) / SR + tail
        segs.append((i, j, cur, lead, sp, st.get("sfx"), dur)); cur += dur
T = cur + 3.0; N = int(T * SR); print("Gesamtdauer", round(T / 60, 2), "min")

voice = np.zeros(N, np.float32); fx = np.zeros(N, np.float32)
for i, j, start, lead, sp, sfx, dur in segs:
    a = int((start + lead) * SR); voice[a:a + len(sp)] += sp
    if sfx: b = int(start * SR); x = SFX[sfx]; fx[b:b + len(x)] += x[:N - b]

# --- Musikteppich: ruhige Akkordfolge Am - F - C - G als 32-s-Schleife
L = 32 * SR; loop = np.zeros(L); tl = np.arange(L) / SR
chords = [[110, 130.81, 164.81, 220], [87.31, 110, 130.81, 174.61], [130.81, 164.81, 196, 261.63], [98, 123.47, 146.83, 196]]
for k, ch in enumerate(chords):
    c0 = k * 8.0; w = ((tl - c0 + 1.5) % 32) ; env = np.where(w < 11, np.sin(np.pi * w / 11) ** 2, 0)
    for fr in ch:
        for det in (-0.6, 0, 0.7):
            ph = 2 * np.pi * (fr + det) * tl
            loop += env * (np.sin(ph) + 0.18 * np.sin(2 * ph) + 0.06 * np.sin(3 * ph))
loop = onepole(loop.astype(np.float64), 0.12)
loop /= np.abs(loop).max()
music = np.tile(loop, N // L + 1)[:N].astype(np.float32)
# Lautstärke: leise unter der Sprache, lauter am Anfang und Ende
gain = np.full(N, 0.055, np.float32)
tN = np.arange(N) / SR
gain = np.where(tN < 2.5, 0.16, gain); end = segs[-1][2] + segs[-1][6]
gain = np.where(tN > end - 0.5, 0.14, gain)
gain = onepole(gain.astype(np.float64), 0.0002).astype(np.float32)
fade = np.minimum(1, np.minimum(tN / 1.5, (T - tN) / 2.5)).astype(np.float32)
mix = voice + 0.8 * fx + music * gain * fade
mix /= max(1.0, np.abs(mix).max() / 0.95)
with wave.open(f"{V}/mix.wav", "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((mix * 32767).astype(np.int16).tobytes())

# --- Bildliste für ffmpeg (concat demuxer)
frames = json.load(open(f"{V}/frames/frames.json")); FD = 0.04
by = {}
for fr in frames: by.setdefault((fr["i"], fr["j"]), []).append(fr)
lines = []; total = 0
for i, j, start, lead, sp, sfx, dur in segs:
    fl = by[(i, j)]; anim = [x for x in fl if not x["hold"]]
    for x in anim: lines += [f"file '{x['f']}'", f"duration {FD}"]
    hold = dur - FD * len(anim); lines += [f"file '{fl[-1]['f']}'", f"duration {hold:.3f}"]
lines += [f"file '{frames[-1]['f']}'", "duration 3.0", f"file '{frames[-1]['f']}'"]
open(f"{V}/frames.txt", "w").write("\n".join(lines) + "\n")
# --- Kapitelmarken
md = [";FFMETADATA1", "title=Die arabische Welt seit 1945 – Lernvideo"]
for k, (st, name) in enumerate(chapters):
    en = chapters[k + 1][0] if k + 1 < len(chapters) else T
    md += ["[CHAPTER]", "TIMEBASE=1/1000", f"START={int(st*1000)}", f"END={int(en*1000)}", f"title={name}"]
open(f"{V}/chapters.txt", "w").write("\n".join(md) + "\n")
print("\n".join(f"{int(s//60):02d}:{int(s%60):02d} {n}" for s, n in chapters))
