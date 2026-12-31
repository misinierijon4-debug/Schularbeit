# Roblox-Spiel

Startprojekt: Münzen sammeln, mit Rangliste für alle Mitspieler.

## Spielen und testen

1. [Roblox Studio](https://create.roblox.com/) auf einem Windows-PC oder Mac installieren und anmelden.
2. `spiel.rbxlx` herunterladen und in Studio öffnen.
3. Auf **Play** klicken (oder F5).

## Zu zweit bauen

Das Spiel in Studio zu Roblox hochladen (**File → Publish to Roblox**), dann über
**Collaborate** den anderen einladen. So arbeitet ihr gleichzeitig am selben Spiel.

## Mit Claude weiterbauen

Claude ändert den Code in `src/` und baut mit `./pruefen.sh` eine neue `spiel.rbxlx`.
**Achtung:** Was ihr nur in Studio baut, ist in dieser neuen Datei nicht enthalten.
Sobald ihr selbst in Studio baut, übernehmt ihr deshalb nur die geänderten Skripte
oder verbindet Studio über [Rojo](https://rojo.space/docs/v7/) mit dem Ordner auf eurem PC.

| Ordner | Inhalt |
|---|---|
| `src/shared/Config.luau` | Einstellungen, z. B. Anzahl der Münzen |
| `src/server/` | Spielregeln und Punkte |
| `src/client/` | Anzeige beim Spieler |
| `tests/` | automatische Prüfungen |

Werkzeuge: Rojo, StyLua, Selene und Lune.
