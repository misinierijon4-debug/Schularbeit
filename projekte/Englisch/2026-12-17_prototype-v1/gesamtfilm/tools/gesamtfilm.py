#!/usr/bin/env python3
"""Setzt den ganzen Film "Prototype V-1" zusammen.

Reihenfolge: Szene 1 (R2) → Szene 2 (V5) → kurze Schwarzblende → Szene 3 (mit Musik/Geräuschen)
→ Szene 4 (v2 mit Drone) → 1 s Schwarz → Abspann.

Bild: alle Teile einheitlich 1920×1080, 30 fps (Drehbuch), H.264 yuv420p BT.709, gleiche
Encoder-Einstellungen, danach verlustfrei aneinandergehängt (concat, -c copy).
Ton: die neu gemischten Szenen aus tonmischung.py. Jede Szene wird so verstärkt, dass ihre
Stimmen gleich laut sind (Dialogpegel als Bezug, nicht die Musik), dann der ganze Film auf
-15 LUFS gebracht (Web-Wiedergabe) und seltene Spitzen mit einem weichen True-Peak-Begrenzer
unter -1,5 dBTP gehalten (nach AAC unter -1 dBTP). Jeder Teil wird exakt auf seine Bildlänge
geschnitten, damit nichts verrutscht; AAC 48 kHz Stereo 192 kbit/s.

Voraussetzungen (Reihenfolge): video-szene1-revision/tools/assemble_media.py,
video-szene4/tools/assemble_original.py, tools/stems.py, tools/mix_szene3.py, tools/mix_szene4.py,
tools/tonmischung.py, tools/abspann.py. Mit --neu werden auch unveränderte Bildteile neu kodiert.
"""
import json
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

import numpy as np

from audio import G, ROOT, SR, db, drone, envelope, limiter, load, loudness, s, write_wav

FPS = 30
TARGET = -15.0     # Gesamtfilm, LUFS integriert
DIALOG = -20.0     # Stimmenpegel jeder Szene vor der Gesamtverstärkung (wie tonmischung.py)
CEILING = -1.5     # dBTP vor AAC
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
     B / "szene1-ton.wav", None, 0.4),
    ("s2", ROOT / "Prototype-V1-Szene-2-V5.mp4", B / "szene2-ton.wav", None, 0),
    ("pause", None, None, 0.5, 0),
    ("s3", ROOT / "Prototype-V1-Szene-3.mp4", B / "szene3-ton.wav", None, 0.6),
    ("s4", ROOT / "video-szene4/out/Prototype-V1-Szene-4.mp4", B / "szene4-ton.wav", None, 0),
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
    if dst.exists() and "--neu" not in sys.argv and (src is None or dst.stat().st_mtime > src.stat().st_mtime):
        return name, dst  # Bild unverändert: vorhandene Kodierung wiederverwenden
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


for need in [*(B / f"szene{i}-{k}.wav" for i in range(1, 5) for k in ("ton", "stimme")),
             B / "abspann.mp4", PARTS[0][1], PARTS[4][1]]:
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
            d = d[:n] * db(DIALOG - 20 - loudness(d))  # 20 LU unter den Stimmen
            a[: len(d)] = d * envelope(len(d), [(0, None), (3, 0), (n / SR - 3, 0), (n / SR, None)])
        gain = 0.0
        lufs = None
    else:
        a = load(audio_src)
        lufs = loudness(a)
        voice = loudness(load(B / audio_src.name.replace("-ton", "-stimme")))
        gain = DIALOG - voice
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
                   "lufs_vorher": None if lufs is None else round(float(lufs), 2), "gain_db": round(float(gain), 2),
                   "stimmen_lufs": None if lufs is None else round(float(voice + gain), 2)})
    start += n_frames / FPS

master = np.vstack(chunks)
# Gesamtverstärkung auf TARGET; der Begrenzer kostet etwas Lautheit, daher zweimal nachmessen
up = TARGET - loudness(master)
for _ in range(3):
    limited, g = limiter(master * db(up), CEILING)
    miss = TARGET - loudness(limited)
    if abs(miss) < 0.1:
        break
    up += miss
master = limited
gr = 20 * np.log10(np.maximum(g, 1e-9))
limit_info = {"master_gain_db": round(float(up), 2), "max_absenkung_db": round(float(-gr.min()), 2),
              "sekunden_ueber_1db": round(float((gr < -1).sum() / SR), 2),
              "sekunden_ueber_3db": round(float((gr < -3).sum() / SR), 2)}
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
        "master_lufs": round(float(loudness(master)), 2), "begrenzer": limit_info, "teile": report}
(G / "schnittliste.json").write_text(json.dumps(info, indent=1, ensure_ascii=False) + "\n")
print(json.dumps(info, indent=1, ensure_ascii=False))
