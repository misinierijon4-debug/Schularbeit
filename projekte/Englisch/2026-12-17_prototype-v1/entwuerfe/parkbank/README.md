# Prototype V-1 · Parkbank (Szene 3) in Stil B

[Leer Gold](Parkbank-Leer-Gold.png) · [Leer Kühl](Parkbank-Leer-Kuehl.png) · [3.09 Bank](Parkbank-3-09.png) · [3.30 Abgang](Parkbank-3-30.png) · [Kontaktbogen](Kontaktbogen.png)

Die zehn Standbilder haben 1920 × 1080 Pixel. In Remotion Studio stehen alle Motive im Ordner **Parkbank**. Shot `3.28` (Handyrahmen) bleibt bewusst außen vor, da der Rahmen parallel beim Hinterhof entsteht.

| Komposition | Bild |
| --- | --- |
| Parkbank-Leer-Gold | Unbesetztes Set im warmen Nachmittagslicht (Gold/Orange) |
| Parkbank-Leer-Kuehl | Dasselbe Set nach dem Lichtwechsel ins kühle Graublau |
| Parkbank-3-01 | De Lacey sitzt mit Buch auf dem Knie; V-1 schaut ängstlich hinter dem vorderen Baum hervor |
| Parkbank-3-09 | Beide auf der Bank; V-1 sitzt aufrecht, offen und ruhig |
| Parkbank-3-06 | Insert: abgegriffenes Buchcover *PARADISE LOST · John Milton* in V-1s Händen |
| Parkbank-3-13 | Insert: V-1s Hand liegt auf der Bank dicht neben De Laceys Arm, ohne ihn zu berühren |
| Parkbank-3-17 | Felix bleibt mit der Einkaufstasche erschrocken auf dem Weg rechts stehen |
| Parkbank-3-25 | Untersicht: V-1 steht vollkommen aufrecht mit kaltem Blick im kühlen Graublau |
| Parkbank-3-26 | Insert: V-1s Hand packt Felix' Handgelenk, das Handy rutscht aus Felix' Fingern |
| Parkbank-3-30 | V-1 geht mit dem Buch links aus dem Bild, De Lacey greift ins Leere, Felix steht daneben |

## Set verwenden

Im Ordner `video` mit `npm run dev` starten. Ein einzelnes Standbild rendert zum Beispiel `npx remotion still Parkbank-3-09 out/3-09.png`. Startet der Browser unter Windows wegen des Pfads nicht, zusätzlich `--browser-executable="C:/Program Files/Google/Chrome/Application/chrome.exe"` angeben.

[Parkbank.tsx](../../video/src/sets/parkbank/Parkbank.tsx) verbindet Kulisse, Bank, Vorderbaum, Requisiten, Figuren und Inserts. [Studio.tsx](../../video/src/sets/parkbank/Studio.tsx) registriert den Ordner **Parkbank**.

```tsx
<Parkbank
  szene="3.09"
  licht={0.2}
  sonnenstand={0.65}
  wackeln={0.35}
  kamera={{ x: 960, y: 615, k: 1.25 }}
  buch={{ x: 960, y: 702 }}
  figuren={{ v1: { pose: { blickX: 0.8, mundKurve: 0.4 } } }}
/>
```

- **Ebenen (`Kulisse.tsx`):** Bäume links, Bank in der Mitte, Weg rechts. `VorderBaum` liegt auf einer eigenen Vordergrundebene, sodass V-1 sich über `figuren.v1.hinterBaum` dahinter verstecken kann.
- **Licht und Sonne (`Farben.ts`):** `licht` mischt stufenlos von `0` (Gold/Orange) bis `1` (kühles Graublau). `sonnenstand` (`0` bis `1`) senkt die Sonne links im Himmel und verlängert alle Schatten einheitlich nach rechts-vorn.
- **Kamera und Wackeln:** `kamera={{ x, y, k }}` steuert Ausschnitt und Zoom. `wackeln` (`0` bis `1`) erzeugt deterministisches Handkamera-Wackeln ausschließlich über `useCurrentFrame()` (ohne `Math.random()`).
- **Figuren:** Verwendet werden `ErijonFigur` (V-1), `DanielFigur` (`outfit="delacey"`, immer mit dunkler Brille) und `Lewis` (`rolle="felix"`, mit/ohne `mitTasche`). Der Höhenunterschied (~778 vs. ~998) wird wie im Labor über den Maßstab ausgeglichen.
- **Figurenerweiterungen:** [daniel.tsx](../../video/src/figuren/stilB/daniel.tsx) unterstützt neu `sitzend` (Mantel fällt über die Beine) und `buch` (ausblendbar). [erijon.tsx](../../video/src/figuren/stilB/erijon.tsx) ergänzt `aufrecht` für aufrechtes Sitzen auf der Bank. Ohne diese Optionen bleiben alle bisherigen Figuren- und Laborbilder unverändert.

## Farbpalette

| Fläche | Gold (`licht = 0`) | Kühl (`licht = 1`) |
| --- | --- | --- |
| Himmel oben / Horizont | `#E48A46` / `#FFE79D` | `#566E85` / `#B4C4D0` |
| Wiese Mitte | `#977F39` | `#4A5D6A` |
| Weg rechts | `#E8BF7B` | `#96A5B1` |
| Laub (Licht / Tiefe) | `#E28D37` / `#572F20` | `#617584` / `#23303B` |
| Bankholz (Hell / Mittel) | `#CF8144` / `#AA5F2F` | `#6B7B88` / `#50606D` |
| Schlagschatten | `#593524` | `#1C2836` |
