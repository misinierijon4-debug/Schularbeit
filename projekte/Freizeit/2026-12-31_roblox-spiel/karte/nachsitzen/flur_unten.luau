-- Muster-Flurabschnitt: Westflur von „Flur unten“ (vor Klassenzimmer 1a & 1b) plus Grundbeleuchtung
-- für den gesamten unteren Flur-Ring.
-- Hingucker: Endlose blaue Schulspinde (einer steht schief offen), die rückwärts laufende Fluruhr
-- mit beweglichem Uhrzeiger-Model (Dreht), Schaukasten, Deckenrohre, Kachelboden, Blick in den Hof.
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

	-- 1. Linoleum-Fliesen im Westflur (X -33.5..-20.5, Z -33..33) im alten Schachbrett-Muster
	for i = 0, 2 do
		for j = 0, 15 do
			local x = -31.3 + i * 4.3
			local z = -31.0 + j * 4.1
			local hell = (i + j) % 2 == 0
			local c = hell and rgb(118, 114, 100) or rgb(72, 78, 72)
			part("Flurfliese", x, 0.02, z, 4.22, 0.04, 4.02, ton(c, 0.12), "Concrete", true)
		end
	end
	-- Dunkle Laufspuren und dezenter Staub vor den Klassentüren
	for i = 1, 10 do
		local x = zufall(-31.5, -22.5)
		local z = -28 + i * 5.6
		schmutz(x, 0.055 + i * 0.001, z, zufall(6, 10), zufall(7, 12), "Top", rgb(36, 32, 28), 0.66)
	end

	-- 2. Decke im Westflur: Beton-Querträger, parallele Heizungsrohre, Leuchtstoffröhren
	for z = -30, 30, 10 do
		part("Flurträger", -27, DECK - 0.38, z, 13.0, 0.76, 0.9, rgb(88, 90, 84), "Concrete", true)
	end
	pipe(-22.2, DECK - 1.1, 0, 66, 0.38, "z", rgb(92, 68, 52))
	pipe(-23.0, DECK - 1.0, 0, 66, 0.24, "z", METALL)
	for z = -25, 25, 10 do
		part("Rohrschelle", -22.2, DECK - 0.55, z, 0.5, 1.1, 0.16, METALL, "Metal", true)
	end
	-- Beleuchtung für den ganzen Flur-Ring (6 Lichter, 2 mit Schatten im Westflur-Musterbereich)
	S.leuchte(-27, 12.7, 17, DECK, true, true, rgb(206, 224, 200), 0)
	S.leuchte(-27, 12.7, 0, DECK, true, true, rgb(198, 214, 192), 0)
	-- Kaputte schief hängende Leuchte ohne PointLight im Nord-Westflur
	S.leuchte(-27, 11.4, -14, DECK, false, false, nil, 0.24)
	S.leuchte(-27, 12.7, -25, DECK, true, false, rgb(200, 216, 196), 0)
	S.leuchte(27, 12.7, 14, DECK, true, false, rgb(200, 216, 196), 0)
	S.leuchte(27, 12.7, -14, DECK, true, false, rgb(200, 216, 196), 0)
	S.leuchte(0, 12.7, 27, DECK, true, false, rgb(200, 216, 196), 0)
	-- Hinweis: Gesamtlichter bleiben bei 28 (<= 40) und 8 Schattenlichter (<= 12)

	-- 3. Endlose Schulspinde entlang der Westwand (zwischen den Klassentüren, nur 1.8 tief -> 11+ Studs frei!)
	local function spindReihe(zStart, anzahl, offenerIndex)
		-- Solider Kern (CanCollide=true) für die ganze Spindbank
		local breite = anzahl * 2.1
		local zMitte = zStart + breite / 2 - 1.05
		part("Spindbank", -32.6, 3.6, zMitte, 1.75, 7.2, breite, SPIND, "Metal", false)
		part("Spindsockel", -32.6, 0.22, zMitte, 1.82, 0.44, breite + 0.08, S.DUNKEL, "Metal", true)
		part("Spinddach", -32.6, 7.28, zMitte, 1.85, 0.16, breite + 0.08, rgb(42, 54, 64), "Metal", true)
		for k = 0, anzahl - 1 do
			local sz = zStart + k * 2.1
			local f = ton(SPIND, 0.12)
			if k == offenerIndex then
				-- Dunkler Innenraum + leicht offen stehende Tür mit herausgefallenem Heft
				part("SpindInnen", -31.82, 3.6, sz, 0.25, 6.4, 1.75, rgb(16, 18, 20), "Metal", true)
				local offTuer = part("SpindtürOffen", 0, 0, 0, 0.12, 6.4, 1.85, f, "CorrodedMetal", true)
				offTuer.CFrame = C.new(-31.7, 3.6, sz - 0.92) * C.Angles(0, -0.58, 0) * C.new(0, 0, 0.92)
				local buch = part("Heft", -31.0, 0.07, sz + 0.2, 0.9, 0.08, 1.25, rgb(138, 44, 36), "Fabric", true)
				buch.CFrame *= C.Angles(0, 0.65, 0)
			else
				part("Spindtür", -31.7, 3.6, sz, 0.1, 6.4, 1.86, f, "CorrodedMetal", true)
				for s = 0, 2 do
					part("Lüftung", -31.63, 5.7 + s * 0.28, sz, 0.04, 0.08, 1.15, S.DUNKEL, "Metal", true)
				end
				part("Griff", -31.6, 3.6, sz + 0.65, 0.14, 0.52, 0.1, S.MESSING, "Metal", true)
				part("Schildchen", -31.63, 5.0, sz, 0.03, 0.34, 0.65, rgb(172, 166, 146), "Metal", true)
			end
		end
	end
	-- Zwischen den beiden Türen von Klassenzimmer 1a (Z 12..22, 5 Spinde!)
	spindReihe(12.8, 5, 2)
	-- Zwischen 1a und 1b (Z -2.5..2.5, 3 Spinde!)
	spindReihe(-2.1, 3, -1)
	-- Nördlich von 1b's Südtür neben FlurSpindWest (Z -13.5..-11.5 -> 2 Spinde)
	spindReihe(-13.8, 2, 0)
	-- Wandaufschrift über den Spinden von 1a: „RUHE IM FLUR!“
	local mahn = part("Schild", -33.42, 9.4, 17.0, 0.1, 1.45, 7.6, rgb(34, 48, 42), "Metal", true)
	b.sign(mahn, "RUHE IM FLUR!", "Right", false).TextColor3 = rgb(206, 200, 182)
	part("Schildrahmen", -33.46, 9.4, 17.0, 0.08, 1.7, 7.9, HOLZ_D, "Wood", true)

	-- 4. HINGUCKER: Doppelseitige Bahnhofsuhr quer in den Flur gehängt (X = -22.8, Y = 10.1, Z = 5.5)
	-- Schaut direkt den Flur entlang (nach +Z und -Z), sodass man die rückwärts laufenden Zeiger sofort sieht!
	local UX, UY, UZ = -22.8, 10.1, 5.5
	-- Wandausleger vom Hofpfeiler
	part("Uhrflansch", -20.55, UY, UZ, 0.18, 1.4, 0.9, S.DUNKEL, "Metal", true)
	part("Uhrarm", -21.65, UY, UZ, 2.2, 0.24, 0.24, S.DUNKEL, "Metal", true)
	w.strecke("Uhrstrebe", -20.6, UY + 1.1, UZ, -22.2, UY + 0.1, UZ, 0.14, S.DUNKEL, "Metal", true)
	-- Schweres Messing- und Eisengehäuse (Zylinder entlang Z -> Zifferblätter schauen nach +Z und -Z!)
	pipe(UX, UY, UZ, 0.85, 3.15, "z", S.DUNKEL)
	pipe(UX, UY, UZ, 0.68, 3.3, "z", S.MESSING)
	for _, s in { -1, 1 } do
		local ziffer = pipe(UX, UY, UZ + s * 0.44, 0.08, 2.8, "z", rgb(204, 196, 172))
		ziffer.Material = E.Material.SmoothPlastic
		for i = 0, 11 do
			local a = i * pi / 6
			local lang = i % 3 == 0 and 0.34 or 0.18
			local dick = i % 3 == 0 and 0.1 or 0.06
			local strich = part("Stundenstrich", 0, 0, 0, dick, lang, 0.04, S.DUNKEL, "Metal", true)
			strich.CFrame = C.new(UX, UY, UZ + s * 0.5) * C.Angles(0, 0, a) * C.new(0, 1.14, 0)
		end
	end
	-- Bewegliches Model „Uhrzeiger“ mit Attribut Dreht = true und PrimaryPart = Drehpunkt
	local alt = b.raum()
	local uhr = b.neu("Model", "Uhrzeiger", alt)
	uhr:SetAttribute("Dreht", true)
	b.raum(uhr)
	local nabe = pipe(UX, UY, UZ, 1.12, 0.24, "z", S.MESSING)
	uhr.PrimaryPart = nabe
	for _, s in { -1, 1 } do
		-- Stundenzeiger (3 Uhr), Minutenzeiger (kurz vor 12), roter Sekundenzeiger
		local stunde = part("Stundenzeiger", 0, 0, 0, 0.13, 0.82, 0.05, S.DUNKEL, "Metal", true)
		stunde.CFrame = C.new(UX, UY, UZ + s * 0.53) * C.Angles(0, 0, -s * pi / 2) * C.new(0, 0.36, 0)
		local minute = part("Minutenzeiger", 0, 0, 0, 0.09, 1.14, 0.05, S.DUNKEL, "Metal", true)
		minute.CFrame = C.new(UX, UY, UZ + s * 0.55) * C.Angles(0, 0, s * 0.14) * C.new(0, 0.5, 0)
		local sek = part("Sekundenzeiger", 0, 0, 0, 0.04, 1.2, 0.03, rgb(172, 34, 28), "Metal", true)
		sek.CFrame = C.new(UX, UY, UZ + s * 0.57) * C.Angles(0, 0, -s * 0.72) * C.new(0, 0.54, 0)
	end
	b.raum(alt)
	for _, s in { -1, 1 } do
		local uhrGlas = pipe(UX, UY, UZ + s * 0.6, 0.04, 2.82, "z", S.GLAS)
		uhrGlas.Material = E.Material.Glass
		uhrGlas.Transparency = 0.82
	end

	-- 5. Schaukasten am Hofpfeiler (X = -20.6, Z = 16.5) + Schulklingel & Feuerlöscherkasten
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

	-- Alte Schulklingel (Messingglocke) oben neben der Uhr
	pipe(-20.68, 11.4, -5.5, 0.24, 1.05, "x", S.MESSING)
	part("Klingelklöppel", -20.82, 10.65, -5.5, 0.14, 0.65, 0.14, METALL, "Metal", true)
	-- Roter Feuerlöscherkasten an der Südwest-Ecke (Z = 31.8)
	part("Löscherkasten", -33.25, 5.4, 31.8, 0.55, 3.0, 1.6, rgb(118, 28, 24), "Metal", true)
	local lGlas = part("Löscherglas", -32.96, 5.5, 31.8, 0.04, 2.1, 1.15, S.GLAS, "Glass", true)
	lGlas.Transparency = 0.65
	pipe(-33.15, 5.1, 31.8, 2.0, 0.68, "y", rgb(146, 30, 26))

	-- Heizkörper unter den Hoffenstern im Westflur
	for _, hz in { -11, 0, 11 } do
		for k = -3, 3 do
			part("Heizrippe", -21.0, 1.5, hz + k * 0.72, 0.65, 2.3, 0.2, rgb(122, 120, 112), "CorrodedMetal", true)
		end
	end

	-- Wandflecken im Westflur
	for _, vz in { -22, -4, 10, 24 } do
		schmutz(-33.4, 3.6, vz, 6.5, 5.2, "Right", rgb(20, 18, 14), 0.35)
		schmutz(-20.6, 3.6, vz, 6.5, 5.2, "Left", rgb(20, 18, 14), 0.35)
	end
end
