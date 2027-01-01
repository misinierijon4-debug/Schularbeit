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
	local METALL = S.STAHL
	local SPIND = S.SPIND_BLAU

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

	-- 3. Endlose Schulspinde mit 3D-Spindblättern (Schulspind) im West- und Ostflur
	local function spindReihe(seiteX, zStart, anzahl, offenerIndex)
		-- seiteX = -1 (Westwand X=-33.5, schaut nach +X) oder +1 (Ostwand X=33.5, schaut nach -X)
		local xKern = seiteX * 32.6
		local xTuer = seiteX * 31.68
		local dreh = seiteX == -1 and pi / 2 or -pi / 2
		local breite = anzahl * 2.1
		local zMitte = zStart + breite / 2 - 1.05
		part("Spindbank", xKern, 3.6, zMitte, 1.75, 7.2, breite, SPIND, "Metal", false)
		part("Spindsockel", xKern, 0.22, zMitte, 1.82, 0.44, breite + 0.08, S.DUNKEL, "Metal", true)
		part("Spinddach", xKern, 7.28, zMitte, 1.85, 0.16, breite + 0.08, rgb(42, 54, 64), "Metal", true)
		for k = 0, anzahl - 1 do
			local sz = zStart + k * 2.1
			if k == offenerIndex then
				part("SpindInnen", xTuer + seiteX * 0.12, 3.6, sz, 0.25, 6.4, 1.75, rgb(16, 18, 20), "Metal", true)
				local offTuer = part("SpindtürOffen", 0, 0, 0, 0.12, 6.4, 1.85, SPIND, "CorrodedMetal", true)
				offTuer.CFrame = C.new(xTuer, 3.6, sz - 0.92) * C.Angles(0, seiteX * 0.58, 0) * C.new(0, 0, 0.92)
				local buch = part(
					"Heft",
					xTuer - seiteX * 0.7,
					0.07,
					sz + 0.2,
					0.9,
					0.08,
					1.25,
					rgb(138, 44, 36),
					"Fabric",
					true
				)
				buch.CFrame *= C.Angles(0, 0.65, 0)
			else
				S.spindblatt3d(xTuer, 3.6, sz, dreh)
			end
		end
	end
	-- Westflur (vor 1a & 1b)
	spindReihe(-1, 12.8, 5, 2)
	spindReihe(-1, -2.1, 3, -1)
	spindReihe(-1, -13.8, 2, 0)
	-- Ostflur (vor Lehrerzimmer & Naturwissenschaften)
	spindReihe(1, -2.1, 3, 1)
	spindReihe(1, -21.2, 5, -1)
	-- Nordflur (zwischen den beiden Turnhallen-Türen)
	part("Spindbank", 0, 3.6, -32.6, 12.6, 7.2, 1.75, SPIND, "Metal", false)
	for k = 0, 5 do
		S.spindblatt3d(-5.25 + k * 2.1, 3.6, -31.68, 0)
	end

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
	local blatt2 = part("Aushang", -20.98, 6.1, 15.3, 0.04, 2.0, 2.0, rgb(172, 164, 138), "Fabric", true)
	blatt2.CFrame *= C.Angles(0.06, 0, 0)
	b.sign(blatt2, "VERGESSEN?\nFUNDBÜRO → FOYER", "Left", false).TextColor3 = rgb(78, 28, 22)
	local kGlas = part("Kastenglas", -21.02, 6.2, 16.5, 0.04, 4.0, 5.0, S.GLAS, "Glass", true)
	kGlas.Transparency = 0.74

	-- Zweiter Schaukasten im Südflur (Blick Richtung Foyer)
	part("Schaukasten", 0, 6.2, 33.25, 6.8, 3.6, 0.42, HOLZ_D, "Wood", true)
	local wegw = part("Aushang", 0, 6.2, 33.0, 6.1, 2.9, 0.05, rgb(42, 54, 48), "Metal", true)
	b.sign(wegw, "OBERGESCHOSS\nMUSIK • KUNST • BIBLIOTHEK", "Front", false).TextColor3 = rgb(206, 200, 182)

	pipe(-20.68, 11.4, -5.5, 0.24, 1.05, "x", S.MESSING)
	part("Löscherkasten", -33.25, 5.4, 31.8, 0.55, 3.0, 1.6, rgb(118, 28, 24), "Metal", true)
	pipe(-33.15, 5.1, 31.8, 2.0, 0.68, "y", rgb(146, 30, 26))
	S.ranzen(-21.6, EG, 24.8, -0.8, 1.0, 0.12)
	S.ranzen(21.6, EG, -24.5, 2.1, 0.96, -0.1)

	-- Heizkörper unter den Hoffenstern im West- und Ostflur
	for _, hx in { -21.0, 21.0 } do
		for _, hz in { -11, 0, 11 } do
			part("Heizkörper", hx, 1.5, hz, 0.65, 2.3, 5.2, rgb(124, 122, 114), "CorrodedMetal", true)
		end
	end

	-- Szene-Kamera für „Jagd beginnt“
	S.szene("JagdBeginnt", -27, 5.2, 22, -27, 5.8, -12)
end
