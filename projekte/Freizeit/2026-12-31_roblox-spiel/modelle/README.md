# Choco-Alan in Roblox Studio holen

1. `ChocoAlan.glb` herunterladen.
2. In Studio **Import 3D** (3D-Importer) öffnen, die Datei wählen und importieren.
   Die Teile einzeln lassen, also nicht zu einem Mesh zusammenfassen.
3. Das neue Modell im **Explorer** anklicken.
4. Die **Command Bar** einblenden, den ganzen Text aus `in-studio-zusammenbauen.luau` hineinkopieren, Enter.
5. Die fertige Figur liegt in `ServerStorage > Monster > ChocoAlan`. Größe und Drehung stimmen automatisch.
6. Das importierte Modell in der Map löschen. Die Figur mit Rechtsklick als `.rbxm` speichern und
   Claude schicken, dann kommt sie fest ins Projekt.

29 Teile, 248.046 Dreiecke (höchstens 20.000 je Teil), Gelenke für Kopf, Arme und Beine.

Neu erzeugen (Python mit `bpy`, `scikit-image`, `scipy`):

    ALAN_SPIEL=1 python choco_alan.py <Ordner>
    python fuer_roblox.py <Ordner> ChocoAlan.glb

## Bewegungen

`src/client/Monster/` bewegt jedes Modell im Workspace, das das Attribut `Zustand` hat
(`Ruhe`, `Streife`, `Horchen`, `Suche`, `Jagd`). Die Haltungen stehen in `src/shared/MonsterPosen.luau`.
Wird ein Spieler zur Statue (Spieler-Attribut `Statue`), startet der Jumpscare. Mit dem
Spieler-Attribut `WenigerGrusel` läuft nur Schokolade über den Bildschirm.
Animationen müssen nicht zu Roblox hochgeladen werden.
