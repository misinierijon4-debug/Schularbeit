-- Architektur-Gerüst der gesamten Schule „Roans Nachsitzen“ (Wände, Böden, Decken, Treppen, Türen, Wegpunkte).
-- Alle 15 Räume und die Kreidewelt werden vollständig über die Detail-Module eingerichtet.
local r = require("@lune/roblox")
local V, C = r.Vector3.new, r.CFrame
local rgb = r.Color3.fromRGB
local pi = math.pi

return function(S, module)
	local b, w = S.b, S.w
	local part, kasten, wand = b.part, w.kasten, w.wand
	local EG, OG = 0, 18
	local EG_H, OG_H, TH_H = 14, 13, 26

	local FLUR_U = S.wandStil(S.SOCKEL_GRUEN, S.PUTZ, S.HOLZ_DUNKEL, EG, EG_H, 4.4)
	local FLUR_O = S.wandStil(S.SOCKEL_BLAU, S.PUTZ_KALT, S.HOLZ_DUNKEL, OG, OG + OG_H, 4.2)
	local KLASSE = S.wandStil(S.SOCKEL_GRUEN, S.PUTZ, S.HOLZ_HELL, EG, EG_H, 4.0)
	local LEHRER = S.wandStil(S.SOCKEL_BRAUN, S.PUTZ, S.HOLZ_DUNKEL, EG, EG_H, 4.2)
	local CHEMIE = S.wandStil(rgb(84, 112, 100), rgb(122, 134, 124), S.STAHL, EG, EG_H, 5.2)
	local FOYER = S.wandStil(S.SOCKEL_BRAUN, S.PUTZ, S.HOLZ_DUNKEL, EG, EG_H, 4.6)
	local HALLE = S.wandStil(rgb(104, 78, 52), rgb(124, 118, 104), S.HOLZ_DUNKEL, EG, TH_H, 6.0)
	local TREPPE = S.wandStil(S.SOCKEL_GRUEN, S.PUTZ, S.HOLZ_DUNKEL, EG, OG + OG_H, 4.4)
	local MUSIK = S.wandStil(S.SOCKEL_BRAUN, rgb(134, 124, 106), S.HOLZ_DUNKEL, OG, OG + OG_H, 4.2)
	local KUNST = S.wandStil(rgb(58, 74, 92), rgb(154, 128, 86), S.HOLZ_HELL, OG, OG + OG_H, 4.0)
	local BIB = S.wandStil(S.HOLZ_DUNKEL, rgb(118, 108, 92), S.HOLZ_DUNKEL, OG, OG + OG_H, 5.0)
	local DIREKTOR = S.wandStil(S.HOLZ_DUNKEL, rgb(92, 74, 60), S.MESSING, OG, OG + OG_H, 4.5)
	local HOF_AUSSEN = S.wandStil(S.BACKSTEIN, S.BACKSTEIN, nil, EG, OG + OG_H, 3.0)

	------------------------------------------------------------------ 1. Innenhof
	S.raum("Innenhof")
	S.boden(-20.5, 20.5, -20.5, 20.5, EG, rgb(64, 66, 58), "Cobblestone")
	S.raumfeld(-19.5, 19.5, EG, OG + OG_H, -19.5, 19.5, false)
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
	S.tuerschild("x", -20, 0, 11.1, "HOF", "FLUR")
	S.tuerschild("x", 20, 0, 11.1, "FLUR", "HOF")
	module.eg.innenhof(S)
	S.monsterwege({ { 0, -11 }, { 11, 0 }, { -11, 0 }, { 0, 11 } }, EG)

	------------------------------------------------------------------ 2. Flur unten
	S.raum("Flur unten")
	S.boden(-34.5, -19.5, -34.5, 34.5, EG, S.FLIESE_FLUR, "Concrete")
	S.boden(19.5, 34.5, -34.5, 34.5, EG, S.FLIESE_FLUR, "Concrete")
	S.boden(-20.5, 20.5, -34.5, -19.5, EG, S.FLIESE_FLUR, "Concrete")
	S.boden(-20.5, 20.5, 19.5, 34.5, EG, S.FLIESE_FLUR, "Concrete")
	S.zwischendecke(-34.5, -19.5, -34.5, 34.5, EG_H, OG, S.DECKE, "Concrete")
	S.zwischendecke(19.5, 34.5, -34.5, 34.5, EG_H, OG, S.DECKE, "Concrete")
	S.zwischendecke(-20.5, 20.5, -34.5, -19.5, EG_H, OG, S.DECKE, "Concrete")
	S.zwischendecke(-20.5, 20.5, 19.5, 34.5, EG_H, OG, S.DECKE, "Concrete")
	S.raumfeld(-33.5, -20.5, EG, EG_H, -33.5, 33.5, true)
	S.raumfeld(20.5, 33.5, EG, EG_H, -33.5, 33.5, true)
	S.raumfeld(-20.5, 20.5, EG, EG_H, -33.5, -20.5, true)
	S.raumfeld(-20.5, 20.5, EG, EG_H, 20.5, 33.5, true)
	S.lautsprecher(-20.8, 11.8, 22, "O")
	S.flurbank(-21.8, EG, 16, pi / 2, 6.2)
	S.flurbank(-21.8, EG, -16, pi / 2, 6.2)
	S.flurbank(21.8, EG, 16, -pi / 2, 6.2)
	S.flurbank(21.8, EG, -16, -pi / 2, 6.2)
	S.flurbank(-14, EG, -21.8, 0, 6.2)
	S.flurbank(14, EG, -21.8, 0, 6.2)
	S.flurbank(-14, EG, 21.8, pi, 6.2)
	S.flurbank(14, EG, 21.8, pi, 6.2)
	S.versteck(-31.8, EG, -17, -pi / 2, S.SPIND_BLAU, "FlurSpindWest")
	S.versteck(31.8, EG, 17, pi / 2, S.SPIND_BLAU, "FlurSpindOst")
	local sperre = part("Sperre", 27, EG + 3, -2, 11, 6, 3, S.SPIND_GRAU, "Metal", true)
	sperre.Transparency = 1
	sperre.CastShadow = false
	sperre:AddTag("Sperre")
	sperre:SetAttribute("Raum", "Flur unten")
	sperre:SetAttribute("ImFinale", true)
	module.flur_unten(S)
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

	------------------------------------------------------------------ 3. Klassenzimmer 1a
	local klasse1a = S.raum("Klassenzimmer 1a")
	S.boden(-62.5, -33.5, -0.5, 34.5, EG, S.HOLZ_PULT, "WoodPlanks")
	S.zwischendecke(-62.5, -33.5, -0.5, 34.5, EG_H, OG, S.DECKE, "Concrete")
	S.raumfeld(-61.5, -34.5, EG, EG_H, 0.5, 33.5, false)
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
	module.klasse1a(S)
	S.monsterwege({ { -40, 7 }, { -48, 17 }, { -40, 27 } }, EG)

	------------------------------------------------------------------ 4. Klassenzimmer 1b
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
	module.eg.klasse1b(S)
	S.monsterwege({ { -40, -27 }, { -50, -28 }, { -40, -7 } }, EG)

	------------------------------------------------------------------ 5. Lehrerzimmer
	S.raum("Lehrerzimmer")
	S.boden(33.5, 62.5, -0.5, 34.5, EG, rgb(76, 56, 40), "WoodPlanks")
	S.zwischendecke(33.5, 62.5, -0.5, 34.5, EG_H, OG, S.DECKE, "Concrete")
	S.raumfeld(34.5, 61.5, EG, EG_H, 0.5, 33.5, false)
	wand("z", 34, -0.5, 34.5, EG, OG, { { m = 7, b = 8, h = 10 }, { m = 27, b = 8, h = 10 } }, FLUR_U, LEHRER)
	wand("x", 0, 33.5, 62.5, EG, OG - 0.3, nil, CHEMIE, LEHRER)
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
	module.eg.lehrerzimmer(S)
	S.monsterwege({ { 40, 7 }, { 43, 17 }, { 40, 27 } }, EG)
	S.marke("Fluchtpfeil", 44, EG + 1.2, 27, { 34, 27 })
	S.marke("Fluchtpfeil", 36, EG + 1.2, 27, { 27, 27 })

	------------------------------------------------------------------ 6. Naturwissenschaften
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
	module.eg.naturwissenschaften(S)
	S.monsterwege({ { 40, -25 }, { 40, -17 }, { 40, -7 } }, EG)

	------------------------------------------------------------------ 7. Foyer
	S.raum("Foyer")
	S.boden(-20.5, 20.5, 33.5, 62.5, EG, rgb(92, 86, 76), "Marble")
	S.zwischendecke(-20.5, 20.5, 33.5, 62.5, EG_H, OG, S.DECKE, "Concrete")
	S.raumfeld(-19.5, 19.5, EG, EG_H, 34.5, 61.5, false)
	wand("x", 34, -20.5, 20.5, EG, OG, { { m = -10, b = 8, h = 10 }, { m = 10, b = 8, h = 10 } }, FLUR_U, FOYER)
	wand("x", 62, -20.5, 20.5, EG, OG, { { m = 0, b = 12, h = 10 } }, FOYER, {})
	S.tuer("x", 34, -10, EG, 8, 10, 1)
	S.tuer("x", 34, 10, EG, 8, 10, 1)
	S.tuerschild("x", 34, -10, 11.1, "FOYER", "FLUR")
	S.tuerschild("x", 34, 10, 11.1, "FOYER", "FLUR")
	module.eg.foyer(S)
	S.monsterwege({ { -10, 41 }, { 10, 41 }, { 0, 55 } }, EG)

	------------------------------------------------------------------ 8. Turnhalle
	S.raum("Turnhalle")
	S.boden(-34.5, 34.5, -90.5, -33.5, EG, rgb(124, 96, 62), "WoodPlanks")
	S.decke(-34.5, 34.5, -90.5, -33.5, TH_H, rgb(76, 78, 74), "Concrete")
	S.raumfeld(-33.5, 33.5, EG, TH_H, -89.5, -34.5, false)
	wand("x", -34, -34.5, 34.5, EG, OG, { { m = -22, b = 10, h = 11 }, { m = 22, b = 10, h = 11 } }, HALLE, FLUR_U)
	wand("z", -34, -90.5, -33.5, EG, TH_H + 1, nil, {}, HALLE)
	wand("z", 34, -90.5, -33.5, EG, TH_H + 1, nil, HALLE, {})
	wand("x", -90, -34.5, 34.5, EG, TH_H + 1, { { m = 0, b = 10, h = 10 } }, {}, HALLE)
	S.tuer("x", -34, -22, EG, 10, 11, -1)
	S.tuer("x", -34, 22, EG, 10, 11, -1)
	S.tuerschild("x", -34, -22, 12.1, "FLUR", "HALLE")
	S.tuerschild("x", -34, 22, 12.1, "FLUR", "HALLE")
	module.eg.turnhalle(S)
	S.monsterwege({ { -22, -44 }, { 22, -44 }, { 0, -62 }, { 0, -82 } }, EG)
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

	------------------------------------------------------------------ 9 & 10. Treppenhaus West & Ost
	local function baueTreppenhaus(name, seite)
		local xAussen = seite == -1 and -34 or 34
		local xInnen = seite == -1 and -20 or 20
		local x1, x2 = math.min(xAussen, xInnen), math.max(xAussen, xInnen)
		local xMitte = (x1 + x2) / 2
		local lauf1X = xMitte + seite * 3.375
		local lauf2X = xMitte - seite * 3.375
		local schildText = seite == -1 and "TREPPE W" or "TREPPE O"

		S.raum(name)
		S.boden(x1 - 0.5, x2 + 0.5, 33.5, 62.5, EG, S.FLIESE_DUNKEL, "Concrete")
		S.decke(x1 - 0.5, x2 + 0.5, 33.5, 62.5, OG + OG_H, S.DECKE, "Concrete")
		S.raumfeld(x1 + 0.5, x2 - 0.5, EG, OG + OG_H, 34.5, 61.5, false)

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

		S.tuerschild("x", 34, xMitte, 11.1, schildText, "FLUR")
		S.tuerschild("x", 34, xMitte, OG + 11.1, schildText, "FLUR")
		S.tuerschild(
			"z",
			xInnen,
			38.25,
			11.1,
			seite == -1 and "FOYER" or schildText,
			seite == -1 and schildText or "FOYER"
		)
		S.tuerschild(
			"z",
			xInnen,
			38.25,
			OG + 11.1,
			seite == -1 and "DIREKTORAT" or schildText,
			seite == -1 and schildText or "DIREKTORAT"
		)

		kasten("PodestMitte", x1 + 0.5, x2 - 0.5, 8.4, 9.0, 55.5, 61.5, S.FLIESE_FLUR, "Concrete")
		kasten("PodestOben", x1 + 0.5, x2 - 0.5, 17.2, OG, 34.5, 42.0, S.FLIESE_FLUR, "Concrete")
		w.keil("TreppeUnten", "z", 42.0, EG, 55.5, 9.0, lauf1X, 6.25, S.FLIESE_FLUR, "Concrete")
		w.stufen("z", 42.0, EG, 55.5, 9.0, lauf1X, 6.25, S.FLIESE_DUNKEL, "Concrete")
		w.keil("TreppeOben", "z", 55.5, 9.0, 42.0, OG, lauf2X, 6.25, S.FLIESE_FLUR, "Concrete")
		w.stufen("z", 55.5, 9.0, 42.0, OG, lauf2X, 6.25, S.FLIESE_DUNKEL, "Concrete")

		local u1, u2 = math.min(xMitte, xInnen - seite * 0.5), math.max(xMitte, xInnen - seite * 0.5)
		kasten("Treppenwand", u1, u2, EG, 8.5, 42.0, 55.5, S.PUTZ, "Concrete")
		w.gelaender(xMitte, EG, 42.0, xMitte, 9.0, 55.5)
		w.gelaender(xMitte, 9.0, 55.5, xMitte, OG, 42.0)
		local g1 = seite == -1 and (x1 + 0.6) or xMitte
		local g2 = seite == -1 and xMitte or (x2 - 0.6)
		w.gelaender(g1, OG, 42.0, g2, OG, 42.0)

		S.lautsprecher(xMitte, OG + 11.2, 61.1, "S")
		S.stuhl(xMitte, 9.0, 60.4, 0)
		S.leuchte(xMitte, 13.0, 48, 31, true, false)
		S.leuchte(xMitte, 29.8, 48, 31, true, false)
		if seite == -1 then
			module.og.treppenhaus_west(S)
		else
			module.og.treppenhaus_ost(S)
		end
		S.monsterwege({
			{ xMitte, 38, EG },
			{ xMitte, 59, 9 },
			{ xMitte, 38, OG },
		}, EG)
	end
	baueTreppenhaus("Treppenhaus West", -1)
	baueTreppenhaus("Treppenhaus Ost", 1)

	------------------------------------------------------------------ 11. Flur oben
	S.raum("Flur oben")
	S.decke(-34.5, -19.5, -34.5, 34.5, OG + OG_H, S.DECKE, "Concrete")
	S.decke(19.5, 34.5, -34.5, 34.5, OG + OG_H, S.DECKE, "Concrete")
	S.decke(-20.5, 20.5, -34.5, -19.5, OG + OG_H, S.DECKE, "Concrete")
	S.decke(-20.5, 20.5, 19.5, 34.5, OG + OG_H, S.DECKE, "Concrete")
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
	S.flurbank(-21.8, OG, 16, pi / 2, 6.2)
	S.flurbank(-21.8, OG, -16, pi / 2, 6.2)
	S.flurbank(21.8, OG, 16, -pi / 2, 6.2)
	S.flurbank(21.8, OG, -16, -pi / 2, 6.2)
	S.flurbank(-14, OG, -21.8, 0, 6.2)
	S.flurbank(14, OG, -21.8, 0, 6.2)
	S.flurbank(-14, OG, 21.8, pi, 6.2)
	S.flurbank(14, OG, 21.8, pi, 6.2)
	S.versteck(-22.2, OG, -29, pi / 2, S.SPIND_BLAU, "FlurSpindObenWest")
	S.versteck(22.2, OG, 29, -pi / 2, S.SPIND_BLAU, "FlurSpindObenOst")
	module.og.flur_oben(S)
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

	------------------------------------------------------------------ 12. Musikraum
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
	module.og.musikraum(S)
	S.monsterwege({ { -40, 7 }, { -43, 17 }, { -40, 27 } }, OG)

	------------------------------------------------------------------ 13. Kunstraum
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
	module.og.kunstraum(S)
	S.monsterwege({ { -40, -27 }, { -48, -24 }, { -40, -7 } }, OG)

	------------------------------------------------------------------ 14. Bibliothek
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
	module.og.bibliothek(S)
	S.monsterwege({ { 40, -24 }, { 42, 0 }, { 50, 0 }, { 40, 24 } }, OG)

	------------------------------------------------------------------ 15. Direktorat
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
	S.tuerschild("x", 34, -10, OG + 11.1, "DIREKTORAT", "FLUR")
	S.tuerschild("x", 34, 10, OG + 11.1, "DIREKTORAT", "FLUR")
	module.og.direktorat(S)
	S.monsterwege({ { -10, 42 }, { 10, 42 }, { 0, 58 } }, OG)

	------------------------------------------------------------------ 16. Kreidewelt (Y = -120)
	module.kreidewelt(S)
end
