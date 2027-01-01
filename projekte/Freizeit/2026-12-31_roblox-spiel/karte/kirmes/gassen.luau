-- Budengasse, Zirkuszelt und Wagenburg.
local r = require("@lune/roblox")
local C = r.CFrame

return function(k)
	local part, w, F, lage, pi = k.part, k.w, k.FARBE, k.lage, k.pi

	local function garderobe(x, z, dreh)
		k.bauteil("Garderobe", lage(x, 0, z, dreh), k.klotz(F.dunkel, "Fabric", 0.7))
	end

	-- ================================================================
	-- Budengasse (X 30..84, Z 18..62, Höhe 11)
	-- ================================================================
	do
		k.neuesModell("Budengasse")
		w.kasten("Pflaster", 30, 84, -0.5, 0.05, 18, 62, F.kies, "Cobblestone")
		-- Zwei Reihen Buden mit 20 Studs breiter Gasse dazwischen. Jede Bude steht ein wenig anders da.
		local buden = {}
		for i, v in { { 42, 26 }, { 58, 26 }, { 74, 26 }, { 42, 54 }, { 58, 54 }, { 74, 54 } } do
			local nord = v[2] < 40
			local cf = lage(v[1], 0, v[2], (nord and 0 or pi) + 0.018 * k.sin(i * 2.7))
			buden[i] = cf
			k.bauteil("Bude", cf, function()
				w.kasten(
					"Budenkasten",
					v[1] - 5,
					v[1] + 5,
					0,
					9.2,
					v[2] - 4,
					v[2] + 4,
					i % 2 == 0 and F.rot or F.blauGrau,
					"Wood"
				)
			end, { 1, 0.97 + 0.03 * (i % 3), 1 })
		end
		-- Schießbude: fünf Masken als Ziele
		local cf = buden[2]
		k.bauteil("Zielreihe", cf * C.new(0, 5.1, -2.4), k.klotz(F.rot, "Wood", 0.4))
		for i = 1, 5 do
			k.maske(
				i,
				cf
					* C.new(-3.4 + (i - 1) * 1.7, 7.35 - (i == 4 and 0.25 or 0), -2.2)
					* C.Angles(0, 0, i == 4 and 0.5 or 0),
				1.2
			)
		end
		k.schildpaar(
			"Schiess",
			"SCHIESSBUDE",
			"STAND DE TIR",
			cf * C.new(0, 10.2, 4.35),
			cf * C.new(0, 1.75, 4.25),
			0.82
		)
		-- Zuckerwatte mit Fäden wie Spinnweben
		cf = buden[3]
		k.bauteil(
			"Zuckermaschine",
			cf * C.new(-1.6, 3.5, 3.1) * C.Angles(0, 0.3, 0),
			k.klotz(F.rotHell, "Fabric", 0.6),
			0.72
		)
		k.puppe(false, 1, cf * C.new(1.5, 0.3, 0.6) * C.Angles(0, -0.2, 0), 1)
		k.schildpaar(
			"Zucker",
			"ZUCKERWATTE",
			"BARBE À PAPA",
			cf * C.new(0, 10.3, 4.35),
			cf * C.new(0, 1.75, 4.25),
			0.82
		)
		-- Losbude mit Glücksrad und alten Stofftieren
		cf = buden[4]
		k.bauteil("Gluecksrad", cf * C.new(-2.2, 3.5, 2.9) * C.Angles(0, 0, 0), k.klotz(F.goldAlt, "Wood", 0.5), 0.78)
		k.bauteil("Teddys", cf * C.new(1.9, 7.1, -2.9), k.klotz(F.holz, "Fabric", 0.6), 0.95)
		k.bauteil("Teddys", cf * C.new(-1.9, 5.3, -2.9) * C.Angles(0, 0.1, 0), k.klotz(F.holz, "Fabric", 0.6), 0.88)
		k.schildpaar("Los", "LOSBUDE", "LOTERIE", cf * C.new(0, 10.3, 4.35), cf * C.new(0, 1.75, 4.25), 0.82)
		-- Die übrigen drei sind verlassen: Masken im Regal, ein vergessener Bär, ein Verkäufer im Dunkeln
		for i = 1, 4 do
			k.maske(
				i + 1,
				buden[1]
					* C.new(-3.6 + i * 1.55, (i % 2 == 0 and 7.1 or 5.3) + 0.75, -2.5)
					* C.Angles(-0.2, 0, 0.12 * (i - 2)),
				1.25
			)
		end
		k.bauteil("Teddys", buden[5] * C.new(0.4, 3.5, 3.1) * C.Angles(0, 0.3, 0), k.klotz(F.holz, "Fabric", 0.6), 0.8)
		k.puppe(false, 3, buden[6] * C.new(-1.2, 0.3, -0.4) * C.Angles(0, 0.3, 0), 1.05)
		-- Sichtschutz für den Umziehplatz
		k.wand("WandSchwarz", "z", 78, 32, 48, 11, -1)
		k.versteck("Losbude", 34.5, 56, pi / 2, F.rotHell)
		k.versteck("Zuckerwattestand", 79, 24, -pi / 2, F.elfenbein)
		k.mark("Chipplatz", 58, 40, 3, { Attraktion = "Budengasse" })
		k.mark("Umziehplatz", 81, 40, 3)
		garderobe(82.3, 45.5, -pi / 2)
		k.zettel(66, 46, 0.14, 6)
		k.pappfigur(14, 34, 40, -1.6)
		k.mark("MonsterWeg", 36, 40, 3)
		k.mark("MonsterWeg", 58, 40, 3)
		k.mark("MonsterWeg", 72, 40, 3)
		-- Kabel mit Birnen quer über die Gasse, nur eine Birne brennt noch richtig
		for i, x in { 46, 58, 70 } do
			local letzte
			for s = 0, 8 do
				local t = s / 8
				local y, z = 9.9 - 2.2 * k.sin(t * pi) + 0.1 * i, 29.8 + t * 20.4
				if letzte then
					w.strecke("Kabel", x, letzte[1], letzte[2], x, y, z, 0.07, F.dunkel, "SmoothPlastic", true).CastShadow =
						false
				end
				if s % 2 == 1 or s == 4 then
					local an = s == 4
					local b = w.ei(
						"Birne",
						x,
						y - 0.25,
						z,
						0.3,
						0.4,
						0.3,
						an and F.gluehWarm or F.glas,
						an and "Neon" or "Glass"
					)
					b.CastShadow = false
					if an then
						k.light(b, F.gluehWarm, 28, i == 2 and 0.95 or 0.6, false)
					end
				end
				letzte = { y, z }
			end
		end
	end

	-- ================================================================
	-- Zirkuszelt (X 42..74, Z -78..-46, Höhe 26)
	-- ================================================================
	do
		local m = k.neuesModell("Zirkuszelt")
		w.kasten("Boden", 42, 74, -0.5, 0.05, -78, -46, F.kies, "Sand")
		k.wand("Zeltbahn", "x", -78, 42, 74, 14, -1)
		k.wand("Zeltbahn", "z", 74, -78, -46, 14, 1)
		k.wand("Zeltbahn", "x", -46, 42, 74, 14, 1, { { m = 58, b = 12, h = 11 } })
		k.wand("Zeltbahn", "z", 42, -78, -46, 14, -1, { { m = -62, b = 12, h = 11 } })
		k.bauteil("Zeltdach", lage(58, 14.1, -62), function()
			k.pipe(58, 16, -62, 4, 31, "y", F.rot, "Fabric", true)
			k.pipe(58, 20.5, -62, 5, 18, "y", F.elfenbein, "Fabric", true)
			k.pipe(58, 24.2, -62, 3.6, 6, "y", F.rotHell, "Fabric", true)
		end, { 0.95, 0.98, 0.95 })
		-- Ein einzelner Scheinwerfer über der Manege
		local _, alt = k.drehmodell("Scheinwerfer", 58, 11.5, -62, "y", m)
		k.bauteil("Strahler", lage(58, 11.5, -62), k.klotz(F.eisen, "Metal", 0.6))
		local quelle = part("Lichtquelle", 58, 10, -62, 0.3, 0.2, 0.3, F.gluehWarm, "SmoothPlastic", true)
		quelle.Transparency = 1
		quelle.CastShadow = false
		k.light(quelle, F.gluehWarm, 42, 2.2, true, "Bottom", 80)
		k.setzeRaum(alt)
		w.strecke("Halteseil", 58, 14, -62, 58, 25, -62, 0.14, F.eisen, "Metal", true)
		for i = 1, 3 do
			local a = pi / 4 + i * pi / 2
			k.bauteil("Manegenring", lage(58, 0.05, -62, a), k.klotz(F.elfenbein, "Wood", 0.1), 0.82)
		end
		-- Ränge mit 20 Pappgästen, alle schauen in die Manege. Nicht begehbar.
		local gast = 0
		for _, v in { { 56.5, -75.3, 0 }, { 71.2, -60.6, -pi / 2 }, { 69, -48.8, pi }, { 47, -48.8, pi } } do
			local cf = lage(v[1], 0.05, v[2], v[3])
			k.bauteil("Rang", cf, function()
				for j = 1, 3 do
					local p = part("Stufe", 0, 0, 0, 9.8, 1.2 * j, 1.1, F.rot, "WoodPlanks")
					p.CFrame = cf * C.new(0, 0.6 * j, 1.9 - (j - 1) * 1.75)
				end
			end, { 0.98, 1, 0.98 })
			for j = 0, 4 do
				gast += 1
				local reihe = j * 2 % 3
				local sitz = cf
					* C.new(-3.6 + j * 1.75, 1.2 * (reihe + 1) - 0.02, 1.85 - reihe * 1.75)
					* C.Angles(0, 0.12 * k.sin(gast * 2.9), 0.05 * k.sin(gast * 1.3))
				k.bauteil(
					({ "GastMann", "GastFrau", "GastKind" })[gast % 3 + 1],
					sitz,
					k.klotz(F.elfenbein, "Wood", 0.6),
					0.66 + 0.05 * (gast % 3)
				)
				local p = sitz.Position
				k.mark("Logenplatz", p.X, p.Z, p.Y, { Nr = gast })
			end
		end
		-- Trennwand hinten für den Umziehplatz (vom Ring aus nicht einsehbar)
		k.wand("WandRot", "x", -66, 62, 74, 12, 1)
		k.schildpaar(
			"Zelt",
			"ZIRKUSZELT",
			"CHAPITEAU",
			lage(58, 12.6, -44.9),
			lage(41, 12.6, -62, -pi / 2),
			{ 1.1, 1.1, 1 }
		)
		k.versteck("UnterDerBuehne", 47, -72.5, 0, F.holzAlt)
		k.mark("MonsterStart", 58, -56, 3)
		k.mark("Chipplatz", 58, -62, 3, { Attraktion = "Zirkuszelt" })
		k.mark("Umziehplatz", 68, -72, 3)
		garderobe(68, -76.3, 0)
		k.pappfigur(15, 50, -54, 0.8)
		k.mark("MonsterWeg", 58, -50, 3)
		k.mark("MonsterWeg", 50, -62, 3)
		k.mark("MonsterWeg", 66, -62, 3)
		k.light(w.ei("Zeltbirne", 58, 11.2, -43.6, 0.4, 0.5, 0.4, F.gluehWarm, "Neon"), F.gluehWarm, 24, 0.7, false)
		w.strecke("Lampenarm", 58, 11.4, -43.6, 58, 13.4, -45.4, 0.08, F.eisen, "Metal", true)
	end

	-- ================================================================
	-- Wagenburg (X -84..-40, Z -76..-46, Höhe 12)
	-- ================================================================
	do
		k.neuesModell("Wagenburg")
		w.kasten("Boden", -84, -40, -0.5, 0.05, -76, -46, F.kies, "Grass")
		-- Hasans Wohnwagen. Drinnen brennt Licht, und überall hängen Masken.
		k.bauteil("Wohnwagen", lage(-65, 0, -66), function()
			w.kasten("Aufbau", -78, -52, 1.6, 10.6, -71, -61, F.gruenAlt, "Wood")
			w.kasten("WohnwagenDach", -79, -51, 10.6, 11.6, -72, -60, F.elfenbein, "Metal", true)
		end)
		for i = 1, 10 do
			local x = ({ -75, -73.2, -71.4, -66.2, -65, -63.8, -58.8, -57.1, -55.3, -65.3 })[i]
			local y = 6.4 + 1.1 * k.sin(i * 2.2)
			k.maske(i, lage(x, y, -70.2) * C.Angles(0.05, 0, 0.2 * k.sin(i * 3.7)), 1.35 + 0.3 * (i % 2))
		end
		k.maske(3, lage(-72, 7.1, -61.5) * C.Angles(0, 0, 0.1), 1.5)
		k.maske(1, lage(-58.2, 7.4, -61.4) * C.Angles(0, 0, -0.15), 1.3)
		local innen = w.ei("Wagenlampe", -65, 8.9, -65.5, 0.4, 0.5, 0.4, F.gluehWarm, "Neon")
		innen.CastShadow = false
		w.strecke("Kabel", -65, 9.1, -65.5, -65, 10.4, -65.5, 0.06, F.dunkel, "SmoothPlastic", true)
		k.light(innen, F.gluehWarm, 24, 1.2, false)
		-- Kleiner Packwagen im Nordwesten, der Riss in der Plane zeigt zum Lagerplatz
		k.bauteil("Packwagen", lage(-76, 0, -51, pi), function()
			w.kasten("PackwagenKasten", -82, -70, 1.2, 8.8, -55, -47, F.holzAlt, "Wood")
		end)
		k.schildpaar(
			"Wagen",
			"WAGENBURG",
			"CAMPEMENT",
			lage(-69.4, 12.1, -59.9),
			lage(-60.6, 12.1, -59.9),
			{ 0.8, 0.9, 1 }
		)
		k.bauteil("Feuerstelle", lage(-53.5, 0.05, -50.5, 0.7), k.klotz(F.eisen, "Slate", 0.3), 1.05)
		k.bauteil("Maskenleine", lage(-46, 0.05, -74.2, 0.05), k.klotz(F.elfenbein, "Fabric", 0.1), 1.02)
		k.bauteil("Kistenstapel", lage(-80, 0.05, -72, 0.8), k.klotz(F.holzAlt, "WoodPlanks", 0.7))
		for i = 1, 12 do
			local x, z = -83 + (i * 31 % 42), -75 + (i * 17 % 29)
			if z > -60 or z < -72 then
				k.bauteil("Grasbueschel", lage(x, 0.03, z, i * 2.1), nil, 0.7 + 0.12 * (i % 5))
			end
		end
		k.mark("MonsterStart", -58, -54, 3)
		k.mark("Umziehplatz", -72, -75.5, 3)
		garderobe(-77.5, -74.5, 0.15)
		k.zettel(-50, -58, 0.14, 2)
		k.pappfigur(16, -46, -54, 1.1)
		k.mark("MonsterWeg", -46, -56, 3)
		k.mark("MonsterWeg", -62, -56, 3)
		k.mark("MonsterWeg", -46, -68, 3)
	end
end
