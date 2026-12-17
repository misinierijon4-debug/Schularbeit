# Prototype V-1 – Gesamtfilm

Alle vier Szenen in einem Film, mit Musik, fehlenden Geräuschen und Abspann. Der Ton wurde
danach mit dem Cinetic-Studio-Ablauf (Audit mit Zeitmarken, Reparatur, Prüfung im kodierten
Export) überarbeitet: Stimmen angeglichen, Räume pro Schauplatz, Ducking, -15 LUFS.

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

### Ton-Überarbeitung (Stimmen, Räume, Pegel)

Audit vorher (alle 85 Sprechzeilen einzeln gemessen, Werte in `build/ton-bericht.json` nach dem
Bauen):

| Befund | Wo | Reparatur |
|---|---|---|
| V-1 (Erijon) dumpf: +4 bis +8 dB mehr Bass unter 180 Hz als die anderen Stimmen, hellere Zischlaute | alle Szenen | Hochpass 90 Hz, −4 dB Shelf bei 220 Hz, +1,5 dB bei 3,2 kHz, De-Esser |
| V-1 in Szene 4 rund 3–4 dB leiser als Victor und Vance; einzelne Takes bis 11 dB auseinander (S4-04 −23,3 vs. S4-32 −12,4 LUFS) | Szene 4 (z. B. 4.03, 4.13, 4.21) | Abstand jeder Zeile zum Szenenmittel halbiert; Rufe bleiben lauter, leise Takes kommen nach vorn |
| Stimmen trocken vor nassen Geräuschen („klebt nicht im Raum“) | alle Szenen | gleicher Raum wie die Geräusche: Labor (Impulsantwort aus `mix_s4.py`), Gasse (Wandreflexionen 33/69 ms wie die Foley in Szene 2), Park (kurzer offener Hauch) |
| Unter dem Dialog fast Stille (Hintergrund −47 LUFS, 29 LU unter der Stimme) | Szene 1 | Laborraumton aus Szene 4 (`lab_room_tone.mp3`) leise darunter |
| Klavier in der Lesemontage bis 8 LU über dem Dialog, Plattenkratzer +8 LU | Szene 3 (3.05–3.08, 113,9 s) | Klavier −3 dB, Kratzer −4 dB |
| Atmo/Musik nur in Szene 4 vom Dialog abgesenkt | Szenen 2–3 | Ducking von der fertigen Stimme gesteuert (Atmo 4 dB, Musik 3 dB, Geräusche kaum) |
| Film bei −18 LUFS (leise für Web und Laptop) | gesamt | Stimmen jeder Szene gleich laut, ganzer Film −15 LUFS, weicher True-Peak-Begrenzer (−1,5 dBTP vor AAC) |

So entsteht der Ton:

1. `tools/stems.py` startet Kopien der Original-Mischskripte von Szene 1, 2 und 4 (nur um ein paar
   Zeilen ergänzt, die die Busse vor dem Summieren speichern) und holt die Dialogspur von Szene 3 aus
   dem Projekt-ZIP. Jede Rekonstruktion wird gegen den freigegebenen Master geprüft (Szene 1
   bitgenau, Szenen 2–4 bis auf das AAC-Rauschen). Ergebnis: getrennte Stimmen- und Restspuren
   plus `zeilen.json` mit Start und Ende jeder Sprechzeile.
2. `tools/mix_szene3.py` und `tools/mix_szene4.py` schreiben Musik, Atmo, Geräusche und Drone als
   eigene Spuren.
3. `tools/tonmischung.py` bearbeitet jede Zeile (Sprecher-EQ, De-Esser, Kompressor 2,2:1, Pegel)
   **ohne ihr Timing zu ändern**, legt den Raum dazu, senkt Atmo und Musik unter der Stimme ab und
   schreibt pro Szene `build/szeneN-ton.wav`.
4. `tools/gesamtfilm.py` bringt die Stimmen aller Szenen auf denselben Pegel, dann den Film auf
   −15 LUFS. Der Begrenzer arbeitet insgesamt nur gut 5 s lang mit mehr als 1 dB.

Neue Sprachaufnahmen gab es keine (dafür wäre ElevenLabs-Zugang nötig); bearbeitet wurden die
freigegebenen Takes.

## Neu bauen

Voraussetzungen: FFmpeg, Python 3 mit NumPy, SciPy, Pillow, pyloudnorm.

```sh
cd ..                                             # Projektordner
python3 video-szene1-revision/tools/assemble_media.py
python3 video-szene4/tools/assemble_original.py
cd gesamtfilm
python3 tools/stems.py                            # getrennte Spuren, gegen die Master geprüft
python3 tools/mix_szene3.py
python3 tools/mix_szene4.py
python3 tools/tonmischung.py                      # Stimmen, Räume, Ducking pro Szene
python3 tools/abspann.py
python3 tools/gesamtfilm.py                       # ca. 10 min bei 4 Kernen (--neu: alle Bildteile neu)
python3 tools/pruefen.py                          # inkl. Lippensynchron-Prüfung jeder Zeile
python3 tools/zusammensetzen.py --teilen          # für GitHub in Teile zerlegen
```

`build/` (Zwischenstände) wird nicht eingecheckt.
