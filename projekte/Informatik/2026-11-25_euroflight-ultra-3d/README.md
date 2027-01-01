# EuroFlight Ultra 3D

Ein 3D-Flugsimulator für ganz Europa, der komplett im Browser läuft (HTML5, CSS3, JavaScript und
Three.js r160 per CDN). Alles wird per Code erzeugt: Gelände, Texturen, Flugzeuge, Wolken, Cockpits
und Sound. Es gibt keine Bild- oder Audiodateien.

## Starten

| Weg | So geht's |
|---|---|
| **Einzeldatei** | `EuroFlight-Ultra-3D.html` per Doppelklick im Browser öffnen (Chrome, Edge, Firefox, Safari). Internet wird für Three.js vom CDN gebraucht. |
| **Web-Server** | Ordner `app/` auf einen Webserver legen (z. B. GitHub Pages, Netlify) oder lokal: `cd app && python3 -m http.server` und dann `http://localhost:8000` öffnen. |
| **iPad / iPhone** | Die gehostete Seite in Safari öffnen, *Teilen → Zum Home-Bildschirm*. Dann läuft sie im Vollbild und das Querformat wird empfohlen. |

Die Einzeldatei wird aus den Quelldateien erzeugt mit: `cd app && node build.mjs`.

## Steuerung

| Funktion | Tastatur | Touch |
|---|---|---|
| Nicken / Rollen | W/S bzw. ↑/↓ · A/D bzw. ←/→ | virtueller Steuerknüppel links |
| Seitenruder | Q / E | (am Boden: Knüppel seitlich = Bugradsteuerung) |
| Schub | Shift / Strg (auch Bild↑/Bild↓, +/−) | Schubregler rechts, oberer orangefarbener Bereich = Nachbrenner |
| Fahrwerk · Klappen · Bremse · Luftbremse | G · F · B · X | Tasten rechts |
| Kamera · Autopilot · Karte · Hangar · Wetter | C · Z · M · H · V | Tasten rechts |
| Zeitraffer · Landescheinwerfer · Pause | T · L · P | Tasten rechts |
| Wetter direkt | 1 Tag · 2 Sonnenuntergang · 3 Nacht · 4 Sturm | Wetter-Taste |
| Blick drehen / Zoom | Maus ziehen / Mausrad, Doppelklick = zurücksetzen | wischen / zwei Finger |

Wie in den meisten Simulatoren gilt: **W/↑ drückt die Nase nach unten, S/↓ zieht sie hoch.** In den
Einstellungen (Wetter-Taste) lässt sich das umkehren.

## Was drin ist

- **Grafik:** WebGL mit `logarithmicDepthBuffer` (kein Z-Fighting), ACES-Tonemapping, sRGB, weiche
  Schatten, deren Frustum mit dem Flugzeug mitwandert. Dazu ein prozeduraler Himmel mit Sonne,
  Sonnenglühen, Sternen und Mond, Höhennebel, Wasser-Shader mit Sonnenspiegelung, instanzierte
  Wolkenfelder, Regen, Blitze, Kondensstreifen, Reifenqualm und Nachbrennerflammen mit Punktlicht.
- **Europa:** Küstenlinien (Großbritannien, Irland, Iberien, Italien, Skandinavien, Griechenland,
  Türkei, Nordafrika, Inseln), Alpen, Pyrenäen, Karpaten, Skanden und weitere Gebirge mit
  Schneegrenze je nach Breitengrad. Das Gelände nutzt Quadtree-LOD und wird nachts von Städten und
  Straßen beleuchtet.
- **28 Flughäfen** an ihren echten Positionen mit realitätsnaher Bahnanordnung. Dazu gehören
  Bahnmarkierungen (Piano Keys, Nummern, Aufsetzzone, Reifenabrieb), Rollwege, Vorfeld, Terminal
  mit Fluggastbrücken, geparkte Flugzeuge, Tower mit drehendem Radar, Hangars und Bäume sowie die
  komplette Befeuerung: Rand-, Mittel- und Schwellenfeuer, Anflugbefeuerung mit Lauflicht und
  **PAPI**, das je nach Anflugwinkel rot oder weiß leuchtet.
- **14 Flugzeuge:** A380, 747-8, A350-1000, Concorde, An-225, Beluga XL, G650, Cessna 172,
  Eurofighter, F-22, F-35, SR-71, B-2 und A400M. Alle haben bewegliche Ruder, Klappen und Spoiler,
  einfahrbares Fahrwerk (die Cessna hat ein festes), drehende Fans und Propeller sowie Positions-,
  Blitz- und Landelichter.
- **Cockpits:** Airbus-Cockpit (Sidestick), Boeing-Cockpit (Steuerhorn), Cessna mit G1000-artigem
  Glascockpit und Kampfjet-Kanzel. Die Live-Anzeigen sind PFD (künstlicher Horizont, Geschwindigkeits-
  und Höhenband, Variometer, ILS-Ablagen), ND/MFD (Karte mit Flughäfen, Route, Verkehr/TCAS) und EICAS.
  Militärflugzeuge haben zusätzlich ein grünes HUD mit Flugbahnvektor.
- **Flugphysik (6-DoF):** Schub mit Höhen- und Machzahl-Abhängigkeit, Auftrieb nach Anstellwinkel
  und Klappen, Widerstand (induziert, Fahrwerk, Klappen, Spoiler, Wellenwiderstand), Strömungsabriss
  mit Warnung und abkippender Nase, Bodeneffekt, Rad- und Bugradmodell, harte Landung und Absturz.
  Die Drehungen werden mit Quaternionen berechnet, dadurch gibt es keinen Gimbal-Lock.
- **Autopilot:** hält Kurs, Höhe und Geschwindigkeit. Mit gesetztem Ziel fliegt er den
  Endanflugpunkt an, beginnt rechtzeitig den Sinkflug, fängt LOC und G/S ein, fährt Klappen und
  Fahrwerk aus und landet automatisch mit Abfangen.
- **KI-Verkehr:** Flugzeuge starten, kreisen in Warteschleifen, fliegen mit Kondensstreifen und
  landen.
- **Sound:** Web Audio API, das heißt Triebwerke (Tonhöhe folgt der Drehzahl), Nachbrenner, Wind,
  Rollgeräusch, Fahrwerk, Reifenquietschen, Stall-Warnung, Overspeed, Donner und GPWS-Ansagen über die
  Sprachausgabe des Browsers. Die Ansagen sind wie im echten Cockpit auf Englisch.

## Technik und Projektaufbau

```
app/
├── index.html      # Oberfläche, Import-Map für Three.js
├── style.css       # Touch-first-Layout, iOS-Safe-Areas
├── build.mjs       # erzeugt ../EuroFlight-Ultra-3D.html
└── js/
    ├── main.js     # Initialisierung, Spielschleife, Spawns, GPWS
    ├── physics.js  # Atmosphäre, 6-DoF-Flugmodell, Autopilot, ILS-Berechnung
    ├── terrain.js  # Höhenkarte, Quadtree-LOD, Wasser, Stadtlichter
    ├── sky.js      # Himmels-Shader, Tageszeiten, Wolken, Regen, Blitze
    ├── airports.js # Bahnen, Texturen, Gebäude, Befeuerung, PAPI
    ├── layout.js   # Bahn- und Terminal-Geometrie der Flughäfen
    ├── models.js   # prozedurale Flugzeugmodelle
    ├── cockpit.js  # 3D-Cockpits, PFD/ND/EICAS/HUD
    ├── camera.js   # 4 Kameraansichten
    ├── audio.js    # synthetische Sound-Engine
    ├── traffic.js  # KI-Flugverkehr
    ├── effects.js  # Partikel, Nachbrenner-Shader
    ├── ui.js       # Touch/Tastatur, Karte, Hangar
    ├── data.js     # Geodaten, Flughäfen, Flugzeugdaten
    └── util.js     # Mathe, Rauschen, Projektion
```

## Grenzen und Hinweise (ehrlich angegeben)

- **Maßstab:** Europa ist waagerecht im Maßstab **1 : 5 gestaucht**, damit Streckenflüge in
  vernünftiger Zeit möglich sind. Die Flughäfen und Bahnen selbst sind 1 : 1, die Höhen sind real.
  Der Flug Frankfurt–München dauert deshalb mit einem Airliner nur etwa 5 Minuten.
- Die Küstenlinien und Gebirge sind von Hand vereinfacht (einige hundert Stützpunkte). Sie sind
  erkennbar, aber nicht kartengenau.
- Die Flughafenpositionen und Höhen sind real. Bahnrichtungen und -längen sind gerundet und die
  Abstände der Bahnen zueinander geschätzt. Terminal und Tower sind stark vereinfacht und werden
  automatisch platziert.
- **Flugzeugdaten:** Länge, Spannweite, Startmasse, Schub und Geschwindigkeiten sind gerundete
  öffentliche Herstellerangaben. Die aerodynamischen Beiwerte (Widerstand, Auftriebsanstieg usw.)
  sind **geschätzt** und so abgestimmt, dass Anflug-, Abhebe- und Höchstgeschwindigkeiten realistisch
  ausfallen. Es ist ein Spiel- und Lernsimulator, kein zertifiziertes Trainingsgerät.
- Die Darstellung der Flugzeuge ist vereinfacht und trägt eine fiktive „EuroFlight“-Lackierung.
- Für Three.js wird eine Internetverbindung gebraucht (CDN jsDelivr), außerdem ein Browser mit
  WebGL 2 und Import-Maps (Safari ab 16.4).
