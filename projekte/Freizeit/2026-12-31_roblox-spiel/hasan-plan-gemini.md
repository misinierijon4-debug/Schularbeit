> **Überholt.** Es gilt `plan-hasan-show.md`. Die Karussell-Fassung mit der Blickregel war den Spielern zu langweilig.

# Hasans Kirmes (Level 2) – Erweiterter Spielplan: „Nicht wegschauen“

**Kurz gesagt:** Vier dunkle Fahrgeschäfte einschalten, Hasan mit dem Blick festnageln – bis am Ende das Licht ausgeht und die Regel nicht mehr gilt.

Dieser Plan baut auf [`hasan-neu-plan.md`](hasan-neu-plan.md) auf und nutzt die fertige Kirmes-Karte (`karte/kirmes/`), Hasans fertiges 3D-Modell samt 20 Animationen (`src/shared/HasanPosen.luau`), den Intro-Film (`src/client/FilmKirmes/`) und die Musik (`src/client/Kirmes/Musik.luau`). Alles, was Revision 30 kaputtgemacht hat (Textaufgaben, Bilder merken, Tafeln vergleichen, Symbol-Rufe, Abstimmung im Zirkuszelt), fliegt restlos raus.

## Warum die Fabrik Spaß macht – und was die Kirmes daraus lernt

In Level 1 (Schokoladenfabrik mit Alan) begreift man in drei Sekunden ohne Anleitung: *Licht an, Gefahr hören, laufen oder verstecken, Freund retten, ab zum Tor.*
Genau diese Klarheit bekommt jetzt Hasans Kirmes – aber mit einem **völlig eigenen Gefühl**:

- **Fabrik (Alan):** *Lauf oder versteck dich* (Hektik, Verstecken, Ablenken).
- **Kirmes (Hasan):** *Schau hin – und verlier ihn nicht aus den Augen* (Nervenkitzel, Schatten, Teamwork im Dunkeln).

### Feste Spielregeln für das Handy (gelten überall)

- **Steuerung:** Nur **Laufen** (linker Daumen), **Umsehen** (rechter Daumen), **Taschenlampe** (direkt am Anfang am Kassenhaus geholt, danach immer in der Hand – ein kleiner Knopf zum An-/Ausmachen reicht) und **ein einziger Aktionsknopf** unten in der Mitte (`ProximityPromptStyle.Custom`, genau wie in `src/client/Anzeige.luau`), der nur erscheint, wenn man ihn wirklich braucht (Kurbeln, Schieben, Einsteigen, Schalter ziehen, Retten, Tor aufdrücken). Kein Springen, kein Ballwerfen, kein Rühr-Kreis, kein Symbol-Menü.
- **Sicht & Tempo:** Ego-Sicht, sehr dunkel, kein Springen. Normales Gehen: `13` Studs/s. Im Finale bekommen alle automatisch Flucht-Tempo (`24`–`26` Studs/s), ohne dass man einen extra Renn-Knopf drücken muss.
- **Text:** Höchstens **ein kurzer Satz gleichzeitig** auf dem Bildschirm, immer auf Deutsch und Französisch. Jedes Ziel findet man auch ohne Text über **Licht und Geräusche**.
- **Kindgerecht:** Unheimliche Holzmasken, Puppen, Stille, Schatten und kühler Nervenkitzel – **keine Verletzungen, keine Körperteile, kein Blut, keine leidenden Kinder**.
- **Handy-Technik:** Die vorhandene Karte bleibt weit unter dem Limit von **9.000 Bauteilen** (aktuell 27 von max. 40 Lichtern, nur 2 von max. 12 Schattenlichtern). Keine zusätzlichen Spiegel-Kameras, höchstens 40 Partikel gleichzeitig.

---

## 1. Die 3 größten Schwächen des bisherigen Plans – und wie wir sie beheben

Der Entwurf in `hasan-neu-plan.md` trifft mit „Nicht wegschauen“ und den vier Fahrgeschäften genau den richtigen Nerv. Aber wenn man ihn auf echten Handys zu zweit, allein und zu viert durchspielt, zeigen sich **drei große Schwächen**:

### Schwäche 1: „Einer arbeitet, einer starrt“ lässt sich leicht austricksen – und wird dem Aufpasser schnell langweilig
- **Das Problem:** Wenn Hasan sich *nie* bewegt, solange ihn jemand anschaut, kann im Duo (oder erst recht zu viert!) einfach ein Spieler wie ein Stativ stehen bleiben und Hasan eine ganze Minute lang anstarren. Dann passiert **gar nichts mehr**. Der Aufpasser langweilt sich, der Arbeiter hat null Angst, und die ganze Spannung bricht zusammen.
- **Die Lösung (drei einfache Regeln ohne Text):**
  1. **Umgebungs-Blinzeln in jedem Fahrgeschäft:** Die Kirmes selbst zerschneidet euch immer wieder die Sicht! Am Karussell fahren die großen Pferde und die Mittelsäule durchs Bild; in der Geisterbahn flackert das Licht unter jedem Dachbinder aus; im Spiegelkabinett bricht die Sicht an den Wand-Ecken und einem reißenden Spiegel; am Riesenrad fährt die Stahlstrebe durch den Scheinwerfer-Kegel. Jeder kurze Schnitt reicht für einen trockenen Walzerschritt von Hasan!
  2. **Hasans „Blinzel-Druck“ ab Fahrgeschäft 3:** Starrt jemand Hasan länger als **7 Sekunden ohne Unterbrechung** an derselben Stelle an, klackt sein Holzkiefer und die nächste Lampe flackert **0,8 Sekunden** dunkel – genau in diesem Wimpernschlag rückt er vor oder wechselt die Seite. Man kann ihn also nicht für immer einfrieren.
  3. **Aktive Rollen für beide:** Niemand steht nur herum. Wer Wache hält, muss sich mitbewegen (ums Karussell mitlaufen, rückwärts im fahrenden Geisterbahnwagen zielen, an den Spiegeln entlanggehen oder oben im Riesenrad den Scheinwerfer schwenken).

### Schwäche 2: „Hasan ist nur im Spiegel zu sehen“ funktioniert technisch auf dem Handy so nicht – und die halbe fertige Karte bleibt leer
- **Das Problem:** Roblox kann auf Handys keine echten Spiegelungen darstellen (das steht auch schon in `plan-kirmes.md`). Echte Render-Kameras je Spiegel würden Handys sofort ruckeln lassen. Außerdem stehen in `karte/Kirmes.rbxm` schon zehn liebevoll gebaute Bereiche – wenn der ganze Platz zwischen den vier Fahrgeschäften nur dunkler Leerlauf ist, verschenken wir die beste Grusel-Kulisse (Kassierer-Puppe, 16 Pappfiguren, Budengasse, Autoscooter, Zirkuszelt, Wagenburg, 12 Verstecke).
- **Die Lösung:**
  1. **Der Handy-Spiegel-Trick (0 Extra-Kameras!):** Im `Spiegelkabinett` (`karte/kirmes/hallen.luau`) gibt es bereits einen vorderen Gang (`X 44..65`) und einen hinteren Gang (`X 66..84`) mit 4 großen Spiegelscheiben genau dazwischen (`X = 65,2`). Wir machen diese Scheiben zu halbdurchsichtigem Dunkelglas: Der **echte Hasan im vorderen Gang ist unsichtbar** (man hört nur seine Holzschuhe und sieht einen schwachen Bodenschatten), aber **auf der Rückseite des Glases läuft sein sichtbares Spiegelbild genau gespiegelt mit!** Schaust du auf das Spiegelbild in der Scheibe, erstarrt der echte Hasan genau so, als würdest du ihn direkt ansehen. Das kostet fast null Leistung und fühlt sich an wie echte Magie!
  2. **Keine Extrarätsel in den Nebenbereichen – aber sie leben:** Wir bleiben eisern bei **vier** Fahrgeschäften (wenige starke Ideen!). `Budengasse`, `Autoscooter`, `Zirkuszelt` und `Wagenburg` sind Abkürzungen mit Verstecken, Auslöser für unheimliche Momente auf dem Weg und Fundorte für die freiwilligen Geschichten-Zettel.

### Schwäche 3: Die Gefangen-Regel („auf dem Pferd warten“) und der „Falsche Freund“ haben Frust- und Solo-Löcher
- **Das Problem:**
  - Wer am Riesenrad oder in der Geisterbahn gefangen wird und dann am Karussell auf einem Pferd sitzt, muss **15 bis 30 Sekunden warten**, bis der Freund quer über den Platz gerannt kommt. Nur zuschauen verstößt gegen unsere feste Regel und nervt Kinder sofort.
  - Wenn Hasan nach dem Fang direkt neben dem Pferd stehen bleibt, kann der Freund niemanden retten.
  - Im **Einzelspiel** wäre „gefangen = sofort Runde vorbei“ nach 9 Minuten extrem frustrierend – und einen Mitspieler für den „Falschen Freund“ gibt es allein gar nicht.
- **Die Lösung:**
  1. **Aktiver Gefangener am Karussell:** Du sitzt mit Holzmaske auf einem der 8 Karussellpferde (Blick durch die zwei Augenlöcher der Maske, genau wie im Intro-Film!). Weil das Pferd dich leicht erhöht im Kreis dreht, siehst du den halben Platz – und **immer wenn dein Masken-Blick über Hasan streicht, friert er kurz ein!** Mit dem einen Aktionsknopf („Glocke“ / „Sonner“) läutest du die Karussellglocke, schickst einen goldenen Lichtimpuls zum Freund und verkürzt die Rettungszeit (von 3 s auf 1,5 s). Nach jedem Fang zieht Hasan sich wie Alan in der Fabrik **8 Sekunden** in den Schatten zurück, damit Rettung immer fair bleibt.
  2. **Nie ewig warten & faires Einzelspiel:** Jeder Spieler hat **3 Masken-Chancen** (kleine Holzmasken oben rechts, wie die 3 Tropfen in der Fabrik).
     - **Zu zweit / zu viert:** Holt dich ein Freund vom Pferd (Aktionsknopf, 1,5–3 s), kostet das **keine** Chance. Schafft es niemand innerhalb von **15 Sekunden**, rüttelst du dich automatisch selbst los – das kostet 1 Chance. Erst wenn **alle gleichzeitig** auf Pferden sitzen (oder niemand mehr frei ist), ist die Runde verloren.
     - **Allein:** Du sitzt nur **4 Sekunden** auf dem Pferd, tippst 3-mal auf den Aktionsknopf, wirfst die Maske ab (1 Chance weg), und Hasan weicht 8 Sekunden zurück. Erst bei 0 Chancen ist die Runde verloren.
  3. **Der Falsche Freund funktioniert auch allein – und hat echte Gefahr:** Zu zweit trägt er das Aussehen deines Mitspielers (ohne Taschenlampe!), **allein trägt er dein eigenes Aussehen** ohne Taschenlampe! Er steht still und winkt im Walzertakt. Er ist eine **Blick- und Lockfalle**: Kommt man ihm näher als 6 Studs, läuft ein glühender Riss durch sein Gesicht (`Hasan.riss()`), er platzt in Konfetti auf (`Enttarnt`) und nimmt dir für 2 Sekunden das Licht – genau die Zeit, die der echte Hasan für einen Schritt braucht!

---

## 2. Die vier Fahrgeschäfte – und wie die Karte genutzt wird

### Überblick über den Weg auf der vorhandenen Karte (`karte/kirmes/`)

```
                  [Wagenburg]     [Riesenrad (4)]     [Zirkuszelt]
                 (X -84..-40)      (X -22..22)        (X 42..74)
                                        |
                                    WegNord
                                        |
  [Geisterbahn (2)] -- WegWest -- [Karussell (1)] -- WegOst -- [Spiegelkabinett (3)]
    (X -84..-44)                   (X -16..16)                     (X 44..84)
                                        |
   [Autoscooter]                    WegSued                      [Budengasse]
   (X -84..-30)                         |                         (X 30..84)
                          [Kassenhaus]  |
                          (X -21..-11)  |
                                  [Haupttor (FINALE)]
                                    (X -14..14, Z 77)
```

Der Platz ist ein sauberer Ring um das Karussell. Nach jedem eingeschalteten Fahrgeschäft geht ein Stück Kirmeslicht an und **führt die Spieler mit Licht und Geräusch direkt zum nächsten Ziel**.

---

### Fahrgeschäft 1: Das Karussell – „Die erste Kurbel“

- **Ort auf der Karte:** `Karussell` in der Platzmitte (`X -16..16, Z -16..16`, `karte/kirmes/karussell.luau`). Drehbare `KarussellScheibe` mit 8 großen Holzpferden (`Pferd_1..8` auf Radius `9,75`), 2 `Schwanengondel` innen (Radius `5,9`), der Mittelsäule mit `SaeuleOrgel` vorn (`Z ≈ +3,3`), der `Zentrallampe` und 3 Außenlampen. Rundherum der Ringweg mit den 4 `Lichtmast`-Laternen (`±24, ±22`).
- **Was wir sehen:** Im kalten Mondnebel liegt das Karussell wie eine dunkle Insel. Nur die `Suedlampe` über der Stufe brennt. Direkt vorn an der alten Orgel (`SaeuleOrgel`) leuchtet eine goldene Handkurbel mit 4 dunklen Lampen-Segmenten darüber. Die 8 Pferde mit ihren geschnitzten Holzmasken stehen reglos und starren nach außen in die Dunkelheit.
- **Was wir tun:** An die Kurbel treten und den Aktionsknopf („Kurbeln“ / „Tourner“) halten. Sobald jemand kurbelt, **beginnt `KarussellScheibe` sich knarrend zu drehen** und die verstimmte Drehorgel setzt ein. Alle 25 % rastet ein Viertel fest ein (ein neuer Lampenkranz am Dach springt warm an – Fortschritt geht nie verloren!). Gesamte Kurbelzeit: ca. 28 Sekunden reines Kurbeln.
- **Was Hasan macht:** Er schleicht draußen am Ringweg (`Radius 22..26`) im dunklen Schatten auf das Karussell zu. Solange jemand ihn sieht, steht er stocksteif (`Ruhe`). **Aber die 8 großen Pferde, Stangen und die Mittelsäule drehen sich dauernd genau durch eure Sichtlinie!** Jedes Mal, wenn ein Pferdekörper Hasan für eine halbe Sekunde verdeckt, ertönt ein trockenes `Holzklack` und er steht 3 bis 4 Studs näher.
- **Der schlimmste Moment:** Bei **75 %** stolpert die Orgel kurz, die `Zentrallampe` geht für eine Sekunde aus – wenn sie wieder aufflackert, steht Hasan nicht mehr draußen am Ring, sondern **mitten auf dem Drehboden zwischen zwei Pferden** und fährt lautlos im Kreis auf euch zu (wie in `animation-hasan.md`: *„Am Karussell steht er still und lässt sich mitdrehen“*).
- **Beide Spieler (Duo):**
  - **Spieler A (Kurbler):** Steht an der `SaeuleOrgel` innen auf der Scheibe, dreht sich mit und kurbelt. Weil die Mittelsäule hinter ihm liegt, sieht er immer nur eine halbe Seite des Platzes.
  - **Spieler B (Ausguck):** Läuft auf dem festen Außenrand (`Podest`, Radius `14`) oder zwischen den Pferden mit, sucht Hasan mit der Taschenlampe und wechselt die Position, sobald ein Pferd oder die Säule die Sicht schneidet. Wenn Hasan auf seine Seite klettert, können beide blitzschnell die Rollen tauschen – ganz ohne Menüs.
- **Allein:** Auf dem festen Außenrand stehen **2 feste Karussell-Strahler** (Süd und Nord). Mit dem Aktionsknopf schaltet man einen Strahler ein – er wirft 10 Sekunden lang einen hellen Kegel über den Ring und hält Hasan darin fest. Währenddessen kurbelt man an der Orgel, hört am Flackern/Brummen, wann der Strahler ausgeht, lässt kurz los, schaut Hasan direkt an und schaltet den Strahler wieder an.
- **Zu dritt / zu viert:** Kurbelzeit etwas länger (~38 s), und ab 50 % taucht auf der gegenüberliegenden Seite des Rings der **Falsche Freund** auf und winkt – wer blind in die falsche Richtung starrt, lässt den echten Hasan durchschlüpfen.
- **Weg zum nächsten Ziel:** Bei 100 % strahlt das ganze Karussell golden auf, die Orgel klingt klar – und entlang von `WegWest` (`X -20..-42, Z -8`) springt eine Reihe kleiner Lämpchen an, die genau auf den **rot glimmenden `Schlund`** der Geisterbahn zeigen. Aus dem Maul hört man leises Schienenrattern.

---

### Fahrgeschäft 2: Die Geisterbahn – „Rückwärts durch den Schlund“

- **Ort auf der Karte:** `Geisterbahn` im Westen (`X -84..-44, Z -34..14`, `karte/kirmes/hallen.luau`). Eingang durch das riesige lachende Maul (`Schlund` bei `-42.8, -20`), Ausgang bei `-43.1, +2`. Innen liegt das 30 Studs lange `Gleis` (`X = -58, Z = -24..+6`) mit dem beweglichen `Geisterbahnwagen` (`Dreht = true`, darauf die `Sitzpuppe` mit Maske) und dem `Weichenhebel` (`Weiche` bei `-54.6, -22`). An der Trennwand (`X = -67.3`) hängen die 9 großen Wandmasken. Dahinter liegt der dunkle Hintergang (`X -84..-68`) mit 2 `Versteck`-Kabinen (`Requisitenkiste`, `Ausgangsbude`).
- **Was wir sehen:** Man tritt durch die Zähne des roten Schlunds in eine enge, pechschwarze Halle. Vor uns steht der rote `Geisterbahnwagen` auf den Schienen (`X = -58, Z = +2`, Richtung Norden gedreht). Am Heck brennt eine schwache Laterne. Links an der schwarzen Innenwand starren 9 riesige Holzmasken auf das Gleis. Am anderen Ende der Schiene (`Z = -22`) blinkt warm der große `Weichenhebel` neben dem Stromkasten.
- **Was wir tun:** Den Geisterbahnwagen die gesamte Schiene entlang von Süd (`Z = +2`) nach Nord (`Z = -22`) bis zum Stromkontakt schieben (Aktionsknopf „Schieben“ / „Pousser“ halten, Tempo ca. `2` Studs/s). Bei halber Strecke (`Z = -10`) klemmt die Bremse kurz (einmal kurz am Wagen lösen), und am Nordende zieht man den großen **`Weichenhebel`** (`-54.6, -22`) um – der Wagen rollt ratternd in den Stromkontakt und schaltet die ganze Geisterbahn an!
- **Was Hasan macht:** Kaum rollt der Wagen an, steigt Hasan hinter euch am Süd-Eingang (`Z = +8`) auf die Schienen und schleicht im Walzertakt genau hinter dem Wagen her. Jedes Mal, wenn der Wagen unter einem der 5 dunklen `Dachbinder` durchfährt (`Z = 2, -8, -18`), **flackern `Bahnlampe1` und die Wagenlaterne 1 Sekunde lang aus!** In diesem kurzen Schwarz macht Hasan einen großen Schritt nach vorn – oder verschwindet hinter der schwarzen Trennwand (`X = -68`), um plötzlich aus dem anderen Durchgang aufzutauchen!
- **Der schlimmste Moment:** Auf halber Strecke (`Z = -10`) **bleibt der Wagen mit einem metallischen Ruck stehen**, und beide Deckenlampen gehen aus (`BahnHalt`, Mechanik gibt es sogar schon in `Geisterbahn.luau`!). Für 3 Sekunden drehen sich alle Puppenköpfe an der Strecke mit einem langsamen Holzknarren von euch weg und starren in dieselbe dunkle Ecke. Als das Licht anspringt, **ist die Sitzpuppe, die eben noch auf dem anderen Platz im Wagen saß, verschwunden** – und steht reglos fünf Meter vor euch auf den Schienen. (Oder ist das Hasan?)
- **Beide Spieler (Duo):**
  - **Spieler A (Schieber):** Steht hinter/neben dem Wagen, schaut nach vorn ins dunkle Gleis und schiebt. Er sieht NICHT, was hinter seinem Rücken auf den Schienen lauert – er muss seinem Freund vertrauen!
  - **Spieler B (Rückwärts-Wache im Wagen):** Tippt den Aktionsknopf („Einsteigen“ / „Monter“) und **sitzt rückwärts im Geisterbahnwagen!** Während der Wagen ruckelnd vorwärts rollt, leuchtet er die Schienen hinter dem Wagen ab und nagelt Hasan mit dem Blick fest. Am Ende bei `Z = -22` springt Spieler B raus, um den `Weichenhebel` zu ziehen – in diesen 3 Sekunden muss Spieler A sich umdrehen und selbst Wache halten!
- **Allein:** Am Heck des Wagens sitzt ein **fester Rückscheinwerfer**. Ein Druck auf den Aktionsknopf schaltet ihn für 8 Sekunden ein und hält Hasan auf den Schienen fest, während man ein Stück nach vorn schiebt. Sobald die Lampe flackert und ausgeht, dreht man sich um, starrt Hasan direkt fest, startet die Lampe erneut und schiebt das nächste Stück – bis zum `Weichenhebel`.
- **Zu dritt / zu viert:** Spieler 3 (und 4) geht parallel durch den **dunklen Hintergang (`X -84..-68`)** hinter der schwarzen Trennwand, um dort den Strom-Unterbrecher an der Rückwand umzulegen, der die Bremse bei `Z = -10` löst. Hasan pendelt dabei zwischen Schiene und Hintergang, sodass beide Seiten wachsam bleiben müssen.
- **Weg zum nächsten Ziel:** Mit einem tiefen Brummen springen alle Geisterbahn-Lichter an, das Maul (`Schlund`) leuchtet jetzt warm-golden statt blutrot. Draußen quer über den Platz (`WegOst`, `X +25..+44, Z -8`) erwacht eine eiskalte, silberblaue Lichtspur zum **Spiegelkabinett**, begleitet von leisem Glasklirren.

---

### Fahrgeschäft 3: Das Spiegelkabinett – „Blick über Bande“

- **Ort auf der Karte:** `Spiegelkabinett` im Osten (`X 44..84, Z -34..6`, `karte/kirmes/hallen.luau`). Zwei Bögen im Westen (`X = 44`, bei `Z = -24` und `Z = -4`). Der vordere Raum (`X 44..65`) und der hintere Gang (`X 66..84`) werden von `WandSchwarz` (`X = 66, Z = -26..-2`) getrennt – genau davor stehen die **4 großen Spiegel (`X = 65,2` bei `Z = -23, -17.2, -11, -5`)**, dazu 3 Spiegel an der Nordwand (`Z = -33,2`), 3 an der Südwand (`Z = 5,2`) und 2 ganz hinten an der Ostwand (`X = 83,2`). Dazu 2 Verstecke (`Spiegelkabine` bei `79, -26`, `Vorhangnische` bei `49, 0.5`).
- **Was wir sehen:** Eine eiskalte, bläuliche Halle (`Spiegellampe1` & `2` in `gluehKalt`). Alles glänzt dunkel. Du hörst Hasans klackende Holzschuhe mitten im Raum – **aber wenn du dich umdrehst, ist der Gang leer!** Erst wenn dein Taschenlampenkegel über eine der großen dunklen Spiegelscheiben streicht, erstarrt dir das Herz: **Im Spiegel steht Hasan direkt hinter dir!**
- **So funktioniert der Handy-Spiegel-Trick (technisch simpel & butterweich):** Der echte Hasan ist im Spiegelkabinett für alle Augen fast unsichtbar (nur ein winziger Bodenschatten + laute 3D-Holzschritte). Gleichzeitig bewegt der Server eine sichtbare **Spiegel-Figur von Hasan** direkt hinter den halbdurchsichtigen Glasscheiben (`X = 65,2` und Wandspiegel), exakt gespiegelt zu seiner echten Position. **Schaust du auf das Spiegelbild von Hasan im Glas, zählt das genau wie direkter Blickkontakt – der echte Hasan friert sofort ein!**
- **Was wir tun:** Drei deutlich leuchtende, summende **Spiegel-Stromschalter** im Kabinett umlegen (Aktionsknopf je 3 Sekunden halten):
  1. Nordwand-Schalter bei `57.5, -32` (zwischen den Nordspiegeln),
  2. Südwand-Schalter bei `62.5, 4` (zwischen den Südspiegeln),
  3. Ostgang-Hauptschalter ganz hinten hinter der Trennwand bei `82, -14` (zwischen den 2 Ostspiegeln).
- **Was Hasan macht:** Er schleicht unsichtbar um die Trennwand (`X = 66`) herum und versucht, euch in den spiegel-losen Ecken (`Z = -28` und `Z = 0`, wo man um die Wand biegt) zu erwischen. Außerdem setzt ab hier sein **Blinzel-Druck** ein: Hält jemand sein Spiegelbild länger als 7 Sekunden am selben Glas fest, flackert `Spiegellampe1` kurz aus und er huscht zwei Spiegel weiter!
- **Der schlimmste Moment:** Du stehst vor einem der 4 Mittelspiegel (`X = 65,2`) und hältst Hasan im Glas fest. Plötzlich **reißt genau diese Scheibe mit einem scharfen Knacken** (`SpiegelRiss`-Effekt, kurz blind für 1 Sekunde). Wenn sich der Nebel im Glas lichtet, steht Hasan nicht mehr zwei Meter entfernt – **er drückt im Spiegel beide Hände von innen genau gegen das Glas vor deinem Gesicht**, während die Holzschritte hinter dir im echten Raum plötzlich verstummen.
- **Beide Spieler (Duo):**
  - **Spieler A (Spiegel-Wache):** Bleibt im vorderen Gang entlang der 4 großen Mittelspiegel (`X = 55..63`), folgt Hasans Spiegelbild von Scheibe zu Scheibe und hält ihn dadurch eingefroren – und sieht im Glas rechtzeitig, auf welcher Seite Hasan um die Trennwand will!
  - **Spieler B (Schalter-Läufer):** Läuft nacheinander zum Nord-, Süd- und schließlich durch die Lücke (`Z = -28` oder `Z = 0`) zum Ost-Schalter im Hintergang (`X 66..84`). Im Hintergang nutzt Spieler B die 2 Ostspiegel (`X = 83,2`), um sich selbst abzusichern, während Spieler A ihn für zwei Sekunden an der Ecke verliert.
- **Allein:** An der Westseite gegenüber den 4 Mittelspiegeln (`X = 52, Z = -14`) steht ein **fester Spiegel-Strahler**. Einschalten (Aktionsknopf) beleuchtet alle 4 Mittelspiegel 12 Sekunden lang hell und hält Hasan fest, solange sein Spiegelbild davor auftaucht. Du schaltest ihn ein, sprintest zum nächsten Schalter, sicherst dich an den Wandspiegeln mit der eigenen Taschenlampe ab und kehrst zurück, wenn der Strahler flackert.
- **Zu dritt / zu viert:** Ein vierter Schalter liegt an der `Spiegelkabine` (`79, -26`). Außerdem erscheint einmal kurz ein **zweites falsches Spiegelbild** (der Falsche Freund, der im Glas winkt) – nur das Bild mit dem trockenen Holzklacken aus der echten Richtung ist der echte Hasan.
- **Weg zum nächsten Ziel:** Beim dritten Schalter fluten alle 12 Spiegel in warmem Gold auf, die gruseligen Masken in den Rahmen erlöschen – und draußen hoch über den Dächern im Norden **springt der riesige Lichterkranz des Riesenrads an** (`24 Radbirnen` + `Nabenlampe` in 35 Studs Höhe). Man sieht ihn sofort von jedem Meter des Platzes!

---

### Fahrgeschäft 4: Das Riesenrad – „Der Scheinwerfer aus der Höhe“

- **Ort auf der Karte:** `Riesenrad` im Norden (`X -22..22, Z -66..-46, Höhe 60`, `karte/kirmes/eingang.luau`) mit dem drehbaren `RiesenradRad` (Achse bei `0, 34, -56`, 12 `Gondel_1..12`), dem `Schaltpult` (`0, -47.2`), 2 Verstecken (`Steuerhaus` bei `-18.5, -50` und `Materialschrank` bei `18.5, -50`). Direkt links daneben liegt die **Wagenburg** (`X -84..-40, Z -76..-46` mit Hasans Wohnwagen und `MonsterStart` bei `-58, -54`), direkt rechts das **Zirkuszelt** (`X 42..74, Z -78..-46`).
- **Was wir sehen:** Das 60 Studs hohe, rostige Riesenrad dreht sich noch nicht, aber oben am Kranz glimmen einzelne Birnen im Nebel. Unten am `Schaltpult` (`0, -47.2`) leuchten drei grüne Lampen (Karussell, Geisterbahn, Spiegelkabinett), die vierte blinkt rot. Ganz unten hängt `Gondel_1` offen bereit – vorn am Korb sitzt ein großer, schwenkbarer **Suchscheinwerfer**. Draußen im dunklen Nordwest-Nebel am Rand der Wagenburg (vor Hasans Wohnwagen bei `X = -44, Z = -56`) blinkt wie ein Leuchtfeuer der **große Hauptstrom-Hebel** – aber dazwischen liegt tiefste Dunkelheit!
- **Was wir tun:** Einer steigt in `Gondel_1` (Aktionsknopf „Einsteigen“ / „Monter“) – das Riesenrad fährt langsam und knirschend nach oben (`Y = 11 → 48`). Von oben lenkt man den riesigen Suchscheinwerfer direkt mit der eigenen Blickrichtung über den dunklen Boden! Der andere läuft unten im schützenden Lichtkegel hinüber zum Hauptstrom-Hebel am Rand der Wagenburg (`-44, -56`), hält ihn **5 Sekunden** fest (Aktionsknopf „Einschalten“ / „Allumer“) und rennt zurück zum `Schaltpult`, während die Gondel wieder sanft nach unten kommt!
- **Was Hasan macht:** Er kommt direkt aus seiner **Wagenburg (`MonsterStart` bei `-58, -54`)** – so schnell und entschlossen wie noch nie (`Tempo 17`). Der Scheinwerfer aus der Gondel hält ihn aus 45 Studs Höhe zuverlässig fest – **aber zwei Dinge machen es höllisch spannend:**
  1. Während das Rad hochfährt, **schieben sich zweimal die dicken Stahlstreben (`Radbock` / `Speiche`) durch den Lichtstrahl**, sodass der Kegel für 1 Sekunde reißt – genau dann springt Hasan zwei große Walzerschritte näher an den Boden-Läufer heran!
  2. Er schleicht im Dunkeln gern **von der Seite (hinter dem `Packwagen` oder den `Kistenstapel`)** herum, sodass der Gondel-Spieler ständig suchen und mitschwenken muss.
- **Der schlimmste Moment:** Ganz oben (bei `Y ≈ 48`) bleibt das Riesenrad für 3 Sekunden knirschend stehen. Direkt neben dir in **`Gondel_11`** (in der die ganze Runde über die stumme `Sitzpuppe` aus `eingang.luau` saß!) bewegt sich plötzlich der Kopf – **der Falsche Freund sitzt dort und winkt dir im langsamen Walzertakt zu!** Schaust du aus Schreck auch nur zwei Sekunden hinüber in die Nachbargondel, **reißt dein Suchscheinwerfer unten am Boden von Hasan weg** – genau während dein Freund am Hebel vor Hasans Wohnwagen steht!
- **Beide Spieler (Duo):**
  - **Spieler A (Scheinwerfer in der Gondel):** Fährt hoch, sieht zum ersten Mal die ganze Kirmes von oben im Nebel, sucht Hasan mit dem hellen Kegel, hält ihn fest und leuchtet dem Freund gleichzeitig den Weg zur Wagenburg.
  - **Spieler B (Läufer am Boden):** Läuft allein im Lichtkegel vom Riesenrad-Schaltpult hinüber zum Hauptstrom-Hebel vor Hasans Wohnwagen (`-44, -56`), zieht ihn durch und flitzt zurück zur Plattform. Hat als Rückversicherung am Rand das `Steuerhaus`-Versteck (`-18.5, -50`).
- **Allein:** Statt hochzufahren drückt man am `Schaltpult` (`0, -47.2`) den Aktionsknopf („Scheinwerfer“ / „Projecteur“). Oben an der `Radnabe` (`Y = 34`) springt ein **automatischer Leuchtturm-Scheinwerfer** an, dessen breiter Kegel langsam zwischen Riesenrad und Wagenburg hin- und herschwenkt. Man läuft **im wandernden Lichtkegel mit** bis zum Hauptstrom-Hebel, dreht sich kurz um und hält Hasan selbst mit der Taschenlampe fest, wenn der Kegel wegschwenkt, zieht den Hebel und sprintet im nächsten Licht-Schwenk zurück!
- **Zu dritt / zu viert:** Es gibt **zwei** Bodenschalter: einen links an der Wagenburg (`-44, -56`) und einen rechts vor dem Zirkuszelt (`40, -60`). Spieler 1 steuert oben den Scheinwerfer zwischen beiden Seiten, Spieler 2 und 3 laufen links und rechts los, Spieler 4 hält am `Schaltpult` den Motor auf Tempo (oder sichert den Rückweg).
- **Weg zum Finale:** Kaum rastet der Hauptstrom-Hebel ein, fährt die Gondel schnell nach unten – und **die gesamte Kirmes strahlt für 2 Sekunden in warmem Gold auf.** Dann: Stromausfall! (Siehe Abschnitt 8.)

---

### Wie die übrigen fertigen Orte der Karte mitspielen (ohne neue Rätsel!)

Die fertige Karte hat vier weitere wunderbare Bereiche. Sie bekommen **keine** neuen Aufgaben, machen den Weg dazwischen aber lebendig:

| Vorhandener Ort | Koordinaten | Aufgabe im neuen Ablauf |
|---|---|---|
| **`Kassenhaus`** | `X -21..-11, Z 53..63` | Startpunkt (`SpielerStart`), 4 `Taschenlampe_1..4` auf dem Tresen, und der `Kassierer` (`KassiererGesicht`) für die allererste Grusel-Lektion in Sekunde 5–12. |
| **`Autoscooter`** | `X -84..-30, Z 26..66` | Abkürzung zwischen Start/Karussell und Geisterbahn mit 2 Verstecken (`Scooterhaeuschen`, `Fahrerstand`), Fundort für Zettel Nr. 5 und Grusel-Kulisse (ein leerer Scooterwagen ruckt an, wenn man vorbeiläuft). |
| **`Budengasse`** | `X 30..84, Z 18..62` | Unheimlicher Durchgang auf dem Weg zum Spiegelkabinett mit 2 Verstecken (`Losbude`, `Zuckerwattestand`), Fundort für Zettel Nr. 6 und **Lieblingsplatz des Falschen Freundes**, der still zwischen den Buden winkt. |
| **`Zirkuszelt` & `Wagenburg`** | `X 42..74` & `X -84..-40` (Nord) | Hasans Verstecke (`MonsterStart` & `Umziehplatz`), Kulisse beim Riesenrad-Finale (Schalter vor Hasans Wohnwagen mit 12 Masken; klatschende Pappgäste im Zelt), sowie Bühne für die End-Szenen. |
| **`Haupttor`** | `X -14..14, Z 68..80` | Fällt zu Beginn zu, ist im Finale das rot leuchtende Fluchtziel mit den beiden beweglichen Eisenflügeln (`TorfluegelLinks` & `TorfluegelRechts`). |

---

## 3. Die ersten 60 Sekunden – Sekunde für Sekunde (ganz ohne Text)

Direkt nach dem Intro-Film (`KirmesFilm`, 46 s beim ersten Mal, 6 s ab Runde 2) beginnt das Spiel. **In den ersten 55 Sekunden steht kein einziger Erklärtext auf dem Bildschirm.** Jeder Spieler – auch ein jüngeres Kind – versteht die Regel allein durch Sehen und Hören. Während dieser 60 Sekunden kann Hasan noch niemanden fangen (faire Schonzeit).

| Zeit | Ort | Was die Spieler sehen & hören | Was sie dabei ohne Text lernen |
|---|---|---|---|
| **0–5 s** | Vor dem `Kassenhaus` (`-6, 55`) | Hinter euch kracht das große eiserne `Haupttor` zu (`Rolltor`-Ton). Alles ist stockdunkel. Direkt links neben euch glimmen auf dem Zahlbrett des Kassenhauses die 4 `Taschenlampe_1..4` in warmem Licht. | *„Der Ausgang ist zu. Hier liegen unsere Taschenlampen!“* (1× Aktionsknopf → Lampe leuchtet sofort.) |
| **5–12 s** | Am `Kassenhaus` | Hinter dem Gitter sitzt reglos der `Kassierer` (`Sitzpuppe` mit Holzmaske). Solange du hinschaust, rührt er sich nicht. Sobald du dich nach vorn zum Weg drehst, hörst du ein trockenes **`Holzklack`**. Schaust du zurück, **hat `KassiererGesicht` sich exakt zu dir gedreht** – und steht sofort wieder still. | Unterbewusste Vorübung: *„Trockenes Holzklack = etwas hat sich bewegt, als ich nicht hingeschaut habe!“* |
| **12–20 s** | `WegSued` (`X 0, Z 50 → 36`) | Am anderen Ende des dunklen Südwegs blinkt als **einziges helles Ziel** die warme `Suedlampe` am Karussell. Dazu drei langsame, verstimmte Drehorgel-Töne im Walzertakt. Beide Spieler laufen automatisch dorthin. | *„Licht und Musik zeigen uns immer, wohin wir müssen.“* |
| **20–30 s** | Mitte `WegSued` (`Z = 34`) | Plötzlich erfasst dein Lichtkegel **Hasan** – er steht mitten auf dem Weg bei `X 0, Z 22`, neben dem einzelnen roten Luftballon (`6.6, 15.4`). Er hält eine Holzmaske, völlig erstarrt wie eine Puppe. Selbst wenn ihr 5 Sekunden auf ihn leuchtet: Er bewegt sich keinen Millimeter. | *„Da steht er! Aber warum bewegt er sich nicht?“* |
| **30–38 s** | `WegSued` (`Z = 30`) | **Der Aha-Moment:** Rechts am Wegrand (bei `Pappfigur_6`, `X 22, Z 34`) platzt mit einem Funken eine kleine Glühbirne (`Schalter` + leises Kichern). Fast jeder zuckt kurz mit der Kamera nach rechts (falls jemand stur geradeaus schaut, flackert die Lampe über Hasan 1 Sekunde dunkel!). **Im selben Moment:** `Schritt – Schritt – Holzklack!` | Reflexartiges Wegschauen für 1 Sekunde – genau das löst die Regel aus! |
| **38–48 s** | `WegSued` (`Z = 28`) | Du reißt die Kamera zurück nach vorn: **Hasan steht plötzlich 8 Studs näher** – ein Bein noch halb in der Luft, ein Arm nach vorn gestreckt (`Horchen`), wieder völlig eingefroren! Wenn du jetzt neugierig kurz wegschaust und wieder zurückschaust, hörst du sofort `Schritt – Holzklack` und siehst, wie er mitten in einer tiefen `Verbeugung` erstarrt. | **100 % kapiert – ohne ein einziges Wort:** *„Er bewegt sich NUR, wenn wir wegschauen!“* |
| **48–55 s** | Stufe am `Karussell` (`Z = 16`) | Hinter Hasan flammt plötzlich die warme Lampe über der goldenen Handkurbel an `SaeuleOrgel` auf, und die Orgel spielt lauter. Hasan zieht den Frack wie einen Theatervorhang vor sich zu (`Verschwinden`) und löst sich in einer leisen Staub- und Konfettiwolke auf. | Das Ziel (die leuchtende Kurbel) übernimmt sofort die Aufmerksamkeit. |
| **55–60 s** | Am `Karussell` | Ihr tretet auf das Karussell-Podest. Erst jetzt erscheint der allererste kurze Satz oben am Schirm: **„Dreht das Karussell an.“** (*„Lancez le carrousel.“*) Draußen am dunklen Ringweg taucht Hasans Silhouette zwischen zwei Pferden auf. Die Schonzeit endet – die Runde läuft! | Sofort im Spiel, 0 Textwände, volle Spannung! |

---

## 4. 10 gruselige Momente (ohne laute billige Jumpscares)

Alle 10 Momente sind kindgerecht (keine Gewalt, kein Blut, keine schmerzenden Figuren) und leben von **Stille, Licht, Geräuschen, falscher Sicherheit und dem Unterschied zwischen dem, was Spieler A und Spieler B sehen**. Pro Runde wählt der Server nur 4 bis 5 davon zufällig aus, damit nichts vorhersehbar wird.

1. **Der Kassierer, der mitgeht (Stille & Augenwinkel):** Jedes Mal, wenn du beim Vorbeilaufen am `Kassenhaus` wegschaust, dreht `KassiererGesicht` sich lautlos weiter zu dir. Läufst du nach Fahrgeschäft 2 noch einmal vorbei, ist der Stuhl hinter dem Gitter leer – und nur die lachende Maske liegt auf dem Zahlbrett.
2. **Der Schatten mit Zylinder (Nur einer von uns sieht es!):** Zu zweit sieht *nur Spieler A* (per privatem Client-Signal `remote:FireClient`), dass der Schatten seines Freundes an der Hallenwand einen hohen Zylinder trägt und eine halbe Sekunde zu spät losläuft. Spieler B sieht nur einen normalen Schatten – bis A ruft: *„Dein Schatten hat einen Hut!“*
3. **Der winkende Freund am Budenrand (Falsche Sicherheit):** Auf dem Weg zum Spiegelkabinett steht am Rand der `Budengasse` der **Falsche Freund** (sieht exakt aus wie dein Mitspieler – nur ohne Taschenlampe!), völlig reglos, und winkt langsam im Walzertakt (`Winken`). Wenn du im selben Moment die echte Taschenlampe deines Freundes *hinter dir* siehst, läuft es dir eiskalt den Rücken runter.
4. **Sechs Sekunden völlige Stille (Stille):** Zwischen Geisterbahn und Spiegelkabinett bricht plötzlich jedes Geräusch der Kirmes ab – keine Orgel, kein Wind, kein Summen. Sechs Sekunden lang hörst du nur deinen eigenen Atem (`Atem`) und ein einzelnes trockenes `Holzklack` ganz nah. Nichts springt dich an. Die Stille selbst macht dich nervös.
5. **Die 16 Pappfiguren rücken näher (Unheimliche Umgebung):** Nach jedem eingeschalteten Fahrgeschäft drehen sich alle 16 `Pappfigur`-Gäste auf der Karte unbemerkt genau in eure Richtung. Und eine einzelne Figur (die eben noch weit weg stand) steht plötzlich stumm 10 Studs näher am Karussell.
6. **Beifall aus dem leeren Zirkuszelt (Geräusch & falsche Sicherheit):** Läufst du auf dem Weg zum Riesenrad am `Zirkuszelt` vorbei, hörst du aus dem dunklen Eingang langsames, perfekt gleichmäßiges Klatschen im Dreiertakt (`Klatschen`). Leuchtest du hinein, sitzen dort nur die 20 flachen Holz-Pappgäste (`GastMann`/`GastFrau`/`GastKind`) mucksmäuschenstill. Sobald du dich umdrehst, klatscht es noch genau *einmal* direkt hinter dir.
7. **Die verschwundene Puppe im Geisterbahnwagen (Licht & Nah-Horror):** Zu Beginn der Geisterbahn sitzt die harmlose `Sitzpuppe` mit Holzmaske stumm auf dem freien Platz im Wagen. Beim dunklen Zwischenhalt geht für 3 Sekunden das Licht aus – als es wieder angeht, ist der Sitz neben dir leer.
8. **Das falsche Flüstern (Nur einer hört es):** Wie der Rohrruf in der Fabrik hört *nur ein Spieler* hinter einer nahen Bude oder Trennwand ein leises `Fluestern` oder das kurze `Kichern1` aus genau der Richtung, in der er gerade seinen Freund vermutet. Schaut er hin, pendelt dort nur eine leere Holzmaske an einem Faden.
9. **Der wandernde rote Luftballon (Falsche Sicherheit):** Am Start hängt der einzelne rote `Luftballon` harmlos an der Karussell-Stufe (`platz.luau`). Nach dem Karussell hängt derselbe Ballon plötzlich im `Schlund` der Geisterbahn, danach vor dem `Spiegelkabinett`, dann am `Schaltpult` des Riesenrads. Erst freut man sich über den „netten Wegweiser“ – bis man merkt: **Hasan bindet ihn immer genau dorthin, wo er schon wartet.**
10. **Zwei Sekunden heile Kirmes (Falsche Sicherheit vor dem Finale):** Sobald das Riesenrad eingeschaltet ist, flammt die ganze Kirmes für zwei herrliche Sekunden in warmem Gold auf, alle Lampen leuchten, die Musik klingt freundlich. Man atmet aus – *„Geschafft!“* – und genau dann knallt von hinten nach vorn eine Laterne nach der anderen aus (`Ring`-Effekt), und das Finale bricht los.

---

## 5. Hasans Verhalten – Bewegung, Sätze und wie er immer schlimmer wird

### Wie er sich bewegt (und wie die Blickprüfung fair bleibt)

- **Sofortiges Einfrieren:** Sobald Hasan im Sichtfeld eines Spielers (oder eines aktiven Scheinwerfers / Spiegels) steht, friert er **ohne Verzögerung** ein – genau in der Haltung, in der er gerade war (manchmal mitten im Walzerschritt, ein Bein hoch, manchmal ein Arm ausgestreckt, manchmal in tiefer `Verbeugung`).
- **Faire Handy-Blickprüfung (`Blick.luau`):** Weil man auf kleinen Handy-Bildschirmen nicht punktgenau zielen kann, zählt ein großzügiger Blickwinkel (ca. **55°–60°** rund um die Bildschirmmitte), bis **45 Studs** im Lichtkegel der Taschenlampe (und **20 Studs** auch ohne direktes Licht im Halbdunkel). Ein echter Raycast prüft, ob eine Wand, ein Karussellpferd oder ein Wagen dazwischen steht – nur wenn wirklich etwas die Sicht verdeckt, darf er sich bewegen!
- **Klares Feedback ohne Text:** In dem Moment, in dem dein Blick ihn festnagelt, ertönt ein subtiles, kurzes `Holzklack` und sein einziges leuchtendes Auge (`Glut`) glimmt kurz heller auf – du *spürst* sofort: „Ich halte ihn fest!“
- **Außerhalb des Blicks:** Er gleitet im **Walzertakt** (eins-zwei-drei, `0,42 s` je Schlag aus `HasanBewegung.luau`) mit leise klackenden Holzschuhen (`Schritt1–4`) auf das nächste Ziel zu. Wie in `animation-hasan.md` beschrieben, bleibt sein Kopf dabei gruselig ruhig auf einer Höhe, während die Gelenke wie an Marionetten-Fäden leicht verzögert nachziehen.
- **Der Falsche Freund (`FalscherFreund.luau`):** Ab Fahrgeschäft 2 erscheint er gelegentlich 15–25 Studs entfernt am Rand des Lichtkegels. Er trägt die Figur des Mitspielers (allein: deine eigene Figur!), **aber ohne Taschenlampe**, steht völlig still und hebt langsam die Hand zum `Winken` im Walzertakt. Kommst du näher als 6 Studs, läuft ein roter Riss über sein Gesicht (`Hasan.riss()`), er platzt in Konfetti (`Hasan.wolke()`) und deine Lampe flackert 2 Sekunden aus.

### Was Hasan sagt (kurze Sätze – Deutsch & Französisch)

Hasan brüllt nie. Er bleibt der überhöfliche, gekränkte Kirmesdirektor, für den alles eine Show ist. Es steht **immer höchstens ein kurzer Satz gleichzeitig** auf dem Bildschirm (nie länger als 3,5 Sekunden):

| Situation | Deutsch | Französisch |
|---|---|---|
| Erste Begegnung / Regel | „Nicht wegschauen.“ | « Ne détournez pas le regard. » |
| Aufgabe Karussell | „Dreht das Karussell an.“ | « Lancez le carrousel. » |
| Aufgabe Geisterbahn | „Schiebt den Wagen durch.“ | « Poussez le wagon. » |
| Aufgabe Spiegelkabinett | „Schau in den Spiegel.“ | « Regarde dans le miroir. » |
| Aufgabe Riesenrad | „Oben Licht, unten der Schalter.“ | « Lumière en haut, levier en bas. » |
| Wenn er jemanden überrascht | „Ich bin schon da.“ | « Je suis déjà là. » |
| Wenn der Falsche Freund winkt | „Wer steht neben dir?“ | « Qui est à côté de toi ? » |
| Wenn jemand auf dem Pferd sitzt | „Ein Platz ist noch frei.“ | « Il reste une place. » |
| Gefangener (Hilferuf) | „Hol mich vom Karussell!“ | « Viens m’aider au carrousel ! » |
| Übergang nach einem Fahrgeschäft | „Die nächste Nummer!“ | « Numéro suivant ! » |
| Stromausfall / Finale | „Glaubt ihr, ich sehe euch nicht?“ | « Vous croyez que je ne vous vois pas ? » |
| Flucht zum Tor | „Raus durchs Haupttor!“ | « Fuyez par la grande entrée ! » |
| Gewinn-Szene | „Diesmal lacht niemand.“ | « Cette fois, personne ne rit. » |
| Verlust-Szene | „Die Vorstellung endet nie.“ | « Le spectacle ne finit jamais. » |

*(Alle vorhandenen Schilder auf der Karte sind über `src/shared/Level/KirmesTexte.luau` bereits zweisprachig DE/FR.)*

### Wie Hasan immer schlimmer wird (5 klare Eskalationsstufen)

| Stufe | Wann | Tempo (unbeobachtet) | Was neu dazukommt | Gefühl für die Spieler |
|---|---|---|---|---|
| **1 – Der höfliche Gastgeber** | Karussell | `10` Studs/s (Walzer) | Verbeugt sich vor dem ersten Vorrücken. Kein Falscher Freund, kein Licht-Flackern. | *„Okay, wir haben die Regel verstanden – und es ist schon unheimlich!“* |
| **2 – Der Schattenspieler** | Geisterbahn | `13` Studs/s | Nutzt jedes Tunnel-Flackern sofort aus, friert in gruseligeren Posen (`Horchen`) ein. Danach erster Auftritt des Falschen Freundes. | *„Hilfe, er schleicht genau hinter unserem Wagen!“* |
| **3 – Der Unsichtbare** | Spiegelkabinett | `15` Studs/s | Im Kabinett nur im Spiegel sichtbar. **Neu: Blinzel-Druck** – nach 7 s Dauer-Starren flackert eine Lampe 0,8 s aus, damit er die Position wechseln kann. | *„Ich seh ihn nicht – er steht nur im Glas hinter mir!!“* |
| **4 – Der Jäger aus dem Nebel** | Riesenrad | `17` Studs/s | Kommt aggressiv aus der Wagenburg, wechselt im Dunkeln schnell die Seite (flankiert), und sein Falscher Freund taucht sogar oben in `Gondel_11` auf. | *„Halt das Licht auf ihm! NICHT wegschwenken!!“* |
| **5 – Das zweite Gesicht** | Finale | `17` Studs/s (**Galopp!**) vs. Spieler-Flucht `25` Studs/s | **Regelbruch!** Kopf dreht sich um 180°. Er **galoppiert** (`Jagd`-Pose wie ein Karussellpferd) auch dann weiter, wenn man ihn anschaut! Nur ein direkter Taschenlampen-Blick ins Gesicht lässt ihn 1,5 s zucken (`Zucken`, danach 8 s immun). | *„ER BLEIBT NICHT MEHR STEHEN – RENN ZUM TOR!!“* |

---

## 6. Was in jeder Runde anders ist (Wiederspielwert)

Damit man nach einer Runde sofort wieder auf „Noch einmal“ tippen will – ganz ohne komplizierte Menüs:

1. **Wechselnde Reihenfolge ab Runde 2:** In der allerersten Runde einer Gruppe ist die Reihenfolge fest (`Karussell → Geisterbahn → Spiegelkabinett → Riesenrad`), damit jeder sauber lernt. Ab Runde 2 tauscht der Server zufällig **Geisterbahn und Spiegelkabinett**, dreht die **Drehrichtung des Karussells** um und spiegelt die Schalter-Reihenfolge im Spiegelkabinett.
2. **„Vorstellung der Nacht“ (ab Runde 2, wie in der Fabrik!):** Auf der Eintrittskarte am Start steht kurz ein einziger Satz (DE/FR), der die Runde spürbar verändert:
   - **Dichter Nebel** (*Brouillard épais*): Kürzere Sicht, dafür glühen alle Ziel-Lichter und Hasans Auge doppelt so stark.
   - **Doppelter Freund** (*Double reflet*): Der Falsche Freund taucht doppelt so oft auf und dreht beim Winken einmal ruckartig den Kopf.
   - **Eilige Orgel** (*Orgue pressé*): Karussell, Wagen und Riesenrad laufen schneller – aber auch Hasan rückt schneller vor.
   - **Wackelkontakt** (*Panne de courant*): Ab und zu flackert eine Platzlaterne kurz aus – dafür brennt eine extra Not-Laterne am Ring als sicherer Orientierungspunkt.
3. **Wechselnde Grusel-Momente:** Aus den 10 unheimlichen Momenten (Abschnitt 4) wählt der Server pro Runde nur **4 bis 5** zufällig aus. Erst nach mehreren Runden hat man wirklich jeden kleinen Trick erlebt.
4. **6 versteckte Geschichten-Zettel (`Zettelplatz` 1–6 sind schon auf der Karte!):** Liegen freiwillig in Kassenhaus, Wagenburg, Geisterbahn, Spiegelkabinett, Autoscooter und Budengasse. Man muss sie nicht suchen – wer sie aber beim Vorbeilaufen antippt, erfährt in je einem kurzen Satz, wie Hasan seine Maske geschnitzt hat, und schaltet im guten Ende ein kleines Extra frei (goldene Schokolade + Hasans Zylinder liegt vor dem Tor).
5. **Freiwillige „Zugabe“-Runde (wie die Herausforderung in der Fabrik):** Wenn die Gruppe einmal gewonnen hat, können alle gemeinsam „Zugabe“ (*Rappel*) wählen: Hasan rückt schneller vor, hat nur 5 s Blinzel-Druck, und im Finale versperrt eine umgefallene Pappfiguren-Wand kurz den geraden Südweg, sodass man im Bogen über `Budengasse` oder `Autoscooter` zum Haupttor sprinten muss!

---

## 7. Der Spannungsverlauf über 10 bis 12 Minuten

Guter Horror braucht **Wellen**: Nach jedem Hoch kommt eine echte Atempause, in der man durchatmen, lachen und sich neu orientieren kann.

```
Spannung
10 |                                                                        /\
 9 |                                                             /\        /  \
 8 |                                          /\                /  \      /    \
 7 |                      /\                 /  \              /    \    /      \
 6 |          /\         /  \               /    \            /      \  /        \
 5 |    /\   /  \       /    \       /\    /      \          /        \/          \
 4 |   /  \ /    \     /      \     /  \  /        \        /   (2s Gold!)         \
 3 |  /    V      \___/        \___/    \/          \______/                        \___
 2 | /  Intro    Pause 1      Pause 2              Pause 3                         Ende
   +----------------------------------------------------------------------------------->
   0m   1m   2m   3m   4m   5m   6m   7m   8m   9m   10m   11m   12m
```

| Zeit | Abschnitt | Spannung | Was passiert – und warum genau jetzt |
|---|---|---|---|
| **0:00 – 0:45** | **Vorspann** *(ab Runde 2 nur 6 s)* | 4 / 10 | Der fertige Intro-Film baut Neugier und Mitgefühl für Hasan auf. |
| **0:45 – 1:45** | **Die ersten 60 Sekunden** | 3 → 5 / 10 | Taschenlampen holen, Kassierer-Trick, sichere „Nicht wegschauen“-Lektion auf dem Südweg. |
| **1:45 – 3:45** | **1. Karussell** | 6 → 7 / 10 | Erster echter Nervenkitzel: Kurbeln, während die Pferde den Blick auf Hasan zerschneiden. |
| **3:45 – 4:15** | **Atempause 1 (30 s)** | **2 / 10** | Das Karussell leuchtet warm! Hasan ruht garantiert 20 Sekunden. Gemütlicher Gang der Lichtspur entlang nach Westen. |
| **4:15 – 6:30** | **2. Geisterbahn** | 7 → 8 / 10 | Enge Halle, Rückwärts-Wache im Wagen, Licht-Aussetzer unter den Dachbindern, verschwundene Sitzpuppe. |
| **6:30 – 7:10** | **Atempause 2 + Zweifel (40 s)** | **3 → 5 / 10** | Ruhiger Weg nach Osten – aber am Rand der Budengasse winkt zum ersten Mal still der **Falsche Freund** (kein Angriff, nur Gänsehaut!). |
| **7:10 – 9:10** | **3. Spiegelkabinett** | 8 → 8,5 / 10 | Eiskalte Halle, unsichtbarer Hasan nur in den Scheiben, Blinzel-Druck, reißender Spiegel! |
| **9:10 – 9:45** | **Atempause 3 (35 s)** | **3 / 10** | Das große Riesenrad flammt am Nachthimmel auf. Kurzer Gang nach Norden (evtl. fernes Klatschen aus dem Zirkuszelt). |
| **9:45 – 11:15** | **4. Riesenrad** | 8 → 9 / 10 | Trennung! Einer hoch oben am Scheinwerfer (mit Nachbargondel-Schreck), der andere allein unten vor Hasans Wohnwagen. |
| **11:15 – 12:15** | **Falsches Aufatmen → Finale** | **2 → 10 / 10** | 2 Sekunden goldene Kirmes → Stromausfall → Regelbruch → voller Sprint zum Haupttor → gemeinsam aufdrücken → End-Szene! |

---

## 8. Das Finale und die End-Szenen

### Das Finale (ca. 45–60 Sekunden pures Adrenalin)

1. **Falsche Sicherheit (2 Sekunden):** Der Riesenrad-Schalter sitzt! Sofort gehen **alle Lichter der gesamten Kirmes** in warmem Gold an, die Gondel landet sicher unten, die Musik klingt für zwei Sekunden erlösend.
2. **Der Stromausfall (3 Sekunden):** Klack – Klack – Klack! Von Nord nach Süd knallt jede Lampe aus. Gleichzeitig leuchten am Boden die **24 bereits gebauten goldenen `Fluchtpfeile`** (`platz.luau`) auf – vom Riesenrad im Bogen links und rechts ums Karussell bis genau zum **rot strahlenden `Haupttor`**!
3. **Der Regelbruch (4 Sekunden):** Am Fuß des Riesenrads steht Hasan im roten Notlicht. Sein Kopf dreht sich langsam mit trockenem Holzknacken um 180° (`ZweitesGesicht` aus `HasanBewegung.luau`) – auf dem Hinterkopf sitzt ein zweites Gesicht, das **nicht** lächelt. Ein einziger Satz erscheint: **„Glaubt ihr, ich sehe euch nicht?“** (*„Vous croyez que je ne vous vois pas ?“*).
4. **Die Jagd (25–35 Sekunden):**
   - Alle Spieler erhalten automatisch **Flucht-Tempo (`25` Studs/s)** – kein extra Knopf nötig!
   - Hasan **galoppiert** (`Jagd`-Animation wie ein Karussellpferd, `17` Studs/s – also immer spürbar langsamer als laufende Spieler, genau wie Alan in der Fabrik!). **Anschauen stoppt ihn jetzt nicht mehr!**
   - **Taschenlampen-Stoß (Team-Rettung):** Wenn jemand sich beim Rennen kurz umdreht und Hasan 0,4 Sekunden lang direkt ins Gesicht leuchtet, zuckt er mit der Hand vor dem Auge für **1,5 Sekunden** zurück (`Zucken`, danach 8 s immun) – perfekt, um einem Freund am Tor die entscheidende Sekunde zu schenken!
5. **Das Haupttor aufdrücken (4–6 Sekunden):**
   - Vor dem Haupttor (`Z = 76`) glühen an `TorfluegelLinks` und `TorfluegelRechts` zwei große goldene Handgriffe (ein Aktionsknopf: „Aufdrücken“ / „Pousser“).
   - **Zu zweit (oder zu viert):** Beide drücken gleichzeitig – in **4 Sekunden** schwingen die beiden schweren Eisenflügel nach außen auf (Fortschritt rastet ein, fällt nie zurück!). Auch einer allein kann weiterdrücken, während der andere Hasan kurz anblitzt.
   - **Allein:** Sobald du das Tor anfasst, kreischen die rostigen Scharniere so laut, dass Hasan sich für **4 Sekunden** die Holzmaske zuhält (genau wie Alan bei `Kurbeln.luau`) – in **3,5 Sekunden** ist das Tor offen!
   - Alle laufen durch das offene Maultor auf den `Vorplatz` (`Z > 82`) → **Gewonnen!**

### Kurze Gewinn-Szene (ca. 10 Sekunden)

*(Nutzt die vorhandenen Elemente aus Film 5 `Gut` in `src/client/FilmKirmes/Runde.luau`, gestrafft auf 10 Sekunden.)*
- Ihr stolpert durch das riesige Maultor hinaus in die klare Nacht. Hinter euch schlagen die Eisenflügel zu – aber statt Rot gehen auf der Kirmes plötzlich warme goldene Lichter an.
- Ein Blick zurück durch das Gitter: Hasan steht allein vor dem Karussell. Sein Zylinder fällt ihm vom Kopf und rollt ein Stück über das Pflaster – genau wie im Intro-Film. Doch diesmal lacht niemand.
- Nur von hinten zu sehen (sein echtes Gesicht bleibt für immer geheim!) sinken seine Marionetten-Schultern, er nimmt langsam die Holzmaske ab (`MaskeAbnehmen`) und verbeugt sich tief. Vor euren Füßen auf der Stufe liegt ein kleines Stück goldener Schokolade.
- Ein Satz: **„Diesmal lacht niemand.“** (*„Cette fois, personne ne rit.“*)
- Danach sofort zwei klare Knöpfe: **„Noch einmal“** (*„Encore une fois“*) und **„Zur Lobby“**.

### Kurze Verlust-Szene (ca. 8 Sekunden)

*(Nutzt das fertige Ränge-Klatschen aus Film 6 `Schlecht` in `src/client/FilmKirmes/Runde.luau`.)*
- Wenn alle Spieler gleichzeitig auf den Karussellpferden sitzen (oder allein die 3 Masken-Chancen aufgebraucht sind), dreht sich das Karussell langsam im Nebel, die Drehorgel spielt einen letzten ruhigen Walzer.
- Schnitt auf die Ränge im Zirkuszelt: Eure Spielfiguren sitzen friedlich und unverletzt in der Mitte der Pappgäste – jeder mit einer freundlich lächelnden Holzmaske vor dem Gesicht – und beginnen langsam im Walzertakt zu klatschen. Vor euch steht Hasan im Scheinwerferlicht und verbeugt sich zufrieden.
- Ein Satz: **„Die Vorstellung endet nie.“** (*„Le spectacle ne finit jamais.“*)
- Sofort danach **„Noch einmal“** und **„Zur Lobby“** – ohne jede Wartezeit.

---

## 9. Bauliste – Was zuerst, was schon da ist, was fehlt, was Bonus ist

Oberste Regel aus `hasan-neu-plan.md`: **Kein neuer Abschnitt, bevor der vorige auf echten Handys Spaß macht!**

### A) Was schon fertig da ist (unbedingt behalten!)

| Bereich | Vorhandene Dateien | Was wir direkt nutzen |
|---|---|---|
| **Fertige Karte** | `karte/kirmes/platz.luau`, `karussell.luau`, `eingang.luau`, `hallen.luau`, `gassen.luau`, `werk.luau`, `masse.luau`, `karte/Kirmes.rbxm` | Alle 10 Bereiche, alle 7 Drehteile (`KarussellScheibe`, `RiesenradRad`, `TorfluegelLinks/Rechts`, `Geisterbahnwagen`, `Weiche`, `Scheinwerfer`), `KassiererGesicht`, 24 `Fluchtpfeil`, 16 `Pappfigur`, 12 `Versteck`, 4 `Maskenplatz`, 6 `Zettelplatz`, `Luftballon`. Aktuell 27/40 Lichter, 2/12 Schattenlichter. |
| **Hasan-Modell & Posen** | `src/server/Kirmes/Figur.luau`, `src/shared/HasanPosen.luau`, `src/shared/Level/HasanBewegung.luau`, `src/client/Monster/Hasan.luau` | 15 Motor6D-Gelenke, leuchtendes Auge `Glut`, alle 20 Posen (`Ruhe`, `Streife`, `Horchen`, `Verbeugung`, `Jagd`, `Winken`, `Enttarnt`, `Zucken`, `Verschwinden`, `Fang`, `ZweitesGesicht`, `MaskeAbnehmen`), dazu `Hasan.riss()` und `Hasan.wolke()`. |
| **Filme** | `src/client/FilmKirmes/init.luau`, `Buehne.luau`, `Runde.luau`, `src/shared/Level/KirmesFilm.luau`, `KirmesFilmTexte.luau` | Langer & kurzer Vorspann, End-Filme `Finale` (Nr. 4), `Gut` (Nr. 5), `Schlecht` (Nr. 6) sowie die fertige Masken-Augenloch-Überlagerung `auge(gui)` für Gefangene! |
| **Musik & Geräusche** | `src/client/Kirmes/Musik.luau`, `src/client/Geraeusch.luau`, `src/shared/Toene.luau`, `ToeneZeiten.luau`, `MusikZeiten.luau` | Dynamische Musik (`Suche`, `Spannung`, `Jagd`, `Filmlang`, `Lobby`) und alle Grundgeräusche (`Schritt1–4`, `Kichern1–3`, `Atem`, `Schreck`, `Statue`, `Fluestern`, `Schalter`, `Knopf`, `Rolltor`, `Strom`, `Herzschlag`). |
| **Start, Licht & UI-Basis** | `src/server/Nacht/Kirmes.luau`, `src/client/Nacht/Kirmes.luau`, `src/client/Anzeige.luau`, `src/client/Zusatzanzeige.luau`, `src/client/Kirmes/Welt.luau`, `src/client/Kirmes/Schreck.luau` | Nacht-Atmosphäre, 1-Zeile-Aufgabe, 1-Aktionsknopf (`ProximityPromptStyle.Custom`), Taschenlampen-Kegel, Gefahrenrand, Licht-Flackern und fertige Grusel-Effekte (`Koepfe`, `Lampen`, `Schritte`, `Ring`). |
| **Vorlagen aus Fabrik** | `src/server/Monster.luau`, `src/server/Kurbeln.luau`, `src/server/Versteck.luau`, `src/server/Rettung.luau` | Bewährte Bausteine für Pathfinding, einrastendes Kurbeln, Verstecke und faires Retten. |

### B) Was aus Revision 30 wegfällt (nicht mehr laden / aufräumen)

- **Server:** `src/server/Kirmes/Anklage.luau`, `Auftraege.luau`, `Besucher.luau`, `Budengasse.luau`, `Tricks.luau`, `Stationen.luau` (komplett raus).
- **Client / Shared:** `src/shared/Kirmes/Bahn.luau` (Ballwurf/Rad), `src/client/Kirmes/Dinge.luau` (Glücksrad/Zuckerkessel/Bildtafeln) – weg; Ball-HUD, Rad-Knopf, Zuckerkessel, Bildruf-Tasten und Anklage-Karten in `src/client/Kirmes/Schirm.luau` und `Start.luau` rauswerfen.

### C) Was neu gebaut oder umgebaut werden muss (mit Dateinamen)

- **Kleine Karten-Ergänzungen (unter +80 Bauteile, weit unter 9.000!):**
  - `karte/kirmes/karussell.luau`: Kurbel-Marke an `SaeuleOrgel` + 2 Solo-Strahler-Marken am Podest + 4 Sitz-Marken auf Pferden für Gefangene.
  - `karte/kirmes/hallen.luau`: 3 Schalter-Marken im `Spiegelkabinett` + 1 Solo-Spiegelstrahler-Marke + Rückscheinwerfer-Marke am `Geisterbahnwagen`.
  - `karte/kirmes/eingang.luau` & `gassen.luau`: Gondel-Scheinwerfer an `Gondel_1` + Hauptstrom-Hebel-Marke am Rand der Wagenburg (`-44, -56`) + 2 Torgriff-Marken an `TorfluegelLinks`/`TorfluegelRechts`.
  - Danach `karte/Kirmes.rbxm` neu bauen und mit `tests/kirmes/karte.luau` prüfen.
- **Neue & umgebaute Skripte:**
  - `src/server/Kirmes/Blick.luau` *(neu)* – zentrale Blick- & Licht-Prüfung (Spieler-Kamera + Raycast gegen Pferde/Wände + Scheinwerfer-Kegel + Spiegelbild-Blick).
  - `src/server/Kirmes/Hasan.luau` *(umbauen)* – echte „Nicht wegschauen“-KI mit Pathfinding über den ganzen Platz, sofortiges Einfrieren, Blinzel-Druck, 5 Eskalationsstufen, 8 s Rückzug nach Fang.
  - `src/server/Kirmes/Karussell.luau` *(neu)* – Kurbel an `SaeuleOrgel`, 4 einrastende Viertel, Drehung von `KarussellScheibe`, Solo-Strahler.
  - `src/server/Kirmes/Gefangen.luau` *(neu)* – Aufs Karussellpferd setzen, Masken-Sicht + Glocke/Licht-Knopf, Retten in 1,5–3 s, 15 s Selbstfrei, 3 Masken-Chancen, Solo-Losrütteln.
  - `src/server/Kirmes/Geisterbahn.luau` *(umbauen)* – Schieben, rückwärts im Wagen sitzen, Dachbinder-Flackern, `Weiche` umlegen, Solo-Hecklampe, Puppen-Schreck.
  - `src/server/Kirmes/Spiegel.luau` *(umbauen)* & `src/client/Kirmes/Spiegel.luau` *(umbauen)* – unsichtbarer Hasan + synchrone Spiegel-Figur hinter den halbdurchsichtigen Scheiben (`X = 65,2`), 3 Schalter, reißender Spiegel, Solo-Spiegelstrahler.
  - `src/server/Kirmes/Riesenrad.luau` *(neu)* – Drehung `RiesenradRad` mit geraden Gondeln, Einsteigen + steuerbarer Suchscheinwerfer in `Gondel_1`, Bodenschalter an der Wagenburg, Solo-Leuchtturm-Kegel.
  - `src/server/Kirmes/FalscherFreund.luau` *(neu)* – Mitspieler-Kopie (bzw. eigene Kopie im Solo) ohne Taschenlampe, `Winken`, `Riss` + Konfetti-Explosion bei Nähe.
  - `src/server/Kirmes/Finale.luau` *(neu)* – 2 s Gold-Licht → Stromausfall → 24 `Fluchtpfeile` an → `ZweitesGesicht` → Galopp-Jagd + Lampen-Zucken → `TorfluegelLinks/Rechts` aufdrücken → Sieg/Verlust-Film.
  - `src/server/Kirmes/Runde.luau` *(umbauen)* – schlanker Hauptablauf: Vorspann → Erste 60 s → 4 Fahrgeschäfte + Licht-Leitlinien + 20 s Atempausen → Finale → Neustart.
  - `src/client/Kirmes/Start.luau`, `Schirm.luau`, `Welt.luau` *(umbauen)* – drastisch entschlackt auf 1 Satz + 1 Aktionsknopf + Masken-Chancen + Masken-Augenlöcher für Gefangene + Kamera-Blickrichtung an Server melden.
  - `src/shared/Kirmes/Zahlen.luau` & `Texte.luau` *(umbauen)* – neue Spielwerte & die kurzen DE/FR-Sätze aus Abschnitt 5.
  - `tests/kirmesspiel/` *(anpassen)* – alte Rätsel-Tests durch Tests für Blick-Einfrieren, Karussell, Gefangen-Rettung, Solo und Finale ersetzen.

### D) Reihenfolge beim Bauen (erst testen, dann erweitern!)

1. **Stufe 1 – Spielbare Testfassung „Karussell“ (ZUERST!):**
   - `Blick.luau` + neuer `Hasan.luau` + `Karussell.luau` + `Gefangen.luau` + erste 60 Sekunden (`Kassenhaus` → `WegSued` → `Karussell`) + entschlackter `Schirm.luau` (nur 1 Aktionsknopf + 1 Satz).
   - **Test-Stopp auf echten Handys (allein & zu zweit):** Ist die Regel sofort ohne Text klar? Gruselt das Karussell? Macht es Spaß? Erst nach „Ja!“ weiter zu Stufe 2!
2. **Stufe 2 – Die übrigen drei Fahrgeschäfte:**
   - `Geisterbahn.luau` → kurz testen → `Spiegel.luau` (Handy-Spiegel-Trick!) → kurz testen → `Riesenrad.luau` → Licht-Leitlinien dazwischen anschließen.
3. **Stufe 3 – Finale & Der Falsche Freund:**
   - `Finale.luau` (Stromausfall, `Fluchtpfeile`, Galopp-Jagd, Haupttor aufdrücken, Gewinn- & Verlust-Szene aus `FilmKirmes`), `FalscherFreund.luau` und Eskalationsstufen 1–5.
4. **Stufe 4 – Nur Bonus (erst wenn das Hauptspiel schon 9/10 ist!):**
   - Alle 10 Grusel-Momente (wandernder Ballon, Schatten mit Zylinder, klatschende Ränge, Kassierer-Stuhl leer).
   - „Vorstellung der Nacht“-Karten (ab Runde 2) und freiwillige „Zugabe“-Runde.
   - Die 6 Geschichten-Zettel (`Zettelplatz`) mit kleinem Extra-Detail im guten Ende.
   - Eigene Holzklack-/Drehorgel-Tondateien (bis dahin reichen die vorhandenen Töne aus `ToeneZeiten.luau` & `MusikZeiten.luau` völlig aus!).

---

## 10. Die 3 Ideen, die den größten Unterschied machen

1. **Die Kirmes selbst zwingt euch zum „Blinzeln“:**
   Durch vorbeifahrende Karussellpferde, flackernde Geisterbahn-Dachbinder, reißende Spiegel und Riesenrad-Streben wird die Blicklinie auf Hasan ständig kurz zerschnitten. So funktioniert „Nicht wegschauen“ auch zu zweit und zu viert **ohne Langeweile und ohne Trick-Schlupfloch** – jede einzelne Sekunde hat Herzklopfen!
2. **Der Handy-Spiegel-Trick ohne Lag:**
   Im Spiegelkabinett ist der echte Hasan unsichtbar, aber direkt hinter den schon vorhandenen Glasscheiben bewegt sich sein sichtbares Spiegelbild synchron mit – und wer das Spiegelbild anschaut, friert den echten Hasan ein. Das schafft echten Kino-Horror ganz ohne Texträtsel und läuft auf jedem Handy flüssig.
3. **Aktiver Gefangener am Karussell + Der Falsche Freund ohne Taschenlampe:**
   Wer gefangen wird, langweilt sich nie (er schaut durch die Holzmaske, hält Hasan beim Vorbeidrehen kurz fest und läutet die Glocke), und der stumme, winkende Doppelgänger ohne Taschenlampe sorgt für den besten gemeinsamen Schrei-Moment im ganzen Spiel (*„Warte – bist du das da vorn?!“ – „NEIN, ICH BIN HINTER DIR!“*).
