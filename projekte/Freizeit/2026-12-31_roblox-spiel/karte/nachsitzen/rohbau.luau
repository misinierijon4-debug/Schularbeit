-- Rohbau der gesamten Schule „Roans Nachsitzen“ (beide Stockwerke, Treppen, Türen, alle Marken).
-- Fertig gestaltete Räume werden als eigene Module eingebunden.
local r = require("@lune/roblox")
local V, C, E = r.Vector3.new, r.CFrame, r.Enum
local rgb = r.Color3.fromRGB
local pi = math.pi

return function(S, fertig)
	local b, w = S.b, S.w
	local part, pipe, kasten, wand = b.part, b.pipe, w.kasten, w.wand
	local EG, OG = 0, 18
	local EG_H, OG_H, TH_H = 14, 13, 26

	-- Wandstile pro Bereich
	local FLUR_U = S.wandStil(S.SOCKEL_GRUEN, S.PUTZ, S.HOLZ_DUNKEL, EG, EG_H, 4.4)
	local FLUR_O = S.wandStil(S.SOCKEL_BLAU, S.PUTZ_KALT, S.HOLZ_DUNKEL, OG, OG + OG_H, 4.2)
	local KLASSE = S.wandStil(S.SOCKEL_GRUEN, S.PUTZ, S.HOLZ_HELL, EG, EG_H, 4.0)
	local LEHRER = S.wandStil(S.SOCKEL_BRAUN, S.PUTZ, S.HOLZ_DUNKEL, EG, EG_H, 4.2)
	local CHEMIE = S.wandStil(rgb(132, 140, 134), S.PUTZ_KALT, S.STAHL, EG, EG_H, 5.2)
	local FOYER = S.wandStil(S.SOCKEL_BRAUN, S.PUTZ, S.HOLZ_DUNKEL, EG, EG_H, 4.6)
	local HALLE = S.wandStil(rgb(104, 78, 52), rgb(124, 118, 104), S.HOLZ_DUNKEL, EG, TH_H, 6.0)
	local TREPPE = S.wandStil(S.SOCKEL_GRUEN, S.PUTZ, S.HOLZ_DUNKEL, EG, OG + OG_H, 4.4)
	local MUSIK = S.wandStil(S.SOCKEL_BRAUN, rgb(134, 124, 106), S.HOLZ_DUNKEL, OG, OG + OG_H, 4.2)
	local KUNST = S.wandStil(rgb(86, 74, 68), S.PUTZ, S.HOLZ_HELL, OG, OG + OG_H, 4.0)
	local BIB = S.wandStil(S.HOLZ_DUNKEL, rgb(118, 108, 92), S.HOLZ_DUNKEL, OG, OG + OG_H, 5.0)
	local DIREKTOR = S.wandStil(S.HOLZ_DUNKEL, rgb(92, 74, 60), S.MESSING, OG, OG + OG_H, 4.5)
	local HOF_AUSSEN = S.wandStil(S.BACKSTEIN, S.BACKSTEIN, nil, EG, OG + OG_H, 3.0)

	------------------------------------------------------------------ 1. Innenhof (offen bis zum Himmel)
	S.raum("Innenhof")
	S.boden(-20.5, 20.5, -20.5, 20.5, EG, rgb(64, 66, 58), "Cobblestone")
	S.raumfeld(-19.5, 19.5, EG, OG + OG_H, -19.5, 19.5, false)
	-- Hofwände getrennt für EG (Y 0..18) und OG (Y 18..32), damit übereinanderliegende Öffnungen sauber gebaut werden
	wand("z", -20, -20.5, 20.5, EG, OG, {
		{ m = -11, b = 8, u = 3.5, h = 7.5, roh = true },
		{ m = 0, b = 8, u = 3.5, h = 7.5, roh = true },
		{ m = 11, b = 8, u = 3.5, h = 7.5, roh = true },
	}, FLUR_U, HOF_AUSSEN)
	wand("z", -20, -20.5, 20.5, OG, 32, {
		{ m = -11, b = 8, u = OG + 3.5, h = 7.5, roh = true },
		{ m = 0, b = 8, u = OG + 3.5, h = 7.5, roh = true },
		{ m = 11, b = 8, u = OG + 3.5, h = 7.5, roh = true },
	}, FLUR_O, HOF_AUSSEN)
	wand("z", 20, -20.5, 20.5, EG, OG, {
		{ m = -11, b = 8, u = 3.5, h = 7.5, roh = true },
		{ m = 0, b = 8, u = 3.5, h = 7.5, roh = true },
		{ m = 11, b = 8, u = 3.5, h = 7.5, roh = true },
	}, HOF_AUSSEN, FLUR_U)
	wand("z", 20, -20.5, 20.5, OG, 32, {
		{ m = -11, b = 8, u = OG + 3.5, h = 7.5, roh = true },
		{ m = 0, b = 8, u = OG + 3.5, h = 7.5, roh = true },
		{ m = 11, b = 8, u = OG + 3.5, h = 7.5, roh = true },
	}, HOF_AUSSEN, FLUR_O)
	wand("x", -20, -19.5, 19.5, EG, OG, {
		{ m = -12, b = 7, u = 3.5, h = 7.5, roh = true },
		{ m = 0, b = 8, u = EG, h = 10 },
		{ m = 12, b = 7, u = 3.5, h = 7.5, roh = true },
	}, FLUR_U, HOF_AUSSEN)
	wand("x", -20, -19.5, 19.5, OG, 32, {
		{ m = -11, b = 8, u = OG + 3.5, h = 7.5, roh = true },
		{ m = 0, b = 8, u = OG + 3.5, h = 7.5, roh = true },
		{ m = 11, b = 8, u = OG + 3.5, h = 7.5, roh = true },
	}, FLUR_O, HOF_AUSSEN)
	wand("x", 20, -19.5, 19.5, EG, OG, {
		{ m = -12, b = 7, u = 3.5, h = 7.5, roh = true },
		{ m = 0, b = 8, u = EG, h = 10 },
		{ m = 12, b = 7, u = 3.5, h = 7.5, roh = true },
	}, HOF_AUSSEN, FLUR_U)
	wand("x", 20, -19.5, 19.5, OG, 32, {
		{ m = -11, b = 8, u = OG + 3.5, h = 7.5, roh = true },
		{ m = 0, b = 8, u = OG + 3.5, h = 7.5, roh = true },
		{ m = 11, b = 8, u = OG + 3.5, h = 7.5, roh = true },
	}, HOF_AUSSEN, FLUR_O)
	-- Fensterscheiben und Rahmen rund um den Hof (dicht!)
	for _, x in { -20, 20 } do
		for _, m in { -11, 0, 11 } do
			S.fenster("z", x, m, 3.5, 8, 7.5)
			S.fenster("z", x, m, OG + 3.5, 8, 7.5)
		end
	end
	for _, z in { -20, 20 } do
		for _, m in { -12, 12 } do
			S.fenster("x", z, m, 3.5, 7, 7.5)
		end
		for _, m in { -11, 0, 11 } do
			S.fenster("x", z, m, OG + 3.5, 8, 7.5)
		end
	end
	S.tuer("x", -20, 0, EG, 8, 10, 1)
	S.tuer("x", 20, 0, EG, 8, 10, -1)
	S.tuerschild("x", -20, 0, 11.1, "FLUR", "HOF")
	S.tuerschild("x", 20, 0, 11.1, "HOF", "FLUR")
	-- Rohbau-Platzhalter: Toter Baum im Hof + Bänke
	local stamm = pipe(0, 5.5, 0, 11, 3.2, "y", rgb(56, 44, 34))
	stamm.Material = E.Material.Wood
	stamm.CanCollide = true
	for i = 0, 3 do
		local a = i * pi / 2 + 0.4
		w.strecke("Ast", 0, 8.5, 0, math.cos(a) * 6, 13, math.sin(a) * 6, 0.7, rgb(56, 44, 34), "Wood", true)
	end
	S.flurbank(-12, EG, -12, pi / 4, 6)
	S.flurbank(12, EG, -12, -pi / 4, 6)
	S.flurbank(-12, EG, 12, -pi / 4, 6)
	S.flurbank(12, EG, 12, pi / 4, 6)
	-- Schwaches Hoflicht (1 Schattenlicht für Mondlicht-Stimmung)
	local mond = part("Hoflicht", 0, 26, 0, 0.4, 0.4, 0.4, S.DUNKEL, "SmoothPlastic", true)
	mond.Transparency = 1
	local ml = b.neu("PointLight", "Licht", mond)
	ml.Color, ml.Range, ml.Brightness, ml.Shadows, ml.Enabled = rgb(146, 174, 214), 48, 0.55, true, true
	S.marke("Heftplatz", 12, EG + 2.0, -12)
	S.marke("Zettelplatz", -12, EG + 2.0, 12)
	S.monsterwege({ { 0, -11 }, { 11, 0 }, { -11, 0 }, { 0, 11 } }, EG)

	------------------------------------------------------------------ 2. Flur unten (Ring um den Hof, 14 breit)
	local flurUnten = S.raum("Flur unten")
	-- 4 Boden- und Zwischendecken-Streifen (Y 14..18 schließt sauber ans OG an)
	S.boden(-34.5, -19.5, -34.5, 34.5, EG, S.FLIESE_FLUR, "Concrete")
	S.boden(19.5, 34.5, -34.5, 34.5, EG, S.FLIESE_FLUR, "Concrete")
	S.boden(-20.5, 20.5, -34.5, -19.5, EG, S.FLIESE_FLUR, "Concrete")
	S.boden(-20.5, 20.5, 19.5, 34.5, EG, S.FLIESE_FLUR, "Concrete")
	S.zwischendecke(-34.5, -19.5, -34.5, 34.5, EG_H, OG, S.DECKE, "Concrete")
	S.zwischendecke(19.5, 34.5, -34.5, 34.5, EG_H, OG, S.DECKE, "Concrete")
	S.zwischendecke(-20.5, 20.5, -34.5, -19.5, EG_H, OG, S.DECKE, "Concrete")
	S.zwischendecke(-20.5, 20.5, 19.5, 34.5, EG_H, OG, S.DECKE, "Concrete")
	-- 4 Raumfelder mit Flur = true (ohne Innenhof)
	S.raumfeld(-33.5, -20.5, EG, EG_H, -33.5, 33.5, true)
	S.raumfeld(20.5, 33.5, EG, EG_H, -33.5, 33.5, true)
	S.raumfeld(-20.5, 20.5, EG, EG_H, -33.5, -20.5, true)
	S.raumfeld(-20.5, 20.5, EG, EG_H, 20.5, 33.5, true)
	S.lautsprecher(-20.8, 11.8, 22, "O")
	-- Sitzplätze alle ~22 Studs rund um den Flur-Ring (8 Stück)
	S.flurbank(-21.8, EG, 16, pi / 2, 6.2)
	S.flurbank(-21.8, EG, -16, pi / 2, 6.2)
	S.flurbank(21.8, EG, 16, -pi / 2, 6.2)
	S.flurbank(21.8, EG, -16, -pi / 2, 6.2)
	S.flurbank(-14, EG, -21.8, 0, 6.2)
	S.flurbank(14, EG, -21.8, 0, 6.2)
	S.flurbank(-14, EG, 21.8, pi, 6.2)
	S.flurbank(14, EG, 21.8, pi, 6.2)
	-- 2 Versteck-Spinde im Flur unten (zwischen den Klassentüren, LookVector in den Flur)
	S.versteck(-31.8, EG, -17, -pi / 2, S.SPIND_BLAU, "FlurSpindWest")
	S.versteck(31.8, EG, 17, pi / 2, S.SPIND_BLAU, "FlurSpindOst")
	-- Sperre im Ostflur nördlich vom Lehrerzimmer (erst im Finale sichtbar/fest)
	local sperre = part("Sperre", 27, EG + 3, -2, 11, 6, 3, S.SPIND_GRAU, "Metal", true)
	sperre.Transparency = 1
	sperre.CastShadow = false
	sperre:AddTag("Sperre")
	sperre:SetAttribute("Raum", "Flur unten")
	sperre:SetAttribute("ImFinale", true)
	-- Rückwärts laufende Fluruhr (eigenes Model mit Dreht + Drehpunkt) – wird im Muster-Flur verfeinert
	if not fertig or not fertig.flur_unten then
		-- Rohbau-Uhr im Westflur
		local alt = b.raum()
		local uhr = b.neu("Model", "Uhrzeiger", alt)
		uhr:SetAttribute("Dreht", true)
		b.raum(uhr)
		local nabe = pipe(-20.7, 10.5, 0, 0.25, 0.28, "x", S.MESSING)
		uhr.PrimaryPart = nabe
		part("Stundenzeiger", -20.85, 11.1, 0, 0.08, 1.1, 0.12, S.DUNKEL, "Metal", true)
		part("Minutenzeiger", -20.88, 10.5, 0.65, 0.08, 0.1, 1.4, S.DUNKEL, "Metal", true)
		b.raum(alt)
		S.leuchte(-27, 13.2, 14, EG_H, true, true)
		S.leuchte(-27, 13.2, -14, EG_H, true, false)
		S.leuchte(27, 13.2, 14, EG_H, true, false)
		S.leuchte(27, 13.2, -14, EG_H, true, false)
		S.leuchte(0, 13.2, 27, EG_H, true, false)
		S.leuchte(0, 13.2, -27, EG_H, true, false)
	end
	S.monsterwege({
		{ -27, 27 },
		{ -27, 7 },
		{ -27, -7 },
		{ -27, -27 },
		{ 0, -27 },
		{ 27, -27 },
		{ 27, 7 },
		{ 27, 27 },
		{ 0, 27 },
	}, EG)
	-- Fluchtpfeile im Flur unten: Ostflur Süd → Südflur → Westflur → Nordflur zur Turnhalle
	local FLUR_PFEILE = {
		{ 29, 27, 27, 27 },
		{ 22, 27, 14, 27 },
		{ 14, 27, 6, 27 },
		{ 6, 27, -2, 27 },
		{ -2, 27, -10, 27 },
		{ -10, 27, -18, 27 },
		{ -18, 27, -27, 27 },
		{ -27, 27, -27, 19 },
		{ -27, 19, -27, 11 },
		{ -27, 11, -27, 3 },
		{ -27, 3, -27, -5 },
		{ -27, -5, -27, -13 },
		{ -27, -13, -27, -21 },
		{ -27, -21, -27, -28 },
		{ -25, -28, -22, -34 },
	}
	for _, p in FLUR_PFEILE do
		S.marke("Fluchtpfeil", p[1], EG + 1.2, p[2], { p[3], p[4] })
	end

	------------------------------------------------------------------ 3. Klassenzimmer 1a (Startraum, X -62..-34, Z 0..34)
	local klasse1a = S.raum("Klassenzimmer 1a")
	S.boden(-62.5, -33.5, -0.5, 34.5, EG, S.HOLZ_PULT, "WoodPlanks")
	S.zwischendecke(-62.5, -33.5, -0.5, 34.5, EG_H, OG, S.DECKE, "Concrete")
	S.raumfeld(-61.5, -34.5, EG, EG_H, 0.5, 33.5, false)
	-- Wände (Y 0..18 damit Zwischendecke nach außen dicht bleibt)
	wand("z", -34, -0.5, 34.5, EG, OG, { { m = 7, b = 8, h = 10 }, { m = 27, b = 8, h = 10 } }, KLASSE, FLUR_U)
	wand("x", 0, -62.5, -33.5, EG, OG, nil, KLASSE, KLASSE)
	wand("x", 34, -62.5, -33.5, EG, OG, nil, KLASSE, {})
	wand("z", -62, -0.5, 34.5, EG, OG, {
		{ m = 8, b = 8, u = 3.5, h = 7.5, roh = true },
		{ m = 18, b = 8, u = 3.5, h = 7.5, roh = true },
		{ m = 28, b = 8, u = 3.5, h = 7.5, roh = true },
	}, {}, KLASSE)
	for _, m in { 8, 18, 28 } do
		S.fenster("z", -62, m, 3.5, 8, 7.5)
	end
	S.tuer("z", -34, 7, EG, 8, 10, -1)
	S.tuer("z", -34, 27, EG, 8, 10, -1)
	S.tuerschild("z", -34, 7, 11.1, "FLUR", "1a")
	S.tuerschild("z", -34, 27, 11.1, "FLUR", "1a")
	-- Pflichtmarken Klassenzimmer 1a (4 SpielerStart, 4 Lampenplatz, 1 Tafel, 1 Lautsprecher, 1 Versteck, 1 Heftplatz, 1 Zettelplatz, 8 Sitz, 3 MonsterWeg)
	for i = 1, 4 do
		local sx = -53.5 + (i - 1) * 4.0
		S.marke("SpielerStart", sx, EG + 3, 27.5)
		local sp = b.neu("SpawnLocation", "Startpunkt", klasse1a)
		sp.Size = V(3.6, 0.2, 3.6)
		sp.CFrame = C.new(sx, EG + 0.1, 27.5)
		sp.Transparency = 1
		sp.Anchored = true
		sp.CanCollide = false
		sp.CanTouch = false
		sp.CanQuery = false
		sp.Neutral = true
		sp.Duration = 0
	end
	if not fertig or not fertig.klasse1a then
		S.tafel(-48, 6.2, 0.72, 16, 5.2, "N", "Nachsitzen bis 6 Uhr.")
		S.lautsprecher(-34.9, 11.8, 17, "O")
		S.versteck(-59.5, EG, 31.8, 0, S.HOLZ_DUNKEL, "Klassenschrank1a")
		for i = 1, 4 do
			local sx = -54 + (i - 1) * 5.2
			S.stuhl(sx, EG, 13.5, 0)
			S.stuhl(sx, EG, 24.5, 0)
			S.marke("Lampenplatz", sx, EG + 3.0, 11.5)
		end
		S.marke("Heftplatz", -48, EG + 3.3, 6.0)
		S.marke("Zettelplatz", -59.5, EG + 2.5, 18)
		S.leuchte(-48, 13.2, 10, EG_H, true, true)
		S.leuchte(-48, 13.2, 24, EG_H, true, false)
	end
	S.monsterwege({ { -40, 7 }, { -48, 17 }, { -40, 27 } }, EG)

	------------------------------------------------------------------ 4. Klassenzimmer 1b (X -62..-34, Z -34..0)
	S.raum("Klassenzimmer 1b")
	S.boden(-62.5, -33.5, -34.5, 0.5, EG, S.HOLZ_PULT, "WoodPlanks")
	S.zwischendecke(-62.5, -33.5, -34.5, 0.5, EG_H, OG, S.DECKE, "Concrete")
	S.raumfeld(-61.5, -34.5, EG, EG_H, -33.5, -0.5, false)
	wand("z", -34, -34.5, 0.5, EG, OG, { { m = -27, b = 8, h = 10 }, { m = -7, b = 8, h = 10 } }, KLASSE, FLUR_U)
	wand("x", -34, -62.5, -33.5, EG, OG, nil, {}, KLASSE)
	wand("z", -62, -34.5, 0.5, EG, OG, {
		{ m = -26, b = 8, u = 3.5, h = 7.5, roh = true },
		{ m = -16, b = 8, u = 3.5, h = 7.5, roh = true },
		{ m = -6, b = 8, u = 3.5, h = 7.5, roh = true },
	}, {}, KLASSE)
	for _, m in { -26, -16, -6 } do
		S.fenster("z", -62, m, 3.5, 8, 7.5)
	end
	S.tuer("z", -34, -27, EG, 8, 10, -1)
	S.tuer("z", -34, -7, EG, 8, 10, -1)
	S.tuerschild("z", -34, -27, 11.1, "FLUR", "1b")
	S.tuerschild("z", -34, -7, 11.1, "FLUR", "1b")
	S.tafel(-48, 6.2, -33.28, 15, 5, "N", "NICHT UMDREHEN.")
	S.lautsprecher(-34.9, 11.8, -17, "O")
	S.versteck(-59.5, EG, -2.4, 0, S.HOLZ_DUNKEL, "Klassenschrank1b")
	for row = 0, 1 do
		for col = 0, 2 do
			local tx, tz = -55 + col * 6.5, -22 + row * 8
			part("Schultisch", tx, EG + 1.4, tz, 4.2, 2.8, 2.2, S.HOLZ_PULT, "Wood")
			S.stuhl(tx, EG, tz + 2.2, 0)
		end
	end
	S.leuchte(-48, 13.2, -17, EG_H, true, false)
	S.marke("Heftplatz", -55, EG + 3.0, -22)
	S.marke("Heftplatz", -42, EG + 3.0, -14)
	S.monsterwege({ { -40, -27 }, { -50, -28 }, { -40, -7 } }, EG)

	------------------------------------------------------------------ 5. Lehrerzimmer (X 34..62, Z 0..34)
	S.raum("Lehrerzimmer")
	S.boden(33.5, 62.5, -0.5, 34.5, EG, rgb(76, 56, 40), "WoodPlanks")
	S.zwischendecke(33.5, 62.5, -0.5, 34.5, EG_H, OG, S.DECKE, "Concrete")
	S.raumfeld(34.5, 61.5, EG, EG_H, 0.5, 33.5, false)
	wand("z", 34, -0.5, 34.5, EG, OG, { { m = 7, b = 8, h = 10 }, { m = 27, b = 8, h = 10 } }, FLUR_U, LEHRER)
	wand("x", 0, 33.5, 62.5, EG, OG, nil, CHEMIE, LEHRER)
	wand("x", 34, 33.5, 62.5, EG, OG, nil, LEHRER, {})
	wand("z", 62, -0.5, 34.5, EG, OG, {
		{ m = 8, b = 8, u = 3.5, h = 7.5, roh = true },
		{ m = 18, b = 8, u = 3.5, h = 7.5, roh = true },
		{ m = 28, b = 8, u = 3.5, h = 7.5, roh = true },
	}, LEHRER, {})
	for _, m in { 8, 18, 28 } do
		S.fenster("z", 62, m, 3.5, 8, 7.5)
	end
	S.tuer("z", 34, 7, EG, 8, 10, 1)
	S.tuer("z", 34, 27, EG, 8, 10, 1)
	S.tuerschild("z", 34, 7, 11.1, "LEHRER", "FLUR")
	S.tuerschild("z", 34, 27, 11.1, "LEHRER", "FLUR")
	S.tafel(48, 6.2, 0.72, 13, 4.8, "N", "HAUSAUFGABEN\nHIER ABGEBEN")
	S.lautsprecher(34.9, 11.8, 17, "W")
	-- Roans Pult auf einem Berg aus Heften (Platzhalter) + Abgabe-Marke
	part("RoansPult", 52, EG + 1.6, 17, 6.4, 3.2, 4.2, S.HOLZ_DUNKEL, "Wood")
	S.marke("Abgabe", 52, EG + 3.6, 17)
	-- Tafel Schokolade aus Alans Fabrik in Roans Pult
	part("Schokolade", 50.5, EG + 3.3, 17.5, 1.1, 0.14, 0.65, rgb(64, 34, 18), "SmoothPlastic", true)
	S.versteck(59.5, EG, 31.8, 0, S.HOLZ_DUNKEL, "Lehrerschrank")
	S.stuhl(48, EG, 13, pi)
	S.stuhl(48, EG, 21, 0)
	S.stuhl(56, EG, 17, pi / 2)
	S.stuhl(42, EG, 17, -pi / 2)
	S.leuchte(48, 13.2, 17, EG_H, true, false)
	S.marke("Heftplatz", 55, EG + 2.6, 5)
	S.marke("Zettelplatz", 52, EG + 3.4, 15.8)
	S.monsterwege({ { 40, 7 }, { 45, 17 }, { 40, 27 } }, EG)
	-- Erste Fluchtpfeile aus dem Lehrerzimmer Richtung Südflur
	S.marke("Fluchtpfeil", 44, EG + 1.2, 27, { 34, 27 })
	S.marke("Fluchtpfeil", 36, EG + 1.2, 27, { 27, 27 })

	------------------------------------------------------------------ 6. Naturwissenschaften (X 34..62, Z -34..0)
	S.raum("Naturwissenschaften")
	S.boden(33.5, 62.5, -34.5, 0.5, EG, rgb(104, 108, 102), "Marble")
	S.zwischendecke(33.5, 62.5, -34.5, 0.5, EG_H, OG, S.DECKE, "Concrete")
	S.raumfeld(34.5, 61.5, EG, EG_H, -33.5, -0.5, false)
	wand("z", 34, -34.5, 0.5, EG, OG, { { m = -27, b = 8, h = 10 }, { m = -7, b = 8, h = 10 } }, FLUR_U, CHEMIE)
	wand("x", -34, 33.5, 62.5, EG, OG, nil, {}, CHEMIE)
	wand("z", 62, -34.5, 0.5, EG, OG, {
		{ m = -26, b = 8, u = 3.5, h = 7.5, roh = true },
		{ m = -16, b = 8, u = 3.5, h = 7.5, roh = true },
		{ m = -6, b = 8, u = 3.5, h = 7.5, roh = true },
	}, CHEMIE, {})
	for _, m in { -26, -16, -6 } do
		S.fenster("z", 62, m, 3.5, 8, 7.5)
	end
	S.tuer("z", 34, -27, EG, 8, 10, 1)
	S.tuer("z", 34, -7, EG, 8, 10, 1)
	S.tuerschild("z", 34, -27, 11.1, "CHEMIE", "FLUR")
	S.tuerschild("z", 34, -7, 11.1, "CHEMIE", "FLUR")
	S.tafel(48, 6.2, -33.28, 14, 4.8, "N", "VERSUCH 4\nNICHT ANFASSEN")
	S.lautsprecher(34.9, 11.8, -17, "W")
	S.versteck(59.5, EG, -2.4, 0, S.SPIND_GRAU, "Laborschrank")
	for _, tz in { -22, -12 } do
		part("Labortisch", 49, EG + 1.6, tz, 14, 3.2, 3.2, S.STAHL, "Metal")
		S.stuhl(45, EG, tz + 2.8, 0)
		S.stuhl(53, EG, tz + 2.8, 0)
	end
	S.leuchte(48, 13.2, -17, EG_H, true, false)
	S.marke("Heftplatz", 49, EG + 3.4, -22)
	S.marke("Heftplatz", 54, EG + 3.4, -12)
	S.monsterwege({ { 40, -27 }, { 40, -17 }, { 40, -7 } }, EG)

	------------------------------------------------------------------ 7. Foyer (X -20..20, Z 34..62)
	S.raum("Foyer")
	S.boden(-20.5, 20.5, 33.5, 62.5, EG, rgb(92, 86, 76), "Marble")
	S.zwischendecke(-20.5, 20.5, 33.5, 62.5, EG_H, OG, S.DECKE, "Concrete")
	S.raumfeld(-19.5, 19.5, EG, EG_H, 34.5, 61.5, false)
	wand("x", 34, -20.5, 20.5, EG, OG, { { m = -10, b = 8, h = 10 }, { m = 10, b = 8, h = 10 } }, FLUR_U, FOYER)
	wand("x", 62, -20.5, 20.5, EG, OG, { { m = 0, b = 12, h = 10 } }, FOYER, {})
	-- Vernagelter Haupteingang (zu, dicht!)
	local tor = kasten("Haupteingang", -6, 6, EG, 10, 61.6, 62.4, S.HOLZ_DUNKEL, "WoodPlanks")
	b.sign(tor, "HAUPTEINGANG  •  ZU", "Front", false)
	for i = 0, 3 do
		local brett = part("Brett", 0, 2.2 + i * 2.1, 61.3, 13.2, 0.9, 0.35, S.HOLZ_HELL, "WoodPlanks", true)
		brett.CFrame *= C.Angles(0, 0, (i % 2 == 0 and 0.08 or -0.06))
	end
	S.tuer("x", 34, -10, EG, 8, 10, 1)
	S.tuer("x", 34, 10, EG, 8, 10, 1)
	S.tuerschild("x", 34, -10, 11.1, "FLUR", "FOYER")
	S.tuerschild("x", 34, 10, 11.1, "FLUR", "FOYER")
	S.lautsprecher(0, 11.8, 34.9, "N")
	-- Vitrine (Platzhalter) in der Mitte des Foyers
	part("Vitrine", 0, EG + 3.5, 49, 8, 7, 3.2, S.HOLZ_DUNKEL, "Wood")
	S.flurbank(-12, EG, 58.5, pi, 6)
	S.flurbank(12, EG, 58.5, pi, 6)
	S.stuhl(-15, EG, 49, -pi / 2)
	S.stuhl(15, EG, 49, pi / 2)
	S.leuchte(0, 13.2, 46, EG_H, true, true)
	S.marke("Heftplatz", -12, EG + 2.0, 58.5)
	S.marke("Zettelplatz", 0, EG + 3.5, 47.0)
	S.monsterwege({ { -10, 41 }, { 10, 41 }, { 0, 55 } }, EG)

	------------------------------------------------------------------ 8. Turnhalle (X -34..34, Z -90..-34, 26 hoch)
	S.raum("Turnhalle")
	S.boden(-34.5, 34.5, -90.5, -33.5, EG, rgb(124, 96, 62), "WoodPlanks")
	S.decke(-34.5, 34.5, -90.5, -33.5, TH_H, rgb(76, 78, 74), "Concrete")
	S.raumfeld(-33.5, 33.5, EG, TH_H, -89.5, -34.5, false)
	wand("x", -34, -34.5, 34.5, EG, OG, { { m = -22, b = 10, h = 11 }, { m = 22, b = 10, h = 11 } }, HALLE, FLUR_U)
	-- Obere Südwand der Turnhalle (Y 18..26) grenzt an Flur oben; Wand Z=-34 Y 18..31 gehört Flur oben
	wand("z", -34, -90.5, -33.5, EG, TH_H + 1, nil, {}, HALLE)
	wand("z", 34, -90.5, -33.5, EG, TH_H + 1, nil, HALLE, {})
	wand("x", -90, -34.5, 34.5, EG, TH_H + 1, { { m = 0, b = 10, h = 10 } }, {}, HALLE)
	S.tuer("x", -34, -22, EG, 10, 11, -1)
	S.tuer("x", -34, 22, EG, 10, 11, -1)
	S.tuerschild("x", -34, -22, 12.1, "HALLE", "FLUR")
	S.tuerschild("x", -34, 22, 12.1, "HALLE", "FLUR")
	-- Notausgang im Norden (Z = -90): zwei bewegliche Flügel mit Dreht + Drehpunkt + 2 Riegel
	for _, s in { -1, 1 } do
		local alt = b.raum()
		local fl = b.neu("Model", s == -1 and "NotausgangLinks" or "NotausgangRechts", alt)
		fl:SetAttribute("Dreht", true)
		b.raum(fl)
		local p = part("Drehpunkt", s * 5, EG + 5, -90, 0.25, 10, 0.25, S.STAHL, "Metal", true)
		p.Transparency = 1
		fl.PrimaryPart = p
		local blatt = part("Torblatt", s * 2.5, EG + 5, -90, 5, 10, 0.8, rgb(52, 74, 58), "Metal")
		if s == -1 then
			b.sign(blatt, "NOTAUSGANG", "Back", true)
		end
		b.raum(alt)
		local riegel = part("Riegel", s * 2.2, EG + 4.4, -89.3, 3.6, 0.5, 0.45, S.MESSING, "Metal", true)
		riegel:AddTag("Riegel")
		riegel:SetAttribute("Raum", "Turnhalle")
	end
	S.tafel(33.28, 12, -62, 12, 5, "O", "PUNKTE\n0  :  0")
	S.lautsprecher(-33.1, 18, -62, "W")
	S.versteck(31.2, EG, -86, pi / 2, S.SPIND_GRAU, "GeraeteraumSpind")
	-- Kletterseile (Platzhalter) und Bänke
	for i = -2, 2 do
		w.strecke("Seil", i * 8, 3, -62, i * 8, TH_H, -62, 0.24, rgb(124, 104, 72), "Fabric", true)
	end
	S.flurbank(-28, EG, -54, pi / 2, 8)
	S.flurbank(-28, EG, -72, pi / 2, 8)
	S.flurbank(28, EG, -54, -pi / 2, 8)
	S.flurbank(28, EG, -72, -pi / 2, 8)
	S.leuchte(-14, 24.5, -56, TH_H, true, false)
	S.leuchte(14, 24.5, -72, TH_H, true, true)
	S.marke("MonsterStart", 0, EG + 3, -76)
	S.marke("Heftplatz", -28, EG + 2.0, -72)
	S.marke("Heftplatz", 28, EG + 2.0, -54)
	S.monsterwege({ { -22, -44 }, { 22, -44 }, { 0, -62 }, { 0, -82 } }, EG)
	-- Fluchtpfeile in der Turnhalle bis zum Notausgang
	local HALLE_PFEILE = {
		{ -22, -40, -16, -48 },
		{ -16, -48, -10, -56 },
		{ -10, -56, -5, -64 },
		{ -5, -64, 0, -72 },
		{ 0, -72, 0, -80 },
		{ 0, -80, 0, -86 },
		{ 0, -86, 0, -89 },
	}
	for _, p in HALLE_PFEILE do
		S.marke("Fluchtpfeil", p[1], EG + 1.2, p[2], { p[3], p[4] })
	end

	------------------------------------------------------------------ 9 & 10. Treppenhaus West & Ost (zweiläufige Podesttreppe)
	-- Geometrie: Innenbreite 13 Studs, zwei Läufe je 6.25 breit, Steigung 9 / 13.5 = 33.69° (≤ 35°!)
	local function baueTreppenhaus(name, seite)
		-- seite = -1 für West (X -34..-20), +1 für Ost (X 20..34)
		local xAussen = seite == -1 and -34 or 34
		local xInnen = seite == -1 and -20 or 20
		local x1, x2 = math.min(xAussen, xInnen), math.max(xAussen, xInnen)
		local xMitte = (x1 + x2) / 2 -- -27 oder +27
		-- Lauf 1 (unten → Mitte, Y 0→9, Z 42→55.5) liegt an der Außenwand
		local lauf1X = xMitte + seite * 3.375 -- -30.375 (West) oder +30.375 (Ost), Breite 6.25
		-- Lauf 2 (Mitte → oben, Y 9→18, Z 55.5→42) liegt an der Foyer-/Direktoratswand
		local lauf2X = xMitte - seite * 3.375 -- -23.625 (West) oder +23.625 (Ost), Breite 6.25
		local schildText = seite == -1 and "TREPPE W" or "TREPPE O"

		S.raum(name)
		S.boden(x1 - 0.5, x2 + 0.5, 33.5, 62.5, EG, S.FLIESE_DUNKEL, "Concrete")
		S.decke(x1 - 0.5, x2 + 0.5, 33.5, 62.5, OG + OG_H, S.DECKE, "Concrete")
		S.raumfeld(x1 + 0.5, x2 - 0.5, EG, OG + OG_H, 34.5, 61.5, false)

		-- Wände über beide Stockwerke (Y 0..32)
		wand("z", xAussen, 33.5, 62.5, EG, 32, nil, seite == -1 and {} or TREPPE, seite == -1 and TREPPE or {})
		wand("x", 62, x1 - 0.5, x2 + 0.5, EG, 32, nil, TREPPE, {})
		wand("x", 34, x1 - 0.5, x2 + 0.5, EG, OG, { { m = xMitte, b = 8, u = EG, h = 10 } }, FLUR_U, TREPPE)
		wand("x", 34, x1 - 0.5, x2 + 0.5, OG, 32, { { m = xMitte, b = 8, u = OG, h = 10 } }, FLUR_O, TREPPE)
		wand(
			"z",
			xInnen,
			33.5,
			62.5,
			EG,
			OG,
			{ { m = 38.25, b = 6.5, u = EG, h = 10 } },
			seite == -1 and TREPPE or FOYER,
			seite == -1 and FOYER or TREPPE
		)
		wand(
			"z",
			xInnen,
			33.5,
			62.5,
			OG,
			32,
			{ { m = 38.25, b = 6.5, u = OG, h = 10 } },
			seite == -1 and TREPPE or DIREKTOR,
			seite == -1 and DIREKTOR or TREPPE
		)

		S.tuerschild("x", 34, xMitte, 11.1, "FLUR", schildText)
		S.tuerschild("x", 34, xMitte, OG + 11.1, "FLUR", schildText)
		S.tuerschild(
			"z",
			xInnen,
			38.25,
			11.1,
			seite == -1 and schildText or "FOYER",
			seite == -1 and "FOYER" or schildText
		)
		S.tuerschild(
			"z",
			xInnen,
			38.25,
			OG + 11.1,
			seite == -1 and schildText or "DIREKTORAT",
			seite == -1 and "DIREKTORAT" or schildText
		)

		-- Zwischenpodest (Süden, Z 55.5..61.5, Y = 9)
		kasten("PodestMitte", x1 + 0.5, x2 - 0.5, 8.4, 9.0, 55.5, 61.5, S.FLIESE_FLUR, "Concrete")
		-- Oberes Podest (Norden, Z 34.5..42.0, Y = 18)
		kasten("PodestOben", x1 + 0.5, x2 - 0.5, 17.2, OG, 34.5, 42.0, S.FLIESE_FLUR, "Concrete")
		-- Lauf 1: Z 42.0 (Y=0) → Z 55.5 (Y=9), Breite 6.25
		w.keil("TreppeUnten", "z", 42.0, EG, 55.5, 9.0, lauf1X, 6.25, S.FLIESE_FLUR, "Concrete")
		w.stufen("z", 42.0, EG, 55.5, 9.0, lauf1X, 6.25, S.FLIESE_DUNKEL, "Concrete")
		-- Lauf 2: Z 55.5 (Y=9) → Z 42.0 (Y=18), Breite 6.25
		w.keil("TreppeOben", "z", 55.5, 9.0, 42.0, OG, lauf2X, 6.25, S.FLIESE_FLUR, "Concrete")
		w.stufen("z", 55.5, 9.0, 42.0, OG, lauf2X, 6.25, S.FLIESE_DUNKEL, "Concrete")

		-- Unterseite von Lauf 2 unten sauber abgetrennt (damit niemand darunter kriecht)
		local u1, u2 = math.min(xMitte, xInnen - seite * 0.5), math.max(xMitte, xInnen - seite * 0.5)
		kasten("Treppenwand", u1, u2, EG, 8.5, 42.0, 55.5, S.PUTZ, "Concrete")
		-- Mittelspindel-Geländer zwischen Lauf 1 und Lauf 2 (xMitte, 0.4 breit)
		w.gelaender(xMitte, EG, 42.0, xMitte, 9.0, 55.5)
		w.gelaender(xMitte, 9.0, 55.5, xMitte, OG, 42.0)
		-- Absturzsicherung oben am offenen Schacht über Lauf 1 (Z = 42.0, Y = 18)
		local g1 = seite == -1 and (x1 + 0.6) or xMitte
		local g2 = seite == -1 and xMitte or (x2 - 0.6)
		w.gelaender(g1, OG, 42.0, g2, OG, 42.0)

		S.lautsprecher(xMitte, OG + 11.2, 61.1, "S")
		-- Kleiner Sitz am Zwischenpodest (an der Südwand, lässt 4+ Studs zum Wenden frei)
		S.stuhl(xMitte, 9.0, 60.4, 0)
		S.leuchte(xMitte, 13.0, 48, 31, true, false)
		S.leuchte(xMitte, 29.8, 48, 31, true, false)
		S.monsterwege({
			{ xMitte, 38, EG },
			{ xMitte, 59, 9 },
			{ xMitte, 38, OG },
		}, EG)
	end
	baueTreppenhaus("Treppenhaus West", -1)
	baueTreppenhaus("Treppenhaus Ost", 1)

	------------------------------------------------------------------ 11. Flur oben (Ring um den Hof, Y = 18..31)
	S.raum("Flur oben")
	S.decke(-34.5, -19.5, -34.5, 34.5, OG + OG_H, S.DECKE, "Concrete")
	S.decke(19.5, 34.5, -34.5, 34.5, OG + OG_H, S.DECKE, "Concrete")
	S.decke(-20.5, 20.5, -34.5, -19.5, OG + OG_H, S.DECKE, "Concrete")
	S.decke(-20.5, 20.5, 19.5, 34.5, OG + OG_H, S.DECKE, "Concrete")
	-- Nordwand des oberen Flurs (Z = -34, Y 18..32) über der Turnhalle, mit hohen Fenstern in die Halle
	wand("x", -34, -34.5, 34.5, OG, 32, {
		{ m = -18, b = 10, u = OG + 3.5, h = 4.5, roh = true },
		{ m = 0, b = 10, u = OG + 3.5, h = 4.5, roh = true },
		{ m = 18, b = 10, u = OG + 3.5, h = 4.5, roh = true },
	}, HALLE, FLUR_O)
	for _, m in { -18, 0, 18 } do
		S.fenster("x", -34, m, OG + 3.5, 10, 4.5)
	end
	S.raumfeld(-33.5, -20.5, OG, OG + OG_H, -33.5, 33.5, true)
	S.raumfeld(20.5, 33.5, OG, OG + OG_H, -33.5, 33.5, true)
	S.raumfeld(-20.5, 20.5, OG, OG + OG_H, -33.5, -20.5, true)
	S.raumfeld(-20.5, 20.5, OG, OG + OG_H, 20.5, 33.5, true)
	S.lautsprecher(20.8, OG + 10.8, -22, "W")
	-- 8 Sitzbänke rund um den oberen Ring (Abstand ≤ 26 Studs)
	S.flurbank(-21.8, OG, 16, pi / 2, 6.2)
	S.flurbank(-21.8, OG, -16, pi / 2, 6.2)
	S.flurbank(21.8, OG, 16, -pi / 2, 6.2)
	S.flurbank(21.8, OG, -16, -pi / 2, 6.2)
	S.flurbank(-14, OG, -21.8, 0, 6.2)
	S.flurbank(14, OG, -21.8, 0, 6.2)
	S.flurbank(-14, OG, 21.8, pi, 6.2)
	S.flurbank(14, OG, 21.8, pi, 6.2)
	-- 2 Versteck-Spinde im Flur oben
	S.versteck(-22.2, OG, -29, pi / 2, S.SPIND_BLAU, "FlurSpindObenWest")
	S.versteck(22.2, OG, 29, -pi / 2, S.SPIND_BLAU, "FlurSpindObenOst")
	S.leuchte(-27, OG + 12.2, 14, OG + OG_H, true, true)
	S.leuchte(-27, OG + 12.2, -14, OG + OG_H, true, false)
	S.leuchte(27, OG + 12.2, 14, OG + OG_H, true, false)
	S.leuchte(27, OG + 12.2, -14, OG + OG_H, true, false)
	S.monsterwege({
		{ -27, 27 },
		{ -27, 0 },
		{ -27, -27 },
		{ 0, -27 },
		{ 27, -27 },
		{ 27, 0 },
		{ 27, 27 },
		{ 0, 27 },
	}, OG)

	------------------------------------------------------------------ 12. Musikraum (oben, X -62..-34, Z 0..34)
	S.raum("Musikraum")
	S.decke(-62.5, -33.5, -0.5, 34.5, OG + OG_H, S.DECKE, "Concrete")
	S.raumfeld(-61.5, -34.5, OG, OG + OG_H, 0.5, 33.5, false)
	wand(
		"z",
		-34,
		-0.5,
		34.5,
		OG,
		32,
		{ { m = 7, b = 8, u = OG, h = 10 }, { m = 27, b = 8, u = OG, h = 10 } },
		MUSIK,
		FLUR_O
	)
	wand("x", 0, -62.5, -33.5, OG, 32, nil, KUNST, MUSIK)
	wand("x", 34, -62.5, -33.5, OG, 32, nil, MUSIK, {})
	wand("z", -62, -0.5, 34.5, OG, 32, {
		{ m = 8, b = 8, u = OG + 3.5, h = 7.5, roh = true },
		{ m = 24, b = 8, u = OG + 3.5, h = 7.5, roh = true },
	}, {}, MUSIK)
	for _, m in { 8, 24 } do
		S.fenster("z", -62, m, OG + 3.5, 8, 7.5)
	end
	S.tuer("z", -34, 7, OG, 8, 10, -1)
	S.tuer("z", -34, 27, OG, 8, 10, -1)
	S.tuerschild("z", -34, 7, OG + 11.1, "FLUR", "MUSIK")
	S.tuerschild("z", -34, 27, OG + 11.1, "FLUR", "MUSIK")
	S.tafel(-48, OG + 6, 0.72, 13, 4.6, "N", "TONLEITER\nC  D  E  F  G  A  H")
	S.lautsprecher(-34.9, OG + 10.8, 17, "O")
	-- Klavier mit Versteck darunter (LookVector nach +X in den Raum)
	S.versteck(-57.5, OG, 17, -pi / 2, rgb(28, 24, 22), "KlavierVersteck")
	for i = 0, 3 do
		S.stuhl(-49 + i * 3.5, OG, 24, 0)
	end
	S.leuchte(-48, OG + 12.2, 17, OG + OG_H, true, false)
	S.marke("Heftplatz", -56, OG + 4.4, 17)
	S.marke("Heftplatz", -46, OG + 2.2, 10)
	S.monsterwege({ { -40, 7 }, { -46, 17 }, { -40, 27 } }, OG)

	------------------------------------------------------------------ 13. Kunstraum (oben, X -62..-34, Z -34..0)
	S.raum("Kunstraum")
	S.decke(-62.5, -33.5, -34.5, 0.5, OG + OG_H, S.DECKE, "Concrete")
	S.raumfeld(-61.5, -34.5, OG, OG + OG_H, -33.5, -0.5, false)
	wand(
		"z",
		-34,
		-34.5,
		0.5,
		OG,
		32,
		{ { m = -27, b = 8, u = OG, h = 10 }, { m = -7, b = 8, u = OG, h = 10 } },
		KUNST,
		FLUR_O
	)
	wand("x", -34, -62.5, -33.5, OG, 32, nil, {}, KUNST)
	wand("z", -62, -34.5, 0.5, OG, 32, {
		{ m = -24, b = 8, u = OG + 3.5, h = 7.5, roh = true },
		{ m = -10, b = 8, u = OG + 3.5, h = 7.5, roh = true },
	}, {}, KUNST)
	for _, m in { -24, -10 } do
		S.fenster("z", -62, m, OG + 3.5, 8, 7.5)
	end
	S.tuer("z", -34, -27, OG, 8, 10, -1)
	S.tuer("z", -34, -7, OG, 8, 10, -1)
	S.tuerschild("z", -34, -27, OG + 11.1, "FLUR", "KUNST")
	S.tuerschild("z", -34, -7, OG + 11.1, "FLUR", "KUNST")
	S.tafel(-48, OG + 6, -33.28, 13, 4.6, "N", "PORTRAIT\nHERR ROAN")
	S.lautsprecher(-34.9, OG + 10.8, -17, "O")
	S.versteck(-59.5, OG, -2.4, 0, S.HOLZ_DUNKEL, "Farbschrank")
	for i = 0, 3 do
		local x = -54 + i * 4.5
		part("Staffelei", x, OG + 2.8, -17, 1.8, 5.6, 1.4, S.HOLZ_HELL, "Wood")
		S.stuhl(x, OG, -11, 0)
	end
	S.leuchte(-48, OG + 12.2, -17, OG + OG_H, true, false)
	S.marke("Heftplatz", -54, OG + 2.5, -26)
	S.marke("Heftplatz", -44, OG + 2.5, -6)
	S.monsterwege({ { -40, -27 }, { -48, -24 }, { -40, -7 } }, OG)

	------------------------------------------------------------------ 14. Bibliothek (oben, X 34..62, Z -34..34)
	S.raum("Bibliothek")
	S.decke(33.5, 62.5, -34.5, 34.5, OG + OG_H, S.DECKE, "Concrete")
	S.raumfeld(34.5, 61.5, OG, OG + OG_H, -33.5, 33.5, false)
	wand(
		"z",
		34,
		-34.5,
		34.5,
		OG,
		32,
		{ { m = -24, b = 8, u = OG, h = 10 }, { m = 24, b = 8, u = OG, h = 10 } },
		FLUR_O,
		BIB
	)
	wand("x", -34, 33.5, 62.5, OG, 32, nil, {}, BIB)
	wand("x", 34, 33.5, 62.5, OG, 32, nil, BIB, {})
	wand("z", 62, -34.5, 34.5, OG, 32, {
		{ m = -20, b = 8, u = OG + 3.5, h = 7.5, roh = true },
		{ m = 0, b = 8, u = OG + 3.5, h = 7.5, roh = true },
		{ m = 20, b = 8, u = OG + 3.5, h = 7.5, roh = true },
	}, BIB, {})
	for _, m in { -20, 0, 20 } do
		S.fenster("z", 62, m, OG + 3.5, 8, 7.5)
	end
	S.tuer("z", 34, -24, OG, 8, 10, 1)
	S.tuer("z", 34, 24, OG, 8, 10, 1)
	S.tuerschild("z", 34, -24, OG + 11.1, "BIBLIOTHEK", "FLUR")
	S.tuerschild("z", 34, 24, OG + 11.1, "BIBLIOTHEK", "FLUR")
	S.lautsprecher(34.9, OG + 10.8, 0, "W")
	-- Regalgänge als kleines Labyrinth mit breiten Gängen (mind. 6 Studs für Roan)
	for _, v in { { 46, -14, 14 }, { 54, -26, -6 }, { 54, 6, 26 } } do
		kasten("Bücherregal", v[1] - 1.2, v[1] + 1.2, OG, OG + 9.5, v[2], v[3], S.HOLZ_DUNKEL, "Wood")
	end
	S.versteck(59.5, OG, 31.8, 0, S.HOLZ_DUNKEL, "Bibliotheksschrank")
	S.stuhl(40, OG, -8, -pi / 2)
	S.stuhl(40, OG, 8, -pi / 2)
	S.stuhl(58, OG, 0, pi / 2)
	S.stuhl(46, OG, 26, 0)
	S.leuchte(48, OG + 12.2, -16, OG + OG_H, true, false)
	S.leuchte(48, OG + 12.2, 16, OG + OG_H, true, false)
	S.marke("Heftplatz", 40, OG + 2.0, -8)
	S.marke("Heftplatz", 58, OG + 2.0, 0)
	S.marke("Zettelplatz", 40, OG + 2.0, 8)
	S.monsterwege({ { 40, -24 }, { 40, 0 }, { 50, 0 }, { 40, 24 } }, OG)

	------------------------------------------------------------------ 15. Direktorat (oben, X -20..20, Z 34..62)
	S.raum("Direktorat")
	S.decke(-20.5, 20.5, 33.5, 62.5, OG + OG_H, S.DECKE, "Concrete")
	S.raumfeld(-19.5, 19.5, OG, OG + OG_H, 34.5, 61.5, false)
	wand(
		"x",
		34,
		-20.5,
		20.5,
		OG,
		32,
		{ { m = -10, b = 8, u = OG, h = 10 }, { m = 10, b = 8, u = OG, h = 10 } },
		FLUR_O,
		DIREKTOR
	)
	wand("x", 62, -20.5, 20.5, OG, 32, {
		{ m = -10, b = 8, u = OG + 3.5, h = 7.5, roh = true },
		{ m = 10, b = 8, u = OG + 3.5, h = 7.5, roh = true },
	}, DIREKTOR, {})
	for _, m in { -10, 10 } do
		S.fenster("x", 62, m, OG + 3.5, 8, 7.5)
	end
	S.tuer("x", 34, -10, OG, 8, 10, 1)
	S.tuer("x", 34, 10, OG, 8, 10, 1)
	S.tuerschild("x", 34, -10, OG + 11.1, "FLUR", "DIREKTORAT")
	S.tuerschild("x", 34, 10, OG + 11.1, "FLUR", "DIREKTORAT")
	S.tafel(0, OG + 6, 34.72, 10, 4.4, "N", "DURCHSAGE\nBEREIT")
	S.lautsprecher(0, OG + 10.8, 34.9, "N")
	-- Sprecherpult mit Mikrofon (Platzhalter)
	part("Sprecherpult", 0, OG + 1.6, 51, 8, 3.2, 4, S.HOLZ_DUNKEL, "Wood")
	pipe(0, OG + 3.8, 50.6, 1.2, 0.25, "y", S.STAHL)
	S.stuhl(0, OG, 54.5, 0)
	S.stuhl(-12, OG, 56, pi / 4)
	S.stuhl(12, OG, 56, -pi / 4)
	S.stuhl(0, OG, 46, pi)
	S.leuchte(0, OG + 12.2, 48, OG + OG_H, true, true)
	S.marke("MonsterStart", 0, OG + 3, 42)
	S.marke("Heftplatz", 0, OG + 3.4, 51)
	S.marke("Heftplatz", -12, OG + 2.0, 56)
	S.marke("Zettelplatz", 12, OG + 2.0, 56)
	S.monsterwege({ { -10, 42 }, { 10, 42 }, { 0, 58 } }, OG)

	-- Fertig ausgebaute Räume einbinden
	if fertig and fertig.klasse1a then
		b.raum(klasse1a)
		fertig.klasse1a(S)
	end
	if fertig and fertig.flur_unten then
		b.raum(flurUnten)
		fertig.flur_unten(S)
	end
end
