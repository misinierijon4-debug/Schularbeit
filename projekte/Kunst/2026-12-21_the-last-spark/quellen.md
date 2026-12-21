# Quellen und Nachweise

## Eigene Arbeit (aus dem Programmcode in `build/` erzeugt)

Geometrie, Figur, Bewegung, Physiksimulation, Shader, Licht, Wolken, Kamera, Geräusche, Musik, Titel.

## Oberflächenfotos (Texturen)

Alle Texturen stammen von Poly Haven und stehen unter **CC0** (gemeinfrei, Nennung freiwillig).
Lizenz: <https://polyhaven.com/license>. Urheberangaben am 21.12.2026 über die Schnittstelle
`api.polyhaven.com` abgefragt.

| Textur | Urheber | Seite |
|---|---|---|
| Rusty Metal 02 | Rob Tuytel | <https://polyhaven.com/a/rusty_metal_02> |
| Rusty Metal 04 | Amal Kumar | <https://polyhaven.com/a/rusty_metal_04> |
| Rusty Metal 05 | Amal Kumar | <https://polyhaven.com/a/rusty_metal_05> |
| Rusty Metal Sheet | Amal Kumar | <https://polyhaven.com/a/rusty_metal_sheet> |
| Metal Plate 02 | Rob Tuytel | <https://polyhaven.com/a/metal_plate_02> |
| Metal Plate | Rob Tuytel | <https://polyhaven.com/a/metal_plate> |
| Mossy Rock | Rob Tuytel | <https://polyhaven.com/a/mossy_rock> |
| Concrete Moss | Rob Tuytel | <https://polyhaven.com/a/concrete_moss> |
| Bark Willow | Dario Barresi, Dimitrios Savva | <https://polyhaven.com/a/bark_willow> |
| Rust Coarse 01 | Dimitrios Savva, Rico Cilliers | <https://polyhaven.com/a/rust_coarse_01> |

## Schrift

Inter (Schnitt „Inter Display“), Rasmus Andersson, SIL Open Font License 1.1, <https://rsms.me/inter/>

## Werkzeuge

| Werkzeug | Version | Zweck |
|---|---|---|
| Blender als Python-Modul (`bpy`), Cycles | 5.3.1 | Bildberechnung (Path Tracing) |
| Open Image Denoise (in Blender enthalten) | – | Rauschentfernung |
| Python | 3.13 | alle Programme |
| NumPy / SciPy / Numba | 2.5.3 / 1.18.1 / 0.68.1 | Geometrie, Physik, Wolken, Ton |
| OpenCV / Pillow | 5.1 / 13.0 | Bildbearbeitung, Titel |
| OpenColorIO (AgX aus der Blender-Konfiguration) | 2.6.0 | Farbumsetzung |
| OpenEXR | 3.5.5 | Zwischenbilder |
| FFmpeg | 6.1.1 | Videokodierung |

## Musik und Geräusche

Keine fremden Aufnahmen. Alles wird von `build/audio.py` berechnet.

## Einsatz von KI

Konzept, Programmcode, Animation und Dokumentation sind mit Claude Code (KI-Assistent von Anthropic)
entstanden. Es wurden **keine** KI-Bild-, KI-Video- oder KI-Audiogeneratoren benutzt. Alle Bilder sind
aus 3D-Geometrie gerendert.
