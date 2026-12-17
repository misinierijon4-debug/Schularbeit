"""Platzhalter-Stimmen für die Testszene (Shots 1.05-Ende bis 1.11).

Erzeugt mit Piper (offline, Open Source) eine Computerstimme pro Rolle, damit man Timing und
Lippenbewegung schon vor den echten Stimmen beurteilen kann. Die Dateien sind ausdrücklich
PLATZHALTER: Später ersetzen die echten Aufnahmen bzw. die ElevenLabs-Stimmen sie
(gleiche IDs, Ordner video/public/stimmen/).

Was das Skript macht:
1. Jede Zeile mit Piper sprechen lassen (eine Stimme pro Rolle).
2. Mit ffmpeg auf 48 kHz und eine einheitliche Lautheit bringen, Stille am Rand kürzen.
3. Pro Videobild (30 fps) die Lautstärke messen. Daraus öffnet sich später der Mund.
4. Alles nach video/src/test30/stimmen.ts schreiben (Länge in Bildern + Lautstärkekurve).

Aufruf (Piper und die Stimmen liegen außerhalb des Repos):
    PIPER=/pfad/zu/piper PIPER_STIMMEN=/pfad/zu/voices python3 build/platzhalter_stimmen.py

Stimmen (Download: huggingface.co/rhasspy/piper-voices, MODEL_CARD je Stimme):
    en_US-ryan-high (Victor; Datensatz RyanSpeech, CC BY-NC-SA 4.0)
    en_GB-northern_english_male-medium (Vance; Datensatz OpenSLR 83, CC BY-SA 4.0)
    en_US-joe-medium (Assistant; Datensatz OHF voice-datasets, CC0)
Nicht en_GB-alan nehmen: dessen Datensatz ist "All rights reserved".
"""

from __future__ import annotations

import json
import os
import subprocess
import tempfile
import wave
from pathlib import Path

import numpy as np

FPS = 30
HIER = Path(__file__).resolve().parent
PROJEKT = HIER.parent
ZIEL_AUDIO = PROJEKT / "video" / "public" / "platzhalter"
ZIEL_TS = PROJEKT / "video" / "src" / "test30" / "stimmen.ts"

PIPER = os.environ.get("PIPER", "piper")
STIMMEN = Path(os.environ.get("PIPER_STIMMEN", "voices"))

# Rolle -> (Piper-Stimme, Sprechtempo: >1 langsamer, Variation der Betonung)
ROLLEN = {
    "VICTOR": ("en_US-ryan-high", 0.97, 0.72),
    "VANCE": ("en_GB-northern_english_male-medium", 1.12, 0.45),  # trocken, gelangweilt
    "ASSISTANT": ("en_US-joe-medium", 1.0, 0.7),
}

# ID, Rolle, Text (Wortlaut aus drehbuch.md; "V-1" ausgeschrieben, damit Piper es richtig liest)
ZEILEN = [
    ("S1-04a", "VICTOR", "Behold. Prototype Vee One. Frictionless perfection."),
    ("S1-04b", "VICTOR", "Hit the switch."),
    ("S1-05", "VANCE", "Magnificent. Truly the future of mankind."),
    ("S1-06", "ASSISTANT", "Motor sync at four percent. That's... technically progress."),
    ("S1-07", "VICTOR", "Calibration! Classic newborn motor sync. Give him a second."),
]


def wav_lesen(pfad: Path) -> tuple[np.ndarray, int]:
    with wave.open(str(pfad), "rb") as w:
        rate = w.getframerate()
        daten = np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16)
        if w.getnchannels() > 1:
            daten = daten.reshape(-1, w.getnchannels()).mean(axis=1)
    return daten.astype(np.float32) / 32768.0, rate


def huelle(signal: np.ndarray, rate: int) -> list[float]:
    """Lautstärke pro Videobild, 0 … 1, leicht geglättet (für die Mundöffnung)."""
    pro_bild = rate / FPS
    anzahl = int(np.ceil(len(signal) / pro_bild))
    werte = []
    for i in range(anzahl):
        stueck = signal[int(i * pro_bild) : int((i + 1) * pro_bild)]
        werte.append(float(np.sqrt(np.mean(stueck**2))) if len(stueck) else 0.0)
    werte = np.array(werte)
    oben = np.percentile(werte, 95) or 1.0
    werte = np.clip(werte / oben, 0, 1)
    # Unter einer Schwelle bleibt der Mund zu, darüber öffnet er sich weich
    werte = np.clip((werte - 0.12) / 0.88, 0, 1) ** 0.8
    geglaettet = np.convolve(werte, [0.25, 0.5, 0.25], mode="same")
    return [round(float(x), 3) for x in geglaettet]


def sprechen(text: str, stimme: str, tempo: float, variation: float, ziel: Path) -> None:
    modell = STIMMEN / f"{stimme}.onnx"
    with tempfile.TemporaryDirectory() as tmp:
        roh = Path(tmp) / "roh.wav"
        subprocess.run(
            [
                PIPER,
                "-m",
                str(modell),
                "-f",
                str(roh),
                "--length-scale",
                str(tempo),
                "--noise-scale",
                str(variation),
                "--sentence-silence",
                "0.25",
                "--",
                text,
            ],
            check=True,
            capture_output=True,
        )
        # Stille am Anfang/Ende kürzen, 48 kHz, einheitliche Lautheit
        filter_kette = (
            "silenceremove=start_periods=1:start_threshold=-45dB:start_silence=0.03,"
            "areverse,silenceremove=start_periods=1:start_threshold=-45dB:start_silence=0.08,"
            "areverse,loudnorm=I=-17:TP=-2:LRA=9,aresample=48000"
        )
        subprocess.run(
            ["ffmpeg", "-y", "-loglevel", "error", "-i", str(roh), "-af", filter_kette,
             "-ac", "1", "-c:a", "pcm_s16le", str(ziel)],
            check=True,
        )


def main() -> None:
    ZIEL_AUDIO.mkdir(parents=True, exist_ok=True)
    ZIEL_TS.parent.mkdir(parents=True, exist_ok=True)
    eintraege = {}
    for zeile_id, rolle, text in ZEILEN:
        stimme, tempo, variation = ROLLEN[rolle]
        datei = ZIEL_AUDIO / f"{zeile_id}_{rolle}.wav"
        sprechen(text, stimme, tempo, variation, datei)
        signal, rate = wav_lesen(datei)
        h = huelle(signal, rate)
        eintraege[zeile_id] = {
            "datei": f"platzhalter/{datei.name}",
            "rolle": rolle,
            "text": text,
            "bilder": len(h),
            "huelle": h,
        }
        print(f"{zeile_id:7} {rolle:10} {len(signal) / rate:5.2f} s  {len(h):4} Bilder")

    kopf = (
        "// Automatisch erzeugt von build/platzhalter_stimmen.py – nicht von Hand ändern.\n"
        "// PLATZHALTER-Stimmen (Piper, Computerstimme). Länge in Bildern (30 fps) und\n"
        "// Lautstärke pro Bild (0 … 1) für die Mundöffnung.\n\n"
    )
    inhalt = (
        kopf
        + "export type Stimme = {\n  datei: string;\n  rolle: string;\n  text: string;\n"
        + "  bilder: number;\n  huelle: number[];\n};\n\n"
        + "export const stimmen = {\n"
        + "".join(
            f"  {json.dumps(k)}: {json.dumps(v, ensure_ascii=False)},\n"
            for k, v in eintraege.items()
        )
        + "} satisfies Record<string, Stimme>;\n\n"
        + "export type StimmenId = keyof typeof stimmen;\n"
    )
    ZIEL_TS.write_text(inhalt, encoding="utf-8")
    print(f"→ {ZIEL_TS.relative_to(PROJEKT)}")


if __name__ == "__main__":
    main()
