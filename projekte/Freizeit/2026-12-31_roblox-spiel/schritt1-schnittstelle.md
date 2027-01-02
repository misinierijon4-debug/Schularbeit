# Schritt 1 der Kirmes: Was die Teile voneinander wissen

Gilt für `src/server/Kirmes`, `src/client/Kirmes` und `src/shared/Kirmes`. Zahlen: `src/shared/Kirmes/Jagd.luau`. Spielidee: `plan-hasan-show.md` (Ergänzung geht vor).

## Ablauf

Film → **Nacht**: Auf der ganzen Kirmes liegen leuchtende Bälle. Man trägt höchstens zwei. Liegen genug im Korb vor der Wurfbude, geht sie auf.
Mit Bällen kann man auch auf Hasan werfen (4 s benommen). Dazwischen jagt Hasan, und immer wieder bekommt einer die schwarze Karte.
Wurfbude gewonnen → goldener Chip → **Flucht**: Chip in den Automaten am Riesenrad werfen (`FLUCHT.automat`, am anderen Ende der Kirmes), die Lichtspur geht an, das Haupttor öffnet sich langsam, quer über den Platz dorthin rennen und hinaus → **Ende**.

## Attribute an der Karte (`workspace.Kirmes`), setzt nur der Server

| Name | Werte |
|---|---|
| `Phase` | `Start`, `Ankunft` (Film), `Nacht`, `Flucht`, `Ende` |
| `Beginn`, `FluchtSeit`, `Schluss` | Serverzeit (`workspace:GetServerTimeNow()`) |
| `Runde`, `Gut`, `Allein` | Nummer, gewonnen?, nur ein Spieler? |
| `Korb`, `KorbZiel` | Bälle im Korb und wie viele es braucht |
| `Bude` | `Zu`, `Offen`, `Fertig` |
| `BudeStand` | 0 bis 1 |
| `Chip` | `""`, `Bude` (liegt auf dem Tresen), Name des Trägers, `Tor` (eingeworfen, Tor geht auf) |
| `ChipOrt` | Vector3, solange er liegt |
| `TorSeit` | Serverzeit, ab der das Tor aufgeht. Nach `FLUCHT.oeffnen` Sekunden ist es offen |
| `KarteBei` | `""`, Spielername oder `Pappfigur` |
| `KarteSeit` | Serverzeit der Übergabe an den ersten Träger. Nach `KARTE.dauer` ist sie verbrannt |

## Attribute am Spieler

`Tempo` (`Schritt`/`Rennen`), `Rennwunsch` (bool), `Kraft` (0..1), `Baelle` (0..2), `AmStand` (bool: steht an der offenen Wurfbude und hat beliebig viele Bälle),
`Versteckt` (bool), `VersteckEnde` (Serverzeit, dann muss man raus), `Lauscht` (bool: Hasan steht davor, Knopf halten = Luft anhalten),
`Gefangen` (bool), `FreiAb` (Serverzeit), `Figur` (Nummer der Pappfigur, durch die man sieht), `Leben` (für die ganze Gruppe gleich, 3 am Anfang; eins ist weg, wenn alle zugleich gefangen sind, dann kommen alle nach 4 s frei; bei 0 ist verloren),
`Karte` (bool), `KarteSperre` (Serverzeit, ab der man sie weitergeben kann), `Entdeckt` (Serverzeit), `Draussen` (bool, entkommen),
`Aktion` (was der eine Knopf gerade tut, `""` = kein Knopf), `Hilfe` (0..1 beim Retten).

**Werte von `Aktion`:** `Ball` (aufheben), `Korb` (Bälle hineinlegen), `Verstecken`, `Raus`, `Luft` (halten!), `Retten` (halten!), `Karte` (weitergeben), `Chip` (nehmen), `Tor` (Chip in den Automaten am Riesenrad einwerfen), `Klappern` (gefangen).

## Vom Handy zum Server: `ReplicatedStorage.Kirmes:FireServer(name, wert)`

`Bereit`, `Weiter` (Film), `Nochmal`, `Rennen` (bool), `Druck` (Aktion, einmal beim Antippen), `Halten` (bool, Knopf unten/oben, nur bei `Luft` und `Retten`),
`Werfen` (Richtung als Einheitsvektor der Kamera), `Figur` (+1/-1, gefangen: nächste Pappfigur).

## Vom Server zum Handy: `remote:FireClient(p, name, daten)`

| Name | Daten | Bedeutung |
|---|---|---|
| `Film`, `FilmAus` | | wie bisher |
| `Ton` | `{ name, ort }` | Geräusch, siehe unten |
| `Ansage` | `{ satz }` | Gong und Hasans Durchsage als Untertitel. `satz` = Schlüssel in `src/shared/Kirmes/Ansagen.luau` |
| `Flug` | `{ von, tempo, schwere, dauer, wer }` | Ball fliegt (`von + tempo*t - (0, schwere*t²/2, 0)`) |
| `Getroffen` | `{ ort, wer }` | Hasan getroffen |
| `Karte` | `{ art, wer, von }` | `neu`, `gegeben`, `verbrannt` (Ball gewonnen), `figur` (einer Pappfigur zugesteckt), `weg` |
| `Vorhang` | `{ ort }` | Hasan verschwindet hier: Konfetti, dann Stille |
| `Fang` | `{ wer }` | Schreckbild nur beim Gefangenen |
| `Befreit` | `{ wer, ort }` | |
| `Klappern` | `{ figur, ort }` | Pappfigur leuchtet kurz und klappert |
| `Tuer` | `{ nr, ort }` | verschlossene Tür ging für den Kartenträger auf |
| `Bude` | frei, gehört der Wurfbude | |

**Ansagen (Schlüssel):** `Willkommen`, `Ball` (der erste im Korb), `KarteNeu`, `BudeAuf`, `Chip` (Hasan klatscht), `Flucht`, `Tor`, `Gefangen`, `Laufen` (er lässt euch laufen und verbeugt sich),
`Locken1` bis `Locken5` (zwischendurch).

**Töne, die der Server meldet:** `Ballnahme`, `Ballkorb`, `Aufprall`, `Spindtuer`, `Klatschen`, `Kichern`, `Starren` (er hat dich entdeckt), `Stimme` (Schreck von vorn), `TuerAuf`, `TorAuf`, `ChipNimm`, `ChipRein`, `Umfallen`.

## Hasan: `workspace.Hasan`

`Zustand`, `ZustandSeit`, `Lage` (CFrame der Wurzel, der Client bewegt ihn weich dorthin), `Da` (bool, sonst ist er unter der Karte).
Zustände: `Streife`, `Horchen`, `Suche`, `Jagd`, `Benommen`, `Verbeugung`, `Beifall`, `Winken`, `Ruhe`, `Fang`, `ZweitesGesicht`.

## Dateien

| Wer | Dateien |
|---|---|
| Hauptsitzung | `server/Kirmes/{Runde,Netz,Jaeger,Karte,Baelle,Tueren,Gefangen}.luau`, `client/Kirmes/Start.luau`, `shared/Kirmes/Jagd.luau`, Tests der Runde |
| Helfer 1 | `server/Kirmes/Wurfbude.luau`, `client/Kirmes/Wurfbude.luau`, `shared/Kirmes/Wurf.luau`, `tests/kirmesspiel/wurfbude.luau` |
| Helfer 2 | `client/Kirmes/{Nachtschirm,Nachtklang,Nachtlicht}.luau`, `shared/Kirmes/Ansagen.luau`, `shared/Kirmes/Nachttexte.luau`, `tests/kirmesspiel/nachtschirm.luau` |

**Client-Module** haben alle dieselbe Form: `M.neu(k) -> api` mit `k = { karte, figur, me, gui, remote }`, `api.bild(dt, phase, t)` jedes Bild (`t` = Sekunden seit `Beginn`),
`api.post(name, daten)` für jede Nachricht vom Server. `Nachtschirm` liefert außerdem `api.vorn` (ScreenGui).

**Server-Modul Wurfbude:** `M.neu(o) -> api`.
`o`: `karte`, `eltern` (Ordner für neue Teile), `zufall(a, b)`, `jetzt()`, `alle()` (Liste der freien Spieler), `wurzel(p)`, `sende(name, daten)` (an alle), `ton(name, ort)`, `setze(name, wert)` (Kartenattribut),
`laerm(ort)` (Hasan hört das), `hasanZeig(cf, zustand)` (stellt Hasan hin, `cf` = Füße am Boden, Blick nach -Z des CFrame), `hasanWeg()`, `fertig(ort)` (gewonnen, Chip liegt dort).
`api`: `oeffne()`, `amStand(p, ort) -> bool`, `wirf(p, richtung)`, `schritt(dt)`, `ende()` (räumt alles auf, auch mittendrin).
