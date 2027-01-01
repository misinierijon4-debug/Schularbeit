"""Macht aus bilder/<Film>_0000.png … die Vorschauvideos mit Blenden, Balken und Untertiteln wie im Spiel.

python runde_video.py [Film …]   (im Arbeitsverzeichnis, 12 Bilder je Sekunde, ohne Ton)
"""
import json, subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw

B, H = 1280, 720
for film in sys.argv[1:] or ("Kunst", "Kreidewelt", "Sport", "Gut", "Schlecht"):
    zeilen = [json.loads(l) for l in open(f"film_{film}.jsonl")]
    roh = f"{film}-roh.mp4"
    f = subprocess.Popen(
        f"ffmpeg -y -loglevel error -f rawvideo -pix_fmt rgb24 -s {B}x{H} -r 12 -i - -c:v libx264 -preset veryfast -crf 12 -pix_fmt yuv420p {roh}".split(),
        stdin=subprocess.PIPE,
    )
    for i in range(0, len(zeilen), 2):
        bild = Image.open(Path("bilder") / f"{film}_{i:04d}.png").convert("RGB").resize((B, H), Image.LANCZOS)
        sicht = zeilen[i]["sicht"]
        if sicht < 1:
            bild = Image.eval(bild, lambda v: int(v * sicht))
        d = ImageDraw.Draw(bild)
        d.rectangle((0, 0, B, 0.045 * H), fill=0)
        d.rectangle((0, 0.87 * H, B, H), fill=0)
        f.stdin.write(bild.tobytes())
    f.stdin.close()
    assert f.wait() == 0
    stil = "FontName=DejaVu Sans,FontSize=14,PrimaryColour=&H00DCEDF2,Alignment=2,MarginV=11,Outline=0,Shadow=0"
    for sprache in ("de", "fr"):
        srt = f"{film}{sprache}.srt"
        filter_ = ["-vf", f"subtitles={srt}:force_style='{stil}'"] if Path(srt).stat().st_size else []
        subprocess.run(
            ["ffmpeg", "-y", "-loglevel", "error", "-i", roh, *filter_, "-r", "24", "-c:v", "libx264", "-preset", "medium"]
            + ["-crf", "18", "-pix_fmt", "yuv420p", "-movflags", "+faststart", f"Roan-{film}-{sprache}.mp4"],
            check=True,
        )
    print(film, len(zeilen) / 24, "s")
