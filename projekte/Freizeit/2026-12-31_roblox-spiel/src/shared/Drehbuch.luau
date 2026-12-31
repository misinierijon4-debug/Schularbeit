-- Das Drehbuch als Zahlen: Vorspann (lang und kurz) und Schlussbild. Handlung und Bilder stehen in geschichte.md.
-- Nur Mathematik, damit Tests und Vorschaubilder ohne Roblox denselben Film berechnen wie das Spiel.
-- Orte sind Studs innerhalb der Kulisse (karte/intro.luau). Die Kulisse steht bei ORT, weit weg von der Fabrik.
local M = {}

M.ORT = { 0, 0, 3000 }
M.GRENZE = 75 -- spätestens nach so vielen Sekunden beginnt die Runde
M.NACHZUEGLER = 12 -- so lange darf man noch in den laufenden Vorspann einsteigen
M.AUGENHOEHE = 1.5 -- Augen über der Mitte der Spielfigur
M.FERNE = 34 -- so weit weg steht Alan höchstens, wenn am Ende des Flurs seine Augen angehen

local WARM = { 0.3, 0.215, 0.145 }
local NACHT = { 0.02, 0.022, 0.03 }
local SOCKEL = { 0, 3.2, 12 }

-- Spuren: { Sekunde, Wert }. Dazwischen weich, zwei Werte zur selben Sekunde sind ein harter Schnitt.
-- lampen = wie viele der acht Hängelampen brennen, fluss = Schokolade vom Kessel zum Sockel, guss = auf der Figur,
-- tor = 1 offen und 0 zu, taschenlampe und mond = Helligkeit, schwarz = Abblende
local RUHE = {
	schwarz = 0,
	lampen = 0,
	grund = NACHT,
	dunst = 0.3,
	band = 0,
	brodeln = 0,
	ueberlauf = 0,
	fluss = 0,
	klettern = 0,
	guss = 1,
	alarm = 0,
	augen = 0,
	tor = 1,
	regen = 0,
	heute = 0,
	spuren = 0,
	taschenlampe = 0,
	mond = 0,
	laternen = 0,
	schild = 0,
	beben = 0,
	gang = 0,
}

M.Filme = {}

M.Filme.lang = {
	dauer = 57,
	wartet = true, -- das letzte Bild bleibt stehen, bis der Server die Runde beginnt
	einstellungen = {
		{ name = "Titel", von = 0, bis = 2.2, kamera = { { 0, { 0, 4.6, 68 }, { 0, 8, 30 }, 60 } } },
		{
			name = "Hinein",
			von = 2.2,
			bis = 9.5,
			kamera = {
				{ 2.2, { 0, 4.6, 66 }, { 0, 9, 30 }, 62 },
				{ 4.8, { 0, 5, 47 }, { 0, 9, 14 }, 62 },
				{ 7, { 0, 7, 33 }, { 0, 10, 4 }, 66 },
				{ 9.5, { -1.5, 11, 27 }, { 0, 11.5, -6 }, 68 },
			},
		},
		{
			name = "Maskottchen",
			von = 9.5,
			bis = 14.5,
			kamera = {
				{ 9.5, { 5.2, 4.2, 23 }, { 0.2, 8.2, 12 }, 52 },
				{ 14.5, { -3.6, 4.8, 22.4 }, { 0, 8.7, 12 }, 46 },
			},
		},
		{
			name = "Rezept",
			von = 14.5,
			bis = 20,
			kamera = {
				{ 14.5, { 9, 4.5, -17 }, { 3, 6.2, -31 }, 50 },
				{ 17.2, { 7.5, 11, -17.5 }, { 1.5, 10, -34 }, 54 },
				{ 20, { 2.5, 20, -21.5 }, { 0, 12.5, -39 }, 56 },
			},
		},
		{
			name = "Überlauf",
			von = 20,
			bis = 25,
			kamera = {
				{ 20, { -9, 8, -15 }, { 0, 10, -36 }, 60 },
				{ 25, { -6.5, 5.5, -8 }, { 0, 5, -34 }, 66 },
			},
		},
		{
			name = "Kriechen",
			von = 25,
			bis = 30,
			kamera = {
				{ 25, { 3.4, 1.6, -4 }, { -0.5, 1.8, -30 }, 64 },
				{ 27.8, { 6.2, 1.7, 13 }, { -1, 1.4, -8 }, 62 },
				{ 30, { 7.4, 2.6, 21.5 }, { 0, 4.8, 11.6 }, 60 },
			},
		},
		{
			name = "Augen",
			von = 30,
			bis = 35.6,
			kamera = {
				{ 30, { 2.8, 9.6, 21.5 }, { 0, 9.8, 12.4 }, 44 },
				{ 35.6, { 1.2, 9.9, 17.6 }, { 0, 10, 12.4 }, 40 },
			},
			licht = { ort = { 6.5, 11.5, 17 }, farbe = { 150, 170, 215 }, hell = 1.1, weite = 18 },
		},
		{
			name = "Ruck",
			von = 35.6,
			bis = 37,
			kamera = {
				{ 35.6, { 0.9, 9.9, 16.6 }, { 0, 10.1, 12.4 }, 40 },
				{ 35.72, { 0.5, 10, 15.5 }, { -0.1, 10.2, 12.4 }, 40 },
				{ 37, { 0.4, 10, 15.2 }, { -0.1, 10.2, 12.4 }, 38 },
			},
			licht = { ort = { 3, 11.5, 17 }, farbe = { 235, 200, 180 }, hell = 2.4, weite = 16 },
		},
		{
			name = "Statuen",
			von = 37,
			bis = 41.5,
			kamera = {
				{ 37, { 113, 4.2, 16.5 }, { 116, 5, -4 }, 50 },
				{ 41.5, { 122, 4.4, 15.5 }, { 120, 5.2, -4 }, 48 },
			},
		},
		{
			name = "Anzeige",
			von = 41.5,
			bis = 47,
			hand = 0.09,
			kamera = {
				{ 41.5, { 10.4, 5, 41.5 }, { 12.2, 4.9, 31.5 }, 62 },
				{ 47, { 11.6, 5.2, 38 }, { 12.4, 5, 31.5 }, 60 },
			},
		},
		{
			name = "Eintreten",
			von = 47,
			bis = 53,
			hand = 0.12,
			kamera = {
				{ 47, { 5, 5.2, 43 }, { 1, 6, 28 }, 70 },
				{ 48.8, { 0.8, 5.2, 33 }, { 0, 5, 14 }, 70 },
				{ 50.2, { 0.6, 5.3, 25 }, { 0, 4.2, 12 }, 68 },
				{ 51.05, { 0.6, 5.3, 23.5 }, { 0, 3.8, 12 }, 66 },
				{ 51.5, { 0.8, 5.4, 21.5 }, { 11, 5.6, 25 }, 70 },
				{ 51.9, { 0.6, 5.4, 20 }, { 0, 6.4, 30 }, 70 },
				{ 53, { 0.5, 5.3, 19 }, { 0, 5.6, 30 }, 70 },
			},
		},
		-- Hier gilt nicht die Kulisse, sondern die echte Fabrik: Orte vom Auge des Spielers aus, Blick geradeaus
		{
			name = "Erwacht",
			von = 53,
			bis = 57,
			ich = true,
			hand = 0.05,
			kamera = {
				{ 53, { 0, -2.6, 0.8 }, { 0, -3, -12 }, 56 },
				{ 55.6, { 0, -0.5, 0.2 }, { 0, 0.3, -12 }, 50 },
				{ 57, { 0, 0, 0 }, { 0, 0, -12 }, 70 },
			},
		},
	},
	spuren = {
		schwarz = {
			{ 0, 1 },
			{ 2.2, 1 },
			{ 3, 0 },
			{ 36.4, 0 },
			{ 36.45, 1 },
			{ 37, 1 },
			{ 37.6, 0 },
			{ 41.1, 0 },
			{ 41.5, 1 },
			{ 43, 1 },
			{ 43.5, 0 },
			{ 52.6, 0 },
			{ 53, 1 },
			{ 53.6, 1 },
			{ 54.6, 0 },
		},
		lampen = {
			{ 0, 8 },
			{ 20.5, 8 },
			{ 20.5, 6 },
			{ 20.7, 8 },
			{ 22.4, 8 },
			{ 22.4, 5 },
			{ 22.6, 7 },
			{ 23.4, 4 },
			{ 23.6, 6 },
			{ 25.4, 6 },
			{ 28.2, 2 },
			{ 29.75, 2 },
			{ 29.75, 0 },
		},
		grund = {
			{ 0, WARM },
			{ 20, WARM },
			{ 21, { 0.07, 0.045, 0.035 } },
			{ 25, { 0.06, 0.04, 0.032 } },
			{ 29.7, { 0.04, 0.032, 0.03 } },
			{ 30, NACHT },
			{ 37, { 0.012, 0.014, 0.022 } },
		},
		dunst = { { 0, 0.24 }, { 29, 0.24 }, { 30, 0.3 } },
		band = { { 0, 0 }, { 20, 60 }, { 21.6, 62 } },
		brodeln = { { 0, 0.4 }, { 14, 0.4 }, { 18.5, 1 }, { 20, 1.5 } },
		ueberlauf = { { 19.6, 0 }, { 24.4, 1 }, { 41.5, 1 }, { 41.5, 0 } },
		fluss = { { 21.5, 0 }, { 25, 0.42 }, { 29, 1 }, { 41.5, 1 }, { 41.5, 0 } },
		klettern = { { 27.9, 0 }, { 30.6, 1 }, { 41.5, 1 }, { 41.5, 0 } },
		guss = { { 0, 0 }, { 29.5, 0 }, { 29.5, 0.8 }, { 33, 1 } },
		alarm = { { 20.6, 0 }, { 21, 1 }, { 28.5, 1 }, { 29.8, 0 } },
		augen = {
			{ 32.9, 0 },
			{ 33.1, 0.35 },
			{ 33.2, 0.05 },
			{ 34.4, 0.6 },
			{ 35.58, 0.6 },
			{ 35.6, 1.4 },
			{ 41.5, 1 },
			{ 54.7, 0 },
			{ 54.8, 1 },
			{ 56.1, 1 },
			{ 56.15, 0 },
		},
		tor = { { 0, 1 }, { 51.2, 1 }, { 51.55, 0.86 }, { 51.7, 0.8 }, { 52, 0 } },
		regen = { { 0, 1 }, { 7, 1 }, { 7, 0 }, { 41.5, 0 }, { 41.5, 1 }, { 52, 1 }, { 52, 0 } },
		heute = { { 41.5, 0 }, { 41.5, 1 } },
		taschenlampe = { { 43, 0 }, { 43.4, 0 }, { 43.4, 0.7 }, { 46.8, 0.7 }, { 47, 1 }, { 52.9, 1 }, { 52.9, 0 } },
		mond = { { 0, 0.5 }, { 7, 0.5 }, { 7, 0 }, { 41.5, 0 }, { 41.5, 0.5 } },
		laternen = { { 0, 1 }, { 9.5, 1 }, { 9.5, 0 } },
		schild = { { 0, 1 }, { 9.5, 1 }, { 9.5, 0 }, { 41.5, 0 }, { 41.5, 0.35 } },
		beben = {
			{ 20, 0 },
			{ 22, 0.16 },
			{ 25, 0.1 },
			{ 26, 0.03 },
			{ 35.58, 0 },
			{ 35.6, 0.3 },
			{ 36.4, 0.05 },
			{ 38.4, 0 },
			{ 51.98, 0 },
			{ 52, 0.5 },
			{ 52.7, 0 },
		},
		gang = { { 46.9, 0 }, { 47.4, 1 }, { 50.4, 1 }, { 50.9, 0 } },
	},
	alan = {
		{ von = 0, bis = 30, ort = SOCKEL, dreh = 180, zustand = "Sockel" },
		{ von = 30, bis = 37, ort = SOCKEL, dreh = 180, zustand = "Erwachen", null = 35.6 },
		{
			von = 37,
			bis = 41.5,
			ort = { 135, 0, -5 },
			nach = { 111, 0, -5 },
			dreh = 90,
			zustand = "Streife",
		},
		{ von = 53, bis = 57, fern = true, zustand = "Starren", null = 53 },
	},
	texte = {
		{ von = 0.2, bis = 2.7, titel = true, de = "Werk 13", fr = "Vor vielen Jahren  /  Il y a longtemps" },
		{ von = 5, bis = 9, de = "Morgen sollte Eröffnung sein.", fr = "Demain, c’était l’ouverture." },
		{
			von = 10,
			bis = 14.2,
			de = "Choco-Alan war das Maskottchen. Ganz aus Schokolade.",
			fr = "Choco-Alan était la mascotte. Tout en chocolat.",
		},
		{
			von = 15,
			bis = 19.4,
			de = "Rezept 13: Schokolade, die niemals schmilzt.",
			fr = "Recette 13 : un chocolat qui ne fond jamais.",
		},
		{ von = 21.2, bis = 24.6, de = "Dann lief Kessel 13 über.", fr = "Puis la cuve 13 a débordé." },
		{ von = 31.6, bis = 34.9, de = "Und Alan machte die Augen auf.", fr = "Et Alan a ouvert les yeux." },
		{
			von = 37.6,
			bis = 41.2,
			de = "Er will nie wieder allein sein. Wen er fängt, der bleibt.",
			fr = "Il ne veut plus être seul. Qui il attrape reste ici.",
		},
		{ von = 41.6, bis = 43.2, titel = true, de = "Heute Nacht", fr = "Cette nuit" },
		{
			von = 43.8,
			bis = 47,
			de = "", -- steht groß auf dem Zettel
			fr = "Cherche veilleur de nuit. Une nuit. Bien payé. Pas de questions sur la cuve 13.",
		},
		{ von = 49.4, bis = 51.2, de = "Der Sockel ist leer.", fr = "Le socle est vide." },
		{ von = 54.6, bis = 56.9, de = "Er weiß, dass du da bist.", fr = "Il sait que tu es là." },
	},
	-- Ersatz, solange die Tonspur toene/FilmToene.ogg noch nicht hochgeladen ist: Geräusche aus ToeneZeiten
	toene = {
		{ 0, "Fabriknacht", bis = 30, laut = 0.3 },
		{ 14.5, "Tropfen", bis = 20 },
		{ 21, "Alarm", bis = 29 },
		{ 24, "Statue" },
		{ 32.9, "Herzschlag" },
		{ 34, "Herzschlag" },
		{ 34.7, "Schreck", laut = 0.8 }, -- der Schlag darin kommt nach 0,9 Sekunden, also genau bei 35,6
		{ 38, "Schritt1" },
		{ 39, "Schritt2" },
		{ 40, "Schritt3" },
		{ 39.2, "Kichern2" },
		{ 41.5, "Fabriknacht", bis = 57, laut = 0.5 },
		{ 50.95, "Presse" }, -- Aufprall nach 0,9 bis 1,1 Sekunden: das Tor
		{ 54.8, "Kichern3", laut = 0.5 },
	},
}

M.Filme.kurz = {
	dauer = 4.6,
	einstellungen = {
		{
			name = "Tor",
			von = 0,
			bis = 4.6,
			hand = 0.06,
			kamera = {
				{ 0, { -3.6, 5.4, 17.6 }, { 0.5, 6.6, 30 }, 66 },
				{ 4.6, { -3.3, 5.3, 18.4 }, { 1.6, 6.4, 30 }, 60 },
			},
		},
	},
	spuren = {
		schwarz = { { 0, 1 }, { 0.4, 0 }, { 3.9, 0 }, { 4.4, 1 } },
		tor = { { 0.5, 1 }, { 0.8, 0.86 }, { 0.95, 0.8 }, { 1.3, 0 } },
		beben = { { 1.28, 0 }, { 1.3, 0.4 }, { 1.9, 0 } },
		mond = { { 0, 1.1 } },
		regen = { { 0, 1 }, { 1.3, 1 }, { 1.3, 0 } },
		heute = { { 0, 1 } },
		augen = { { 2.2, 0 }, { 2.7, 1 }, { 3.7, 1 }, { 3.75, 0 } },
		taschenlampe = { { 0, 0.25 }, { 1.3, 0.25 }, { 1.3, 0 } },
	},
	alan = { { von = 1.5, bis = 4.6, ort = { 2.2, 0, 26 }, dreh = 36, zustand = "Starren" } },
	texte = { { von = 1.7, bis = 4.2, de = "Noch eine Nacht.", fr = "Encore une nuit." } },
	toene = { { 0, "Fabriknacht", bis = 4.6, laut = 0.4 }, { 0.25, "Presse" }, { 2.6, "Kichern2", laut = 0.5 } },
}

M.Filme.schluss = {
	dauer = 9,
	einstellungen = {
		{
			name = "Draußen",
			von = 0,
			bis = 3.2,
			hand = 0.16,
			kamera = {
				{ 0, { 0.4, 5, 34 }, { 0, 5.2, 60 }, 72 },
				{ 3.2, { 1.4, 5, 47 }, { -2, 6, 80 }, 70 },
			},
		},
		{
			name = "Blick zurück",
			von = 3.2,
			bis = 6.1,
			hand = 0.07,
			kamera = {
				{ 3.2, { 1.6, 5.1, 50 }, { 0, 6.8, 26 }, 58 },
				{ 6.1, { 1.4, 5.1, 48.6 }, { 0, 5.6, 14 }, 40 },
			},
		},
		{
			name = "Spuren",
			von = 6.1,
			bis = 9,
			hand = 0.05,
			kamera = {
				{ 6.1, { 3.4, 6.4, 53 }, { 0, 3, 24 }, 56 },
				{ 9, { 3.6, 6.2, 54 }, { 0.2, 0.2, 46 }, 60 },
			},
		},
	},
	spuren = {
		schwarz = { { 0, 1 }, { 0.5, 0 }, { 8.2, 0 }, { 8.5, 1 } },
		heute = { { 0, 1 } },
		spuren = { { 0, 1 } },
		regen = { { 0, 1 } },
		mond = { { 0, 2.2 } },
		schild = { { 0, 0.35 } },
		lampen = { { 0, 0 } },
		alarm = { { 0, 0.6 } },
		taschenlampe = { { 0, 0.5 }, { 3.2, 0.5 }, { 3.2, 1 } },
		gang = { { 0, 1 }, { 2.6, 1 }, { 3.2, 0 } },
	},
	alan = {},
	texte = {
		{ von = 0.6, bis = 3, de = "Du bist draußen.", fr = "Tu es dehors." },
		{ von = 3.6, bis = 6, de = "Der Sockel ist leer.", fr = "Le socle est vide." },
		{
			von = 6.3,
			bis = 9,
			de = "Das Tor war für ihn zu. Du hast es geöffnet.",
			fr = "La porte était fermée pour lui. Tu l’as ouverte.",
		},
	},
	toene = {
		{ 0, "Fabriknacht", bis = 9, laut = 0.4 },
		{ 0, "Alarm", bis = 6, laut = 0.12 },
		{ 6.6, "Kichern1", laut = 0.9 },
	},
}

-- Kurze Sätze im Spiel, die erklären, warum man die Aufgabe macht (Schlüssel = Phase der Karte)
M.Saetze = {
	Strom = { de = "Ohne Strom bleibt das Tor zu.", fr = "Sans courant, la porte reste fermée." },
	Rezept = {
		de = "Der Schlüssel steckt in einer Form. Nur Rezept 13 löst sie.",
		fr = "La clé est dans un moule. Seule la recette 13 l’ouvre.",
	},
	Schluessel = {
		de = "Der Direktor hat den Schlüssel vor Alan versteckt.",
		fr = "Le directeur a caché la clé pour qu’Alan ne la trouve pas.",
	},
	Flucht = { de = "Er weiß, dass du gehen willst.", fr = "Il sait que tu veux partir." },
}

------------------------------------------------------------------ Rechnen
local function misch(a, b, k)
	if type(a) == "table" then
		return { a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k }
	end
	return a + (b - a) * k
end

function M.wert(spur, t, gerade)
	local n = #spur
	if t < spur[1][1] then
		return spur[1][2]
	end
	for i = n, 1, -1 do
		local a = spur[i]
		if t >= a[1] then
			local b = spur[i + 1]
			if not b then
				return a[2]
			end
			local k = (t - a[1]) / (b[1] - a[1])
			return misch(a[2], b[2], if gerade then k else k * k * (3 - 2 * k))
		end
	end
	return spur[1][2]
end

-- Weiche Bahn durch alle Punkte (Hermite). Am Anfang und Ende rollt die Kamera nicht abrupt an.
local function bahn(punkte, t, feld)
	local n = #punkte
	if n == 1 or t <= punkte[1][1] then
		return punkte[1][feld]
	end
	if t >= punkte[n][1] then
		return punkte[n][feld]
	end
	local i = 1
	while t >= punkte[i + 1][1] do
		i += 1
	end
	local a, b = punkte[i], punkte[i + 1]
	local dauer = b[1] - a[1]
	local k = (t - a[1]) / dauer
	local function eine(hole)
		local pa, pb = hole(a), hole(b)
		local function steigung(j)
			if j == 1 or j == n then
				return (pb - pa) / dauer * 0.6
			end
			return (hole(punkte[j + 1]) - hole(punkte[j - 1])) / (punkte[j + 1][1] - punkte[j - 1][1])
		end
		local k2, k3 = k * k, k * k * k
		return (2 * k3 - 3 * k2 + 1) * pa
			+ (k3 - 2 * k2 + k) * dauer * steigung(i)
			+ (3 * k2 - 2 * k3) * pb
			+ (k3 - k2) * dauer * steigung(i + 1)
	end
	if type(a[feld]) == "number" then
		return eine(function(p)
			return p[feld]
		end)
	end
	local aus = {}
	for achse = 1, 3 do
		aus[achse] = eine(function(p)
			return p[feld][achse]
		end)
	end
	return aus
end

local function finde(liste, t)
	for _, e in liste do
		if t >= e.von and t < e.bis then
			return e
		end
	end
	return nil
end

-- Alles, was zur Sekunde t zu sehen ist
function M.bild(art, t)
	local film = M.Filme[art]
	t = math.clamp(t, 0, film.dauer)
	local e = finde(film.einstellungen, t) or film.einstellungen[#film.einstellungen]
	local z = { t = t, einstellung = e, licht = e.licht }
	for name, ruhe in RUHE do
		local spur = film.spuren[name]
		z[name] = if spur then M.wert(spur, t, name == "band") else ruhe
	end
	local ort, blick = bahn(e.kamera, t, 2), bahn(e.kamera, t, 3)
	-- Ruhige Hand, Schritte und Beben
	local h = e.hand or 0
	local function schwank(a, b)
		return math.sin(t * a + b) * 0.6 + math.sin(t * a * 2.3 + b * 3) * 0.4
	end
	local b = z.beben
	ort = {
		ort[1] + h * schwank(1.1, 0) + b * math.sin(t * 61),
		ort[2] + h * schwank(1.3, 2) + b * math.sin(t * 73 + 1) + 0.17 * z.gang * math.sin(t * 11),
		ort[3],
	}
	blick = {
		blick[1] + h * 5 * schwank(0.9, 4) + b * 2 * math.sin(t * 47 + 2),
		blick[2] + h * 4 * schwank(1.2, 1) + b * 2 * math.sin(t * 53),
		blick[3],
	}
	z.kamera = { ort = ort, blick = blick, winkel = bahn(e.kamera, t, 4), ich = e.ich == true }
	local a = finde(film.alan, t)
	if a then
		local weg, ortAlan = 0, a.ort
		if a.nach then
			local k = (t - a.von) / (a.bis - a.von)
			ortAlan = misch(a.ort, a.nach, k)
			weg = math.abs(a.nach[1] - a.ort[1]) * k
		end
		z.alan = {
			ort = ortAlan,
			dreh = a.dreh,
			fern = a.fern,
			zustand = a.zustand,
			t = t - (a.null or 0),
			weg = weg,
			tempo = a.nach and math.abs(a.nach[1] - a.ort[1]) / (a.bis - a.von) or 0,
		}
	end
	local text = finde(film.texte, t)
	if text then
		z.text = text
		z.textSicht = math.clamp(math.min((t - text.von) / 0.35, (text.bis - t) / 0.35), 0, 1)
	end
	return z
end

return M
