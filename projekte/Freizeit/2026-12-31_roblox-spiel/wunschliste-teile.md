# Wunschliste: 3D-Teile und Geräusche für Paket 1

Bis dahin laufen Platzhalter: Dose und Batterie sind aus Zylindern gebaut, die Geräusche sind verfremdete vorhandene.
Alles andere an Paket 1 ist unabhängig davon fertig.

## Hochzuladen

| Datei | Als | Nummer eintragen in |
|---|---|---|
| `symbole/symbole2.png` (Dose, Lunge, je 256 Pixel) | Bild | `src/client/Anzeige.luau`, `SYMBOLE2` (Form: `rbxassetid://…`) |
| `symbole/symbole3.png` (sechs Kreidebilder für Tafel und Tresor) | Bild | `src/client/Zeichen.luau`, `BILDER` (Form: `rbxassetid://…`), noch offen |

`symbole2.png` ist hochgeladen und in `SYMBOLE2` eingetragen. Fehlt es einmal (leerer Eintrag), steht auf den Knöpfen „Werfen“ und „Luft“ (französisch „Lancer“ und „Souffle“).

## 3D-Teile

| Name | Maße in Studs | Beschreibung | Eingebaut in |
|---|---|---|---|
| `Blechdose` | 1,0 hoch, 0,75 breit | verbeulte Kakaodose, abgeriebenes Etikett, Rost am Rand, offener Deckel; höchstens 1.500 Dreiecke | `src/server/Dosen.luau`, `baue` |
| `Batterie` | 0,85 lang, 0,5 breit | dicke alte Batterie, schwarz mit Kupferkappe, leicht ausgelaufen; höchstens 800 Dreiecke | `src/server/Batterie.luau`, `baue` |

## Geräusche (echte Aufnahmen, am besten CC0)

Ersatz steht in `src/client/Geraeusch.luau`. Neue Abschnitte in `toene/ChocoAlanToene.ogg` lassen sich dort mit ihrem Namen spielen.

| Name | Länge | Beschreibung | Aufruf in |
|---|---|---|---|
| Dosenknall | 1,5 s | Blechdose schlägt auf Beton, hüpft und rollt aus | `client/Dosen.luau` |
| Dosegriff | 0,4 s | Dose wird aufgehoben, leises Blech | `client/Dosen.luau` |
| Einatmen | 0,5 s | hastiges, erschrockenes Luftholen, Kind oder neutral | `client/Luft.luau` |
| Ausatmen | 1,2 s | zittriges, erleichtertes Ausatmen | `client/Luft.luau` |
| Rohrschlag | 0,8 s | dumpfer Schlag auf ein langes Metallrohr mit Nachhall | `client/Ereignisse.luau`, Klopfen |
| Spindrütteln | 1,8 s | Blechtüren klappern heftig | `client/Ereignisse.luau`, Spinde |
| Lampenaus | 0,5 s | schweres Relais, Leuchtröhre geht aus | `client/Ereignisse.luau`, Lampen |
| Zischen | 4 s Schleife | Dampf entweicht unter Druck | `client/Ereignisse.luau`, Rohrbruch |
| Rohrknall | 2 s | Rohr platzt, danach Dampf und zähe Tropfen | `client/Ereignisse.luau`, Rohrbruch |
| Torschlag | 1,5 s | drei weit entfernte, sehr schwere Schläge gegen ein Tor (einzeln) | `client/Ereignisse.luau`, Kontrolle |
| Kettenzug | 2 s Schleife | schwere rostige Kette läuft über eine Rolle | `client/Halten.luau` |
| Rolltorfall | 1,5 s | Metalltor rauscht herunter und kracht auf Beton | `client/Halten.luau` |
| Torkreischen | 2,5 s | rostiges Metall kreischt sehr laut und langsam | `client/Kurbeln.luau` |
| Kurbel | 2 s Schleife | Zahnräder und Sperrklinke, schwergängig | `client/Kurbeln.luau` |
| Tresorschloss | 1 s | Bolzen fahren zurück, schwere Tür schwingt auf | `client/Tresor.luau` |
| Tresoralarm | 1,5 s | alte Klingel schrillt | `client/Tresor.luau` |
| Batterieklick | 0,6 s | Batterie wird eingelegt, Deckel klickt | `client/Batterie.luau` |
