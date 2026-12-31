# Nachtschicht in der Schokoladenfabrik

Schritt 2 • Private Testversion für 1 bis 4 Personen. Öffne `spiel.rbxlx` auf einem PC oder Mac in Roblox Studio. Mit F5 startest du allein. Für zwei Fenster wähle im Testmenü „Server & Clients“, stelle zwei Spieler ein und starte den Test.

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

- Karte und provisorische Figur entstehen in `karte/bauen.luau`. Für das fertige Modell später nur den Pfad unter ServerStorage → Monster → ChocoAlan in `default.project.json` austauschen.
- In `src/shared/Level/Fabrik.luau` stehen Tempo, Zeiten und Aufgaben. Der Server verwaltet Funde, Spinde, Monster und Rettungen. Die Anzeige und das Licht liegen in `src/client/`.
- 14 Spinde, davon sechs in der Umkleide. Das Monster startet in der Kesselhalle. Im Lager und im Formenraum ist je eine Spur mit dem Tag `Blut` markiert. Die Einstellung „Weniger Grusel“ folgt später.
- Noch stumm. Es fehlen Kichern, Schritte, Herzschlag, Jagdmusik, Lampenschalter, Spindgeräusch, Tropfen, Sicherungsklick, Stromstart, Bandgeräusch, Kühlung, Kessel, Presse, Schlüssel, Alarm, Haupttor und die Geräusche beim Fangen und Befreien.

Änderungen nur in Studio werden beim nächsten Bau aus dem Quellcode überschrieben. Bewahre deine Studio-Fassung separat auf.
