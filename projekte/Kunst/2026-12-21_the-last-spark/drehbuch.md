# Drehbuch: The Last Spark

**Kernbotschaft (1 Satz):** Wer das Letzte, was er hat, weitergibt statt es zu behalten, kann eine ganze Welt wecken.

**Länge:** 29,75 s (714 Bilder) · **Format:** 1920 × 1080, 24 Bilder/s · **Sprache:** keine, verständlich ohne Ton
**Musik und Geräusche:** aus eigenem Programmcode (`build/audio.py`)

## Idee hinter der Geschichte

OHM ist ein kniehoher Wartungsroboter. Er hält die Kugel für seinen Schatz. In Wahrheit steht er die
ganze Zeit **im Brustkorb eines schlafenden Titanen**, der genauso aussieht wie er, nur 170-mal so
groß. Die Kugel ist dessen Herzfunke. Bilder vom Anfang kehren am Ende riesengroß wieder:

| Klein (Anfang) | Groß (Ende) |
|---|---|
| Irisblende in OHMs Auge öffnet sich | Irisblende in der Brust des Titanen öffnet sich |
| Keimling auf OHMs Kopf | blühender Baum auf dem Kopf des Titanen |
| OHM umarmt die Kugel | der Titan hält die Hände schützend vor sein Herz |
| stillstehende kleine Roboter auf dem Steg | weitere Titanen am Horizont |

## Einstellungen

| Nr. | Szene | Zeit | Bild und Handlung | Kamera | Ton |
|---|---|---|---|---|---|
| S1 | Der Blick | 0:00,0–0:02,0 | Dunkelheit. In einer Linse flackert ein Licht auf. Blendenlamellen öffnen sich, das Lid hebt sich, die Kugel spiegelt sich im Glas. | extreme Nahaufnahme, langsames Heranfahren | Flackern, feine Servos, erster Spieluhrton |
| S2 | Der Fund | 0:02,0–0:05,1 | OHM hebt die Glaskugel aus einem Nest aus Kabeln und Moos und staunt. Sie pulsiert, springt ihm aus den Händen und landet auf einer alten Schiene. | Halbnah mit Schwenk und Schärfeverlagerung | Pulsschlag, Aufprall auf Metall |
| S3 | Die Jagd | 0:05,1–0:15,8 | **Plansequenz, 10,7 s ohne Schnitt.** Die Kugel rollt, der Hebel löst die Klinke, das Gegengewicht fällt, das Getriebe läuft an, das Pendel kommt frei und trifft die Stütze, vier Stegplatten brechen weg. OHM rennt nebenher, bremst an der Kante, springt an eine Kette, schwingt über die Lücke, sprintet, hechtet und fängt die Kugel über dem Abgrund. | durchgehende Fahrt neben und über der Bahn, Ketten und Rohre ziehen im Vordergrund vorbei | jedes Geräusch folgt einem Ereignis der Simulation |
| S4 | Die Gabe | 0:15,8–0:19,0 | OHM drückt die Kugel an sich, sieht auf die leere Fassung, zögert und setzt sie ein. Die Klauen schließen, das Licht geht fast aus. Dann zündet das Herz. | ruhige Nahaufnahme | fast Stille, dann tiefer Schlag |
| S5 | Das Erwachen | 0:19,0–0:22,8 | Ringe kreisen, Zahnräder laufen nacheinander an, die kleinen Roboter öffnen die Augen. Die riesige Irisblende geht auf, Morgenlicht und Wind strömen herein. | Kran rückwärts vom Herzen in den Raum | Getriebe, Akkorde, Wind |
| S6 | Die Enthüllung | 0:22,8–0:29,8 | OHM steht vor dem Herzen, sein Keimling blüht. Die Kamera fliegt ohne Schnitt zurück: Brust, Gesicht, ganzer Titan im Wolkenmeer, weitere Titanen. Ein Lichtring läuft durch die Wolken und weckt sie. Titel. | exponentielle Rückfahrt, Abstand 1,4 bis 386 Einheiten | volles Thema, Herzschlag |

## Kettenreaktion in S3 (Ursache → Wirkung)

1. Kugel rollt über den **Hebel** und drückt ihn.
2. Der Hebel hebt die **Klinke** aus dem Sperrrad.
3. Das **Gegengewicht** fällt und dreht die Trommel.
4. Vier **Zahnräder** (32/14 und 44/18 Zähne) übersetzen ins Schnelle.
5. Die **Nocke** löst den Haken, das **Pendel** (9,4 Einheiten lang) schwingt frei.
6. Das Pendel trifft die **Stütze**, sie kippt.
7. Vier **Bodenplatten** reißen nacheinander ab und fallen in den Abgrund.
8. Eine **Kette** wird frei und schwingt. An ihr überquert OHM die Lücke.
9. Am Schienenende fällt die Kugel, OHM fängt sie.

## Figuren und Assets

| Asset | Art | Herkunft | Lizenz |
|---|---|---|---|
| OHM, Titanen, kleine Roboter | 3D-Geometrie aus Code | `build/spark/robot.py`, `titan.py` | eigene Arbeit |
| Brustkorb, Steg, Schienen, Getriebe, Herz | 3D-Geometrie aus Code | `build/spark/world.py` | eigene Arbeit |
| Oberflächenfotos | Texturen | Poly Haven | CC0, siehe `quellen.md` |
