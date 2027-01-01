# Hasans Bewegungen: Vorschau und Prüfung

Die Bewegungen stehen in `src/shared/HasanPosen.luau` (Haltungen) und `src/shared/Level/HasanBewegung.luau` (Zeiten, Zahlen, Tonmarken).
`src/client/Monster/Hasan.luau` stellt damit die Gelenke. Hier wird nur angesehen und gemessen.

Braucht `lune`, Node mit `three` und `playwright`, `ffmpeg` und Python mit `numpy` und `scipy`. In diesem Ordner, `<D>` ist ein Ordner
außerhalb des Repos, in dem `npm i three` gelaufen ist:

```sh
lune run ausgeben <D>                      # spielt alle Szenen ab, 30 Bilder je Sekunde
python pruefen.py <D>                      # Rutschen, Boden, Hände im Körper, Kopfhöhe
node film.js <D> bogen jagd_seite 3 90     # jedes 3. Bild, von der Seite
node film.js <D> video jagd_spiel          # MP4
```

Tests: `lune run tests/hasan/bewegung` und `lune run tests/hasan/figur` im Hauptordner.

## So funktioniert es

- Eine Haltung sagt, **wo die Fäden ziehen**: Hals, Rumpf, Kopf, Füße, Arme. `gelenke` rechnet daraus alle 15 Gelenke aus.
- Der Hals gleitet auf fester Höhe, der Körper hängt darunter. Deshalb ist der Kopf beim Gehen ganz ruhig.
- Die Füße stehen auf festen Punkten am Boden. Die Beine richten sich danach, auch in Kurven.
- `rasten` ist der harte Ruck auf den Schlag, `pendeln` der losgelassene Faden, `faden` die Verspätung von Gelenk zu Gelenk.

## Anschließen (macht die Hauptsitzung)

1. `client/Monster/init.client.luau`: Modelle mit `Bewegung = "Hasan"` an `Hasan.neu(modell)` geben, in `PreSimulation`
   `figur:schritt(dt, workspace:GetServerTimeNow(), wurzel.AssemblyLinearVelocity, Abstand zur Kamera)` aufrufen. Den Zustand nicht durch
   die Liste in `MonsterPosen.ZUSTAENDE` filtern.
2. Der Server setzt `Zustand` und `ZustandSeit`. Bei `Enttarnt`: nach 0,02 s `Hasan.riss(Kopf der Kopie)`, nach 0,15 s Kopie weg,
   Hasan sichtbar und `Hasan.wolke(...)`. Er steht dabei still, ebenso bei der `Verbeugung`.
3. In `pruefen.sh`: die zwei Tests oben.

## Noch nicht in Roblox getestet

Alles ist nur hier gerechnet und mit einem eigenen Programm gezeichnet. Licht, Partikel, Bildrate auf dem Handy und das Zusammenspiel mit
dem Server sind in Roblox noch offen. Die Kopie im Video ist ein Platzhalter für die Spielerfigur.
