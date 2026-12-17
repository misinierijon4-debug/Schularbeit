# Prototype V-1 · Labor in Stil B

[Tag](Labor-Tag-Gruppe.png) · [Nacht](Labor-Nacht-Gruppe.png) · [Vergleich](Labor-Vergleich.png) · [Kontaktbogen](Kontaktbogen.png)

Die sieben Standbilder haben 1920 × 1080 Pixel. Der Vergleich stellt beide Gruppenbilder in voller Auflösung nebeneinander. In Remotion Studio stehen alle acht Motive im Ordner **Labor**.

| Komposition | Bild |
| --- | --- |
| Labor-Tag-Gruppe | 1.01 mit Vance an der Tür, V-1 im Stuhl, Victor am Revers und dem Assistant am Rechner |
| Labor-Nacht-Gruppe | 4.07 nach V-1s Auftritt von links. Das Buch liegt auf dem Tisch. |
| Labor-Tag-Leer und Labor-Nacht-Leer | Unbesetztes Set bei gleicher Kamera |
| Labor-V1-Nahaufnahme | Geschlossene Augen vor dem Erwachen |
| Labor-Schreibtisch | Detailansicht mit Initialisierung bei 64 % als Displaybeispiel |
| Labor-Finale | 4.32 unmittelbar nach dem Stoß. Victor trägt noch den Blazer. Das Kabel ist abgezogen und die LED ist erloschen. |
| Labor-Vergleich | 3840 × 1080 Pixel |

## Set verwenden

Im Ordner `video` mit `npm run dev` starten. Ein Standbild lässt sich zum Beispiel mit `npx remotion still Labor-Tag-Gruppe out/tag.png` erzeugen. Falls Windows den langen Browserpfad nicht öffnen kann, zusätzlich `--browser-executable="C:/Program Files/Google/Chrome/Application/chrome.exe"` verwenden.

[Labor.tsx](../../video/src/sets/labor/Labor.tsx) verbindet Raum, Figuren und Tisch. [Studio.tsx](../../video/src/sets/labor/Studio.tsx) registriert die Ansichten. Beispiel für eine weitere Einstellung innerhalb einer Remotion-Komposition

```tsx
<Labor
  szene="4.07"
  offen={0.45}
  led="puls"
  display="> V-2: hello?"
  kamera={{ x: 1200, y: 465, k: 1.6 }}
  figuren={{ victor: { x: 1275, pose: { blickX: -1 } } }}
/>
```

- [Raum.tsx](../../video/src/sets/labor/Raum.tsx) enthält Raum, Tür und Stuhl. `offen` reicht von 0 bis 1. `dunkel` wählt das Nachtlicht, `palette` überschreibt die Raumfarben. `decke` schaltet die Deckenfelder unabhängig.
- `stuhl={{ x: 960, y: 0, k: 1 }}` verankert den Stuhl mittig. Die sitzende Figur folgt ihm. Bei `stuhl={false}` die Figur bei Bedarf separat ausblenden. 1.01 und 4.32 teilen die Kamera mit Mittelpunkt (960, 540) und Zoom 1.
- `figuren` steuert `vance`, `victor`, `assistant` und `v1` über Fußpunkt x/y, Maßstab k, pose und aus. Die vier Originalmodelle nutzen zwei unterschiedliche Grundhöhen. Die Maßstäbe gleichen sie nach Bildtiefe aus. Die Sitzvarianten von Ben und Erijon verwenden angewinkelte Beine. Der Tisch verdeckt den Assistant teilweise.
- [Tisch.tsx](../../video/src/sets/labor/Tisch.tsx) enthält Tisch, Laptop und Box. `lampe` schaltet den Lichtkegel, `winkel` dreht den Schirm in Grad. `display` akzeptiert Text, SVG-Inhalt auf 170 × 99 Einheiten oder null. `buch` und `kabel` blenden die Requisiten ein. `led` akzeptiert an, aus, blinken und puls. Die Zeitsteuerung nutzt useCurrentFrame und interpolate. Standbilder zeigen Frame 0.
- In 4.07 wartet das Terminal auf eine Eingabe. Die Initialisierung als eigener Insert folgt im Drehbuch erst später. Die Standbilder legen keine Dialogzeiten fest.

## Farbpalette

| Fläche | Tag | Nacht |
| --- | --- | --- |
| Wand | `#EDF6F2` | `#101B38` |
| Paneele | `#CEE7E7` | `#0A1229` |
| Metall | `#176580` | `#060E21` |
| Boden | `#B4DFE2` | `#1E3453` |
| Signallicht | `#00DFED` | `#60EFD9` |

Der Lampenkegel verwendet Ockerorange `#FFAC51`, der Bildschirm Mint `#76FFCF`. Alle Formen sind eigene SVG-Grafiken aus dem Projekt. Grundlage sind [Stil B](../stile/stil.md) und das [Drehbuch](../../drehbuch.md). Die früheren Stilbilder bleiben als historische Entwürfe erhalten.
