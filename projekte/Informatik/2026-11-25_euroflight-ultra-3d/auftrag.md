# Auftrag

| Punkt | Angabe |
|---|---|
| Fach | Informatik (Programmierprojekt) |
| Klassenstufe / Schulform | nicht angegeben |
| Thema | „EuroFlight Ultra 3D“ – realistischer 3D-Flugsimulator für ganz Europa als Web-App |
| Art der Arbeit | Software-Projekt (HTML5, CSS3, JavaScript, Three.js) |
| Format | lauffähige Web-App (`app/`) + Einzeldatei `EuroFlight-Ultra-3D.html` |
| Einzel- oder Gruppenarbeit | nicht angegeben |

## Aufgabenstellung (Kurzfassung der Vorgaben)

- Three.js per CDN, WebGL-Renderer mit `antialias`, `powerPreference: 'high-performance'`, **`logarithmicDepthBuffer: true`**
- ACES-Filmic-Tonemapping, sRGB, weiche Schatten (PCFSoft), Schattenfrustum wandert mit dem Flugzeug
- Prozeduraler Himmel, Nebel passend zur Tageszeit, 4 Modi: Tag, Sonnenuntergang, Nacht, Sturm/Regen
- Prozedurale Texturen: Landebahn (Reifenabrieb, Mittellinie, Piano Keys, Nummern), Wasser, Landschaft, Stadtlichter
- InstancedMesh-Wolken, Kondensstreifen, Reifenqualm, Nachbrenner mit Punktlicht
- 4 Kameraansichten (3D-Cockpit mit Live-PFD/MFD, HUD bei Militärjets; Außen; Kabine/Flügel; Tower/Vorbeiflug)
- 14 Flugzeuge mit animierten Rudern, Fahrwerk, Lichtern und realistischen Leistungsdaten; 6-DoF-Flugphysik mit Stall, Bodeneffekt, Bremsen
- Klappen 0/15/30, Fahrwerk, Luft-/Radbremse, Autopilot (Kurs, Höhe, Zielflughafen), Zeitraffer 1×/2×/4×/8×
- Europa-Karte mit Küsten und Gebirgen, ≥ 25 Großflughäfen mit Bahnen, Rollwegen, Terminals, Tower mit Radar, geparkten Flugzeugen und PAPI
- KI-Flugverkehr; interaktive Karte (Ziel setzen, auf der Bahn starten, Landeanflug 5 NM)
- Synthetischer Sound (Web Audio), Touch-Steuerung für iPad/Handy, Tastatur am Desktop
- Alle UI-Texte auf Deutsch, vollständiger Code ohne Platzhalter

## Besondere Vorgaben

- Regeln zur KI-Nutzung: bitte die Vorgaben der Schule beachten – das Projekt wurde mit Claude Code (KI) erstellt.
