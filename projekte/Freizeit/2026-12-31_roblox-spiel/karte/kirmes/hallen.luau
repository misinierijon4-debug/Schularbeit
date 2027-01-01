-- Die drei Hallen: Geisterbahn, Spiegelkabinett und Autoscooter.
local r = require("@lune/roblox")
local C = r.CFrame

return function(k)
	local part, w, F, lage, pi = k.part, k.w, k.FARBE, k.lage, k.pi

	local function decke(x1, x2, z1, z2, y, binder)
		w.kasten("Decke", x1, x2, y, y + 0.5, z1, z2, F.dunkel, "CorrodedMetal")
		-- Dachbinder aus Stahl, darunter hängt alles andere
		for _, z in binder do
			k.bauteil(
				"Dachbinder",
				lage((x1 + x2) / 2, y - 0.02, z),
				k.klotz(F.eisen, "CorrodedMetal", 0.3),
				{ (x2 - x1 - 1) / 20, 1, 1 }
			)
		end
	end
	-- Zierfries auf der Dachkante
	local function traufe(achse, quer, von, bis, y, dreh)
		local n = math.round((bis - von) / 12)
		for i = 1, n do
			local b = (bis - von) / n
			local q = von + (i - 0.5) * b
			k.bauteil(
				"Traufe",
				lage(achse == "x" and q or quer, y, achse == "x" and quer or q, dreh),
				k.klotz(F.rotHell, "Wood", 0.6),
				{ b / 10, 1.05, 1 }
			)
		end
	end
	local function ersatzBogen(cf, b)
		return function()
			for _, s in { -1, 1 } do
				local p = part("Pfosten", 0, 0, 0, 1, 10.4, 0.9, F.rot, "Wood", true)
				p.CFrame = cf * C.new(s * b * 0.555, 5.2, 0)
			end
			local p = part("Sturzbrett", 0, 0, 0, b * 1.24, 2.4, 0.6, F.blauGrau, "Wood", true)
			p.CFrame = cf * C.new(0, 11.2, 0)
		end
	end
	local function bogen(cf, b)
		k.bauteil("Torbogen", cf, ersatzBogen(cf, b), { b / 10 * 1.02, 1.01, 1 })
	end
	local function birne(name, x, y, z, farbe, weite, hell, decken)
		local b = w.ei(name, x, y, z, 0.4, 0.5, 0.4, farbe, "Neon")
		b.CastShadow = false
		w.strecke("Kabel", x, y + 0.2, z, x, decken, z, 0.06, F.dunkel, "SmoothPlastic", true)
		k.light(b, farbe, weite, hell, false)
	end
	local function garderobe(x, z, dreh)
		k.bauteil("Garderobe", lage(x, 0, z, dreh), k.klotz(F.dunkel, "Fabric", 0.7))
	end

	-- ================================================================
	-- Geisterbahn (X -84..-44, Z -34..14, Höhe 14)
	-- ================================================================
	do
		local m = k.neuesModell("Geisterbahn")
		w.kasten("Boden", -84, -44, -0.5, 0.05, -34, 14, F.asphalt, "Concrete")
		decke(-84, -44, -34, 14, 14, { -28, -18, -8, 2, 9 })
		k.wand("WandSchwarz", "x", -34, -84, -44, 14, 1)
		k.wand("WandSchwarz", "x", 14, -84, -44, 14, -1)
		k.wand("WandSchwarz", "z", -84, -34, 14, 14, 1)
		k.wand("WandRot", "z", -44, -34, 14, 14, 1, { { m = -20, b = 10, h = 10 }, { m = 2, b = 10, h = 10 } })
		-- Innenwand bildet den dunklen Rundweg und verdeckt die Umziehplätze
		k.wand("WandSchwarz", "z", -68, -26, 6, 14, 1)
		traufe("z", -43.4, -34, 14, 14, pi / 2)
		-- Der Schlund: man geht durch das Maul
		local maul = lage(-42.8, 0, -20, pi / 2)
		k.bauteil("Schlund", maul, ersatzBogen(maul, 11))
		bogen(lage(-43.1, 0, 2, pi / 2), 10)
		k.schildpaar(
			"Geister",
			"GEISTERBAHN",
			"TRAIN FANTÔME",
			lage(-43.1, 10, -7.6, pi / 2),
			lage(-43.1, 7.1, -7.6, pi / 2),
			{ 0.72, 0.95, 1 }
		)
		for i = 0, 2 do
			k.bauteil("Gleis", lage(-58, 0.05, -19 + i * 10), function()
				for _, sx in { -57, -59 } do
					w.kasten(
						"Schiene",
						sx - 0.15,
						sx + 0.15,
						0.05,
						0.35,
						-24 + i * 10,
						-14 + i * 10,
						F.eisen,
						"Metal",
						true
					)
				end
			end)
		end
		local _, alt = k.drehmodell("Geisterbahnwagen", -58, 2.2, -10, "y", m)
		k.bauteil("Geisterwagen", lage(-58, 0.4, -10, pi), k.klotz(F.rot, "Wood", 0.85))
		k.puppe(true, 5, lage(-58, 2.2, -8.8, pi), 0.9)
		k.setzeRaum(alt)
		_, alt = k.drehmodell("Weiche", -54.6, 0.5, -22, "y", m)
		k.bauteil("Weichenhebel", lage(-54.6, 0.05, -22, 0.9), k.klotz(F.messing, "Metal", 0.4))
		k.setzeRaum(alt)
		-- Puppen am Streckenrand und ein Schwarm Masken an der Innenwand
		k.puppe(false, 4, lage(-49.5, 0.05, -31, 0.5))
		k.puppe(false, 3, lage(-65.5, 0.05, 9.5, 2.3), 1.08)
		for i = 1, 9 do
			local z = -23.5 + i * 2.9
			k.maske(
				i,
				lage(-67.3, 4.2 + 1.9 * k.sin(i * 2.6) + 1.5, z, pi / 2) * C.Angles(0.1, 0, 0.3 * k.sin(i * 4.1)),
				1.3 + 0.35 * (i % 3)
			)
		end
		k.versteck("Requisitenkiste", -79, -26, pi / 2, F.holzAlt)
		k.versteck("Ausgangsbude", -49, 8.5, pi, F.rot)
		k.mark("Chipplatz", -60, -2, 3, { Attraktion = "Geisterbahn" })
		k.mark("Umziehplatz", -75, -18, 3)
		k.mark("Umziehplatz", -75, -2, 3)
		garderobe(-78.5, -18, pi / 2)
		garderobe(-78.5, -2, pi / 2 + 0.2)
		k.zettel(-78, 8, 0.14, 3)
		k.pappfigur(9, -52, -26, -1.2)
		k.pappfigur(10, -76, -10, 1.5)
		k.mark("MonsterWeg", -52, -20, 3)
		k.mark("MonsterWeg", -52, 2, 3)
		k.mark("MonsterWeg", -76, -10, 3)
		birne("Bahnlampe1", -52, 11, -10, F.gluehWarm, 26, 0.9, 14)
		birne("Bahnlampe2", -76, 11, -10, F.gluehKalt, 24, 0.7, 14)
		local rot = part("Schlundlicht", -40, 8, -20, 0.2, 0.2, 0.2, F.dunkel, "SmoothPlastic", true)
		rot.Transparency = 1
		k.light(rot, F.gluehRot, 22, 1, false)
	end

	-- ================================================================
	-- Spiegelkabinett (X 44..84, Z -34..6, Höhe 12)
	-- ================================================================
	do
		k.neuesModell("Spiegelkabinett")
		w.kasten("Boden", 44, 84, -0.5, 0.05, -34, 6, F.asphalt, "Marble")
		decke(44, 84, -34, 6, 12, { -28, -14, 0 })
		k.wand("WandBlau", "x", -34, 44, 84, 12, 1)
		k.wand("WandBlau", "x", 6, 44, 84, 12, -1)
		k.wand("WandBlau", "z", 84, -34, 6, 12, -1)
		k.wand("WandBlau", "z", 44, -34, 6, 12, -1, { { m = -24, b = 10, h = 10 }, { m = -4, b = 10, h = 10 } })
		-- Spiegelwand verdeckt die Umziehplätze vom Ring aus
		k.wand("WandSchwarz", "z", 66, -26, -2, 12, -1)
		traufe("z", 43.4, -34, 6, 12, -pi / 2)
		bogen(lage(43.1, 0, -24, -pi / 2), 10)
		bogen(lage(43.1, 0, -4, -pi / 2), 10)
		k.bauteil("Spiegelfront", lage(42.6, 12.2, -14, -pi / 2), k.klotz(F.goldAlt, "Metal", 0.5), 1.05)
		k.schildpaar(
			"Spiegel",
			"SPIEGELKABINETT",
			"PALAIS DES GLACES",
			lage(43.1, 7.2, -14, -pi / 2),
			lage(43.1, 3.7, -14, -pi / 2),
			{ 0.66, 0.95, 1 }
		)
		-- Dunkle Spiegel. In manchen schwimmt ein Gesicht, das mitläuft.
		for i, s in
			{
				{ 65.2, -23, -pi / 2 },
				{ 65.2, -17.2, -pi / 2, 3 },
				{ 65.2, -11, -pi / 2 },
				{ 65.2, -5, -pi / 2, 2 },
				{ 51, -33.2, 0 },
				{ 57.5, -33.2, 0, 5 },
				{ 64, -33.2, 0 },
				{ 56, 5.2, pi, 1 },
				{ 62.5, 5.2, pi },
				{ 70, 5.2, pi },
				{ 83.2, -20, -pi / 2, 4 },
				{ 83.2, -12, -pi / 2 },
			}
		do
			local cf = lage(s[1], 0.05 + 0.06 * (i % 3), s[2], s[3]) * C.Angles(0, 0, 0.025 * (i % 3 - 1))
			k.bauteil(i % 3 == 1 and "SpiegelRiss" or "SpiegelHeil", cf, function()
				local p = part("Dunkelspiegel", 0, 0, 0, 4.2, 8.6, 0.16, F.spiegel, "Glass", true)
				p.CFrame = cf * C.new(0, 4.9, 0)
			end, 0.96 + 0.03 * (i * 2 % 4))
			if s[4] then
				k.maske(s[4], cf * C.new(0.3 * k.sin(i), 5.4, 0.08), 1.5)
			end
		end
		k.puppe(false, 2, lage(80.5, 0.05, 2.4, -2.4))
		k.versteck("Spiegelkabine", 79, -26, -pi / 2, F.blauGrau)
		k.versteck("Vorhangnische", 49, 0.5, pi, F.rot)
		k.mark("Chipplatz", 56, -14, 3, { Attraktion = "Spiegelkabinett" })
		k.mark("Umziehplatz", 75, -18, 3)
		k.mark("Umziehplatz", 75, -8, 3)
		garderobe(69, -18, pi / 2)
		garderobe(69, -8, pi / 2 - 0.2)
		k.zettel(77, -28, 0.14, 4)
		k.pappfigur(11, 56, -24, 1.6)
		k.pappfigur(12, 74, -2, -1.5)
		k.mark("MonsterWeg", 54, -24, 3)
		k.mark("MonsterWeg", 54, -4, 3)
		k.mark("MonsterWeg", 74, -14, 3)
		birne("Spiegellampe1", 56, 9.4, -14, F.gluehKalt, 26, 0.9, 12)
		birne("Spiegellampe2", 75, 9.4, -14, F.gluehKalt, 24, 0.7, 12)
		local l = part("Spiegellicht", 38, 10, -14, 0.2, 0.2, 0.2, F.dunkel, "SmoothPlastic", true)
		l.Transparency = 1
		k.light(l, F.gluehWarm, 22, 0.6, false)
	end

	-- ================================================================
	-- Autoscooter (X -84..-30, Z 26..66, Höhe 13)
	-- ================================================================
	do
		k.neuesModell("Autoscooter")
		w.kasten("Fahrbahn", -84, -30, -0.5, 0.1, 26, 66, F.eisen, "DiamondPlate")
		decke(-84, -30, 26, 66, 13, { 32, 46, 60 })
		k.wand("WandBlau", "z", -84, 26, 66, 13, 1)
		k.wand("WandBlau", "x", 66, -84, -30, 13, -1)
		k.wand("WandRot", "z", -30, 26, 66, 13, 1, { { m = 38, b = 12, h = 10 }, { m = 54, b = 12, h = 10 } })
		k.wand("WandRot", "x", 26, -84, -30, 13, -1, { { m = -52, b = 16, h = 10 } })
		-- Kurze Trennwand im Westen als Sichtschutz für den Umziehplatz
		k.wand("WandBlau", "z", -70, 38, 60, 13, 1)
		traufe("z", -29.4, 26, 66, 13, pi / 2)
		traufe("x", 25.4, -84, -30, 13, pi)
		bogen(lage(-29.1, 0, 38, pi / 2), 12)
		bogen(lage(-29.1, 0, 54, pi / 2), 12)
		k.schildpaar(
			"Scooter",
			"AUTOSCOOTER",
			"AUTO-TAMPONNEUSES",
			lage(-52, 11.6, 25.1, pi),
			lage(-28.3, 12, 46, pi / 2),
			{ 0.9, 1, 1 }
		)
		for i, sc in { { -46, 40, 0.25 }, { -60, 40, -0.35 }, { -46, 52, 2.9 }, { -60, 52, 1.9 } } do
			local cf = lage(sc[1], 0.1, sc[2], sc[3])
			k.bauteil(i % 2 == 1 and "Scooterwagen" or "ScooterBlau", cf, function()
				local p = part("Wagen", 0, 0, 0, 4.2, 2.2, 6, i % 2 == 1 and F.rotHell or F.blauGrau, "SmoothPlastic")
				p.CFrame = cf * C.new(0, 1.2, 0)
			end)
			if i == 2 then
				k.puppe(true, 1, cf * C.new(0, 1.35, -0.95), 0.9)
			end
		end
		for _, x in { -60.5, -45.5 } do
			for _, z in { 38.5, 53.5 } do
				k.bauteil("Stromnetz", lage(x, 11.45, z), nil, { 1.5, 1, 1.5 })
			end
		end
		k.versteck("Scooterhaeuschen", -79, 32, pi / 2, F.ocker)
		k.versteck("Fahrerstand", -35, 60.5, pi, F.blauGrau)
		k.mark("Chipplatz", -53, 46, 3, { Attraktion = "Autoscooter" })
		k.mark("Umziehplatz", -77, 48, 3)
		garderobe(-81, 48, pi / 2)
		k.zettel(-75, 58, 0.14, 5)
		k.pappfigur(13, -38, 34, 0.7)
		k.mark("MonsterWeg", -38, 38, 3)
		k.mark("MonsterWeg", -38, 54, 3)
		k.mark("MonsterWeg", -66, 36, 3)
		birne("Scooterlampe", -53, 10.4, 46, F.gluehWarm, 32, 1, 13)
		local l = part("Scooterlicht", -25, 9, 46, 0.2, 0.2, 0.2, F.dunkel, "SmoothPlastic", true)
		l.Transparency = 1
		k.light(l, F.gluehWarm, 22, 0.6, false)
	end
end
