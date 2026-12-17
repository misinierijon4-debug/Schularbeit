#!/usr/bin/env python3
"""Technische Abnahme des Gesamtfilms.

- Format: Auflösung, fps, Bildzahl, Ton, Dauer
- Ton synchron: Kreuzkorrelation zwischen Film-Ton und build/gesamtfilm.wav an jeder Teilgrenze
- Lautheit und True Peak des fertigen Films (FFmpeg ebur128)
- Schwarzbilder (zur Kontrolle gegen die geplanten Blenden)
- Kontaktbogen (alle 15 s ein Bild) und Bilder um jede Schnittgrenze nach build/pruefung/
Ergebnis: pruefbericht.json
"""
import json
import re
import subprocess

import numpy as np

from audio import G, SR, load, s

FILM = G / "Prototype-V1-Gesamtfilm.mp4"
P = G / "build/pruefung"
P.mkdir(parents=True, exist_ok=True)
cut = json.loads((G / "schnittliste.json").read_text())


def probe():
    r = subprocess.run(["ffprobe", "-v", "error", "-count_frames", "-show_entries",
                        "stream=codec_type,codec_name,width,height,r_frame_rate,avg_frame_rate,pix_fmt,"
                        "sample_rate,channels,nb_read_frames,duration:format=duration,size",
                        "-of", "json", str(FILM)], capture_output=True, text=True, check=True)
    return json.loads(r.stdout)


info = probe()
v = next(x for x in info["streams"] if x["codec_type"] == "video")
a = next(x for x in info["streams"] if x["codec_type"] == "audio")
errors = []
if (v["width"], v["height"]) != (1920, 1080):
    errors.append("Auflösung")
if v["r_frame_rate"] != "30/1" or v["avg_frame_rate"] != "30/1":
    errors.append("Bildrate " + v["avg_frame_rate"])
if int(v["nb_read_frames"]) != cut["bilder"]:
    errors.append(f"Bildzahl {v['nb_read_frames']} statt {cut['bilder']}")

# Ton-Synchronität
film = load(FILM).mean(1)
ref = load(G / "build/gesamtfilm.wav").mean(1)
sync = []
for t in cut["teile"]:
    # Abspann: nur synthetischer, periodischer Brummton -> Korrelation am Anfang mehrdeutig, nur Mitte prüfen
    points = (t["start_s"] + t["dauer_s"] / 2,) if t["teil"] == "abspann" else (t["start_s"] + 2.0, t["start_s"] + t["dauer_s"] / 2)
    for at in points:
        a0, w = s(at), s(1.0)
        x, y = film[a0:a0 + w], ref[a0 - s(0.05):a0 + w + s(0.05)]
        if np.sqrt((x ** 2).mean()) < 10 ** (-60 / 20):  # nahezu Stille: kein sinnvoller Abgleich
            continue
        c = np.correlate(y, x, "valid")
        off_ms = (int(np.argmax(c)) - s(0.05)) / SR * 1000
        corr = float(c.max() / (np.linalg.norm(x) * np.linalg.norm(y[np.argmax(c):np.argmax(c) + w]) + 1e-12))
        sync.append({"teil": t["teil"], "zeit_s": round(at, 2), "versatz_ms": round(off_ms, 2), "korrelation": round(corr, 4)})
        if abs(off_ms) > 1 or corr < 0.95:
            errors.append(f"Ton bei {at:.1f} s: {off_ms:.1f} ms, r={corr:.3f}")

# Lautheit
r = subprocess.run(["ffmpeg", "-nostats", "-hide_banner", "-i", str(FILM), "-vn", "-af", "ebur128=peak=true",
                    "-f", "null", "-"], capture_output=True, text=True).stderr
summary = r[r.rfind("Summary:"):]
lufs = float(re.search(r"I:\s+(-?[\d.]+) LUFS", summary).group(1))
tp = float(re.search(r"Peak:\s+(-?[\d.]+) dBFS", summary).group(1))
if tp > -1.0:
    errors.append(f"True Peak {tp} dBFS")

# Schwarzbilder
r = subprocess.run(["ffmpeg", "-hide_banner", "-i", str(FILM), "-an", "-vf", "blackdetect=d=0.2:pix_th=0.06",
                    "-f", "null", "-"], capture_output=True, text=True).stderr
black = [{"von": float(m[0]), "bis": float(m[1])} for m in re.findall(r"black_start:([\d.]+) black_end:([\d.]+)", r)]

# Kontaktbogen und Schnittgrenzen
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(FILM), "-vf", "fps=1/15,scale=384:-1,tile=6x8",
                "-frames:v", "1", str(P / "kontaktbogen.png")], check=True)
for t in cut["teile"][1:]:
    at = t["start_s"]
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{max(0, at - 0.2):.3f}", "-i", str(FILM),
                    "-vf", "fps=30,scale=480:-1,tile=6x2", "-frames:v", "1", str(P / f"grenze-{t['teil']}.png")],
                   check=True)

report = {"film": FILM.name, "groesse_mb": round(int(info["format"]["size"]) / 1e6, 1),
          "dauer_s": float(info["format"]["duration"]), "video": v, "audio": a,
          "lufs": lufs, "true_peak_dbfs": tp, "ton_sync": sync, "schwarz": black,
          "fehler": errors, "bestanden": not errors}
(G / "pruefbericht.json").write_text(json.dumps(report, indent=1, ensure_ascii=False) + "\n")
print(json.dumps({k: report[k] for k in ["groesse_mb", "dauer_s", "lufs", "true_peak_dbfs", "schwarz", "fehler", "bestanden"]},
                 indent=1, ensure_ascii=False))
