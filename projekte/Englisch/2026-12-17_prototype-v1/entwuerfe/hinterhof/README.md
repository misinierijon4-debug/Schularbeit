# Prototype V-1 · Hinterhof (Szene 2) in Stil B

[Kontaktbogen](Kontaktbogen.png) · [Leer](Hinterhof-Leer.png) · [2.01](Hinterhof-2-01.png) · [2.02](Hinterhof-2-02.png) · [2.04](Hinterhof-2-04.png) · [2.05](Hinterhof-2-05.png) · [2.06](Hinterhof-2-06.png) · [2.09](Hinterhof-2-09.png) · [2.13](Hinterhof-2-13.png) · [2.14](Hinterhof-2-14.png)

Alle neun Standbilder haben 1920 × 1080 Pixel. In Remotion Studio liegen sie im Ordner **Hinterhof**. Der [Kontaktbogen](Kontaktbogen.png) zeigt alle neun Motive im 3×3-Raster.

| Komposition | Shot / Motiv |
| --- | --- |
| `Hinterhof-Leer` | Unbesetztes Set, Metalltür geschlossen |
| `Hinterhof-2-01` | 2.01 · Tür offen, Assistant in der Tür, V-1 vorne am Boden (ab Brust, tief im Bild) |
| `Hinterhof-2-02` | 2.02 · Victor in der Tür, kalter Blick auf V-1 am Boden |
| `Hinterhof-2-04` | 2.04 · Bystander 1 (Duc) und Bystander 2 (Daniel) von rechts, weiße Handylichter treffen V-1 an der Tür |
| `Hinterhof-2-05` | 2.05 · Blick durch Bystander 1s Handy im 9:16-Rahmen, schief, LIVE-Badge, Zuschauerzahl und Reaktionen |
| `Hinterhof-2-06` | 2.06 · Nahaufnahme von V-1 mit erzwungenem Lächeln, weit offenen ängstlichen Augen und Handylichtern von rechts |
| `Hinterhof-2-09` | 2.09 · Insert: V-1s Hände halten das aufgehobene Handy vorsichtig hin wie ein Geschenk |
| `Hinterhof-2-13` | 2.13 · POV: V-1s Blick auf seine schmutzigen Hände vor nassem Asphalt (wiederverwendbar für Shot 1.07) |
| `Hinterhof-2-14` | 2.14 · Nahaufnahme von V-1 am Boden, traurig, Blick nach unten |

## Set und wiederverwendbare Komponenten verwenden

Im Ordner `video` mit `npm run dev` starten. Ein einzelnes Standbild entsteht z. B. mit `npx remotion still Hinterhof-2-04 out/2-04.png`. Falls Windows den langen Browserpfad nicht starten kann, zusätzlich `--browser-executable="C:/Program Files/Google/Chrome/Application/chrome.exe"` angeben.

```tsx
<Hinterhof
  szene="2.04"
  offen={0}
  wackeln={0.35}
  handylicht
  kamera={{ x: 960, y: 540, k: 1 }}
  figuren={{
    v1: { x: 618, pose: { blickX: 0.9 } },
    bystander1: { x: 1215, lachen: 0.8 },
  }}
/>
```

- [Hinterhof.tsx](../../video/src/sets/hinterhof/Hinterhof.tsx) verbindet Architektur, Figuren, Handkamera und Handylichter. `offen` (0 bis 1) steuert die Metalltür, `kamera` (`x`, `y`, `k`) den Ausschnitt, `wackeln` (0 bis 1) die deterministische Handkamera-Drift über `useCurrentFrame()` (ohne `Math.random`), `handylicht` die halbtransparenten Lichtflächen und `figuren` Position, Maßstab, Pose sowie Ausblenden (`aus`) aller fünf Figuren. Ben und Lewis (~998 hoch) werden wie im Labor über den Maßstab gegenüber Erijon, Duc und Daniel (~778 hoch) ausgeglichen.
- [Gasse.tsx](../../video/src/sets/hinterhof/Gasse.tsx) zeichnet die graublaue Ziegelwand (Ziegel nur angedeutet), die schwere Metalltür links der Mitte mit Einblick in den Labor-Flur, die Mülltonnen rechts und den nassen Asphalt mit wenigen flachen Spiegelungen.
- [Handyrahmen.tsx](../../video/src/grafiken/Handyrahmen.tsx) liegt als eigene Grafikkomponente für Szene 2 und Szene 3 vor: 9:16-Handyumriss zentriert im 16:9-Bild, Hintergrund unscharf und abgedunkelt, roter Punkt mit `REC` und laufendem Timer; mit `live={true}` zusätzlich `LIVE`-Badge, steigende Zuschauerzahl und Reaktionen. Der gefilmte Inhalt wird als `children` übergeben.
- [Haende.tsx](../../video/src/sets/hinterhof/Haende.tsx) enthält `V1HaendePOV` (für Shot 2.13 mit `schmutzig={true}` und `<AsphaltPOV />`, später mit `schmutzig={false}` und hellem Labor-Hintergrund für Shot 1.07 wiederverwendbar) sowie `V1HaendeHandy` für Shot 2.09.
- [Studio.tsx](../../video/src/sets/hinterhof/Studio.tsx) registriert alle neun Standbilder im Ordner **Hinterhof**.

## Farbpalette

| Fläche | Farbwert |
| --- | --- |
| Ziegelwand | `#6C7989` (Andeutungen `#7A8899` / `#596676`) |
| Betonsockel | `#4C5868` |
| Metalltür & Rahmen | `#333F4E` / `#4A596B` / `#212A36` |
| Nasser Asphalt | `#3F4A59` / `#323B49` |
| Flache Spiegelungen | `#5E7084` / `#798DA2` |
| Mülltonnen | `#2D3B46` / `#434F5E` |
| Akzente | Handylicht `#FFFFFF` (halbtransparent), REC/LIVE `#E63946` |

Alle Formen folgen [Stil B](../stile/stil.md) und dem [Drehbuch](../../drehbuch.md) ohne Konturen, Verläufe oder Texturen.
