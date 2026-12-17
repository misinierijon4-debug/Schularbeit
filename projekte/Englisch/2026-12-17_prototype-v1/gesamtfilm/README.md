# Prototype V-1 – Gesamtfilm

Alle vier Szenen in einem Film, mit Musik, fehlenden Geräuschen und Abspann.

```sh
python3 tools/zusammensetzen.py     # stellt Prototype-V1-Gesamtfilm.mp4 aus Medien/ wieder her
```

Die MP4 ist größer als die 100-MB-Grenze von GitHub und liegt deshalb in Teilen unter
`Medien/` (SHA-256 in `Medien/manifest.json`). Das Skript prüft jeden Teil und den fertigen Film.

## Aufbau

| Teil | Quelle | Anmerkung |
|---|---|---|
| Szene 1 – The Creation | `video-szene1-revision` (R2) | 24 → 30 fps, 0,4 s Einblendung am Filmanfang |
| Szene 2 – The Rejection | `Prototype-V1-Szene-2-V5.mp4` | 24 → 30 fps, endet mit der eigenen Abblende |
| Pause | – | 0,5 s Schwarz |
| Szene 3 – The Lesson | `Prototype-V1-Szene-3.mp4` | 0,6 s Einblendung, **neu: Musik und Geräusche** (`tools/mix_szene3.py`) |
| Szene 4 – The Reversal | `video-szene4` (v2) | 24 → 30 fps, **neu: Drone** (`tools/mix_szene4.py`) |
| Schwarz | – | 1 s |
| Abspann | `tools/abspann.py` | Rolltitel mit Besetzung, Quellen, Lizenzen und KI-Hinweis |

Genaue Startzeiten, Bildzahlen und Pegel stehen in `schnittliste.json`, die technische Abnahme in
`pruefbericht.json`. Alle Quellen mit Lizenz: `../quellen.md`.

### Szene 3: was dazugekommen ist

Szene 3 hatte bisher nur Dialog. Nach Drehbuch ergänzt:

- **Klavier** (Satie, *Gymnopédie Nr. 1*, gemeinfrei) setzt in 3.01 leise ein, trägt die
  Lesemontage 3.05–3.08 allein und läuft danach leiser weiter.
- **Plattenkratzer** nach „Felix? Never.“ (113,95 s), die Musik bricht ab (das Klavier bremst
  in den letzten 0,18 s hörbar ab).
- **Park-Atmo** (Vögel) bis 3.24, Felix' **Schritte** (3.17, 3.20), **Tasche** fällt, **Stoß** und
  **Landung im Gras**, **Handy** fällt ins Gras (3.26) und prallt an Felix' Brust (3.29).
- Ab 3.25 ein **tiefes Summen** als Vorbote des Drones in Szene 4.

Die Zeitpunkte sind an der Schnittliste `video-szene3/src/cues.json` und an Einzelbildern
ausgerichtet (Werte im Kopf von `tools/mix_szene3.py`).

### Szene 4: Drone

Tiefer Brummton (im Code synthetisiert) ab 4.02, bricht bei 4.29 hart ab („Dead silence“), setzt
ab 4.31 wieder ein, wird bis 4.45 lauter und läuft beim Stromausfall in 4.46 mit fallender Tonhöhe
aus. Schlusskarte 4.51 bleibt still.

### Lautstärke

Jede Szene wurde mit fester Verstärkung auf ca. -18 LUFS gebracht (keine Kompression), damit
der Film beim Vorführen nicht zwischen den Szenen lauter und leiser wird.

## Neu bauen

Voraussetzungen: FFmpeg, Python 3 mit NumPy, SciPy, Pillow, pyloudnorm.

```sh
cd ..                                             # Projektordner
python3 video-szene1-revision/tools/assemble_media.py
python3 video-szene4/tools/assemble_original.py
cd gesamtfilm
python3 tools/mix_szene3.py
python3 tools/mix_szene4.py
python3 tools/abspann.py
python3 tools/gesamtfilm.py                       # ca. 10 min bei 4 Kernen
python3 tools/pruefen.py
python3 tools/zusammensetzen.py --teilen          # für GitHub in Teile zerlegen
```

`build/` (Zwischenstände) wird nicht eingecheckt.
