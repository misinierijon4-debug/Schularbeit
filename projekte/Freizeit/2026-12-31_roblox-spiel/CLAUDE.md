# Qualitätsstandard für das Roblox-Spiel

Der Nutzer hat festgelegt: Das Niveau von Choco-Alan (`modelle/`) und seinen Geräuschen (`toene/`)
ist der Standard für alles Weitere, also auch für neue Monster, Level, Räume und Töne.

- **Realistisch und gruselig.** Keine Figuren aus einfachen Blöcken als Endergebnis. Platzhalter sind
  nur übergangsweise erlaubt und werden als Platzhalter benannt.
- **Details behalten.** Figuren als echte Skulptur mit Texturen, aufgeteilt in Teile mit höchstens
  20.000 Dreiecken.
- **Echte Aufnahmen** für Geräusche, frei lizenziert (am besten CC0), verfremdet und gemischt.
  Quelle und Lizenz aufschreiben. Alles möglichst in einer Datei, damit nur ein Upload nötig ist.
- **Bewegung, Ton und Spielablauf passen zusammen**, zum Beispiel Schritte zu den Füßen.
- **Blut sparsam** als Spuren, keine Körperteile, keine Verletzungen an Spielern.
- **Deutsch und Französisch.** Jeder Spieler wählt seine Sprache. Jeder sichtbare Text (Aufgaben, Knöpfe,
  Schilder, Untertitel) steht in beiden Sprachen in `src/shared/Sprache.luau`, `tests/sprache.luau` prüft das.
  Es wird immer nur die gewählte Sprache gezeigt. Gewählt wird beim Spielstart.
- **Freier Bildschirm.** Nur anzeigen, was man gerade braucht. Keine zusätzlichen Dauerknöpfe.
- **Immer Ich-Perspektive** (nur in der Lobby ist die Kamera frei) und **sehr dunkel**: Licht kommt fast nur von der Taschenlampe.
- **Alan ist ein Riese** (8,5 Studs). Türen, Decken und Wege brauchen mindestens 9 Studs Höhe.
- Es gibt keinen ruhigen Modus mehr („Weniger Grusel“ wurde auf Wunsch des Nutzers entfernt).
- **Prüfen vor dem Zeigen:** `./pruefen.sh`, Bilder oder Hörprobe ansehen bzw. messen und dem Nutzer
  schicken. Ehrlich sagen, was noch nicht in Roblox Studio getestet ist.
- **Keine Fotos und keine echten Namen** von Kindern ins Repo, außer dem Figurennamen Choco-Alan.
