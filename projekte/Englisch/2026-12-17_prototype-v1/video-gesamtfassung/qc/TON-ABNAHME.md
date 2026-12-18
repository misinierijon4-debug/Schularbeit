# Technische Tonabnahme · V4-Projektionsmaster

Für die 30-fps-Fassung mit SHA-256 `981f451dcf776ad59a81dc337f079acd010d07b64beb1014847341aa90e78209`:

* Von allen 81 gesprochenen Takes wurden 2 849 tatsächlich aktive Fenster (je 100 ms) im Frequenzbereich 300–3 500 Hz mit dem Original-Szenenton verglichen. Über jede einzelne Replik liegt der ursprüngliche Mittenkanal mindestens 28,77 dB über der Differenz durch neue Musik, Foley und AAC; das ungünstigste Einzelfenster liegt bei 15,30 dB. Der Test misst die Erhaltung des Originalmaterials, keine semantische Spracherkennung.
* Bei Mono-Wiedergabe verlieren 99 % der aktiven Fenster gegenüber der Stereo-Kanalenergie höchstens 0,04 dB. Die größte lokale Abschwächung beträgt 1,32 dB. Der Abspieltest liefert keinen Grund für ein weiteres Lautermachen der Stimmen.
* Übergänge am tatsächlichen 48-kHz-Sample: Labor → Gasse −107,08 dBFS Sprung, Gasse → Park mit vorgesehenem Geräuschvorgriff −53,46 dBFS. Die Übergänge Park → letztes Labor und Labor → Abspann liegen in digitaler Stille.
* Siehe `30fps-v4-fold.json` und `30fps-v4-joins.json` für Einzelmessungen. Die Prüfung deckt nicht Schauspielqualität, Aussprache oder eine menschliche Hörabnahme ab.

**Optional im Drehbuch offen:** Die separaten ausklingenden Lacher von Duc und Daniel (2.12, S2-X1/X2) sind im V5-Original nicht als Takes vorhanden. Das Ledger dokumentiert für beide fehlgeschlagene Tag-only-Aufnahmen. Gehgeräusche und gesprochener Abgang sind enthalten. Keine fremden Lacher als Ersatz, keine neue Stimmgenerierung. Falls später die beiden echte Lacher liefern, separat einpassen und visuell/akustisch gegenprüfen; die fertige Filmdatei ist davon nicht abhängig.

**Bei reiner Bildrevision:** `compare_aac_picture_revisions.py ALT.mp4 NEU.mp4 bericht.json` vergleicht die Hashwerte *aller* AAC-Pakete samt Zeitstempeln, Paketdauer, Anfangsversatz, Priming Side Data und Streamparametern. Erst bei Identität lassen sich die Prüfungen auf den neuen Build übertragen.
