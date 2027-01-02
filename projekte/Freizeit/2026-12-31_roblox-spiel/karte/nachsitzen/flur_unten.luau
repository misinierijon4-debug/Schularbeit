-- Vollständig gestalteter „Flur unten“ (alle vier Flügel im Ring um den Innenhof).
-- Nutzt 3D-Bauteile aus Schulteile.glb: Fluruhr, Schulspind, Schulranzen.
-- Enthält 1 Szene-Kameramarke (JagdBeginnt).
local r = require("@lune/roblox")
local C, E = r.CFrame, r.Enum
local rgb = r.Color3.fromRGB
local pi = math.pi

return function(S)
	local b, w = S.b, S.w
	local part, pipe, schmutz, ton, zufall = b.part, b.pipe, w.schmutz, w.ton, w.zufall
	local EG, DECK = 0, 14

	local HOLZ_D = S.HOLZ_DUNKEL

	-- 1. Kachel-Linoleum rund um alle 4 Flügel (kompakt mit 6.5x6.5 Platten -> wenig Teile, volle Wirkung!)
	for _, x in { -30.2, -23.8, 23.8, 30.2 } do
		for j = 0, 10 do
			local z = -30.5 + j * 6.1
			local hell = ((x > 0 and 1 or 0) + (math.abs(x) > 27 and 1 or 0) + j) % 2 == 0
			part(
				"Flurfliese",
				x,
				0.02,
				z,
				6.28,
				0.04,
				6.0,
				ton(hell and rgb(118, 114, 100) or rgb(72, 78, 72), 0.1),
				"Concrete",
				true
			)
		end
	end
	for _, z in { -30.2, -23.8, 23.8, 30.2 } do
		for i = 0, 5 do
			local x = -17.0 + i * 6.8
			local hell = ((z > 0 and 1 or 0) + (math.abs(z) > 27 and 1 or 0) + i) % 2 == 0
			part(
				"Flurfliese",
				x,
				0.02,
				z,
				6.68,
				0.04,
				6.28,
				ton(hell and rgb(118, 114, 100) or rgb(72, 78, 72), 0.1),
				"Concrete",
				true
			)
		end
	end
	for i = 1, 8 do
		local x = i % 2 == 0 and -27 or 27
		schmutz(x, 0.055 + i * 0.001, -24 + i * 6.5, 8, 9, "Top", rgb(36, 32, 28), 0.68)
	end

	-- Fugen teilen die Platten in kleine Kacheln, dazwischen ausgetauschte und gesprungene Stücke
	local FUGE = rgb(40, 38, 34)
	for _, m in { -30.2, -23.8, 23.8, 30.2 } do
		part("Fuge", m, 0.045, 0, 0.07, 0.02, 67, FUGE, "Concrete", true)
		part("Fuge", 0, 0.045, m, 40.8, 0.02, 0.07, FUGE, "Concrete", true)
	end
	for _, s in { -27, 27 } do
		for j = 0, 10 do
			part("Fuge", s, 0.045, -30.5 + j * 6.1, 12.7, 0.02, 0.07, FUGE, "Concrete", true)
		end
		for i = 0, 5 do
			part("Fuge", -17.0 + i * 6.8, 0.045, s, 0.07, 0.02, 12.7, FUGE, "Concrete", true)
		end
	end
	for i, v in
		{
			{ -25.4, 20.0 },
			{ -31.8, 1.5 },
			{ -22.2, -13.7 },
			{ 22.3, 10.7 },
			{ 28.6, -4.6 },
			{ 25.4, -16.8 },
			{ -18.7, 28.6 },
			{ -1.7, 22.3 },
			{ 11.9, 31.7 },
			{ -11.9, -25.4 },
			{ 5.1, -28.6 },
			{ 15.3, -22.2 },
		}
	do
		local f = part(
			"Flickkachel",
			v[1],
			0.05,
			v[2],
			3.0,
			0.03,
			2.95,
			ton(i % 3 == 0 and rgb(96, 70, 48) or rgb(58, 62, 58), 0.15),
			i % 3 == 0 and "WoodPlanks" or "Concrete",
			true
		)
		f.CFrame *= C.Angles(0, zufall(-0.03, 0.03), 0)
	end

	-- 2. Decke: Querträger und Heizungsrohre in allen 4 Flügeln + 6 Lichter (2 Schatten)
	for z = -30, 30, 12 do
		part("Flurträger", -27, DECK - 0.38, z, 13.0, 0.76, 0.9, rgb(88, 90, 84), "Concrete", true)
		part("Flurträger", 27, DECK - 0.38, z, 13.0, 0.76, 0.9, rgb(88, 90, 84), "Concrete", true)
	end
	for x = -18, 18, 12 do
		part("Flurträger", x, DECK - 0.38, -27, 0.9, 0.76, 13.0, rgb(88, 90, 84), "Concrete", true)
		part("Flurträger", x, DECK - 0.38, 27, 0.9, 0.76, 13.0, rgb(88, 90, 84), "Concrete", true)
	end
	for _, x in { -22.2, 22.2 } do
		pipe(x, DECK - 1.1, 0, 66, 0.36, "z", rgb(92, 68, 52))
	end
	for _, z in { -22.2, 22.2 } do
		pipe(0, DECK - 1.1, z, 42, 0.36, "x", rgb(92, 68, 52))
	end
	S.leuchte(-27, 12.7, 17, DECK, true, true, rgb(206, 224, 200), 0)
	S.leuchte(-27, 12.7, 0, DECK, true, true, rgb(198, 214, 192), 0)
	S.leuchte(-27, 11.4, -14, DECK, false, false, nil, 0.24)
	S.leuchte(27, 12.7, 14, DECK, true, false, rgb(200, 216, 196), 0)
	S.leuchte(27, 12.7, -14, DECK, true, false, rgb(200, 216, 196), 0)
	S.leuchte(0, 12.7, 27, DECK, true, false, rgb(200, 216, 196), 0)
	S.leuchte(0, 12.7, -27, DECK, true, false, rgb(200, 216, 196), 0)

	-- 3. Schulspinde mit echtem Innenraum. Zehn davon kann man öffnen, drei stehen schon offen
	local function spinde(x, z, dreh, wie)
		S.spindreihe(C.new(x, EG, z) * C.Angles(0, dreh, 0), #wie, wie)
	end
	-- Westflur (vor 1a und 1b), von vorn gesehen von links nach rechts
	spinde(-33.4, 22.25, pi / 2, { "zu", "ding", "auf", "zu", "ding" })
	spinde(-33.4, 2.1, pi / 2, { "zu", "ding", "zu" })
	spinde(-33.4, -10.65, pi / 2, { "ding", "auf" })
	-- Ostflur (vor Lehrerzimmer und Naturwissenschaften)
	spinde(33.4, -3.15, -pi / 2, { "ding", "zu", "ding" })
	spinde(33.4, -22.25, -pi / 2, { "zu", "ding", "zu", "auf", "ding" })
	-- Nordflur (zwischen den beiden Turnhallen-Türen)
	spinde(-6.3, -33.4, 0, { "zu", "ding", "zu", "zu", "ding", "zu" })
	S.stelle("Papierblaetter", -29.3, EG + 0.05, 17.4, 0.6, 0.9)

	-- Wandaufschriften
	local mahn = part("Schild", -33.42, 9.4, 17.0, 0.1, 1.45, 7.6, rgb(34, 48, 42), "Metal", true)
	b.sign(mahn, "RUHE IM FLUR!", "Right", false).TextColor3 = rgb(206, 200, 182)
	local mahnOst = part("Schild", 33.42, 9.4, -17.0, 0.1, 1.45, 7.6, rgb(34, 48, 42), "Metal", true)
	b.sign(mahnOst, "NICHT LAUFEN!\nNICHT SPRECHEN!", "Left", false).TextColor3 = rgb(206, 200, 182)

	-- 4. HINGUCKER: 3D-Bahnhofsuhr (Fluruhr) mit beweglichem Uhrzeiger-Model (Dreht)
	local UX, UY, UZ = -22.8, 10.1, 5.5
	S.setze("Fluruhr", C.new(UX, UY, UZ), 1, function(an)
		an(pipe(0, 0, 0, 0.85, 3.15, "z", S.DUNKEL))
		an(pipe(0, 0, 0, 0.68, 3.3, "z", S.MESSING))
		an(part("Uhrarm", 1.15, 0, 0, 2.2, 0.24, 0.24, S.DUNKEL, "Metal", true))
	end)
	local alt = b.raum()
	local uhr = b.neu("Model", "Uhrzeiger", alt)
	uhr:SetAttribute("Dreht", true)
	b.raum(uhr)
	local nabe = pipe(UX, UY, UZ, 1.12, 0.24, "z", S.MESSING)
	uhr.PrimaryPart = nabe
	for _, s in { -1, 1 } do
		local stunde = part("Stundenzeiger", 0, 0, 0, 0.13, 0.82, 0.05, S.DUNKEL, "Metal", true)
		stunde.CFrame = C.new(UX, UY, UZ + s * 0.53) * C.Angles(0, 0, -s * pi / 2) * C.new(0, 0.36, 0)
		local minute = part("Minutenzeiger", 0, 0, 0, 0.09, 1.14, 0.05, S.DUNKEL, "Metal", true)
		minute.CFrame = C.new(UX, UY, UZ + s * 0.55) * C.Angles(0, 0, s * 0.14) * C.new(0, 0.5, 0)
		local sek = part("Sekundenzeiger", 0, 0, 0, 0.04, 1.2, 0.03, rgb(172, 34, 28), "Metal", true)
		sek.CFrame = C.new(UX, UY, UZ + s * 0.57) * C.Angles(0, 0, -s * 0.72) * C.new(0, 0.54, 0)
	end
	b.raum(alt)

	-- 5. Schaukasten Westflur + Schulklingel + Feuerlöscher + vergessener 3D-Ranzen + Heizkörper
	part("Schaukasten", -20.75, 6.2, 16.5, 0.45, 4.4, 5.4, HOLZ_D, "Wood", true)
	part("Kastenboden", -20.92, 6.2, 16.5, 0.08, 3.9, 4.9, rgb(56, 66, 58), "Fabric", true)
	local blatt1 = part("Aushang", -20.98, 6.3, 17.6, 0.04, 2.9, 2.1, S.PAPIER, "Fabric", true)
	b.sign(blatt1, "AUSHANG\n\nNiemand verlässt\ndas Gebäude vor\n6:00 Uhr.", "Left", false).TextColor3 =
		rgb(36, 26, 22)
	local blatt2 = part("Aushang", -20.98, 5.15, 15.3, 0.04, 1.3, 2.0, rgb(172, 164, 138), "Fabric", true)
	blatt2.CFrame *= C.Angles(0.06, 0, 0)
	b.sign(blatt2, "VERGESSEN?\nFUNDBÜRO → FOYER", "Left", false).TextColor3 = rgb(78, 28, 22)
	-- Klassenfoto: alle Gesichter sind ausgekratzt, bis auf eins. Und einer ist viel zu groß
	S.haenge("KlassenfotoA", -20.97, 7.15, 15.35, "O", 0.82, -0.05)
	local kGlas = part("Kastenglas", -21.02, 6.2, 16.5, 0.04, 4.0, 5.0, S.GLAS, "Glass", true)
	kGlas.Transparency = 0.74

	-- Zweiter Schaukasten im Südflur (Blick Richtung Foyer)
	part("Schaukasten", 0, 6.2, 33.25, 6.8, 3.6, 0.42, HOLZ_D, "Wood", true)
	local wegw = part("Aushang", 0, 6.2, 33.0, 6.1, 2.9, 0.05, rgb(42, 54, 48), "Metal", true)
	b.sign(wegw, "OBERGESCHOSS\nMUSIK • KUNST • BIBLIOTHEK", "Front", false).TextColor3 = rgb(206, 200, 182)

	pipe(-20.68, 11.4, -5.5, 0.24, 1.05, "x", S.MESSING)
	S.haenge("Feuerloescher", -33.38, 3.0, 32.2, "W")
	S.ranzen(-21.6, EG, 24.8, -0.8, 1.0, 0.12)
	S.ranzen(21.6, EG, -24.5, 2.1, 0.96, -0.1)

	-- Heizkörper unter den Hoffenstern im West- und Ostflur
	for _, hz in { -11, 0, 11 } do
		S.haenge("Heizkoerper", -20.66, EG, hz, "O")
		S.haenge("Heizkoerper", 20.66, EG, hz, "W")
	end

	-- 6. Geschichte im Südflur: fünf Kinderbilder nebeneinander. Alle gehen heim, einer bleibt im Fenster stehen
	S.haenge("KinderbildA", -16.0, 6.3, 33.42, "S", 0.98)
	S.haenge("KinderbildB", -18.5, 6.1, 33.42, "S", 0.98)
	S.haenge("KinderbildC", -21.0, 6.4, 33.42, "S", 0.98)
	S.haenge("KinderbildD", 16.4, 6.2, 33.42, "S", 1.2)
	S.haenge("KinderbildE", 20.2, 5.9, 33.42, "S", 1.2)
	S.haenge("WandschadenB", 18.4, 10.6, 33.42, "S", 1.1)
	-- Bilderleinen quer über den Flur: Alle Kinder haben denselben leeren Hocker gemalt
	S.stelle("Bilderleine", -18.5, 12.5, 27, pi / 2, 1.3)
	S.stelle("Bilderleine", 18.5, 12.5, 27, pi / 2, 1.3)

	-- 7. Nordflur: Aushänge links, Garderobe rechts. Darunter warten Hausschuhe, die keiner mehr abholt
	S.haenge("Pinnwand", -11.7, 6.4, -33.42, "N", 1.05)
	part("Garderobe", 11.8, 6.25, -33.3, 7.4, 0.5, 0.16, HOLZ_D, "Wood", true)
	S.haenge("JackeB", 9.2, 3.25, -33.28, "N", 1.05)
	S.haenge("Turnbeutel", 11.2, 3.6, -33.28, "N", 1.05)
	S.haenge("Jacke", 13.4, 2.95, -33.28, "N", 1.05)
	S.stelle("Kinderschuhe", 9.2, EG + 0.05, -32.4, pi)
	S.stelle("Kinderschuhe", 13.5, EG + 0.05, -32.5, pi + 0.1)
	S.haenge("Wandschaden", 11.4, 10.4, -33.42, "N", 1.2)

	-- 8. Trinkbrunnen im Ostflur: gurgelt und lockt Roan an
	S.gruppe("Trinkbrunnen", function()
		S.haenge("Trinkbrunnen", 33.38, EG, 13.1, "O")
		-- Wasserstrahl, im Ruhezustand unsichtbar
		local strahl = pipe(32.55, 2.95, 13.1, 0.75, 0.11, "y", rgb(120, 140, 138))
		strahl.Name = "Strahl"
		strahl.Transparency = 1
		S.ding("Brunnen", 32.4, 3.3, 13.1)
	end)
	local function pfuetze(x, z, a, d)
		for i, v in { { 0, 0, 1 }, { 0.42, 0.2, 0.55 }, { -0.35, 0.3, 0.45 } } do
			local f = w.ei(
				"Pfütze",
				x + v[1] * a,
				0.05 + i * 0.003,
				z + v[2] * d,
				a * v[3],
				0.03,
				d * v[3],
				rgb(20, 23, 24),
				"Glass"
			)
			f.Transparency = 0.35
			f.Reflectance = 0.18
			f.CastShadow = false
		end
	end
	pfuetze(31.2, 13.6, 2.6, 2.0)
	pfuetze(-24.2, -4.6, 2.4, 3.2)
	schmutz(-24.2, DECK - 0.06, -4.6, 3, 3, "Top", rgb(40, 34, 24), 0.4)

	-- 9. Hausmeister hat mittendrin aufgehört: Eimer, Wischmopp, nasse Stelle
	S.stelle("Putzeimer", 31.8, EG + 0.02, 21.6, -pi / 2 - 0.2)
	pfuetze(29.6, 22.2, 3.0, 2.2)
	S.stelle("Papierkorb", -21.7, EG + 0.02, 20.3, 0.5)
	S.stelle("Papierkorb", 21.7, EG + 0.02, -20.4, 2.1)
	S.stelle("Papierblaetter", 24.4, EG + 0.05, -7.6, 1.9)
	S.haenge("WandschadenB", -20.58, 7.6, 5.55, "O", 0.9)
	S.haenge("Wandschaden", 33.42, 9.4, 1.0, "O", 1.15)
	for _, v in
		{
			{ -33.3, 8.7, -21, "Right" },
			{ 33.3, 2.4, -9.6, "Left" },
			{ -33.3, 2.2, 9.6, "Right" },
			{ 20.6, 2.2, 17, "Right" },
		}
	do
		schmutz(v[1], v[2], v[3], 5, 4, v[4], rgb(30, 27, 20), 0.55)
	end

	-- 10. Lichtschalter an beiden Seiten des Rings
	S.schalter(-33.36, 5.7, 32.3, "W")
	S.schalter(33.36, 4.9, 20.5, "O")

	-- Szene-Kamera für „Jagd beginnt“
	S.szene("JagdBeginnt", -27, 5.2, 22, -27, 5.8, -12)
end
