-- Alle Zahlen zum Prototyp von Hasans Kirmes (ein Akt: Budengasse, Tausch, zwei Tricks, Anklage). Erste Testwerte.
-- Strecken in Studs, Zeiten in Sekunden. Orte sind { x, z } in der Karte.
return {
	TEMPO = 13,

	-- Wie lange jeder Abschnitt höchstens dauert
	EINLASS = { mindestens = 4, hoechstens = 50 }, -- vom Kassenhaus zur Budengasse
	FAHRT = { hoechstens = 240, nachklang = 4 }, -- endet früher, wenn Masken und Spuren geschafft sind
	WEG_ZUM_ZELT = 40, -- danach stehen alle im Zelt, auch wer sich verlaufen hat
	ANKLAGE = { mindestens = 5, hoechstens = 45, stichwahl = 20 },
	URTEIL = 5,

	GASSE = { x1 = 31, x2 = 77, z1 = 31, z2 = 49 },
	ZELT = { mitte = { 58, -62 }, radius = 17 },

	-- Bälle
	KORB = { orte = { { 50, 31.5 }, { 66, 31.5 } }, nah = 4.5, dauer = 0.8, baelle = 3 },
	WURF = { tempo = 62, schwerkraft = 52, pause = 0.8, kopf = 1.5, dauer = 1.4, radius = 1.05 },

	-- Masken, die umfallen müssen, und wie viele zugleich blinzeln (je nach Spielerzahl)
	ZIEL = { 11, 18, 26, 32 },
	BLINZELN = { zugleich = { 1, 1, 2, 2 }, dauer = { 10, 14 }, liegt = 14, takt = 1.6 },

	-- Hasan selbst
	HASAN = {
		pause = { 12, 18 }, -- so lange ist er weg
		tempo = 6.5,
		nah = 5, -- so nah kommt er, dann greift er zu
		blickweite = 27,
		blick = 0.9, -- Kosinus: So genau muss man ihn anschauen
		blickdauer = 1.1,
		geduld = 16, -- kommt er so lange nicht an, geht er wieder
		klaut = 2, -- so viele Masken stehen wieder auf
	},

	-- Der Tausch
	TAUSCH = { frueh = 60, spaet = 78, niemand = 0.25, antwort = 5.6 },

	-- Die zwei Tricks und ihre Spuren
	TRICK = {
		anzahl = 2,
		nah = 9, -- so nah muss man am Licht oder an der Pappfigur sein
		pause = 40, -- zwischen zwei Tricks eines Spielers
		zuerst = 10, -- und so lange nach dem Tausch
		dunkel = 5,
		dunkelweite = 18,
		erster = { 15, 28 }, -- nach dem Tausch. Länger wartet Hasan nicht, dann zieht er selbst am Faden
		zweiter = { 42, 58 }, -- nach dem ersten
		mensch = 12, -- ein getauschter Spieler darf so viel länger überlegen
		geduld = 14, -- so lange sucht der Computer einen Augenblick, in dem die Spur eindeutig wird
	},
	LICHTER = { { 46, 40 }, { 58, 40 }, { 70, 40 } },
	PAPPPLAETZE = { { 34, 40 }, { 52, 46.5 }, { 68, 33.5 }, { 43, 33.5 }, { 62, 46.5 }, { 75, 40 } },
	SPUR = { nah = 8, blick = 0.55, dauer = 2, bleibt = 50, zeugen = 14 },

	-- Besucher im Einzelspiel. Nummer = Bild auf dem Ballon (Zeichen.luau): Hase, Ei, Mond, Schlüssel, Auge, Herz
	BESUCHER = {
		anzahl = 6,
		tempo = 5,
		pause = { 2, 6 },
		innen = {
			{ 36, 36 },
			{ 40, 45 },
			{ 47, 36 },
			{ 50, 43 },
			{ 56, 36 },
			{ 60, 44 },
			{ 66, 38 },
			{ 73, 44 },
			{ 73, 35 },
		},
		aussen = { { 15, 34 }, { 16, 44 }, { 13, 39 } },
	},
	FARBEN = {
		{ 205, 60, 48 },
		{ 232, 190, 70 },
		{ 86, 140, 214 },
		{ 92, 170, 96 },
		{ 170, 104, 200 },
		{ 232, 130, 60 },
	},

	CHIPS_GUT = 2, -- so viele Fahrchips braucht das gute Ende
}
