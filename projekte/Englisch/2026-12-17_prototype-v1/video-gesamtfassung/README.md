# Prototype V‑1 · Gesamtfilm für die Vorführung

**[Aktuellen Film mit Stadtprolog herunterladen](https://github.com/misinierijon4-debug/Schularbeit/releases/download/prototype-v1-stadtschnitt/Prototype-V1-Stadtschnitt.mp4)** · 11:59 · Full HD · 197 MB

[Änderungen und Bauanleitung](stadtschnitt/README.md) · [Englische Untertitel](stadtschnitt/Prototype-V1-Stadtschnitt.en.srt)

## Ausgangsfassung V6

**Vier Szenen, 11:52 inklusive Abspann, 1920 × 1080 bei konstanten 30 Bildern/s.** Englisch, Stereo. Alle ursprünglichen gesprochenen Zeilen und die Stille der Schlusskarte bleiben erhalten.

## Den fertigen Film öffnen

Im Ordner `video-gesamtfassung` ausführen:

```sh
python3 assemble_export.py
```

Der Befehl erzeugt die abspielbare MP4 aus den Dateien unter `Export/` und verifiziert jede SHA‑256-Prüfsumme. Ein vollständiger Git-Checkout oder der entpackte Download des Ordners ist nötig. Eine vorhandene, andere Ausgabedatei wird nicht überschrieben. Kein FFmpeg nötig für das Zusammenfügen.

Die [englischen Untertitel](untertitel/Prototype-V1.en.srt) sind optional und nicht eingebrannt. Zum Beispiel in VLC über **Untertitel → Untertiteldatei hinzufügen** laden. Details zu Timing und Grenzen stehen im [Untertitel-Liesmich](untertitel/README.md).

## Was überarbeitet wurde

- **Bild:** Die Türkante im Labor verdeckt Vance nachvollziehbar. Im Hinterhof wurden Türnummer, Reflexionen und V‑1s Fingerreaktion korrigiert. Im Park sind der Griff ans Buch und die Hände beim Stoß lesbar. In der Schlusssequenz behalten alle drei Figuren eine eigene Silhouette und die Monitore nur noch den vorgesehenen Cursor.
- **Ton:** Drei neue Originalstücke, gezielte Geräusche im Park, ein auf Victors Atembewegung abgestimmtes Geräusch, ein kurzer Tonvorgriff zum Park und verständliche Dialoge im Gesamtmix. Keine neuen Stimmklone. [Tonquellen](AUDIO-SOURCES.md).
- **Abspann:** Besetzung, Vorlagen und Tonquellen, mit der Stille des Films.

[Reproduzierbarer Schnitt](schnitt/README.md) · [Bildrekonstruktion](BAUPROBE.md) · [Bild- und Tonprüfung](qc/)

Bei der Vorführung das Raumlicht für die dunkle Laborszene möglichst dimmen. Der gesamte Film wurde technisch geprüft; die visuelle Freigabe benennt überprüfte Ausschnitte und die verwendeten automatischen Vergleiche.
