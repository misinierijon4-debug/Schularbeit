# Abspann — Prototype V-1

Nach dem letzten Satzbild von Szene 4 anhängen. Die letzte Szene und deren Stille bleiben erhalten. Grundlage sind Film-Drehbuch v4 und die dort vorgesehenen englischen Credits. Der weiße Abspann auf Schwarz nennt die fünf Rollenbesetzungen, Mary Shelley, Nick Dear, Milton sowie Remotion und die KI-Unterstützung. Die Liste der Tonquellen kommt mit der tatsächlichen Gesamtmischung.

- **Datei:** `Prototype-V1-Credits.mp4`, Full HD, 24 Bilder/s, 480 Bilder, 20,000 Sekunden.
- **SHA-256:** `1bbb1878294f3315f288b37b5d4f10261d78caa46cbca6e2e268ab57eca94854`.
- **Geprüft:** Zielauflösung und Laufzeit, vier tatsächlich decodierte Stichproben zu Titel, Rollen, Vorlagen und Produktion. Der dekodierte Stereo-Ton besteht ausschließlich aus digitalen Nullen.
- **Neu bauen:** `python3 render_credits.py Prototype-V1-Credits.mp4 --fps 24` (Pillow, DejaVu Sans und FFmpeg). Die Zuordnung steht in `credits.json`.
