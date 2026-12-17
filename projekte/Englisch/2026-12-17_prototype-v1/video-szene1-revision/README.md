# Prototype V‑1 · Szene 1 Revision (R2)

Überarbeitete 2D-Animation mit neuer Laborkulisse, Ladeanzeigen und Soundeffekten. Die bisherige Szene 1 liegt unverändert in ihrem eigenen Ordner.

```sh
python3 tools/assemble_media.py
```

Der Befehl erzeugt aus den GitHub-Teilen den geprüften Full-HD-Export unter `Export/` (2:35 bei 24 fps) und den Stereo-Mix unter `public/ton/`. Beide SHA-256-Prüfsummen werden geprüft. Die 15 ursprünglichen Dialog- und Reaktionstakes liegen unter `public/stimmen/`, nur für die autorisierte Filmproduktion.

`npm ci` und `npm run dev` öffnen die Remotion-Vorschau. Details zur Revision und Prüfung stehen in `UEBERGABE.md` und `Pruefung/`.
