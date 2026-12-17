#!/usr/bin/env python3
"""Szene 3 (The Lesson): Klavier, Park-Atmo, Geräusche und Summen unter dem Dialog.

Die Dialogspur aus Prototype-V1-Szene-3.mp4 dient nur als Pegelbezug; die Stimmen selbst
bearbeitet und mischt tonmischung.py. Zeiten in Sekunden ab Szenenbeginn (30 fps,
Schnittliste video-szene3/src/cues.json).
Ergebnis: gesamtfilm/build/szene3-musik.wav, szene3-atmo.wav, szene3-fx.wav
"""
import json

import numpy as np

from audio import G, ROOT, SR, cut, db, drone, envelope, filt, load, loudness, pan, place, s, write_wav

FPS = 30
shots = {c["s"]: c["start"] / FPS for c in json.loads((ROOT / "video-szene3/src/cues.json").read_text())}

dialog = load(ROOT / "Prototype-V1-Szene-3.mp4")
N = len(dialog)
DIALOG_LUFS = loudness(dialog)

def peak_norm(x, peak_db):
    return x / (np.abs(x).max() + 1e-9) * db(peak_db)

# ---------------------------------------------------------------- Zeitpunkte
T_SCRATCH = 113.95          # Kratzer-Spitze: direkt nach "Felix? Never." (Ende ~113,7 s)
T_WHIP = shots[17]           # 114,13 s Reißschwenk, Felix kommt
T_RUSH = shots[20] + 8 / FPS # Felix rennt los (3.20, Bild 8)
T_BAG = shots[20] + 17 / FPS # Tasche landet (3.20, Bild 17)
T_SHOVE = 132.15             # Hand trifft V-1 (Bildprüfung)
T_LAND = 132.36              # Schnitt bei 132,333 s: V-1 liegt im Gras
T_PHONE = shots[26] + 51 / FPS - 0.05  # Handy fällt ins Gras (3.26)
T_CHEST = 167.68             # Handy prallt gegen Felix' Brust (3.29, Bildprüfung)
T_HUM = shots[25]            # 149,8 s: Stille, tiefes Summen setzt ein
END = N / SR

# ---------------------------------------------------------------- Klavier
# Satie, Gymnopédie Nr. 1, Robin Alciatore (Musopen, gemeinfrei)
piano = load(G / "musik/gymnopedie1_alciatore.ogg")
P_START = 1.0
piano_bus = np.zeros_like(dialog)
place(piano_bus, piano, P_START)
p0 = loudness(piano) # Lautheit der ganzen Aufnahme
lvl = lambda target: target - p0  # Verstärkung, damit das Klavier etwa "target" LUFS hat
under = lvl(DIALOG_LUFS - 15)     # leise unter dem Dialog
swell = lvl(DIALOG_LUFS - 3.0)    # Lesemontage: Musik trägt allein (Spitzen bleiben ~4 LU über Dialog)
after = lvl(DIALOG_LUFS - 17)     # "The piano continues, quieter"
m_in, m_out = shots[4], shots[9]  # Montage 3.05–3.08 (vorher 3.04 ohne Dialog)
piano_bus *= envelope(N, [
    (0, None), (P_START, None), (P_START + 4, under),
    (m_in - 0.5, under), (shots[5] + 0.5, swell),
    (m_out - 0.6, swell), (m_out + 0.4, after),
    (T_SCRATCH - 0.12, after), (T_SCRATCH - 0.02, None), (END, None),
])
# kurz vor dem Kratzer bremst das Klavier ab (Tonhöhe fällt) – ein "Plattenstopp"
stop_len = 0.18
seg = piano_bus[s(T_SCRATCH - 0.12 - stop_len):s(T_SCRATCH - 0.12)].copy()
idx = np.cumsum(np.linspace(1.0, 0.35, len(seg)))
idx = np.clip(idx, 0, len(seg) - 1).astype(int)
piano_bus[s(T_SCRATCH - 0.12 - stop_len):s(T_SCRATCH - 0.12)] = seg[idx] * np.linspace(1, 0.4, len(seg))[:, None]

# ---------------------------------------------------------------- Park-Atmo
birds_src = load(G / "geraeusche/park_birds_mafon2_274175.mp3")
birds_src = filt(birds_src, "highpass", 180)
loop = np.zeros_like(dialog)
L, X = len(birds_src), s(3.0)
pos = 0
while pos < N:
    seg = birds_src.copy()
    seg[:X] *= np.linspace(0, 1, X)[:, None] if pos else 1
    seg[-X:] *= np.linspace(1, 0, X)[:, None]
    place(loop, seg, pos / SR)
    pos += L - X
b0 = loudness(birds_src)
blvl = lambda target: target - b0
loop *= envelope(N, [
    (0, blvl(DIALOG_LUFS - 14)), (shots[1] + 3.6, blvl(DIALOG_LUFS - 22)),
    (m_in, blvl(DIALOG_LUFS - 22)), (shots[5], blvl(DIALOG_LUFS - 28)),
    (m_out, blvl(DIALOG_LUFS - 28)), (m_out + 1.5, blvl(DIALOG_LUFS - 23)),
    (T_HUM - 0.2, blvl(DIALOG_LUFS - 24)), (T_HUM + 1.2, None), (END, None),
])

# ---------------------------------------------------------------- Geräusche
fx = np.zeros_like(dialog)
scratch = load(G / "geraeusche/record_scratch_musicvision31_431777.mp3")
scratch = cut(scratch, 0.50, 1.40, 0.03, 0.12)          # Spitze bei 0,24 s im Ausschnitt
place(fx, peak_norm(scratch, -11), T_SCRATCH - 0.24)  # ~4 LU über dem Dialog: Schreck, kein Schmerz

steps = load(G / "geraeusche/footsteps_grass_jojo_673305.mp3")
walk_in = cut(steps, 0.0, 1.55, 0.005, 0.1)              # vier Schritte, ~0,39 s Abstand
place(fx, pan(peak_norm(walk_in, -24), 0.55), T_WHIP + 0.02)
rush = cut(steps, 0.36, 2.2, 0.005, 0.1)                 # schnelleres Anrennen in 3.20
place(fx, pan(peak_norm(rush, -21), 0.35), T_RUSH)

bag = load(G / "geraeusche/bag_drop_davebassguy_262916.mp3")
bag = cut(bag, 10.10, 10.75, 0.004, 0.15)                # Aufprall bei ~0,08 s
place(fx, pan(peak_norm(filt(bag, "lowpass", 5000), -17), 0.5), T_BAG - 0.08)

body = load(ROOT / "video-szene2/public/foley-v5/body1.mp3")   # ElevenLabs-Foley aus Szene 2
grass_body = filt(filt(body, "lowpass", 1800), "highpass", 50)
on = int(np.argmax(np.abs(grass_body).max(1) > 0.3 * np.abs(grass_body).max()))
place(fx, peak_norm(grass_body[max(0, on - s(0.01)):], -9), T_LAND - 0.01)
shove = filt(body[on:on + s(0.12)], "lowpass", 2500) * np.linspace(1, 0, s(0.12))[:, None]
place(fx, pan(peak_norm(shove, -20), -0.2), T_SHOVE)

phone = load(ROOT / "video-szene2/public/foley-v5/phone0.mp3")
phone_grass = filt(phone, "lowpass", 1400)
on = int(np.argmax(np.abs(phone_grass).max(1) > 0.3 * np.abs(phone_grass).max()))
place(fx, peak_norm(phone_grass[max(0, on - s(0.01)):on + s(0.35)], -19), T_PHONE)
chest = filt(phone[on:on + s(0.18)], "lowpass", 900) * np.linspace(1, 0, s(0.18))[:, None]
place(fx, pan(peak_norm(chest, -21), 0.25), T_CHEST)

# ---------------------------------------------------------------- Summen ab 3.25
hum = drone(END - T_HUM + 0.1, seed=3, root=55.0, bright=220.0)
hum_bus = np.zeros_like(dialog)
place(hum_bus, hum, T_HUM)
h0 = loudness(hum)
hum_bus *= envelope(N, [
    (0, None), (T_HUM, None), (T_HUM + 4, DIALOG_LUFS - 21 - h0),
    (END - 0.05, DIALOG_LUFS - 18 - h0), (END, None),
])

write_wav(G / "build/szene3-musik.wav", piano_bus)
write_wav(G / "build/szene3-atmo.wav", loop + hum_bus)
write_wav(G / "build/szene3-fx.wav", fx)
mix = dialog + piano_bus + loop + fx + hum_bus
print(json.dumps({
    "dialog_lufs": round(DIALOG_LUFS, 2), "mix_lufs_original_dialog": round(loudness(mix), 2),
    "seconds": round(N / SR, 3),
    "events": {"scratch": T_SCRATCH, "whip": round(T_WHIP, 3), "bag": round(T_BAG, 3),
               "shove": T_SHOVE, "land": T_LAND, "phone": round(T_PHONE, 3),
               "chest": T_CHEST, "hum": round(T_HUM, 3)},
}, indent=1))
