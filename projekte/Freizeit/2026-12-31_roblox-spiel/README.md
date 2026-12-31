# Nachtschicht in der Schokoladenfabrik

Schritt 3 • Private Testversion für 1 bis 4 Personen. Öffne `spiel.rbxlx` auf einem PC oder Mac in Roblox Studio. Mit F5 startest du allein. Für zwei Fenster wähle im Testmenü „Server & Clients“, stelle zwei Spieler ein und starte den Test.

## Licht, Ton und Schreckmomente testen

Drücke **G** oder tippe oben rechts auf **Weniger Grusel**. Das gilt für dich bis zum Verlassen des Spiels. Dein Mitspieler kann unabhängig wählen. Auch bei einem neuen Versuch bleibt die Wahl bestehen.

1. Beginnt mit zwei Clients. Schaltet den ruhigen Modus in einem Fenster ein. Dort sollen Blutspuren im Lager und Formenraum verschwinden, das Licht heller werden und die Spielgeräusche leiser sein. Prüft, ob der andere weiter die normale Ansicht hat.
2. Vergleicht den blauen Dunst im Kühlraum mit dem warmen Licht am Kessel. Bei Strom soll eine nahe Leuchte gelegentlich abdunkeln. Im ruhigen Modus bleiben Leuchte und Taschenlampe stabil.
3. Schaut aus ein paar Schritten Abstand auf die Vorderseite eines freien Spinds oder eine Statue im Kühlraum. Für den Schatten schaut weit in einen freien Gang. Schreckmomente brauchen freie Sicht, mindestens 60 Sekunden Abstand und einen gewissen Abstand zum echten Gegner. Pro Runde kann jede der drei Szenen einmal auftreten. Der Schatten kann niemanden fangen.
4. Achtet bei der Jagd auf schnellere Schritte, die Arme und den Puls. Für die Nahaufnahme beim Fangen wartet mindestens 60 Sekunden nach dem letzten Schreckmoment. Schaltet zum Vergleich „Weniger Grusel“ ein. Beim Einschalten setzt der Schalter das Spielerattribut `WenigerGrusel` auf `true`, beim Ausschalten auf `false`. Mit aktivem Schalter oder innerhalb der 60 Sekunden läuft beim Fang nur Schokolade über das Bild. In beiden Modi bleiben die Regeln für Rettung und Leben gleich.
5. Achtet auf die Ausgabe in Studio. Prüft die Lautstärke zuerst leise und vergleicht Handy und PC. Echte Bewegung, Tonwiedergabe und Kamerawirkung sind in der Cloud nicht überprüfbar.

## Musterraum Kesselhalle ansehen

Die Kesselhalle ist der erste Raum im neuen, realistischen Stil. Die anderen Räume sind noch im alten Stil (siehe `bestandsaufnahme.md`).

1. Geh ohne Strom durch Eingang und Produktion in die Halle. Nur Notausgangsschilder und schwaches Mondlicht sollen leuchten.
2. Schalte den Strom ein. Jetzt glüht das Ofenloch, und die Hängelampen werfen klare Schatten.
3. Prüfe, ob du an Fässern, Rohren und Treppen nirgends hängen bleibst und ob das Monster dir folgt.
4. Teste einmal auf dem Handy, ob es flüssig läuft.
5. Hol danach die 3D-Teile dazu (Anleitung in `modelle_fabrik/README.md`) und vergleiche.

## Probiert diese Runde aus

1. Geh vom Haupttor geradeaus zum Empfang links. Halte E für eine Lampe. F schaltet sie um. Auf dem Touchscreen kannst du die Hinweise antippen.
2. Folge den grünen Schildern im Kreis über Stromraum, Umkleide und Fließband zurück zum Empfang. Von der Produktion führen weitere Durchgänge zur Presse und in die Kesselhalle. Nur das Haupttor ist verriegelt. Prüfe, ob du bei ausgeschalteter Lampe noch zurückfindest.
3. Nach der ersten Lampe bleiben 12 Sekunden bis zur Streife. Eine Sicherung weckt das Monster sofort, sonst spätestens nach zwei Minuten. Shift schaltet Rennen ein und aus, C schaltet Schleichen um. Renn hinter einem Generator entlang und wechsle dann die Richtung. Prüfe, ob das Monster dich durch die Wand sieht oder am letzten Ort sucht.
4. Geh von vorn an einen Spind. E versteckt dich, F bringt dich heraus. Testet zu zweit, ob derselbe Spind für den anderen besetzt bleibt.
5. Lass dich fangen. Allein hast du drei Leben. Zu zweit muss der andere vier Sekunden direkt neben der Schokoladenstatue bleiben. Geh nach zwei Sekunden weg und prüfe, ob der Fortschritt wieder bei null beginnt. Wenn alle gefangen sind, startet die Runde nach 16 Sekunden neu.
6. Sucht drei gelbe Sicherungen. Sie gehören dem ganzen Team. Setzt sie mit je einmal E am Kasten an der Ostwand im Stromraum ein. Prüft, ob Licht und beide Bänder anspringen. Mit der dritten Sicherung erscheinen die Zutaten.
7. Teilt euch die Suche auf. Kakao liegt im Lager, Milch im Kühlraum und Zucker im Formenraum. Jede Zutat hat drei mögliche Plätze. Die Anzeige nennt noch fehlende Zutaten. Ein Fang löscht keine Funde.
8. Geht durch die Produktion in die Kesselhalle. Nehmt eine der beiden Treppen und füllt auf dem Steg die Zutaten mit E ein. Testet auch den Rückweg über die andere Treppe. Prüft, ob das Monster auf die Treppe kommt.
9. Nach zwölf Sekunden ist der Schlüssel an der Presse im Formenraum bereit. Das Monster bewacht jetzt die Gegend um die Presse. Beim Aufnehmen beginnt die Jagd unter rotem Alarmlicht.
10. Lauft durch die Produktion zum Empfang. Öffnet mit E das Haupttor. Sobald die erste freie Person auf den Vorplatz läuft, gewinnt das Team. Nach 16 Sekunden müssen Tor, Licht und Fortschritt zurückgesetzt sein. Stoppt einmal die Zeit bis zur Flucht, damit wir die Schwierigkeit auf 10 bis 15 Minuten abstimmen können.

## Weiterbauen

`./pruefen.sh` prüft die Formatierung und den Code, erzeugt die Karte samt Platzhalter, baut die Spieldatei und prüft ihren Aufbau. Der Wegtest sucht auf einem Raster mit drei Studs Platz für die Spielfigur nach erreichbaren Punkten, jeweils vor Möbeln. Bewegung, Kamera, Beleuchtung und Monsterverhalten brauchen einen Test in Studio.

- Die Kesselhalle steht in `karte/kesselhalle.luau`. Die weichen Schmutzflecken nutzen eine Textur, die Roblox mitbringt (`rbxasset://textures/particles/explosion01_smoke_main.dds`).
- Kontrollbilder: `lune run karte/ausgeben teile.json`, danach `karte/ansicht.py` (Python mit `bpy`). Sie sind eine Näherung an das Aussehen im Spiel.
- Karte und provisorische Figur entstehen in `karte/bauen.luau`. Für das fertige Modell später nur den Pfad unter ServerStorage → Monster → ChocoAlan in `default.project.json` austauschen.
- In `src/shared/Level/Fabrik.luau` stehen Tempo, Zeiten und Aufgaben. Der Server verwaltet Funde, Spinde, Monster und Rettungen. Die Anzeige und das Licht liegen in `src/client/`. Die Monsterbewegungen und der Fang kommen aus `src/client/Monster/` und `src/shared/MonsterPosen.luau`. Der Platzhalter nutzt dieselben sechs Gelenknamen wie das vorgesehene Modell.
- 14 Spinde, davon sechs in der Umkleide. Das Monster startet in der Kesselhalle. Im Lager und im Formenraum ist je eine Spur mit dem Tag `Blut` markiert.

## Tonquellen

Für Schritte, Puls, Spind, Luftzug, Band, Schalter, Sicherungen, Guss, Schlüssel, Tor und Fang verwendet das Spiel sechs mit Roblox ausgelieferte Effekte in verschiedenen Geschwindigkeiten. Die Dateinamen stehen in `src/client/Ton.luau`. Das Paket `content-sounds.zip` des Windows-Clients `version-dad5a61e875c45b3` wurde mit dem Paketverzeichnis abgeglichen. Alle sechs Dateien ließen sich mit FFmpeg dekodieren. Die Spieldatei verweist ausschließlich auf lokale Roblox-Sounds. Es wurden keine Audiodateien hochgeladen.

Noch offen sind Kichern, Jagdmusik, Alarmsirene, Duschentropfen, Pressengeräusch und ein eigener Befreiungston. Die verwendeten Effekte sind Annäherungen. Das detaillierte Modell liegt als GLB im Modellordner. Bis zum Studio-Import gemäß `modelle/README.md` zeigt das Spiel den beweglichen Platzhalter.

Änderungen nur in Studio werden beim nächsten Bau aus dem Quellcode überschrieben. Bewahre deine Studio-Fassung separat auf.
