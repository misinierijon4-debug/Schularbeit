#!/usr/bin/env python3
"""Setzt den ganzen Film "Prototype V-1" zusammen.

Reihenfolge: Szene 1 (R2) → Szene 2 (V5) → kurze Schwarzblende → Szene 3 (mit Musik/Geräuschen)
→ Szene 4 (v2 mit Drone) → 1 s Schwarz → Abspann.

Bild: alle Teile einheitlich 1920×1080, 30 fps (Drehbuch), H.264 yuv420p BT.709, gleiche
Encoder-Einstellungen, danach verlustfrei aneinandergehängt (concat, -c copy).
Ton: jede Szene auf ca. -18 LUFS angeglichen (feste Verstärkung, keine Kompression), exakt auf
die Bildlänge jedes Teils geschnitten, damit nichts verrutscht; AAC 48 kHz Stereo 192 kbit/s.

Voraussetzungen: python3 tools/mix_szene3.py, tools/mix_szene4.py, tools/abspann.py,
video-szene1-revision/tools/assemble_media.py, video-szene4/tools/assemble_original.py.
"""
import json
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

import numpy as np

from audio import G, ROOT, SR, db, drone, envelope, load, loudness, s, write_wav

FPS = 30
TARGET = -18.0
B = G / "build"
B.mkdir(exist_ok=True)
OUT = G / "Prototype-V1-Gesamtfilm.mp4"
X264 = ["-c:v", "libx264", "-preset", "slow", "-crf", "17", "-profile:v", "high", "-level", "4.1",
        "-pix_fmt", "yuv420p", "-g", "60", "-bf", "2",
        "-color_range", "tv", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709"]
BT709 = "scale=in_range=tv:out_range=tv,setparams=range=tv:colorspace=bt709:color_primaries=bt709:color_trc=bt709"

# name, Bildquelle (None = Schwarz), Tonquelle, Dauer (nur für Schwarz), Bild-Einblendung in s
PARTS = [
    ("s1", ROOT / "video-szene1-revision/Export/Prototype-V1-Szene-1-Ueberarbeitet-R2.mp4",
     ROOT / "video-szene1-revision/Export/Prototype-V1-Szene-1-Ueberarbeitet-R2.mp4", None, 0.4),
    ("s2", ROOT / "Prototype-V1-Szene-2-V5.mp4", ROOT / "Prototype-V1-Szene-2-V5.mp4", None, 0),
    ("pause", None, None, 0.5, 0),
    ("s3", ROOT / "Prototype-V1-Szene-3.mp4", B / "szene3-mix.wav", None, 0.6),
    ("s4", ROOT / "video-szene4/out/Prototype-V1-Szene-4.mp4", B / "szene4-mix.wav", None, 0),
    ("schwarz", None, None, 1.0, 0),
    ("abspann", B / "abspann.mp4", None, None, 0),
]


def run(cmd):
    subprocess.run(cmd, check=True)


def frames(path):
    r = subprocess.run(["ffprobe", "-v", "error", "-count_packets", "-select_streams", "v:0",
                        "-show_entries", "stream=nb_read_packets", "-of", "csv=p=0", str(path)],
                       capture_output=True, text=True, check=True)
    return int(r.stdout.strip())


def encode(part):
    name, src, _, dur, fade = part
    dst = B / f"teil-{name}.mp4"
    if src is None:
        cmd = ["ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", f"color=c=black:s=1920x1080:r={FPS}:d={dur}",
               "-vf", f"format=yuv420p,{BT709}"]
    else:
        vf = f"fps={FPS},format=yuv420p,{BT709}"
        if fade:
            vf += f",fade=t=in:st=0:d={fade}"
        cmd = ["ffmpeg", "-v", "error", "-y", "-i", str(src), "-an", "-vf", vf]
    run(cmd + X264 + ["-an", str(dst)])
    return name, dst


for need in [B / "szene3-mix.wav", B / "szene4-mix.wav", B / "abspann.mp4", PARTS[0][1], PARTS[4][1]]:
    if not need.exists():
        sys.exit(f"Fehlt: {need} (siehe Docstring)")

with ThreadPoolExecutor(2) as ex:
    videos = dict(ex.map(encode, PARTS))

# ------------------------------------------------------------------ Ton
report = []
chunks = []
start = 0.0
for name, _, audio_src, _, fade in PARTS:
    n_frames = frames(videos[name])
    n = s(n_frames / FPS)
    if audio_src is None:
        a = np.zeros((n, 2), np.float32)
        if name == "abspann":   # sehr leiser Drone unter dem Abspann (Drehbuch: "no music or very quiet drone")
            d = drone(n / SR, seed=21, root=49.0, bright=200.0)
            d = d[:n] * db(-38 - loudness(d))
            a[: len(d)] = d * envelope(len(d), [(0, None), (3, 0), (n / SR - 3, 0), (n / SR, None)])
        gain = 0.0
        lufs = None
    else:
        a = load(audio_src)
        lufs = loudness(a)
        gain = TARGET - lufs
        a = a * db(gain)
        a = a[:n] if len(a) >= n else np.vstack([a, np.zeros((n - len(a), 2), np.float32)])
    e = s(0.005)  # Klickschutz an jeder Schnittkante
    a[:e] *= np.linspace(0, 1, e)[:, None]
    a[-e:] *= np.linspace(1, 0, e)[:, None]
    if fade:
        f = s(min(fade, 0.3))
        a[:f] *= np.linspace(0, 1, f)[:, None]
    chunks.append(a)
    report.append({"teil": name, "start_s": round(start, 3), "bilder": n_frames,
                   "dauer_s": round(n_frames / FPS, 3),
                   "lufs_vorher": None if lufs is None else round(float(lufs), 2), "gain_db": round(float(gain), 2)})
    start += n_frames / FPS

master = np.vstack(chunks)
peak = float(np.abs(master).max())
if peak > db(-1.5):  # Sicherheitsabstand für AAC
    master *= db(-1.5) / peak
write_wav(B / "gesamtfilm.wav", master)

# ------------------------------------------------------------------ Zusammensetzen
(B / "teile.txt").write_text("".join(f"file '{videos[p[0]].name}'\n" for p in PARTS))
run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", str(B / "teile.txt"),
     "-i", str(B / "gesamtfilm.wav"), "-map", "0:v", "-map", "1:a", "-c:v", "copy",
     "-c:a", "aac", "-b:a", "192k", "-ar", "48000", "-shortest", "-movflags", "+faststart",
     "-metadata", "title=Prototype V-1", str(OUT)])

total = sum(r["bilder"] for r in report)
info = {"datei": OUT.name, "bilder": total, "dauer_s": round(total / FPS, 3), "fps": FPS,
        "master_peak_dbfs": round(float(20 * np.log10(np.abs(master).max())), 2),
        "master_lufs": round(float(loudness(master)), 2), "teile": report}
(G / "schnittliste.json").write_text(json.dumps(info, indent=1, ensure_ascii=False) + "\n")
print(json.dumps(info, indent=1, ensure_ascii=False))
