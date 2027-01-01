-- Zeiten und Zahlen zu Hasans Bewegungen. Alles in Sekunden und Studs, Takte in Schlägen.
-- Gerechnet wird in HasanPosen, Effekte und Gelenke bewegt client/Monster/Hasan.
return {
	SCHLAG = 0.42, -- Walzertakt: eins, zwei, drei
	JAGDSCHLAG = 0.21, -- in der Jagd doppelt so schnell
	FADEN = 0.06, -- Verspätung von Gelenk zu Gelenk: erst das Handgelenk, dann Ellbogen, dann Schulter

	-- In diesem Bereich bleibt der Takt gleich und die Schritte werden länger. Darunter und darüber ändert sich der Takt.
	TEMPO = { Streife = { 5, 10 }, Jagd = { 10, 18 } },
	-- Mit diesem Schlag setzt die Bewegung ein. Die Jagd beginnt im Sprung aus der Verbeugung.
	EINSATZ = { Streife = 0, Jagd = 2 },

	DAUER = { Verbeugung = 1.4, Enttarnt = 1.1 },
	-- So lange dauert der Übergang in diese Bewegung
	UEBERGANG = { Streife = 0.25, Jagd = 0.14, Verbeugung = 0.2, Enttarnt = 0 },

	-- Enttarnt: Bis TAUSCH steht noch die Kopie da, mit einem Riss im Gesicht. Dann kommt die Eins.
	TAUSCH = 0.15,
	RISS = 0.02,
	KONFETTI = 34, -- zusammen mit dem Staub höchstens 40 Partikel
	STAUB = 6,

	FERN = 90, -- weiter weg nur noch 10 Haltungen pro Sekunde
	FERN_RATE = 10,

	-- Zeitmarken für Töne: Sekunden seit Beginn. Bei Streife und Jagd Schläge im Takt (0 bis 3).
	TOENE = {
		Streife = {
			{ 0, "Schritt" },
			{ 0, "Holzklack" },
			{ 1, "Schritt" },
			{ 2, "Schritt" },
			{ 2, "Holzklack" },
		},
		Jagd = { { 0, "Schritt" }, { 0, "Kiefer" }, { 0.75, "Schritt" }, { 2, "Stoff" } },
		Verbeugung = {
			{ 0, "Stoff" },
			{ 0.42, "Holzklack" },
			{ 0.84, "Holzklack" },
			{ 1.26, "Kiefer" },
			{ 1.26, "Holzklack" },
		},
		Enttarnt = {
			{ 0.02, "Maske" },
			{ 0.15, "Holzklack" },
			{ 0.36, "Holzklack" },
			{ 0.57, "Holzklack" },
			{ 0.78, "Holzklack" },
			{ 0.99, "Kiefer" },
		},
	},
}
