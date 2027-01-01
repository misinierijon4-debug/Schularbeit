-- Haupttor mit dem lachenden Maul, Kassenhaus mit Kassierer und das verrostete Riesenrad.
local r = require("@lune/roblox")
local C, V = r.CFrame, r.Vector3.new

return function(k)
	local part, pipe, w, F, lage, pi = k.part, k.pipe, k.w, k.FARBE, k.lage, k.pi

	-- ================================================================
	-- Haupttor (X -14..14, Z 68..80, Höhe 20)
	-- ================================================================
	do
		local m = k.neuesModell("Haupttor")
		k.bauteil("Maultor", lage(0, 0, 77, pi), function()
			w.kasten("PfeilerWest", -14, -10, 0, 18, 74, 80, F.rot, "Brick")
			w.kasten("PfeilerOst", 10, 14, 0, 18, 74, 80, F.rot, "Brick")
			w.kasten("TorbogenOben", -14, 14, 14, 20, 75, 79, F.rotHell, "Wood", true)
			for _, i in { -1, 1 } do
				w.ei("Auge", i * 5, 18, 74.8, 3, 3, 1, F.elfenbein, "Wood")
			end
		end)
		-- Der deutsche Name steht vorn am Zylinder, der französische hängt auf der Rückseite
		k.schildpaar(
			"Tor",
			"HASANS KIRMES",
			"LA FÊTE FORAINE DE HASAN",
			lage(-0.6, 23.4, 73.5, pi) * C.Angles(0, 0, -0.16),
			lage(0, 17.2, 79.4),
			{ 1.15, 1.15, 1 }
		)
		-- Torflügel, leicht angelehnt
		for _, s in { -1, 1 } do
			local _, alt = k.drehmodell(s < 0 and "TorfluegelLinks" or "TorfluegelRechts", s * 9.75, 6.8, 78.9, "y", m)
			local cf = lage(s * 9.75, 0.15, 78.9, s < 0 and -0.22 or pi + 0.3)
			k.bauteil("Torblatt", cf, function()
				local p = part("Gitter", 0, 0, 0, 9.7, 13, 0.25, F.eisen, "CorrodedMetal", true)
				p.CFrame = cf * C.new(4.9, 6.7, 0)
			end, nil, s < 0 and "TorblattLinks" or "TorblattRechts")
			k.setzeRaum(alt)
		end
		k.versteck("Torwaechterbude", 11.5, 70.5, -pi / 2, F.holzAlt)
		k.mark("MonsterWeg", 0, 71, 3)
		k.mark("MonsterWeg", -6, 70, 3)
		-- Glut in den Augen und eine rote Lampe im Rachen
		for _, i in { -1, 1 } do
			local b = w.ei("Augenglut", i * 4.6, 18, 75.05, 0.5, 0.5, 0.2, F.gluehRot, "Neon")
			b.CastShadow = false
		end
		k.light(w.ei("Torlampe", 0, 14.6, 77.6, 0.5, 0.5, 0.5, F.gluehRot, "Neon"), F.gluehRot, 26, 1.1, false)
		local vorn = part("Torlicht", 0, 9, 66, 0.2, 0.2, 0.2, F.dunkel, "SmoothPlastic", true)
		vorn.Transparency = 1
		k.light(vorn, F.gluehWarm, 30, 0.55, false)
	end

	-- ================================================================
	-- Kassenhaus (X -21..-11, Z 53..63, Höhe 11), der Schalter zeigt nach Osten zum Startplatz
	-- ================================================================
	do
		local m = k.neuesModell("Kassenhaus")
		k.bauteil("Kassenbau", lage(-16, 0, 58, pi / 2), function()
			w.kasten("Sockel", -21, -11, 0, 3.6, 53, 63, F.rot, "Wood")
			w.kasten("Rueckwand", -21, -20.2, 3.6, 10.2, 53, 63, F.holzAlt, "Wood")
			w.kasten("Nordwand", -21, -11, 3.6, 10.2, 53, 53.8, F.holzAlt, "Wood")
			w.kasten("Suedwand", -21, -11, 3.6, 10.2, 62.2, 63, F.holzAlt, "Wood")
			w.kasten("Dach", -22, -10, 10.2, 11, 52, 64, F.rotHell, "Wood", true)
			w.kasten("Zahlbrett", -11.4, -10.2, 3.4, 3.7, 53, 63, F.elfenbein, "Marble", true)
		end)
		k.schildpaar(
			"Kasse",
			"KASSE",
			"CAISSE",
			lage(-10.0, 9.1, 58, pi / 2),
			lage(-10.75, 1.9, 58, pi / 2),
			{ 0.72, 0.72, 0.8 }
		)
		-- Der Kassierer sitzt reglos hinter dem Gitter. Nur sein Gesicht kann sich drehen.
		local sitz = lage(-13.6, 3.7, 58, pi / 2)
		k.bauteil("Sitzpuppe", sitz, k.klotz(F.blauGrau, "Fabric", 0.6))
		local kopf = (sitz * C.new(0, 2.62, 0.1)).Position
		local _, alt = k.drehmodell("KassiererGesicht", kopf.X, kopf.Y, kopf.Z, "y", m)
		k.maske(1, sitz * C.new(0, 2.6, 0.52) * C.Angles(0.05, 0, 0.09), 1.3)
		k.setzeRaum(alt)
		k.maske(4, lage(-20, 7.4, 55.2, pi / 2), 1.2)
		k.maske(2, lage(-20, 7.7, 61, pi / 2), 1.1)
		-- 4 SpielerStart vor dem Kassenhaus + echte SpawnLocations
		for i, sp in { { -6, 55 }, { -6, 61 }, { -2, 55 }, { -2, 61 } } do
			k.mark("SpielerStart", sp[1], sp[2], 3, { Nr = i })
			local spawn = k.neu("SpawnLocation", "Startpunkt_" .. i)
			spawn.Size = V(3.5, 0.2, 3.5)
			spawn.CFrame = C.new(sp[1], 0.1, sp[2])
			spawn.Transparency = 1
			spawn.Anchored = true
			spawn.CanCollide = false
			spawn.Neutral = true
			spawn.Duration = 0
		end
		-- 4 Taschenlampen auf dem Zahlbrett, achtlos hingelegt
		for i, lz in { 54.6, 56.8, 59.0, 61.2 } do
			local cf = lage(-10.75, 3.76, lz, ({ 1.2, 1.9, 1.45, 4.4 })[i])
			k.bauteil("Taschenlampe", cf, k.klotz(F.dunkel, "Metal"), 1, "Taschenlampe_" .. i)
			k.mark("Lampenplatz", -10.8, lz, 4.2, { Nr = i })
		end
		k.zettel(-10.8, 62.2, 3.8, 1)
		k.mark("MonsterWeg", -6, 58, 3)
		pipe(-11.6, 9.3, 58, 1.2, 0.06, "y", F.dunkel, "SmoothPlastic", true)
		k.light(w.ei("Kassenbirne", -11.6, 8.6, 58, 0.34, 0.44, 0.34, F.gluehWarm, "Neon"), F.gluehWarm, 24, 1, false)
	end

	-- ================================================================
	-- Riesenrad (X -22..22, Z -66..-46, Höhe 60)
	-- ================================================================
	do
		local m = k.neuesModell("Riesenrad")
		w.kasten("Plattform", -22, 22, 0, 0.12, -66, -46, F.pflaster, "Concrete")
		-- Zwei Böcke, weit außen, sodass man mittig unter dem Rad durchläuft
		for _, sx in { -10, 10 } do
			k.bauteil("Radbock", lage(sx, 0, -56, sx < 0 and 0 or pi), function()
				w.strecke("StuetzeVorn", sx, 0, -48, sx, 34, -56, 1.6, F.rost, "CorrodedMetal", false, false)
				w.strecke("StuetzeHinten", sx, 0, -64, sx, 34, -56, 1.6, F.rost, "CorrodedMetal", false, false)
			end)
		end
		-- Drehbares Rad. Die Gondeln hängen als eigene Gruppen daran, das Spiel hält sie beim Drehen gerade.
		local _, alt = k.drehmodell("RiesenradRad", 0, 34, -56, "x", m)
		local mitte = C.new(0, 34, -56)
		k.bauteil("Radnabe", mitte, k.klotz(F.rost, "CorrodedMetal", 0.5))
		for i = 0, 11 do
			local a = i * pi / 6
			local y, z = 34 + k.sin(a) * 23, -56 + k.cos(a) * 23
			k.bauteil("Radsegment", mitte * C.Angles(pi / 2 - a, 0, 0), function()
				for _, x in { -3, 3 } do
					w.strecke("Speiche", x, 34, -56, x, y, z, 0.5, F.rost, "CorrodedMetal", true)
				end
			end)
			-- jede Gondel hängt etwas anders
			local cf = C.new(0, y, z) * C.Angles(0.05 * k.sin(i * 2.3), 0.5 * k.sin(i * 1.7), 0.06 * k.cos(i * 3.1))
			k.bauteil("Gondel", cf, function()
				local g = part("Korb", 0, 0, 0, 3.6, 2, 3.6, i % 2 == 0 and F.blauGrau or F.rot, "Metal", true)
				g.CFrame = cf * C.new(0, -3.9, 0)
				local d = part("Schirm", 0, 0, 0, 4, 0.4, 4, F.elfenbein, "Fabric", true)
				d.CFrame = cf * C.new(0, -1, 0)
			end, nil, "Gondel_" .. (i + 1))
			if i == 10 then
				-- Hier sitzt jemand und schaut zum Karussell
				k.puppe(true, 1, cf * C.new(0, -3.6, -0.75), 0.68)
			end
		end
		-- Ein paar Birnen am Radkranz glimmen noch, die übrigen sind durchgebrannt
		for i = 0, 23 do
			if i * 7 % 5 < 3 then
				local a = (i + 0.35) * pi / 12
				local seite = i % 3 == 0 and -1 or 1
				local b = w.ei(
					"Radbirne",
					seite * 3.5,
					34 + k.sin(a) * 23,
					-56 + k.cos(a) * 23,
					0.5,
					0.5,
					0.5,
					F.gluehWarm,
					"Neon"
				)
				b.CastShadow = false
			end
		end
		local nabe = w.ei("Nabenlampe", 2.9, 35.6, -53.4, 0.6, 0.6, 0.6, F.gluehWarm, "Neon")
		nabe.CastShadow = false
		k.light(nabe, F.gluehWarm, 44, 1.4, false)
		k.setzeRaum(alt)
		k.bauteil("Schaltpult", lage(0, 0.1, -47.2), function()
			local kasten = w.kasten("Chipkasten", -2.2, 2.2, 0, 4.6, -48, -46.4, F.eisen, "Metal")
			kasten:SetAttribute("Zweck", "Chipkasten")
		end)
		k.schildpaar("Rad", "RIESENRAD", "GRANDE ROUE", lage(-14, 9.6, -48.1), lage(14, 9.6, -48.1), { 0.95, 1, 1 })
		for _, x in { -17.5, -10.6, 10.6, 17.5 } do
			pipe(x, 5, -48.4, 10, 0.22, "y", F.eisen, "CorrodedMetal", true)
		end
		k.versteck("Steuerhaus", -18.5, -50, 0, F.blauGrau)
		k.versteck("Materialschrank", 18.5, -50, 0, F.rost)
		k.mark("MonsterWeg", -14, -56, 3)
		k.mark("MonsterWeg", 14, -56, 3)
		k.mark("MonsterWeg", 0, -42, 3)
		w.strecke("Lampenarm", 0, 5, -47.4, 0, 7.7, -46.5, 0.1, F.eisen, "Metal", true)
		k.light(w.ei("Radlampe", 0, 7.5, -46.2, 0.4, 0.5, 0.4, F.gluehWarm, "Neon"), F.gluehWarm, 28, 0.9, false)
		for _, x in { -14, 14 } do
			w.strecke("Schildarm", x, 10.6, -48.1, x, 11.5, -47, 0.09, F.eisen, "Metal", true)
			k.light(w.ei("Schildbirne", x, 11.2, -47, 0.3, 0.36, 0.3, F.gluehWarm, "Neon"), F.gluehWarm, 20, 0.5, false)
		end
	end
end
