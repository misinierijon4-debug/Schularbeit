# Choco-Alan

Die Figur liegt als Modell 98731882600483 im Roblox-Konto des Nutzers. Beim Spielstart holt
`src/server/Figur.luau` sie und setzt sie mit Gelenken zusammen. Studio ist dafür nicht nötig.
Lädt sie nicht, erscheint der einfache Platzhalter.

Neue Fassung: mit `fuer_upload.py` unter 20 MB bringen, über die Assets-API als `Model` hochladen und
die neue Nummer in `Figur.luau` eintragen.

29 Teile, 248.046 Dreiecke (höchstens 20.000 je Teil), Gelenke für Kopf, Arme und Beine.

Neu erzeugen (Python mit `bpy`, `scikit-image`, `scipy`):

    ALAN_SPIEL=1 python choco_alan.py <Ordner>
    python fuer_roblox.py <Ordner> ChocoAlan.glb

## Bewegungen

`src/client/Monster/` bewegt jedes Modell im Workspace, das das Attribut `Zustand` hat
(`Ruhe`, `Streife`, `Horchen`, `Suche`, `Jagd`). Die Haltungen stehen in `src/shared/MonsterPosen.luau`.
Wird ein Spieler zur Statue (Spieler-Attribut `Statue`), startet der Jumpscare. Er kommt bei jedem Fang.
`src/server/Figur.luau` streckt die Figur beim Laden auf 8,5 Studs und färbt sie dunkler.
Animationen müssen nicht zu Roblox hochgeladen werden.
