-- Zeiten und Zahlen zu Hasans Bewegungen. Alles in Sekunden und Studs, Takte in Schlägen.
-- Gerechnet wird in HasanPosen, Effekte und Gelenke bewegt client/Monster/Hasan.
return {
	SCHLAG = 0.42, -- Walzertakt: eins, zwei, drei
	JAGDSCHLAG = 0.21, -- in der Jagd doppelt so schnell
	FADEN = 0.06, -- Verspätung von Gelenk zu Gelenk: erst das Handgelenk, dann Ellbogen, dann Schulter

	-- In diesem Bereich bleibt der Takt gleich und die Schritte werden länger. Darunter und darüber ändert sich der Takt.
	TEMPO = { Streife = { 5, 10 }, Jagd = { 10, 18 }, Verkleidet = { 5, 10 } },
	-- Mit diesem Schlag setzt die Bewegung ein. Die Jagd beginnt im Sprung aus der Verbeugung.
	EINSATZ = { Streife = 0, Jagd = 2, Verkleidet = 0 },

	DAUER = {
		Verbeugung = 1.4,
		Enttarnt = 1.1,
		Umziehen = 2.4,
		Zucken = 1.0,
		Benommen = 4.0,
		Verschwinden = 1.2,
		Fang = 2.2,
		Herablassen = 5.0,
		MaskeAnbieten = 3.0,
		Beifall = 3.0,
		ZweitesGesicht = 4.0,
		MaskeAbnehmen = 6.0,
	},
	-- So lange dauert der Übergang in diese Bewegung
	UEBERGANG = {
		Ruhe = 0.25,
		Streife = 0.25,
		Horchen = 0.18,
		Suche = 0.25,
		Umziehen = 0.2,
		Verkleidet = 0.25,
		Zucken = 0.08,
		Enttarnt = 0,
		Benommen = 0.2,
		Verbeugung = 0.2,
		Jagd = 0.14,
		Verschwinden = 0.15,
		Pappfigur = 0.1,
		Fang = 0.12,
		Herablassen = 0.25,
		MaskeAnbieten = 0.25,
		Winken = 0.25,
		Beifall = 0.2,
		ZweitesGesicht = 0.2,
		MaskeAbnehmen = 0.35,
	},

	-- Enttarnt: Bis TAUSCH steht noch die Kopie da, mit einem Riss im Gesicht. Dann kommt die Eins.
	TAUSCH = 0.15,
	RISS = 0.02,
	KONFETTI = 34, -- zusammen mit dem Staub höchstens 40 Partikel
	STAUB = 6,

	FERN = 90, -- weiter weg nur noch 10 Haltungen pro Sekunde
	FERN_RATE = 10,

	-- Zeitmarken für Töne: Sekunden seit Beginn. Bei Streife und Jagd Schläge im Takt (0 bis 3).
	TOENE = {
		Ruhe = { { 1.26, "Holzklack" }, { 2.94, "Holzklack" } },
		Streife = {
			{ 0, "Schritt" },
			{ 0, "Holzklack" },
			{ 1, "Schritt" },
			{ 2, "Schritt" },
			{ 2, "Holzklack" },
		},
		Horchen = { { 0.42, "Holzklack" }, { 1.26, "Holzklack" }, { 2.1, "Holzklack" } },
		Suche = { { 0, "Stoff" }, { 1.26, "Holzklack" }, { 2.52, "Stoff" } },
		Umziehen = { { 0.2, "Stoff" }, { 0.84, "Maske" }, { 1.68, "Holzklack" }, { 2.1, "Stoff" } },
		Verkleidet = { { 0, "Schritt" }, { 1, "Schritt" }, { 2, "Schritt" } },
		Zucken = { { 0.15, "Holzklack" }, { 0.5, "Maske" } },
		Benommen = { { 0.1, "Holzklack" }, { 0.6, "Stoff" }, { 2.1, "Maske" }, { 3.36, "Holzklack" } },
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
		Verschwinden = { { 0.1, "Stoff" }, { 0.6, "Holzklack" }, { 1.0, "Stoff" } },
		Pappfigur = { { 6.0, "Holzklack" } },
		Fang = {
			{ 0.5, "Stoff" },
			{ 0.9, "Maske" },
			{ 1.5, "Klatschen" },
			{ 1.78, "Klatschen" },
			{ 2.06, "Klatschen" },
		},
		Herablassen = { { 0.42, "Stoff" }, { 2.52, "Schritt" }, { 4.2, "Holzklack" } },
		MaskeAnbieten = { { 0.42, "Stoff" }, { 1.26, "Maske" } },
		Winken = { { 0, "Holzklack" }, { 1.26, "Holzklack" } },
		Beifall = { { 0.42, "Klatschen" }, { 1.68, "Klatschen" }, { 2.52, "Klatschen" } },
		ZweitesGesicht = { { 0.42, "Holzklack" }, { 1.68, "Holzklack" }, { 2.94, "Kiefer" } },
		MaskeAbnehmen = { { 0.84, "Maske" }, { 2.52, "Stoff" }, { 4.2, "Stoff" } },
	},
}
