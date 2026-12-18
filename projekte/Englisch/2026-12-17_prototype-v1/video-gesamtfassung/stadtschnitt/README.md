# Prototype V-1 · Stadtschnitt

**[Film als MP4 herunterladen](https://github.com/misinierijon4-debug/Schularbeit/releases/download/prototype-v1-stadtschnitt/Prototype-V1-Stadtschnitt.mp4)** · [Englische Untertitel als SRT](Prototype-V1-Stadtschnitt.en.srt)

Für den Download mit einem GitHub-Konto anmelden, das Zugriff auf das private Repository hat.

Diese Schnittfassung baut auf dem unveränderten [V6-Export](../README.md) auf. Der Film dauert 11:58,967 einschließlich Abspann. Das Bild hat 1920 × 1080 Pixel bei 30 fps. Die MP4 enthält englischen Stereoton und eine wählbare englische Untertitelspur. Einige Player schalten sie beim Öffnen ein. Für die Vorführung ohne Text im Menü „Untertitel“ die Spur deaktivieren.

## Änderungen gegenüber V6

| Filmzeit | Schnitt |
| --- | --- |
| 00:00 | Die Stadt im Morgengrauen mit dem fiktiven Datum 22.09.2030. Die Bahn fährt am Krankenhaus und am Nexus-Turm vorbei. |
| 00:10 | Die Uhr von Vance zeigt denselben Tag. Der Sekundenzeiger und zwei mechanische Klicks leiten zu Victors erster Zeile über. |
| 03:02 und 03:18 | Der Livestream reagiert auf „buffering“ und „clip that“. |
| 04:30 bis 04:50 | Blätter im Park und die Nahaufnahme der Buchseite greifen V-1s spätere Frage an Victor vorweg. |
| 07:12 | Der Zeitsprung führt zur beleuchteten Stadt bei Nacht. |
| 11:12 | Auf den Tastendruck folgt das Erlöschen der Stadtlichter. In der anschließenden Laborszene sind die dunklen Mitteltöne angehoben. |

Der neue Anfang verlängert den Film um 216 Bilder. Alle weiteren Ergänzungen ersetzen Bildmaterial innerhalb des bestehenden Schnitts. Dialoge, Schlusskarte und Abspann behalten ihre Abstände. [Gestaltungsnotizen](design.md)

## Neuerstellung unter Windows

Getestete Einzelwerkzeuge unter Python 3.14 mit den installierten Windows-Schriften Consolas, Georgia und Segoe UI. Aus diesem Ordner in einer Python-Umgebung ausführen. Für die Arbeitsdateien etwa 2 GB freihalten.

```powershell
python -m pip install av==19.1.0 numpy==2.5.4 Pillow==13.0.0 imageio-ffmpeg==0.8.2
$env:FFMPEG = python -c "import imageio_ffmpeg as ff; print(ff.get_ffmpeg_exe())"
python build.py
```

Der Aufruf baut V6 aus den 28 Teilen im übergeordneten Exportordner, rendert die neuen Einstellungen und schreibt die MP4, eine separate englische SRT und den Prüfbericht nach `out/`. Ein optionaler Zielordner kann als Argument angegeben werden. Vorhandene Filmdateien werden nicht überschrieben. Das Programm benötigt nach der Installation keinen Internetzugang. Die 197 MB große neue MP4 bleibt außerhalb der Git-Historie.

## Material und Prüfung

Die neuen Außenbilder, Requisiten und Einblendungen sind eigens programmierte Zeichnungen. Der Buchauszug stammt aus dem vorhandenen [Drehbuch, Zeile S4-04](../../drehbuch.md), John Milton, *Paradise Lost*, Buch X. Die neue Eröffnungsmusik greift das D–E–A-Motiv der [Parkmusik](../score/README.md) auf. Musik, Stadtatmosphäre, Bahn, Tastatur und Uhr entstehen mit KI-Unterstützung per Synthese in `finish.py`. Keine neuen Sprachaufnahmen oder fremden Samples. [Quellen des bisherigen Tons](../AUDIO-SOURCES.md)

Der geprüfte lokale Export hat SHA-256 `495008a5f2240fff668f2060cf78917cc46c10f4323a7740f4890148792302d5`. Der Encoder kann bei anderen Versionen oder anderer Hardware abweichende Dateien erzeugen.

- 21.569 Bilder vollständig dekodiert, Zeitraster und alle fünf Kapitel geprüft.
- 153 Untertitel in MP4 und SRT mit V6 abgeglichen. Der Versatz beträgt überall +7,2 Sekunden. Die Genauigkeit innerhalb einzelner Sätze entspricht der [Originalspur](../untertitel/README.md).
- Kleinste Korrelation des auf 12 kHz heruntergerechneten Monotons in den 153 Dialogfenstern gegenüber V6 bei gleichem Versatz 0,999969. Lautheit −18,5 LUFS, True Peak −1,8 dBTP. Schlusskarte und Abspann bleiben still.
- Sichtkontrolle über Kontaktbögen, einzelne Schnittbilder und Detailausschnitte. Anfang abgehört. Keine vollständige menschliche Echtzeitsichtung und kein Test am Klassenraumbeamer.
