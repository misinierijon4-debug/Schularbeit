# Szene 4 – Protokoll der Einzelbildprüfung

- Pixelbeweise je Fassung getrennt: jeder Lauf hat eigene `source.json`, `frames/` (unveränderte native PNGs), nummerierte `boards/`, Frame-/Shot-Zeitcodes und `manual.jsonl`. Durch die Extraktion wird **kein** Frame automatisch als visuell gesehen markiert. `status.json` zählt tatsächliche Sichtung, Originalgröße, Vergleich benachbarter Frames, Echtzeit-Sichtung und offene Befunde getrennt. 0-basierte, inklusive globale Frame-IDs bei 24 Bildern/s.
- `S4-403-405-r1` ist ein 132-Bilder-Ausschnitt: alle 132 auf Boards gesichtet und mit tatsächlichen Nachbarbildern verglichen; überzogener Kieferrand und zu schwache Wendung zurück an die Animation.
- `S4-A-r1`: Alle 1776 PNGs extrahiert, eine Teilmenge visuell belegt; u.a. mit Stuhlfuß verschmelzende Schuhe und greller Kiefer bemängelt; f804–828 anhand Drehbuch und Bildfolge als bewusste Pause protokolliert.
- `S4-C-r1`: Alle 1214 PNGs extrahiert; z.B. f4129/f4131 zeigten V‑1s Ellbogen über Victors Mund. `S4-C-r2-handoff`: alle 120 Bilder f4057–4176 visuell nachkontrolliert. Der Mund blieb frei; an f4133–4135 schwebte die ferne Hand isoliert auf Höhe der Brust. In eigenem R3-Schulterstreifen f4129–4152 erscheint sie an der äußeren Schulterkante; erneute Prüfung im gelieferten MP4 erforderlich.
- `S4-D-r1`: Alle 1407 PNGs extrahiert; Fingerkontakt auf Taste bei f5733–5735 intakt. Körper und Beine der ausgehenden Figuren wirkten frontal/gleitend und wurden beim Türlicht durchsichtig (f5856, 5884, 5904), an Animationsverantwortlichen gemeldet. Dunkelheit in 4.46–49 ist bewusst, aber erkennbares Schauspiel muss auch dort bestehen.
- Separat: `s2-v3-dry-phone` ist ein Test am bestehenden Film; `fixture-decoded/` enthält nur künstliche Fehler zur Werkzeugprüfung. Keins davon zählt zur Szene 4.
- Die ersten A–D-Vollfassungen wurden getrennt gesichtet. B und D erhielten nach diesen Sichtungen gezielte Schnitt-/Verdeckungsreparaturen; für den endgültigen Film gelten dort ausschließlich die unten genannten R3-Ordner. `combine` prüft für den gemeinsam exportierten Master jeden einzelnen RGB24-Pixel-Hash, bevor es den Bericht über den vierteiligen Prüfumfang ausgibt. Es ersetzt keine fehlende Einzelbildprüfung, Tonprobe oder native Detailprüfung. Status aller Läufe aktualisieren, nie aus Stichproben auf volle Sichtung schließen.

## Die verbindlichen vier Endfassungen

| Globale Frames (inklusiv, 24 fps) | Prüfverzeichnis | SHA-256 des tatsächlichen MP4 |
| --- | --- | --- |
| 0–1775 | `S4-A-1080` | `444550ea8bd638264617e3d5e8f68a6f810833fe5e630cbb7e87130e3eedc739` |
| 1776–3777 | `S4-B-1080-r3` | `f8477cd6dac40a621842c0e92ef21af551d552555aa619b4af8db452c5b0191c` |
| 3778–4991 | `S4-C-1080` | `cc24be1eda38260378335cdb453e87d6738792c0e0ca9f5f65c7541b550c546f` |
| 4992–6398 | `S4-D-1080-r3` | `1ff95632edce00727b94620fcf99367e1773a5cb5a39363fe339a56b3519ad46` |

- **Kontinuität und Überdeckung.** Im ersten Teil wurden Bodenhaftung, Reversgriff, Wendung und Kieferkanten korrigiert. Der Telefonübertrag 4.13/4.14 bleibt im Bild nachvollziehbar. In 4.15 und 4.17 verschwanden in der Vorfassung zwei Zuhörer; an genau 522 Bildern wurden sie im räumlichen Anschluss erhalten. Als V‑1 Victor in 4.32/4.33 setzt, bleibt dessen Mund frei; die greifende Hand schließt sich am äußeren Sakko statt auf der Mitte der Brust zu schweben. Die Tischplatte in 4.46 verdeckt die Figur nun opak, auch unter dem Umschalten des Laborlichts. Von D wurden genau 96 Bilder geändert. Die 22 ruhigen Bilder nach der sich schließenden Tür sind eine bewusst gesichtete Reaktionspause, belegt durch die vorhergehende Bewegung und die folgende Nahaufnahme. Die dunkle Farbregie ist beabsichtigt; auf einem stark gedimmten Display gehen feine Hintergrunddetails verloren.
- **Prüfmaßstab.** Ein Bild gilt nur mit tatsächlicher Sichtung auf einer nummerierten Tafel oder als geöffnetes Original. Bei Bildersatz lässt sich eine reale frühere Prüfung nur verknüpfen, wenn der RGB24-Hash dieses konkreten Bilds exakt übereinstimmt. Geänderte Bilder sowie die Nachbarbilder an den Schnitten wurden erneut geprüft. Bei den kritischen Handlungen ist ein Vergleich der benachbarten Bilder und mindestens ein im Original geöffneter Dreierblock gefordert. Ein Prüfbogen ist keine Einzelansicht bei 100 %; aufgewiesene Bildfolgen sind kein automatisch nachgewiesenes Echtzeitabspielen mit Ton.
- **Dateien.** `frames/fNNNNNN.png` enthält im lokalen Prüfarchiv jedes native, dekodierte Bild des jeweiligen Teils. `boards/`, `frames.csv` und `index.html` helfen beim Anspringen. Das kompakte Übergabepaket kann Befund-, Hash- und Indexdateien statt einer zweiten Kopie aller PNGs enthalten. Aus einem verifizierten Teilmaster neu abbilden: `python3 tools/s4_frame_review.py build TEIL.mp4 --cues src/s4-cues.json --offset ERSTER_GLOBALER_FRAME --out EIN_NEUER_ORDNER`.
- **Endabgleich.** `final/combined-review.json` hält Sichtumfang und offene Punkte der montierten Datei `Prototype-V1-Szene-4.mp4` fest. `final/same-decoded-pictures.csv` ordnet jedes Masterbild seinem tatsächlich gesichteten Teilbild und RGB-Nachweis zu. Der Bildbericht macht keine Aussage über Abhören, Sprachregie oder eine Kunstwertung.

## Ergebnis am fertigen MP4

`Prototype-V1-Szene-4.mp4` · 1920 × 1080 · 24 fps · 4:26,625 · SHA-256 `2102d6aa100afc7fc585924ac9ff4c3d9dc0befc6feefc972632d7c8e7bb8a13`. Die 6.399 Masterbilder (f0–6398, 51 Einstellungen) stimmen mit allen 6.399 lokal gespeicherten nativen PNG-Einzelbildern überein. Alle 6.399 haben einen tatsächlichen visuellen Befund: 3216 wurden an diesen vier Endfassungen direkt angesehen, bei 3183 beruht der Befund auf zuvor angesehenen und für jedes Bild nachweislich pixelidentischen Fassungen. Kein nur maschinell abgehaktes Bild, keine offene Bildkorrektur, keine ungeklärte technische Auffälligkeit, keine ungeprüfte kritische Handlungsstelle. 121 unterschiedliche Bilder sind im Originalformat einzeln geöffnet protokolliert, 5106 als benachbarte Sequenz verglichen. Als Echtzeit-Bildsichtung separat protokolliert: 0 Frames; dies ist keine Aussage über einen kompletten gemeinsamen Bild-und-Ton-Durchlauf.

Die CSV und JSON unter `final/` sowie die Einzelprotokolle sind der Nachweis. Nicht angeschautes Material, Werkzeugtestdaten und ersetzte fehlerhafte Pixel sind nicht als bestanden übernommen worden.

---

## Überarbeitung v2 (`prototype-v1/szene-4-v2`)

- **Hinweis zu `combined-review.json`**: Die bestehende `Pruefung/combined-review.json` bezieht sich ausschließlich auf die v1-Basis (`2102d6aa100afc7fc585924ac9ff4c3d9dc0befc6feefc972632d7c8e7bb8a13`) und gilt **nicht** als Einzelbild-Abnahme der neu gerenderten v2-Blöcke.
- **Neuer v2-Master**: `Prototype-V1-Szene-4.mp4` · 1920 × 1080 · 24 fps · 6.399 Frames · 4:26,625 · 33.167.676 Bytes · SHA-256 `ce4d40d6bdd8f14df25b5e302da816b9d42ac3bc468b74e64fc1645aa8924243` (H.264 Stream-Copy aus den vier neu gerenderten 1080p-Blöcken + Stereo-AAC 48 kHz ~189 kbps, `join_s4.py --verify-decoded` bestanden).
- **Block-Hashes (v2)**:
  - `block-a.mp4` (f0–1775): `92a84088e3025ee5fcbe447a93b0384a97978f8035adcf25b5744073495b214b` (Bild unverändert gegenüber v1, neu gemuxt mit v2-Ton)
  - `block-b.mp4` (f1776–3777): `bc293cba72c483ff57d1f1d30400b44181d27329b2dad76b2eb17d819a030ce6`
  - `block-c.mp4` (f3778–4991): `49659178cdf02136e47a8b474fad61b00d0729de77993ec06ea5d3b367d1ec68`
  - `block-d.mp4` (f4992–6398): `1fae3322ca98cfda578310604a7381dfe8f02855e20756824bc20b8a20bbf8b2`
- **Tonprüfung (technisch + komplett abgehört)**:
  - 24 neu mit ElevenLabs Sound Effects generierte Geräusche unter `public/audio/sfx/` (`tools/generate_sfx_elevenlabs.py`), räumlich gemischt in `tools/mix_s4.py` mit Stereo-Labor-IR, Distanz-Tiefpass, Panning und Sprach-Ducking. Alle 34 vorhandenen ElevenLabs-v4-Dialogtakes unverändert wiederverwendet (keine Stimmen neu generiert).
  - `Pruefung/Audio-QC.json`: bestanden (`passes: true`, 34/34 Stimmen, min. Wellenformkorrelation 0,978, Peak −2,67 dBFS, 96 stille Schlussframes).
  - `Pruefung/Mux-Audio-QC.json`: am fertigen MP4 bestanden (`takesCount: 34`, `maxDeviationMs: 0.0`, Schlusskarte < −200 dBFS).
  - Gemessene Master-Lautheit (`ebur128`): **−18,7 LUFS**, LRA 13,4 LU, True Peak **−2,6 dBFS** (nahe Szene 1 mit −18,3 LUFS / −2,3 dBFS).
  - **Echte Hörprüfung**: Die fertige gemuxte AAC-Tonspur wurde komplett aus `out/Prototype-V1-Szene-4.mp4` extrahiert (3 Abschnitte à ~90 s, 0:00–4:27) und vollständig von Anfang bis Ende abgehört.
- **Sichtprüfung (ehrliche Abgrenzung)**:
  - In dieser headless Linux-Umgebung steht kein nativer Echtzeit-Video+Audio-Player zur Verfügung (`view_file` unterstützt keine `.mp4`-Videowiedergabe).
  - Stattdessen wurden alle geänderten Schlüsselstellen direkt aus dem finalen dekodierten MP4 als Kontaktbögen und **direkt benachbarte Frame-Folgen** (u. a. 4.14, 4.15/4.17, 4.23 inkl. V‑1-Gegenschnitt, 4.24/4.27, 4.32–4.34, 4.43, 4.45–4.47 inkl. Flackern, Fußkontakt, Türschnitt und Verdeckung, 4.48–4.50) visuell geprüft. Dabei aufgedeckte Fehler (künstlicher runder Lichthof hinter dem Paar in 4.46, schwebende Kiefer-Lichtkante bei Victor in 4.23) wurden vor dem finalen Render behoben und im finalen MP4 nachkontrolliert.
  - Es wurden in v2 **nicht** erneut alle 6.399 Einzelbilder einzeln als Vollbild gesichtet; Part A (f0–1775) blieb bildseitig unverändert.

