# Szene 3 · Der Buchabschied

Bildrevision der Einstellung 3.30. V-1 findet das Buch mit den Augen, nimmt es mit einem lesbaren Daumengriff auf und trägt es vom Bild weg. Der Umschlag kippt räumlich vom Bankbrett hoch. Titelprägung, Papierschnitt und Rücken bleiben unterscheidbar. Schnittlänge, Laufweg, Dialog und Musik bleiben wie im Master.

**Vom unveränderten Master zur neuen Full-HD-Datei:** Python ≥3.8, FFmpeg und FFprobe. Aus dem Ordner dieser README:

```sh
python3 assemble.py ../Prototype-V1-Szene-3.mp4 ../Prototype-V1-Szene-3-Buchschluss.mp4
```

Der zweite Dateiname muss frei sein. Die genauen SHA-256-Werte und der beim Referenzexport benutzte FFmpeg-Build stehen in `QC.json`. Das Skript ersetzt ausschließlich die 148 Bilder von 02:58.033 bis unmittelbar vor 03:02.967, kopiert die übrigen Bilder und übernimmt den vollständigen Ton unverändert. Dieses Material liegt **vor** einer eventuellen separaten Tonrevision; für eine neue Mischung die vorhandenen Cue-Zeiten beibehalten.

**Im Remotion-Projekt weiterarbeiten:** Die überarbeiteten Quelldateien sind `../src/Bild.tsx` und `../src/AbschiedBuch.tsx`. Die Änderung betrifft nur Einstellung 3.30. Der kompakte Shot-Patch wurde über die identische React-Szenenfunktion gerastert und selektiv gegen den vorliegenden Master gerechnet, sodass Unterschiede zwischen Renderern nicht alle Bilder der Szene verändern.

**Prüfung:** Siehe `QC.json`. Die neue Geste folgt den vorhandenen Schnitten und dem anschließenden Reaction-Shot. Der Übergang zu Szene 4 ist mit diesem Szenenpatch allein nicht abgenommen.
