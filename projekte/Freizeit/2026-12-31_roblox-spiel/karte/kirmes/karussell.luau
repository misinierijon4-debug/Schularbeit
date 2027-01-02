-- Karussell (X -16..16, Z -16..16, Höhe 18) – fertig gestalteter Musterbereich.
-- Hingucker: 8 geschnitzte Karussellpferde im Galopp. Hals und Holzmaske sind nach außen gedreht.
-- Alles Sichtbare sind 3D-Teile aus modelle_kirmes/ (k.bauteil). Darin stecken einfache Ersatzteile,
-- die man nur sieht, solange die GLB-Dateien nicht bei Roblox liegen.
-- Die drehbare Plattform mit Pferden, Achse und Dach steckt im Model KarussellScheibe (Dreht = true).
local r = require("@lune/roblox")
local C, E, V = r.CFrame, r.Enum, r.Vector3.new
local rgb = r.Color3.fromRGB
local pi, sin, cos = math.pi, math.sin, math.cos

return function(k)
	local part, pipe, wedge, w, F = k.part, k.pipe, k.wedge, k.w, k.FARBE
	local raum = k.neuesModell("Karussell")

	local PFERD_FARBEN = {
		rgb(154, 140, 118), -- verblasstes Elfenbein
		rgb(68, 82, 92), -- staubiges Schieferblau
		rgb(126, 94, 54), -- angelaufenes Ocker
		rgb(86, 30, 28), -- altes Bordeaux
	}
	local HAAR_FARBE = rgb(26, 18, 15)
	local LEDER_FARBE = rgb(52, 20, 16)
	local DACH_ROT = rgb(88, 22, 20)
	local DACH_CREME = rgb(138, 124, 98)
	local GOLD_ALT = rgb(150, 116, 56)
	local HOLZ_DUNKEL = rgb(44, 29, 20)
	local HOLZ_DECK = rgb(66, 44, 30)

	-- Achtel des Kreises: Lage für Teile, deren Ursprung auf der Karussellachse liegt
	local function achtel(y, i, anzahl)
		return C.new(0, y, 0) * C.Angles(0, i * 2 * pi / (anzahl or 8), 0)
	end

	-- ----------------------------------------------------------------
	-- Feste Stufe rundherum (Y = 0..0.44)
	-- ----------------------------------------------------------------
	for i = 0, 7 do
		k.bauteil(i % 3 == 1 and "PodestB" or "PodestA", achtel(0.44, i), function()
			if i == 0 then
				local basis = pipe(0, 0.22, 0, 0.44, 31.2, "y", HOLZ_DUNKEL, "WoodPlanks", false)
				basis.Name = "Podest"
				local randRing = pipe(0, 0.24, 0, 0.28, 31.46, "y", GOLD_ALT, "CorrodedMetal", true)
				randRing.Name = "Podestrand"
			end
		end)
	end

	-- 4 Maskenplätze auf dem festen Außenrand (Radius 14.2, nach außen gerichtet)
	for i, wkl in { pi * 0.25, pi * 0.75, pi * 1.25, pi * 1.75 } do
		local mx, mz = sin(wkl) * 14.2, cos(wkl) * 14.2
		local m = k.mark("Maskenplatz", mx, mz, 3.0, { Nr = i })
		m.CFrame = C.lookAt(V(mx, 3.0, mz), V(mx * 2, 3.0, mz * 2))
	end

	-- Eine Maske ist abgefallen und liegt auf der Stufe, daneben zertretene Fahrscheine
	local function ersatzMaske(gruppe, lage)
		k.holzmaske(lage, 0.56, 0, gruppe)
	end
	k.bauteil("MaskeHalb", C.new(-3.4, 0.72, 14.5) * C.Angles(-pi / 2 + 0.16, 0.5, 0.25), ersatzMaske, 0.95)
	k.bauteil("Fahrscheine", C.new(2.9, 0.47, 14.4) * C.Angles(0, 0.4, 0), function()
		for i, t in { { 2.4, 14.4 }, { 3.1, 14.9 }, { 3.9, 13.9 } } do
			local z =
				part("Eintrittskarte", t[1], 0.47, t[2], 0.55, 0.02, 0.28, w.ton(F.elfenbein, 0.2), "Fabric", true)
			z.CFrame *= C.Angles(0, i * 1.1, 0)
		end
	end)

	-- ----------------------------------------------------------------
	-- Drehbare Scheibe (Attribut Dreht = true, Achse Y): Dielen, Säule, Pferde, Dach
	-- ----------------------------------------------------------------
	local scheibe, alt = k.drehmodell("KarussellScheibe", 0, 0.66, 0, "y", raum)

	for i = 0, 7 do
		k.bauteil((i == 2 or i == 7) and "DielenB" or "DielenA", achtel(0.88, i), function()
			if i == 0 then
				local deck = pipe(0, 0.66, 0, 0.44, 25.8, "y", HOLZ_DECK, "WoodPlanks", false)
				deck.Name = "Drehboden"
				pipe(0, 0.7, 0, 0.28, 26.0, "y", GOLD_ALT, "CorrodedMetal", true).Name = "Drehbodenrand"
			end
		end)
	end

	-- Mittelsäule: acht Seiten mit Schnitzrahmen und blinden Spiegeln, vorn die alte Orgel
	local G, Z = "SaeuleGanz", "SaeuleZerbrochen"
	local SEITEN = { [0] = "SaeuleOrgel", G, Z, G, Z, G, G, Z }
	for i = 0, 7 do
		k.bauteil(SEITEN[i], achtel(0.88, i), function()
			if i == 0 then
				pipe(0, 6.4, 0, 11.2, 6.4, "y", HOLZ_DUNKEL, "Wood", false).Name = "Mittelachse"
				pipe(0, 1.35, 0, 1.0, 7.1, "y", DACH_ROT, "Wood", false).Name = "Achsensockel"
				pipe(0, 11.2, 0, 1.7, 6.9, "y", DACH_ROT, "Wood", true).Name = "Fries"
			end
			local basisCF = achtel(0, i) * C.new(0, 0, 3.22)
			part("Spiegelrahmen", 0, 0, 0, 2.1, 4.9, 0.18, GOLD_ALT, "CorrodedMetal", true).CFrame = basisCF
				* C.new(0, 7.15, 0.08)
			part("Dunkelspiegel", 0, 0, 0, 1.76, 4.5, 0.22, F.spiegel, "Glass", true).CFrame = basisCF
				* C.new(0, 7.15, 0.09)
		end)
		if i ~= 0 then -- alte Maske oben im Fries
			k.bauteil(
				({ "MaskeWeintFern", "MaskeGreisFern", "MaskeLachtFern" })[i % 3 + 1],
				achtel(0.88, i) * C.new(0, 9.98, 3.3) * C.Angles(0.12, 0, (i % 2 - 0.5) * 0.12),
				ersatzMaske,
				0.92
			)
		end
	end

	-- ----------------------------------------------------------------
	-- 8 Pferde: laufen im Kreis, Hals und Maske drehen sich nach außen
	-- ----------------------------------------------------------------
	local LAUF = {
		-- Sorte, Höhe, Maske, Schiefstand der Maske
		{ "PferdA", 3.25, "MaskeLacht", 0.05 },
		{ "PferdC", 4.35, "MaskeNase", -0.1 },
		{ "PferdB", 3.7, "MaskeSchreit", 0.04 },
		{ "PferdA", 4.55, "MaskeTeufel", -0.06 },
		{ "PferdC", 3.2, "MaskePuppe", 0.13 },
		{ "PferdB", 4.3, "MaskeWeint", -0.05 },
		{ "PferdC", 3.75, "MaskeHalb", 0.02 },
		{ "PferdB", 4.5, "MaskeGreis", 0.09 },
	}

	local function ersatzPferd(gruppe, pferdCF, idx)
		local farbe = PFERD_FARBEN[(idx % #PFERD_FARBEN) + 1]

		local function teil(name, x, y, z, sx, sy, sz, c, mat, rx, ry, rz, rund)
			local p
			if rund then
				p = w.ei(name, 0, 0, 0, sx, sy, sz, c or farbe, mat or "SmoothPlastic")
			else
				p = part(name, 0, 0, 0, sx, sy, sz, c or farbe, mat or "Wood", true)
			end
			p.CFrame = pferdCF * C.new(x, y, z) * C.Angles(rx or 0, ry or 0, rz or 0)
			p.Parent = gruppe
			return p
		end

		local function glied(name, x, y, z, lang, dick, c, mat, rx, ry, rz)
			local p = part(name, 0, 0, 0, lang, dick, dick, c or farbe, mat or "Wood", true)
			p.Shape = E.PartType.Cylinder
			p.CFrame = pferdCF * C.new(x, y, z) * C.Angles(rx or 0, ry or 0, rz or 0) * C.Angles(0, 0, pi / 2)
			p.Parent = gruppe
			return p
		end

		-- Schlanker, durchgehender Pferderumpf (glatt ineinander übergehend)
		teil("Bauch", 0, 0, -0.05, 1.24, 1.22, 3.25, farbe, "Wood", 0, 0, 0, true)
		teil("Brust", 0, 0.08, 1.15, 1.26, 1.32, 1.45, farbe, "Wood", 0, 0, 0, true)
		teil("Kruppe", 0, 0.1, -1.25, 1.22, 1.28, 1.35, farbe, "Wood", 0, 0, 0, true)

		-- Geschwungener runder Hals (Zylinder statt Kasten!)
		glied("Hals", 0, 1.05, 1.56, 2.05, 0.86, farbe, "Wood", -0.38, 0, 0)
		teil("Halsansatz", 0, 0.36, 1.3, 1.06, 1.18, 1.16, farbe, "Wood", 0, 0, 0, true)
		teil("Nacken", 0, 1.82, 1.9, 0.72, 0.86, 0.88, farbe, "Wood", -0.25, 0, 0, true)

		-- Zerschlissene dunkle Mähne entlang des Halsrückens
		local maehne = part("Maehne", 0, 0, 0, 0.18, 1.65, 0.42, HAAR_FARBE, "Fabric", true)
		maehne.CFrame = pferdCF * C.new(0, 1.24, 1.18) * C.Angles(-0.4, 0, 0)
		maehne.Parent = gruppe

		-- Geschmeidig geschnitzter Pferdekopf & schmale Schnauze (verschwindet sauber hinter der Maske)
		teil("Kopf", 0, 1.98, 2.26, 0.72, 0.84, 1.28, farbe, "Wood", 0.32, 0, 0, true)
		teil("Schnauze", 0, 1.72, 2.74, 0.46, 0.5, 0.88, farbe, "Wood", 0.36, 0, 0, true)
		for _, s in { -1, 1 } do
			teil("Ohr", s * 0.24, 2.48, 2.02, 0.16, 0.46, 0.24, farbe, "Wood", -0.18, 0, -s * 0.16, true)
		end

		-- 4 schlanke gedrechselte Galopp-Beine mit dunklen Hufen
		for _, s in { -1, 1 } do
			local fv = s < 0 and 0.52 or 0.78
			glied("Vorderbein", s * 0.4, -0.78, 1.28, 1.48, 0.3, farbe, "Wood", -fv, 0, 0)
			teil(
				"Vorderhuf",
				s * 0.4,
				-1.36,
				1.72 + (s < 0 and -0.08 or 0.14),
				0.28,
				0.24,
				0.34,
				HAAR_FARBE,
				"SmoothPlastic",
				-0.35,
				0,
				0,
				false
			)
			local hb = s < 0 and 0.5 or 0.76
			glied("Hinterbein", s * 0.4, -0.82, -1.38, 1.56, 0.32, farbe, "Wood", hb, 0, 0)
			teil(
				"Hinterhuf",
				s * 0.4,
				-1.46,
				-1.86 + (s < 0 and 0.08 or -0.14),
				0.28,
				0.24,
				0.34,
				HAAR_FARBE,
				"SmoothPlastic",
				0.35,
				0,
				0,
				false
			)
		end

		-- Sattel, Decke & Riemen
		teil("Satteldecke", 0, 0.56, -0.06, 1.44, 0.28, 1.58, DACH_ROT, "Fabric", 0, 0, 0, false)
		teil("Sattelborte", 0, 0.42, -0.06, 1.5, 0.1, 1.64, GOLD_ALT, "Metal", 0, 0, 0, false)
		teil("Sattel", 0, 0.74, -0.04, 1.06, 0.28, 0.98, LEDER_FARBE, "Fabric", 0, 0, 0, true)
		teil("Stangenring", 0, 0.94, 0.0, 0.48, 0.26, 0.48, GOLD_ALT, "Metal", 0, 0, 0, true)

		-- Schweif
		glied("Schweif", 0, -0.18, -2.02, 1.25, 0.3, HAAR_FARBE, "Fabric", 0.42, 0, 0)
		glied("Schweifspitze", 0, -0.84, -2.38, 0.88, 0.22, HAAR_FARBE, "Fabric", 0.2, 0, 0)
	end

	local GROSS = 1.3
	for idx, p in LAUF do
		local a = (idx - 1) * (2 * pi / 8)
		local px, pz = sin(a) * 9.75, cos(a) * 9.75
		k.bauteil("Pferdestange", C.new(px, 0.88, pz) * C.Angles(0, idx, 0), function()
			local stange = pipe(px, 6.5, pz, 11.2, 0.28, "y", F.messing, "Metal", false)
			stange.Name = "Pferdestange_" .. idx
		end)
		-- -X der Skulptur ist die Schauseite und zeigt nach außen; kleine Neigung wie mitten im Sprung
		local lage = C.new(px, p[2], pz)
			* C.Angles(0, a + pi / 2, 0)
			* C.Angles(({ -0.05, 0.04, 0, 0.06 })[idx % 4 + 1], 0, 0)
		k.bauteil(p[1], lage, function(g)
			ersatzPferd(g, lage, idx - 1)
		end, GROSS, "Pferd_" .. idx)
		local m = k.MASSE.Maskenlage[p[1]]
		k.bauteil(
			p[3],
			lage
				* C.new(m[1] * (GROSS - 1), m[2] * (GROSS - 1), m[3] * (GROSS - 1))
				* C.new(table.unpack(m))
				* C.Angles(0, 0, p[4]),
			ersatzMaske,
			GROSS * k.MASSE.Maskengroesse * ({ 1, 1.04, 0.97 })[idx % 3 + 1]
		)
	end

	-- Zwei Schwanengondeln auf der inneren Bahn
	for i, a in { pi * 0.37, pi * 1.37 } do
		local lage = C.new(sin(a) * 5.9, 0.88, cos(a) * 5.9) * C.Angles(0, a + pi / 2 + (i - 1.5) * 0.08, 0)
		k.bauteil("Schwanengondel", lage, function()
			part("Gondelsitz", 0, 0, 0, 2, 0.3, 1.2, DACH_ROT, "Fabric", true).CFrame = lage * C.new(0, 0.95, -0.5)
			part("Gondellehne", 0, 0, 0, 2, 1.6, 0.3, DACH_ROT, "Fabric", true).CFrame = lage * C.new(0, 1.7, -1.1)
			for _, s in { -1, 1 } do
				part("Gondelwange", 0, 0, 0, 0.25, 1.5, 3.2, DACH_CREME, "Wood", true).CFrame = lage * C.new(s, 1, 0)
			end
		end)
		-- unsichtbares Hindernis, damit man nicht durch die Gondel läuft
		local block = part("Gondelkoerper", 0, 0, 0, 2, 2, 2.6, HOLZ_DUNKEL, "Wood")
		block.CFrame = lage * C.new(0, 1, 0)
		block.Transparency = 1
		block.CastShadow = false
	end

	-- ----------------------------------------------------------------
	-- Dach: acht Felder mit Stoff, Sparren und Kurbelwellen, dazu 16 Giebelschilder
	-- ----------------------------------------------------------------
	local rDach = 14.6
	local SEGS = 16
	local breiteSeg = 2 * rDach * math.tan(pi / SEGS)
	local dachHoch = 16.48 - 12.52
	local steigungLen = math.sqrt(rDach ^ 2 + dachHoch ^ 2)
	local dachNeigung = math.atan2(dachHoch, rDach)
	local halbBreite = breiteSeg / 2 + 0.04

	local function ersatzDach(i)
		local a = i * (2 * pi / SEGS)
		local rot = i % 2 == 0
		local cDach = rot and DACH_ROT or DACH_CREME

		-- Zwei gespiegelte flache WedgeParts bilden ein exaktes Tortenstück von der Spitze (-Z, oben) bis zur Traufe (+Z, unten)
		local rm = rDach / 2
		local ym = (12.52 + 16.48) / 2
		local mitteCF = C.new(sin(a) * rm, ym, cos(a) * rm) * C.Angles(0, a, 0) * C.Angles(dachNeigung, 0, 0)
		for _, seite in { -1, 1 } do
			local keil = wedge("Dachbahn", 0, 0, 0, 0.16, halbBreite, steigungLen, cDach, "Fabric", true)
			keil.CFrame = mitteCF * C.new(seite * (halbBreite / 2), 0, 0) * C.Angles(0, 0, -seite * (pi / 2))
		end

		-- Goldene Dachrippe von der Traufe bis zur Krone
		local rA = a + pi / SEGS
		w.strecke(
			"Dachrippe",
			sin(rA) * rDach,
			12.58,
			cos(rA) * rDach,
			sin(rA) * 1.1,
			16.52,
			cos(rA) * 1.1,
			0.16,
			GOLD_ALT,
			"CorrodedMetal",
			true
		)
	end

	for i = 0, 7 do
		k.bauteil((i == 1 or i == 4 or i == 6) and "DachRiss" or "DachGanz", achtel(12.52, i), function()
			ersatzDach(2 * i)
			ersatzDach(2 * i + 1)
			if i == 0 then
				pipe(0, 12.18, 0, 0.22, 28.8, "y", HOLZ_DUNKEL, "Wood", true).Name = "DeckeUnten"
			end
		end)
	end
	k.bauteil("Dachkrone", C.new(0, 16.3, 0) * C.Angles(0.06, 0.7, -0.05), function()
		pipe(0, 17.0, 0, 1.4, 0.52, "y", GOLD_ALT, "CorrodedMetal", true).Name = "Spitze"
		w.ei("Knauf", 0, 17.4, 0, 0.85, 0.85, 0.85, GOLD_ALT, "Metal")
	end, 0.8)

	local GIEBEL = { "GiebelRot", "GiebelSpiegel", "GiebelCreme", "GiebelSpiegel" }
	for i = 0, SEGS - 1 do
		local a = i * (2 * pi / SEGS)
		local rot = i % 2 == 0
		k.bauteil(GIEBEL[(i * 3 + i // 4) % 4 + 1], achtel(12, i, SEGS), function()
			-- Außenkranz / Blende (Fascia) sauber ausgerichtet mit Goldleisten
			local fCF = C.new(sin(a) * rDach, 11.95, cos(a) * rDach) * C.Angles(0, a, 0)
			local blende =
				part("Blende", 0, 0, 0, breiteSeg + 0.08, 1.12, 0.28, rot and DACH_CREME or DACH_ROT, "Wood", true)
			blende.CFrame = fCF
			local leisteO = part("Goldleiste", 0, 0, 0, breiteSeg + 0.16, 0.16, 0.42, GOLD_ALT, "CorrodedMetal", true)
			leisteO.CFrame = fCF * C.new(0, 0.56, 0.04)
			local leisteU = part("Goldleiste", 0, 0, 0, breiteSeg + 0.16, 0.16, 0.42, GOLD_ALT, "CorrodedMetal", true)
			leisteU.CFrame = fCF * C.new(0, -0.56, 0.04)
		end)
		if i % 8 ~= 0 then
			k.bauteil(
				(i * 5) % 7 < 4 and "LampenketteA" or "LampenketteB",
				achtel(11.3, i, SEGS) * C.new(0, 0, 14.92) * C.Angles(0, 0, 0),
				function()
					w.ei("Birne", sin(a) * 14.9, 11.2, cos(a) * 14.9, 0.32, 0.38, 0.32, rgb(140, 122, 92), "Glass")
				end
			)
		end
	end

	-- Schriftzug: vorn Deutsch, hinten Französisch. Attribut Sprache, damit das Spiel später nur eine zeigt.
	for i, t in { { "SchriftDeutsch", "KARUSSELL", "de" }, { "SchriftFranz", "CARROUSEL", "fr" } } do
		local lage = achtel(12.15, i - 1, 2) * C.new(0, 0, 15.45)
		local g = k.bauteil(t[1], lage, function()
			local schild = part("KarussellSchild", 0, 0, 0, 9.4, 1.9, 0.2, HOLZ_DUNKEL, "Wood", true)
			schild.CFrame = lage * C.new(0, 0.2, 0)
			k.sign(schild, t[2], "Back", false, GOLD_ALT)
		end)
		g:SetAttribute("Sprache", t[3])
	end

	-- ----------------------------------------------------------------
	-- Wenige warme Glühbirnen brennen noch. Nur eine davon wirft Schatten.
	-- ----------------------------------------------------------------
	local function gluehbirne(name, lage, kabel, weite, hell, schatten, farbe)
		local p = lage.Position
		local b = w.ei(name, p.X, p.Y, p.Z, 0.22, 0.28, 0.22, farbe or F.gluehWarm, "Neon")
		b.CastShadow = false
		if kabel then
			local s = pipe(p.X, p.Y + 0.14 + kabel / 2, p.Z, kabel, 0.05, "y", F.dunkel, "SmoothPlastic", true)
			s.CastShadow = false
			pipe(p.X, p.Y + 0.2, p.Z, 0.16, 0.16, "y", F.dunkel, "Metal", true).CastShadow = false
		end
		if weite then
			k.light(b, farbe or F.gluehWarm, weite, hell, schatten)
		end
	end
	gluehbirne("Zentrallampe", achtel(10.9, 0.5) * C.new(0, 0, 5.6), 0.9, 34, 1.5, true)
	gluehbirne("Suedlampe", achtel(10.72, 15, SEGS) * C.new(0.5, 0, 14.92), nil, 26, 0.85, false)
	gluehbirne("Westlampe", achtel(10.72, 11, SEGS) * C.new(-0.5, 0, 14.92), nil, 20, 0.5, false)
	gluehbirne("Nordlampe", achtel(10.9, 4.4) * C.new(0, 0, 6.2), 0.9, 22, 0.55, false)
	-- glimmen nur noch, ohne eigenes Licht
	gluehbirne("Glimmbirne", achtel(10.78, 2, SEGS) * C.new(1.4, 0, 14.92), nil)
	gluehbirne("Glimmbirne", achtel(10.78, 14, SEGS) * C.new(-1.4, 0, 14.92), nil)

	k.setzeRaum(alt)
	return scheibe
end
