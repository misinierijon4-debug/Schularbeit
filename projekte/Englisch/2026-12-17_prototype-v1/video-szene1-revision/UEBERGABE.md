# Prototype V-1 · Szene 1 Revision
Eigenständige Kopie des neuesten GitHub-Quellstands `video-feinschliff-akzent`. Original und Szenen 2–4 werden nicht bearbeitet. Szene 4 ist separat abgeschlossen und geliefert. In dieser Änderung sind alle durchgehenden Labormerkmale, Figuren, Takes und Schnitte zu bewahren. Ziel: bessere Bewegungen, Hände und Blickachsen, geschichtete Laborbühne, klare Lade-/Fehleranzeigen, präzise Geräusche. Kein Gesamtscore, keine GitHub-Änderungen.
 
## Fester Zeit- und Tonanker
- Die native Quellkomposition `TheCreation` dauert 3.727 Frames bei 24 fps. Der Originalexport kann wegen seiner Exportumwandlung 30 fps haben. Beim Abgleich per Zeitstempel umrechnen und keine 30-fps-Frame-IDs als Quellframes behandeln.
- `src/Schnitt.ts` und `zeiten.json` stammen aus der neuesten Akzentfassung. Sämtliche Originalaufnahmen wiederverwenden, keine neue Sprachgeneration. Originaler Dialogschnitt (insbesondere doppeltes „Ours“ entfernt) und Pause beibehalten.
- Originales `public/geraeusche/labor.wav` aus dem Repo geprüft: elf Sekunden, 24 kHz mono. Die exakt zugehörige Referenzvideo-Datei und 15 vorhandene MP3s wurden auf Erijons Desktop im konkreten Projektordner gefunden; private Übertragung und SHA-Prüfung laufen.
- Remotion-Code ist eigenständig, `node_modules` zur lokalen Prüfung nur separat verlinkt. Die normale Still-CLI kommt an die lokale Netzwerkschnittstelle in diesem Rechner nicht heran. Für den Offline-Renderer die SVG/Grafik und 1.07/1.18 genauso mitprüfen; einzelne Übergänge nicht stillschweigend weglassen.
 
## Aufteilung
- Frühe Figurenanimation: Einstellungen 1.01 bis 1.11, außer Anzeige-UI.
- Spätes Schauspiel: 1.12–1.17 und 1.19–1.24, 1.18 UI.
- Labor, Licht und Vordergrundtiefe separat unter `src/sets/labor`. Bedienanzeigen über eigene UI-Komponente und klare Schnittstellen. Gemeinsame Dateien nur in abgesprochenen, nicht überlappenden Blöcken schreiben.
- Audio getrennt mischen, vorhandene Stimmen und Timing sichern. Fehlende Einzeltakes bei vorhandenem Original-MP4 zuerst aus bester autorisierter Quelle auffinden, nicht neu erzeugen. Danach unabhängige Bildprüfung der echten Exportframes. Wie bei Szene 4 echte Sichtung, Originalgröße und Echtzeitprüfung unterscheiden.
 
## Übergabe
Erijon will erst beim fertigen Ergebnis eine Nachricht. Zwei private Originale (geprüfte MP4 und kompaktes Projektarchiv), kein öffentliches Teilen oder Push. Falls der Chat das Datei-Limit erreicht, private, verifizierte Library-Links im selben Chat senden. Bei noch offenem Bild- oder Tonbefund keinen Prüfstatus erfinden.

## Zusammenbau · 22:35 Uhr
- Überarbeitung als vollständige 24-fps-Szene gerendert. 1.03 erhielt anschließend einen klareren, gebogenen Abwehrgestus mit sichtbarem Abstand zum Monitor. Nur die 295 Bilder f340–634 ersetzt; Schnitte an nachgewiesenen H.264-Schlüsselbildern. Die übrigen 3.432 kodierten Bildpakete stimmen bitgenau. Keine Bildrate geändert.
- Vorläufig gesicherte Ziel-Datei für Bildprüfung: `out/Prototype-V1-Szene-1-Ueberarbeitet.mp4`, Datei-SHA-256 `8122a6b1080c37090273e8307ef00e5d7948cc11af80955199973e9d2b30e814`. Die Vorgänger-MP4 bleibt reiner Vergleich; keine ältere Datei irrtümlich verschicken.
- Alle 15 vorhandenen Akzenttakes weiterverwendet; 17 markierte Stimm-/Atemstellen des echten AAC-Exports auf zeitlichen Nullversatz abgeglichen. Der Stereo-Mix hat abgestimmte Schritte, Tür, Tasten, Stuhl, Luft/Oberflächen und dynamische Labortöne. Keine neue Sprachaufnahme und keine behaupte Hörprüfung. Vor Versand volle tatsächliche Bildprüfung des richtigen Hashs abschließen.

## Lokal weiterarbeiten
- Im Archiv liegt der Videoexport unter `Export/`, der durchgemischte Ton unter `public/ton/Szene1.wav` und die 15 ursprünglichen Takes unter `public/stimmen/`. Nur für die autorisierte Filmproduktion verwenden.
- `npm ci` und `npm run dev` öffnen die Remotion-Vorschau. In einem System mit librsvg, FFmpeg und Node kann `node tools/render_scene1.cjs --width 1920 --jobs 3 --backend librsvg --audio public/ton/Szene1.wav --output out/Prototype-V1-Szene-1.mp4` die lokale Offline-Fassung neu rendern. Für native Bildprüfung `python3 tools/s1_frame_review.py build <MP4> --role revision --out <neuer-Prüfordner>`. Die Offlineausgabe beansprucht keine allgemeine Pixelparität mit Chromium.

## Neuer Export R2
- Die Bildprüfung des ersten Masters fand eine zu helle Trennung zwischen Vances Hose und Jacke beim Stoß in 1.17 und beim Abgang in 1.21. Ein schmaler Überlappungsbereich hält beide Kleidungsstücke in diesen Bewegungen sichtbar verbunden. Kontakt, Timing und Türmechanik sind unverändert.
- Aktueller Export: `Prototype-V1-Szene-1-Ueberarbeitet-R2.mp4`, SHA-256 `f6fb7d1ac7e27a11bc6a412551eddf2fb07e0cdb1e63802ab8b1869e2b978a68`; 1920 × 1080, 24 fps, 3.727 Bilder, 155,292 Sekunden. 3.216 Bildpakete außerhalb der beiden Korrekturfenster und 7.281 Audiopakete sind mit dem vorher geprüften Export bitgleich. Im tatsächlichen R2 die 17 Stimmereignisse erneut technisch abgeglichen, maximal 0 ms Versatz. Kein erneuter ElevenLabs-Aufruf.
- Bildprüfung abgeschlossen: alle 3.727 Bilder gesehen, 3.208 RGB-identische Sichtungen aus dem ersten Prüflauf nachvollziehbar übernommen, alle 519 Bilder der geänderten Stellen und Schnittränder erneut am exakten R2-Export visuell geprüft. Kurze native Bildfolgen bestätigen Stoß, Schritt und Türschließbewegung. Die letzte Ärmelkante ist in genau einem Bild vor dem Schließen wegen niedrigem Kontrast weniger klar, in der Bildfolge aber durchgehend von der Tür verdeckt. Keine offenen Bildfehler. Der Tonsynchronitätsnachweis ist technisch; keine subjektive Hörprüfung behauptet.
