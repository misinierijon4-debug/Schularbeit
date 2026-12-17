# Prototype V-1 · Szene 4 – The Reversal

Eigenständiges lokales Remotion-Projekt. Basis: Originalfiguren und Labor aus `video-feinschliff`; die Dateien von Szene 1–3 und GitHub bleiben unverändert. Szene 3 entsteht separat beim Agenten von Erijon. Alle 51 Einstellungen nach `../drehbuch.md` werden bei 1920×1080 und 24 fps gebaut. Montage und projektweiter Musik-/Effektdurchgang bleiben getrennt.

## Produktion und Wiederanlauf
- Vier unabhängig bearbeitete Bildblöcke: 4.01–13 (`PartA`), 4.14–26 (`PartB`), 4.27–39 (`PartC`), 4.40–51 (`PartD`). `NightLab` hält Bühne, Licht und Bildsprache zusammen. Die Blöcke erhalten die tatsächlichen Frame-Zeiten aus dem Ton.
- Zwei Aufgaben sind getrennt: Produktion und unabhängige Bildprüfung. Vor Freigabe: jeden decodierten Frame als PNG sichern. Automatische Prüfung ist keine Sichtprüfung; echte Betrachtungsbereiche und Restlücken schriftlich ausweisen. Funde mit Einstellung/Frame melden, Bewegungen und Anschlüsse in Sequenzen nachprüfen.
- Alle 34 englischen Dialogzeilen stehen in `lines-source.json`, Rollen wie in Szene 1/2, derselbe deutlich deutsche Akzent als Regie und ElevenLabs v4. Erijons projektbezogene Klonfreigabe steht in der Projektübergabe. Pro Zeile nur ein Auftrag. `audio-ledger.jsonl` ist die Quelle für den tatsächlichen Status. Vor jeder neuen Bestellung nach ID prüfen; offene Sessions abrufen, fertige Downloads wiederverwenden. Der reine Atemzug S4-X1 wird als lokaler Foley umgesetzt.
- Exporte, Sichtungsbilder und Ton unter `out/` bzw. `public/audio/` nicht ins gemeinsame Repo schreiben, wenn nicht ausdrücklich beauftragt. Original-Takes im Projekt behalten. Keine Fotos oder Zugangsdaten ins Paket.
- Alle 34 v4-Dialogtakes liegen lokal und wurden decodiert. `tools/mix_s4.py` erstellt 6.399 zeitlich abgestimmte Frames (4:26,625), Cue-Liste plus Stereo-Mix. Finale schwarz/weiße Schriftkarte bleibt vollständig still. Der aktuelle Zahlenstand dient als Prüfreferenz und kann nach einer Schnittentscheidung aktualisiert werden.

## Zwischenstand · 17.12., 21:53 Uhr
- Part A: Kieferlicht, Schritte am Stuhl und Körperdrehung nach dem Buchaufschlag überarbeitet. Neue Bilder in Prüfung.
- Part B: Handgelenk und Kabelkontakt korrigiert, Telefon ohne Überschneidung mit dem Rechner neu platziert. Full-HD-Blockrender läuft.
- Part C/D: Ältere Prüfexports decodiert. Finale prüft die Lichtkontinuität nach dem Stromausfall, die Laptop-Verdeckung und die Gang-/Türüberlagerung. Noch keine Freigabe.
- Vor der Lieferung werden eingefrorene 1080p-Blöcke mit exakten Framezeiten gemuxt und als finale Datei neu erfasst; Markierungen von Probeexports zählen nicht zur finalen Sichtung.

## Bild- und Tonprüfung · 21:58 Uhr
- Part A/B/C werden als 1080p24-Bildblöcke separat gerendert. Auf die bestätigten Hashes warten; der alte B-1080 und der alte C-1080 sind als überholt benannt. Das V-1-Kantlicht in der Scene-4-Kopie ist inzwischen gedämpft. Part D wird am Türabgang noch korrigiert.
- Starttitel hat leise Tasten-Foley exakt beim Aufschreiben. Der Handyton liegt auf dem ersten Tischkontakt (4.14 +173); der V-2-Puls sitzt auf den zwei Helligkeitsspitzen (4.19 +5/+37). 34 Dialoge, keine nachträgliche Sprachsynthese. Aktuelle Tonprüfung grün inkl. 96 stille Schlussframes.
- Finale Sichtung: A f0–1014 Künstler, f1015–1250 Koordination, f1251–1775 Bildprüfer; B 4.14–19 unabhängige Sichtung, 4.20–26 Künstler; C Künstler und unabhängige Sichtung der Handübergänge; D f4992–5647 Koordination, f5648–6398 Künstler. Nicht geprüfte Bilder niemals als geprüft zählen. Der Bildabgleich über vier Teilarchive übernimmt nur gezählte Befunde exakt identischer Bilder, kein Abhören.
- Technische Audiokontrolle nachgeholt: ca. −19,3 LUFS, echter Peak −3,1 dBFS. Foley-Kontaktpunkte für Finale: Taste +14 in 4.45, versetzte Schritte im Türabgang 4.47, Türschluss +85/+86. Akzent/Sprachregie wurde an die freigegebenen v4-Stimmen angelegt; Hörabnahme bleibt getrennt.

## Zusammenbau · 22:04 Uhr
- Part A und C jeweils komplett gerendert und bildweise gesichtet (zusammen 2.990 Frames). Part D exakt 1.407 Full-HD-Frames; 4.40–4.43 gesichtet, Schlussblock in Prüfung. Korrektur des Türabgangs ist in der aktuellen D-Datei enthalten.
- Letzter B-Nachtrag: In 4.15 fehlen im B-R2 beim Gegenschnitt f1996–2384 zwei vorher anwesende Zuhörer; dasselbe schwächere Problem in 4.17 f2472–2604. Nur diese beiden Bilderbereiche neu. B-R2 nicht zur Übergabe verwenden. B-R3 wird erst nach echter Sichtung übernommen; bereits gesehene R2-Frames dürfen nur mit identischem dekodiertem RGB-Hash übertragen werden.
- Nach B-R3: vier geprüfte Bildblöcke ohne Bild-Neukodierung plus Mix zusammensetzen. Anschließend den Bildabgleich über `tools/s4_frame_review.py combine`, außerdem `tools/qc_s4_mux_audio.py` am endgültigen MP4. 34 exakte Einsätze, Schlusskarte still. Schlussprojekt und Video in den Chat liefern, nichts ins Repo hochladen.
- Vollfassung gemuxt: 1920×1080/24p, 51 Einstellungen, 6.399 Bildframes, 4:26,625, eine Stereo-AAC-Spur. Die MP4-Tonprüfung verglich 34 Takes mit ihrer jeweiligen Quellwellenform; maximaler gemessener Startversatz 0 ms. Schlusskarte ist still. Keine Hörbehauptung zum Akzent.
- B korrigiert an den beiden Gegenschnitten, D jetzt mit echter Aussparung hinter Tisch und Stuhl; die neuen Bilder sind separat überprüfbar. Die anderen Bilder wurden ohne Bild-Neukodierung eingesetzt; Freigabe über kombinierte RGB- und Sichtungsnachweise.

## Abnahme · 22:13 Uhr
- 51 Einstellungen vollständig in Full HD. 6.399/6.399 Bilder des MP4 exakt mit den gesichteten Teilfassungen abgeglichen. Jedes Bild gesichtet, kritische Animationen in benachbarten Sequenzen und ausgewählten Original-PNGs. Keine offenen technischen oder visuellen Befunde im Prüfumfang.
- Der Schluss bleibt nach dem Stromausfall absichtlich dunkel. Die Figurendarstellung ist stilisierte 2D-Animation. Die Tonspur ist technisch abgeprüft; die Gesamtfilm-Mischung bleibt separat.

## Überarbeitung v2 (`prototype-v1/szene-4-v2`)
- **Sound-Überarbeitung (Hauptschwerpunkt)**: Alle synthetischen Platzhalter-Geräusche wurden durch 24 gezielt über ElevenLabs Sound Effects erzeugte Effekte (`public/audio/sfx/`, Skript `tools/generate_sfx_elevenlabs.py`) ersetzt und in `tools/mix_s4.py` mit Laborraum-Hall (Stereo-IR), Distanz-Filterung, Panning und Sprach-Ducking auf den sichtbaren Bildkontakt gelegt (u. a. Laborraumton, Tasten/Enter, Buchaufschlag, Telefonübergabe, V‑2-Hochlauf/LED-Pulse, Kabelkontakt & Abrissfunke, Stuhlstoß, Jackengriff, stimmloses Zittern/Atmen, Stromausfall mit Trafonachlauf, Fluchtschritte, Schiebetür, Laptop-Klappe, 96 stille Schlussframes). Alle 34 ElevenLabs-v4-Dialogtakes blieben unverändert (0 ms Versatz). Master-Lautheit: −18,7 LUFS, True Peak −2,6 dBFS.
- **Bild, Schauspiel und Kontinuität**:
  - `PartBRig.tsx` / `PartDTurn.tsx`: 3/4-gedrehte Köpfe (`BenD`, `ErijonD` mit `expressive`-Modus für Part B) und Körper-Yaw statt starrer Frontalansichten; lesbareres Laptop-Unterlicht in 4.48–4.49.
  - `PartB.tsx`: 4.14–4.17 mit klaren Blickachsen, Zuhörerreaktionen und durchgängig sichtbaren Figuren auf beiden Gegenschnitten; 4.23 mit sichtbarem Sicherheitsverlust Victors und motiviertem 2,6-s-Reaktionsschnitt auf V‑1 (`f394–456`); 4.24 mit sauberem Griff-/Steckerkontakt direkt an der V‑2-Buchse.
  - `PartC.tsx`: 4.27 mit 2-Frame-Funkenstoß und Kamerarückstoß; 4.32–4.34 mit spürbarem Vorwärtsdruck beim Stoß, sauber weggeführter Jacke/Hand (ohne schwebende Hand auf der Brust) und kühler Kontrollverschiebung.
  - `PartD.tsx` / `PartDMacro.tsx`: 4.43 beat-synchrones Spiel zwischen V‑1 und Victor; 4.45 Enter-Tasten-Bestätigungsglow; 4.46 elektrisches Doppel-Flackern, explizit gesetzte Weltkoordinaten-Schritte (ohne Schuh-Rutschen und ohne Sprung zu 4.47) bei opaker Tisch-/Stuhlverdeckung; 4.47 mit Victors Blickwendung zur Tür und besserer Handy-Lesbarkeit im dunklen Labor; 4.49 mit klar akzentuiertem Schluss-Bogen von Nähe zu kalter Kontrolle.
- **Export & Rekonstruktion**: Die vollständige Full-HD-MP4 (`ce4d40d6bdd8f14df25b5e302da816b9d42ac3bc468b74e64fc1645aa8924243`, 33.167.676 Bytes) ist in `Export/` (6 Teile + `original.json`) verpackt und lässt sich jederzeit per `python3 tools/assemble_original.py` nach `out/Prototype-V1-Szene-4.mp4` zusammensetzen. Details zu Sicht- und Hörprüfung stehen in `Pruefung/PRUEFSTAND.md`.

