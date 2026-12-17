# Merkmale der Darsteller (Vorlage für die Figuren)

Hier steht, woran man die fünf im Film wiedererkennen soll. Die Fotos und Videos selbst sind
**nicht** im Repo (nur lokal in `referenzfotos/`, nie committen, nie an externe Dienste geben).
Die Merkmale von Erijon (V-1) stehen in `UEBERGABE.md`, Abschnitt 5.

Für jede Person gilt: Die Figur trägt in beiden Rollen dieselben Erkennungsmerkmale (Frisur,
Brille, Gesicht). Nur das Kostüm wechselt (siehe „Characters, outfits & expressions“ in
`drehbuch.md`). Gezeichnet wird alles in **Stil B – Flächengrafik**; die verbindlichen Regeln
stehen in `entwuerfe/stile/stil.md`.

## Duc (VANCE, Investor / BYSTANDER 1)

Grundlage: zwei kurze Handyvideos (17.12.2026): draußen vor einem Gebäude in Daunenjacke und
im Schulflur mit Selfie-Nahaufnahmen. In beiden Videos ist er die Hauptperson (vom Nutzer
bestätigt). Dazu kommen zwei Fotos: ein sauberes Porträt vor weißem Hintergrund und ein
Nachtfoto. Das Porträt ist die beste Vorlage für die Proportionen. Im Flur-Video sind noch zwei weitere Personen zu sehen. Die sind hier nicht
beschrieben.

Achtung: Die Nahaufnahmen sind mit der Frontkamera aus kurzer Entfernung gefilmt. Dabei wirken
Nase und Mitte des Gesichts größer und das Gesicht länger, als sie sind. Für Proportionen die
halbnahen Bilder nehmen (Flur-Video ca. 3,0–3,8 s, Außen-Video ca. 1,7–2,0 s).

**Erkennungsmerkmale, nach Wichtigkeit**

1. **Brille:** rechteckig mit leicht gerundeten Ecken, mittelgroße Gläser, Kunststoffrahmen
   in durchscheinendem Grau mit leichtem Blaustich (oben etwas dunkler). Die Brille ist sein
   stärkstes Merkmal und gehört in beiden Rollen dazu.
2. **Haare:** schwarz, dicht, **wellig und zerzaust** (auf dem Nachtfoto fast lockig),
   mittellang. Die Form ist ein breiter Mopp wie ein Pilz: oben eine eher flache Kuppel, am
   breitesten auf Brillenhöhe, deutlich breiter als das Gesicht. Ein dichter **Pony fällt in
   welligen Strähnen bis zu den Augenbrauen** und geht in der Mitte leicht auseinander.
   Seitlich bedecken die Haare die Schläfen und laufen auf Brillenhöhe in Spitzen nach außen
   aus; die Ohren schauen darunter hervor. Nichts gegelt.
3. **Lachen:** sehr breites, offenes Grinsen, bei dem man die oberen Zähne sieht. Die Augen
   werden dabei zu schmalen Halbmonden. Er lacht in den Videos viel; das ist typisch für ihn.

**Gesicht**

- Form: länglich, schlanke Wangen, **kantiger Kiefer mit deutlichem Kieferwinkel** und
  eckigem Kinn, kein Babyspeck. Ein rundes, weiches Kinn lässt die Figur weiblich wirken
  (Rückmeldung vom Nutzer), deshalb ist die Kieferlinie scharf gezeichnet.
- Augen: dunkelbraun, schmale Mandelform, Oberlid ohne sichtbare Lidfalte. Brauen dunkel und
  gerade, meist halb unter dem Pony.
- Nase: gerade, eher lang, breite Nasenflügel.
- Mund: mittelbreit, Lippen eher voll. Über der Oberlippe ein ganz dünner, leichter Bartflaum
  (im Stil höchstens andeuten).
- Haut: hell bis mittel, warmer, leicht beiger Ton.

**Statur und Haltung**

- Schlank, eher schmale Schultern, lange Arme. Wie groß er im Vergleich zu den anderen ist,
  lässt sich aus den Videos nicht sicher sagen.
- Sehr lebhaft: große Gesten, zeigt mit dem Finger, lehnt sich zur Kamera, tanzt und
  albert herum.

**Kleidung in den Videos** (nur als Hinweis auf seinen Stil; im Film trägt er die Kostüme aus
dem Drehbuch)

- Schwarzer Langarmpullover mit kleinem hellem Logo auf der Brust, graue weite Jeans.
- Draußen: schwarze glänzende Daunenjacke mit Kapuze, weiße Jogginghose.
- Markenlogos nicht in die Figur übernehmen.

**Hinweise für seine zwei Rollen** (die Rollen bleiben wie im Drehbuch, es geht nur darum,
wie die Figur gezeichnet wird)

- **VANCE** (Investor, Anzug, glänzende Uhr): Brille und Pony bleiben. Vance schaut
  trocken, gelangweilt und überheblich. In den Videos lacht Duc fast nur, so einen Ausdruck
  gibt es dort nicht. Die Figur braucht deshalb zusätzlich die Ausdrücke `gelangweilt` und
  `ueberheblich` (siehe Drehbuch), die man nicht vom Video abschauen kann.
- **BYSTANDER 1** (Hoodie, Cap, Handy hoch): Hier passt seine echte, verspielte Art. Die Cap
  so zeichnen, dass Pony und Brille sichtbar bleiben, zum Beispiel nach hinten gedreht.
  Alternative: nur die Kapuze. Sonst erkennt man ihn nicht.

**Umsetzung in Stil B (umgesetzt in `video/src/figuren/stilB/duc.tsx`)**

Bilder: `entwuerfe/Duc_Figurenblatt_StilB.png`, `entwuerfe/Duc_Kopf_StilB.png`,
`entwuerfe/Duc_als_Vance_im_Labor_StilB.png`. Stills in Remotion: `Figurenblatt-Duc-B`,
`Kopf-Duc-B`, `Labor-Duc-B`.

- **Silhouette:** Was ihn erkennbar macht, ist die Kopfform: eine einzige Haarfläche als
  zerzauster Mopp mit welligen Büscheln (Umriss abwechselnd Spitze und Kerbe, jede Kante leicht
  gebogen), am breitesten auf Brillenhöhe. Vorne ein dichter Pony mit Mittelscheitel bis knapp
  über die Brauen. Von Erijon unterscheidet ihn die Mopp-Form mit Pony über der ganzen Stirn
  und die Brille, nicht der Unterschied zwischen Locken und glatt.
- **Brille:** zwei rechteckige Flächen mit leicht gerundeten Ecken als Rahmen, dazu ein
  schmaler Steg. Die Gläser bleiben ungefüllt. Höchstens ein kleiner heller Lichtreflex
  pro Glas als eigene Fläche, damit man die Brille auch klein erkennt. Der Rahmen muss mit
  dem Kopf mitgehen (Neigung, Drehung). Die Augen sitzen dahinter und blinzeln normal.
- **Augen:** schmaler als bei Erijon, flache Mandelform ohne Lidfalte. Beim Lachen werden sie
  zu Halbmonden (eigene Mundform-Kombination „breites Grinsen“ mit sichtbarer oberer
  Zahnreihe als heller Fläche).
- **Gesicht:** etwas schmaler und länger als Erijons Grundform, gerade Wangen, kantiger
  Kiefer (Kieferwinkel auf Mundhöhe), eckiges Kinn. Eine flache Schattenfläche an der rechten
  Kieferseite betont die Kieferlinie. Brauen dick und gerade, Lippen eher schmal gezeichnet,
  kräftiger Hals.
- **Körper:** schlanker als Erijon, schmalere Schultern, längere Arme.
- **Farben (Tag):** Haut `#E59C66` (etwas gedämpfter und goldener als Erijons `#EF9B67`),
  Schatten `#BF6443`, Lippen `#C47250`, Haare `#17181F` (kühles Blauschwarz statt Erijons
  Violettschwarz `#211D33`), Glanzsträhnen `#3A3F52`, Brillenrahmen `#6E7686`. Die Werte sind
  geschätzt, nicht gemessen: Im Flur-Video färbt das gelbe Licht die Haut deutlich wärmer,
  draußen wirkt sie heller und neutraler. Nachts werden alle Töne wie bei Erijon ins
  Nachtschema aus `stil.md` übertragen.

## Daniel (BYSTANDER 2 / DE LACEY, blinder Lehrer)

Grundlage: drei Fotos vom Nutzer (17.12.2026), alle abends mit Blitz bzw. Kunstlicht. Auf
zwei Fotos sind noch andere Personen zu sehen. Die sind hier nicht beschrieben. Das Blitzlicht
macht rote Augen und die Haut rosiger; die Augenfarbe ist deshalb nur grob zu erkennen.

**Erkennungsmerkmale, nach Wichtigkeit**

1. **Haare:** mittelbraun mit helleren, goldbraunen Strähnen, **wellig bis lockig**,
   mittellang. Oben Volumen, an den Seiten bis zu den Ohren, hinter den Ohren kringeln sich die
   Spitzen nach außen. Die **Stirn ist größtenteils frei**; vorne fallen ein paar Locken hinein,
   auf seiner rechten Seite (links im Bild) tiefer. Auf einem Foto sind die Haare nach hinten
   geschoben.
2. **Gesicht:** länglich, hohe Stirn, deutliche Wangenknochen, **kantiger Kiefer** und klares
   Kinn.
3. **Augen und Brauen:** tief liegende Augen mit etwas schweren Lidern (wirkt entspannt,
   leicht verschlafen), Lidfalte sichtbar. Brauen gerade, kräftig, hellbraun, tief über den
   Augen.

**Weitere Merkmale**

- Nase: lang und gerade, runde Spitze. Am Nasenflügel ist auf einem Foto vielleicht ein
  kleiner Stecker zu sehen; das ist nicht sicher und wird nicht gezeichnet.
- Mund: volle Lippen, mittelbreit, oft ein geschlossenes, leicht schiefes Lächeln.
- Ohren: stehen etwas ab und sind gut zu sehen.
- Haut: hell, rosig (die hellste Haut der bisherigen Figuren).
- Statur: sportlich, breite Schultern, kräftiger Hals und Arme.
- Kleidung auf den Fotos: schwarzes T-Shirt, schwarze Hose. Logos nicht übernehmen.

**Hinweise für seine zwei Rollen**

- **BYSTANDER 2** (Hoodie, Cap, Handy hoch): spöttisch, lacht V-1 aus, springt erschrocken
  zurück. Damit man ihn neben Bystander 1 (Duc) sofort unterscheidet: ziegelroter Hoodie statt
  Ocker und Cap mit Schirm nach vorne statt nach hinten. Die Locken schauen seitlich und vorne
  unter der Cap heraus.
- **DE LACEY** (dunkle Brille, Mantel, altes Buch): gleiches Gesicht, damit das Publikum sieht,
  dass dieselbe Person erst grausam und dann gütig ist (so steht es im Drehbuch). Runde dunkle
  Brille, die Augen sind nicht zu sehen; die Gefühle laufen über Brauen, Mund und Kopfhaltung.
  Er wird nicht älter gezeichnet.

**Umsetzung in Stil B (umgesetzt in `video/src/figuren/stilB/daniel.tsx`)**

Bilder: `entwuerfe/Daniel_Figurenblatt_StilB.png`, `entwuerfe/Daniel_Kopf_StilB.png`,
`entwuerfe/Bystander_1_und_2_StilB.png`. Stills in Remotion: `Figurenblatt-Daniel-B`,
`Kopf-Daniel-B`, `Bystander-B`.

- **Haare:** eine Fläche mit runden, welligen Bögen (Funktion `locken` in `teile.tsx`), freie
  Stirn mit Lockenrand, links im Bild tiefer. Hellere Bogenstücke als Glanz.
- **Gesicht:** Kieferwinkel auf Mundhöhe, eckiges Kinn, eine Schattenfläche an der rechten
  Wange und Kieferseite. Augen mit Lidfalte und brauner Iris, gerade Brauen tief darüber.
  Nase als lange Schattenfläche, volle Lippen, große Ohren mit Schatten innen.
- **Körper:** breitere Schultern und dickere Arme als Duc.
- **Farben (Tag):** Haut `#F2B08A`, Schatten `#D27B5C`, Haare `#5B3A25`, Glanz `#8C5F3D`,
  Brauen `#4A2E1E`, Iris `#7A5236`, Lippen `#DE8577` / Oberlippe `#C9665A`. Hoodie `#A8473D`,
  Mantel `#B98A52`. Die Werte sind geschätzt: Alle Fotos haben Blitz oder warmes Kunstlicht.
  Nachts gilt das Nachtschema aus `stil.md`, die Haare etwas heller (`#1B2440`), damit sie sich
  von schwarzen Haaren abheben.
