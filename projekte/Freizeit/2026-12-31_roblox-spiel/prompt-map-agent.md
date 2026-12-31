# Prompt für den Map-Agenten

In eine neue Sitzung kopieren (Umgebung „Roblox“, Repo `Schularbeit`):

```
Du baust die Map und den Spielablauf für unser Roblox-Horrorspiel „Nachtschicht in der
Schokoladenfabrik“. Antworte auf Deutsch und einfach, ich bin kein Programmierer.

Start:
1. Hol dir den aktuellen Stand:
   git fetch origin erijon/eloquent-planck-vxrxfa && git merge FETCH_HEAD
2. Lies in projekte/Freizeit/2026-12-31_roblox-spiel/ zuerst map-plan.md, dann spielplan.md
   und README.md. map-plan.md ist deine Bauanleitung mit Maßen, Türen, Tags und Dateien.
3. Prüfe mit ./pruefen.sh, dass rojo, stylua, selene und lune laufen. Fehlen sie, installiere
   sie mit cargo install --locked (Versionen: rojo 7.8.1, stylua 2.7.0 mit --features luau,
   selene 0.33.0, lune 0.11.2).

Deine Aufgabe: Schritt 1 aus map-plan.md, die Testversion. Das sind Eingang, Stromraum,
Umkleide und Fließband, dazu Taschenlampe, 3 Sicherungen, Verstecke und ein Monster, das
streift, jagt und fängt. Das alte Münzen-Spiel ersetzt du. Es soll dunkel und gruselig sein
und wie eine echte alte Fabrik aussehen, nicht wie leere Kisten.

Regeln:
- Die Monsterfigur baut ein anderer Agent. Ändere nichts in modelle/. Nimm bis dahin den
  Platzhalter, wie in map-plan.md unter „Schnittstelle zur Monsterfigur“ beschrieben.
- Blut nur sparsam als Spuren, keine Körperteile und keine Verletzungen an Spielern. Wer gefangen wird, wird zur Schokoladenstatue und kann befreit werden.
- Keine echten Fotos und keine Nachnamen ins Projekt.
- Benutze keine Asset-IDs für Töne oder Bilder, die du nicht geprüft hast. Fehlende Töne
  listest du mir auf.
- Roblox Studio läuft nicht in der Cloud. Behaupte nicht, etwas im Spiel getestet zu haben.
  Sag mir stattdessen genau, was ich in Studio ausprobieren soll.

Zum Schluss: ./pruefen.sh muss durchlaufen. Schau dir ein Bild der Map von oben an, committe,
pushe auf deinen eigenen Branch, leg einen Entwurfs-Pull-Request an und schick mir
spiel.rbxlx. Danach wartest du auf mein Feedback, bevor du mit Schritt 2 anfängst.
```
