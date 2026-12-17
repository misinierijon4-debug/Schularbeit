# Quellen – Animationsfilm „Prototype V-1“

Stand: 17.12.2026. Alle Angaben erscheinen in Kurzform auch im Abspann des Gesamtfilms.

## Literarische Vorlagen

- Shelley, Mary: *Frankenstein; or, The Modern Prometheus.* London 1818.
- Dear, Nick: *Frankenstein.* Bühnenfassung nach Mary Shelley, National Theatre, London 2011.
- Milton, John: *Paradise Lost.* London 1667, Buch X, Verse 743–744
  („Did I request thee, Maker, from my clay / To mould me man?“), zitiert in Zeile S4-04.

## Musik

| Stück | Aufnahme | Quelle | Lizenz | Verwendung |
|---|---|---|---|---|
| Erik Satie: *Gymnopédie Nr. 1* (1888), „Lent et douloureux“ | Robin Alciatore (Klavier), Musopen, ca. 2008 | [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Erik_Satie_-_gymnopedies_-_la_1_ere._lent_et_douloureux.ogg), Datei `gesamtfilm/musik/gymnopedie1_alciatore.ogg` (SHA-1 `96b2343c81047abd9723488d8540b5a2af688233`, stimmt mit Commons überein) | gemeinfrei (Komposition: Satie † 1925; Aufnahme vom Urheber freigegeben, Musopen bittet um Nennung) | Szene 3, 3.01–3.16 (leise unter dem Dialog, voll in der Lesemontage 3.05–3.08) |

## Geräusche

| Geräusch | Urheber | Quelle | Lizenz | Verwendung |
|---|---|---|---|---|
| „Record Scratch #4“ | musicvision31 | [Freesound #431777](https://freesound.org/people/musicvision31/sounds/431777/) | CC0 1.0 | Szene 3, Plattenkratzer bei 3.16 |
| „Park ambience - mostly birds“ | Mafon2 | [Freesound #274175](https://freesound.org/people/Mafon2/sounds/274175/) | CC0 1.0 | Szene 3, Vögel/Park 3.01–3.24 |
| „Coffee Bag Pick Up & Drop.wav“ | davebassguy | [Freesound #262916](https://freesound.org/people/davebassguy/sounds/262916/) | CC0 1.0 | Szene 3, Felix lässt die Tasche fallen (3.20) |
| Schritte auf Gras („6 footsteps grass“) | Freesound-Nutzer (Name im Link) | [Freesound #673305](https://freesound.org/s/673305/) | CC0 1.0 | Szene 3, Felix kommt (3.17) und rennt los (3.20) |
| Sturz, Handy | ElevenLabs Sound Effects (Szene-2-Foley `video-szene2/public/foley-v5/body1.mp3`, `phone0.mp3`) | eigene Generierung, Nachweis in `video-szene2/tools/v5-recordings.json` | Nutzung nach ElevenLabs-Bedingungen | Szene 3, Stoß, Landung im Gras, Handy fällt, Handy an Felix' Brust (gefiltert) |
| Szene 2 und 4: alle Geräusche | ElevenLabs Sound Effects | Nachweise in `video-szene2/tools/v5-recordings.json` und `video-szene4/audio-ledger.jsonl` | Nutzung nach ElevenLabs-Bedingungen | Szenen 2 und 4 |
| Laborraumton | ElevenLabs Sound Effects (`video-szene4/public/audio/sfx/lab_room_tone.mp3`) | Nachweis in `video-szene4/public/audio/sfx/sfx-manifest.json` | Nutzung nach ElevenLabs-Bedingungen | zusätzlich leise unter Szene 1 (gleiches Labor) |
| Szene 1: Laborgeräusche | im Code synthetisiert | `video-szene1-revision/` | eigene Arbeit | Szene 1 |
| Summen (3.25–3.31), Drone (Szene 4), leiser Drone im Abspann | im Code synthetisiert (`gesamtfilm/tools/audio.py`, Funktion `drone`) | eigene Arbeit | eigene Arbeit | Szene 3, Szene 4, Abspann |

Die CC0-Dateien wurden als HQ-Vorschau (MP3) von Freesound geladen und liegen unter
`gesamtfilm/geraeusche/`. CC0 verlangt keine Namensnennung; die Urheber stehen trotzdem im
Abspann (außer bei #673305, dort nur die Nummer).

## Stimmen

Alle Dialogzeilen: ElevenLabs, Modell `eleven_v4`, aus geklonten Stimmen der fünf Darsteller
(Ben, Duc, Lewis, Daniel, Erijon), mit Einwilligung aller fünf (vom Projektinhaber am 17.12.2026
bestätigt). Nachweise je Szene: `video-szene2/audio-ledger.jsonl`, `audio-accent-ledger.jsonl`,
`video-szene3/audio-ledger.jsonl`, `video-szene4/audio-ledger.jsonl`, `video-szene1-revision/ELEVENLABS.md`.

## Werkzeuge

Remotion 4 (React), FFmpeg, Python (NumPy, SciPy, Pillow, pyloudnorm). Schrift im Abspann:
Inter (SIL Open Font License 1.1, ins Bild gerendert).

## KI-Nutzung (für die Kennzeichnung)

Animationscode, Tonmischung und Schnitt sind mit KI-Programmierassistenten (Claude, Codex)
entstanden. Stimmen und die meisten Geräusche sind mit ElevenLabs erzeugt. Geschichte,
Dialoge und Besetzung stammen von der Gruppe. Der Abspann weist das aus. Ob die Schule eine
bestimmte Form der Kennzeichnung verlangt, ist noch offen (siehe `auftrag.md`).
