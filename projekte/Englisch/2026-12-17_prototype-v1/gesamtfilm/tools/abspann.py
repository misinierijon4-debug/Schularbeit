#!/usr/bin/env python3
"""Abspann: weiße Schrift auf Schwarz, langsamer Rolltitel (Drehbuch: END CREDITS).

Schreibt build/abspann.png (hohes Bild) und build/abspann.mp4 (1920×1080, 30 fps, ohne Ton).
Die Rollgeschwindigkeit ist ganzzahlig (5 px pro Bild), damit nichts ruckelt.
"""
import subprocess

from PIL import Image, ImageDraw, ImageFont

from audio import G

W, H, FPS, SPEED = 1920, 1080, 30, 5
INTER = "/usr/share/fonts/opentype/inter/"
WHITE, GREY = (238, 238, 238), (150, 158, 164)

# (Art, Text): T = Titel, U = Untertitel, H = Überschrift, L = Zeile, K = kleine Zeile, S = Abstand
CREDITS = [
    ("T", "PROTOTYPE V-1"),
    ("U", "A short animated film inspired by Nick Dear's"),
    ("U", "stage adaptation of Frankenstein"),
    ("S", 150),
    ("H", "WRITTEN BY"),
    ("L", "Ben · Daniel · Duc · Erijon · Lewis"),
    ("S", 90),
    ("H", "CAST"),
    ("L", "Victor  ·  Ben"),
    ("L", "V-1  ·  Erijon"),
    ("L", "Vance, Bystander 1  ·  Duc"),
    ("L", "Assistant, Felix  ·  Lewis"),
    ("L", "Bystander 2, De Lacey  ·  Daniel"),
    ("S", 30),
    ("K", "The characters are drawn after the five cast members."),
    ("K", "Their voices were generated with ElevenLabs (Eleven v4)"),
    ("K", "from voice clones of the cast, with everyone's consent."),
    ("S", 90),
    ("H", "INSPIRED BY"),
    ("L", "Mary Shelley, Frankenstein (1818)"),
    ("L", "Nick Dear, Frankenstein (National Theatre, 2011)"),
    ("S", 90),
    ("H", "QUOTED"),
    ("L", "John Milton, Paradise Lost (1667), Book X, lines 743–744"),
    ("S", 90),
    ("H", "MUSIC"),
    ("L", "Erik Satie, Gymnopédie No. 1 (1888)"),
    ("K", "performed by Robin Alciatore · Musopen · public domain"),
    ("K", "via Wikimedia Commons"),
    ("S", 90),
    ("H", "SOUND"),
    ("L", "Scenes 2 and 4: ElevenLabs Sound Effects"),
    ("K", "Scene 1 shares the lab room tone of Scene 4"),
    ("L", "Scene 3: Freesound (CC0 1.0) and ElevenLabs Sound Effects"),
    ("K", "“Record Scratch #4” by musicvision31 · “Park ambience - mostly birds” by Mafon2"),
    ("K", "“Coffee Bag Pick Up & Drop” by davebassguy · footsteps on grass (Freesound #673305)"),
    ("L", "Scene 1 effects, drone and hum: synthesized in code"),
    ("S", 90),
    ("H", "MADE WITH"),
    ("L", "Remotion (React) · FFmpeg · Python"),
    ("S", 90),
    ("H", "USE OF AI"),
    ("K", "Animation code, sound mix and editing were made with the help of"),
    ("K", "AI coding assistants (Claude, Codex). Voices and most sound effects"),
    ("K", "are AI-generated (ElevenLabs). Story, dialogue and casting: the team."),
    ("K", "All usernames shown in the live chat are fictional."),
    ("S", 150),
    ("U", "An English class project · 2026"),
]

fonts = {  # durchgehend serifenlos (Inter, SIL OFL), wie es Cinetic für Filmtext empfiehlt
    "T": ImageFont.truetype(INTER + "InterDisplay-SemiBold.otf", 86), "U": ImageFont.truetype(INTER + "Inter-Light.otf", 36),
    "H": ImageFont.truetype(INTER + "Inter-Medium.otf", 26), "L": ImageFont.truetype(INTER + "Inter-Regular.otf", 42),
    "K": ImageFont.truetype(INTER + "Inter-Light.otf", 29),
}
gap = {"T": 40, "U": 14, "H": 26, "L": 18, "K": 12}
color = {"T": WHITE, "U": GREY, "H": GREY, "L": WHITE, "K": GREY}


def layout(draw=None):
    y = 0
    for kind, text in CREDITS:
        if kind == "S":
            y += text
            continue
        f = fonts[kind]
        label = " ".join(text) if kind == "H" else text  # Überschriften gesperrt
        x0, y0, x1, y1 = f.getbbox(label)
        if draw:
            draw.text(((W - (x1 - x0)) / 2 - x0, y), label, font=f, fill=color[kind])
        y += f.size + gap[kind]
    return y


height = layout()
img = Image.new("RGB", (W, height + 2 * H), (0, 0, 0))
canvas = Image.new("RGB", (W, height), (0, 0, 0))
layout(ImageDraw.Draw(canvas))
img.paste(canvas, (0, H))
# Zum Schluss steht die letzte Zeile in der Bildmitte und bleibt 3 s stehen
stop = H + height - H // 2 - 40
frames = stop // SPEED
hold = 3 * FPS
out = G / "build"
out.mkdir(parents=True, exist_ok=True)
img.save(out / "abspann.png")
total = frames + hold
subprocess.run([
    "ffmpeg", "-v", "error", "-y", "-loop", "1", "-framerate", str(FPS), "-i", str(out / "abspann.png"),
    "-vf", f"crop={W}:{H}:0:'min(n,{frames})*{SPEED}',fade=t=out:st={(total - 30) / FPS}:d=1,format=yuv420p",
    "-frames:v", str(total), "-r", str(FPS), "-c:v", "libx264", "-crf", "16", "-preset", "medium",
    "-color_range", "tv", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709",
    str(out / "abspann.mp4"),
], check=True)
print(f"Abspann: {total} Bilder = {total / FPS:.2f} s, Bildhöhe {height} px")
