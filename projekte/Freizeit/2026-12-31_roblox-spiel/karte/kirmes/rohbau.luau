-- Baut alle 9 übrigen Bereiche von Hasans Kirmes als begehbaren Rohbau
-- mit exakten Planmaßen, Rundwegen, Drehteilen und allen Marken aus plan-kirmes.md.
local r = require("@lune/roblox")
local C, V = r.CFrame, r.Vector3.new
local rgb = r.Color3.fromRGB

return function(k)
	local part, pipe, w, F = k.part, k.pipe, k.w, k.FARBE

	-- Hilfsfunktion: Wandschild auf einer Fläche
	local function schild(name, x, y, z, breite, hoch, text, face, lit)
		local quer = (face == "Left" or face == "Right")
		local p = part(name, x, y, z, quer and 0.24 or breite, hoch, quer and breite or 0.24, F.holzAlt, "Wood", true)
		k.sign(p, text, face, lit, F.elfenbein)
		return p
	end

	-- Hilfsfunktion: Hübsches einfaches Dach / Decke
	local function dach(x1, x2, z1, z2, y, farbe, mat)
		return w.kasten("Decke", x1, x2, y, y + 0.8, z1, z2, farbe or F.holzAlt, mat or "Wood", true)
	end

	-- Hilfsfunktion: Zettel auf Tisch oder Boden
	local function zettel(x, z, y, nr)
		local p = part("Zettel", x, y or 0.14, z, 0.9, 0.04, 1.2, F.elfenbein, "Fabric", true)
		p.CFrame *= C.Angles(0, nr * 0.6, 0)
		k.mark("Zettelplatz", x, z, (y or 0.14) + 1.4, { Nr = nr })
		return p
	end

	-- ================================================================
	-- 1. Haupttor (X -14..14, Z 68..80, Höhe 20)
	-- ================================================================
	do
		local m = k.neuesModell("Haupttor")
		-- Zwei massive Seitenpfeiler mit Platz für die breite Öffnung (X -10..10 = 20 breit, 14 hoch)
		w.kasten("PfeilerWest", -14, -10, 0, 18, 74, 80, F.rot, "Brick")
		w.kasten("PfeilerOst", 10, 14, 0, 18, 74, 80, F.rot, "Brick")
		-- Torbogen oben (als Rohbau des lachenden Mauls, ab Y = 14)
		w.kasten("TorbogenOben", -14, 14, 14, 20, 75, 79, F.rotHell, "Wood", false)
		schild("Torschild", 0, 17, 74.8, 18, 3.2, "HASANS KIRMES", "Front", false)
		-- Bewegliche Torflügel (stehen offen? Nein, leicht angelehnt/zu, aber als Fluchtmarken gekennzeichnet)
		local links, alt = k.drehmodell("TorfluegelLinks", -10, 6.8, 77, "y", m)
		local flL = w.kasten("FluegelL", -9.9, -0.1, 0.2, 13.6, 76.7, 77.3, F.eisen, "CorrodedMetal", true)
		flL.Name = "TorblattLinks"
		k.setzeRaum(alt)
		local rechts
		rechts, alt = k.drehmodell("TorfluegelRechts", 10, 6.8, 77, "y", m)
		local flR = w.kasten("FluegelR", 0.1, 9.9, 0.2, 13.6, 76.7, 77.3, F.eisen, "CorrodedMetal", true)
		flR.Name = "TorblattRechts"
		k.setzeRaum(alt)
		-- Sperre im Tor-Durchgang erst in Etappe 2 (Fluchtweg-Prüfung muss durchlaufen können)
		local _ = links
		local _ = rechts
		k.versteck("Torwaechterbude", 11.5, 70.5, -k.pi / 2, F.holzAlt)
		k.mark("MonsterWeg", 0, 71, 3)
		k.mark("MonsterWeg", -6, 70, 3)
		k.light(w.ei("Torlampe", 0, 13.6, 74.2, 0.7, 0.7, 0.7, F.gluehRot, "Neon"), F.gluehRot, 26, 0.9, false)
	end

	-- ================================================================
	-- 2. Kassenhaus (X -21..-11, Z 53..63, Höhe 11)
	-- ================================================================
	do
		k.neuesModell("Kassenhaus")
		w.kasten("Sockel", -21, -11, 0, 3.6, 53, 63, F.rot, "Wood")
		w.kasten("Rueckwand", -21, -20.2, 3.6, 10.2, 53, 63, F.holzAlt, "Wood")
		w.kasten("Nordwand", -21, -11, 3.6, 10.2, 53, 53.8, F.holzAlt, "Wood")
		w.kasten("Suedwand", -21, -11, 3.6, 10.2, 62.2, 63, F.holzAlt, "Wood")
		dach(-22, -10, 52, 64, 10.2, F.rotHell, "Wood")
		-- Kassenscheibe / Tresen nach Osten zum Startplatz
		local tresen = w.kasten("Tresen", -11.4, -10.2, 3.4, 3.7, 53, 63, F.elfenbein, "Marble", true)
		tresen.Name = "Zahlbrett"
		schild("Kassenschild", -10.8, 9.6, 58, 7.2, 1.4, "KASSE", "Right", false)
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
		-- 4 Taschenlampenplätze auf dem Kassen-Tresen
		for i, lz in { 54.6, 56.8, 59.0, 61.2 } do
			local p = pipe(-10.8, 3.9, lz, 1.6, 0.45, "z", F.dunkel, "Metal", true)
			p.Name = "Taschenlampe_" .. i
			k.mark("Lampenplatz", -10.8, lz, 4.2, { Nr = i })
		end
		zettel(-10.8, 62.2, 3.75, 1)
		k.mark("MonsterWeg", -6, 58, 3)
		k.light(w.ei("Kassenbirne", -10.2, 8.6, 58, 0.6, 0.7, 0.6, F.gluehWarm, "Neon"), F.gluehWarm, 24, 0.85, false)
	end

	-- ================================================================
	-- 3. Riesenrad (X -22..22, Z -66..-46, Höhe 60)
	-- ================================================================
	do
		local m = k.neuesModell("Riesenrad")
		w.kasten("Plattform", -22, 22, 0, 0.4, -66, -46, F.pflaster, "Concrete")
		-- Zwei Stützböcke links/rechts (A-Form, weit außen sodass man mittig drunter durchläuft!)
		for _, sx in { -10, 10 } do
			w.strecke("StuetzeVorn", sx, 0, -48, sx, 34, -56, 1.6, F.rost, "CorrodedMetal", false, false)
			w.strecke("StuetzeHinten", sx, 0, -64, sx, 34, -56, 1.6, F.rost, "CorrodedMetal", false, false)
		end
		-- Drehbares Rad (Dreht = true, Achse X)
		local rad, alt = k.drehmodell("RiesenradRad", 0, 34, -56, "x", m)
		for i = 0, 11 do
			local a = i * (2 * k.pi / 12)
			local ry, rz = 34 + k.sin(a) * 23, -56 + k.cos(a) * 23
			w.strecke("Speiche", -3, 34, -56, -3, ry, rz, 0.5, F.rost, "CorrodedMetal", true)
			w.strecke("Speiche", 3, 34, -56, 3, ry, rz, 0.5, F.rost, "CorrodedMetal", true)
			local gondel =
				part("Gondel", 0, ry - 1.5, rz, 4.6, 3.2, 3.2, i % 2 == 0 and F.blauGrau or F.rot, "Metal", true)
			gondel.Name = "Gondel_" .. (i + 1)
		end
		k.setzeRaum(alt)
		-- Chipkasten an der Vorderseite
		local kasten = w.kasten("Chipkasten", -2.2, 2.2, 0, 4.6, -48, -46.4, F.eisen, "Metal")
		schild("RiesenradSchild", 0, 5.4, -46.3, 9, 1.4, "RIESENRAD", "Back", false)
		kasten:SetAttribute("Zweck", "Chipkasten")
		-- 2 Verstecke an den Außenrändern
		k.versteck("Steuerhaus", -18.5, -50, 0, F.blauGrau)
		k.versteck("Materialschrank", 18.5, -50, 0, F.rost)
		k.mark("MonsterWeg", -14, -56, 3)
		k.mark("MonsterWeg", 14, -56, 3)
		k.mark("MonsterWeg", 0, -42, 3)
		k.light(w.ei("Radlampe", 0, 7.6, -46.2, 0.7, 0.7, 0.7, F.gluehWarm, "Neon"), F.gluehWarm, 28, 0.85, false)
	end

	-- ================================================================
	-- 4. Geisterbahn (X -84..-44, Z -34..14, Höhe 14)
	-- ================================================================
	do
		local m = k.neuesModell("Geisterbahn")
		w.kasten("Boden", -84, -44, -0.5, 0.05, -34, 14, F.asphalt, "Concrete")
		dach(-84, -44, -34, 14, 14, F.dunkel, "Slate")
		-- Außenwände mit 2 großen Zugängen (Ostseite zum Ring: Z = -20 und Z = 2, je 10 breit, 10 hoch)
		w.wand("x", -34, -84, -44, 0, 14) -- Nord
		w.wand("x", 14, -84, -44, 0, 14) -- Süd
		w.wand("z", -84, -34, 14, 0, 14) -- West
		w.wand("z", -44, -34, 14, 0, 14, { { m = -20, b = 10, h = 10 }, { m = 2, b = 10, h = 10 } }) -- Ost
		-- Innenwand bildet dunklen Rundweg + versteckte Umziehplätze hinter der Wand (vom Ring aus nicht einsehbar!)
		w.wand("z", -68, -26, 6, 0, 14)
		-- Schienen (Deko)
		for _, sx in { -57, -59 } do
			w.kasten("Schiene", sx - 0.15, sx + 0.15, 0.05, 0.25, -24, 4, F.eisen, "Metal", true)
		end
		-- Drehbare Geisterbahnwagen & Weiche
		local wagen, alt = k.drehmodell("Geisterbahnwagen", -58, 2.2, -10, "y", m)
		part("Wagenkoerper", -58, 1.8, -10, 4.0, 2.4, 5.2, F.rot, "Wood", true)
		k.setzeRaum(alt)
		local weiche
		weiche, alt = k.drehmodell("Weiche", -58, 0.5, -22, "y", m)
		part("Weichenhebel", -58, 2.0, -22, 0.4, 3.6, 0.4, F.messing, "Metal", true)
		k.setzeRaum(alt)
		local _ = wagen
		local _ = weiche
		schild("GeisterbahnSchild", -43.2, 11.6, -20, 10, 1.8, "GEISTERBAHN", "Right", false)
		k.versteck("Requisitenkiste", -79, -26, k.pi / 2, F.holzAlt)
		k.versteck("Ausgangsbude", -49, 8.5, k.pi, F.rot)
		k.mark("Chipplatz", -60, -2, 3, { Attraktion = "Geisterbahn" })
		-- 2 Umziehplätze hinter der Innenwand X = -68 (nicht einsehbar vom Ring!)
		k.mark("Umziehplatz", -75, -18, 3)
		k.mark("Umziehplatz", -75, -2, 3)
		zettel(-78, 8, 0.14, 3)
		k.pappfigur(9, -52, -26, -1.2)
		k.pappfigur(10, -76, -10, 1.5)
		k.mark("MonsterWeg", -52, -20, 3)
		k.mark("MonsterWeg", -52, 2, 3)
		k.mark("MonsterWeg", -76, -10, 3)
		k.light(w.ei("Bahnlampe1", -52, 12.2, -10, 0.6, 0.6, 0.6, F.gluehWarm, "Neon"), F.gluehWarm, 26, 0.75, false)
		k.light(w.ei("Bahnlampe2", -76, 12.2, -10, 0.6, 0.6, 0.6, F.gluehKalt, "Neon"), F.gluehKalt, 22, 0.6, false)
	end

	-- ================================================================
	-- 5. Spiegelkabinett (X 44..84, Z -34..6, Höhe 12)
	-- ================================================================
	do
		k.neuesModell("Spiegelkabinett")
		w.kasten("Boden", 44, 84, -0.5, 0.05, -34, 6, F.asphalt, "Marble")
		dach(44, 84, -34, 6, 12, F.dunkel, "Metal")
		-- Außenwände, 2 Zugänge an der Westseite zum Ring (Z = -24 und Z = -4, je 10 breit, 10 hoch)
		w.wand("x", -34, 44, 84, 0, 12)
		w.wand("x", 6, 44, 84, 0, 12)
		w.wand("z", 84, -34, 6, 0, 12)
		w.wand("z", 44, -34, 6, 0, 12, { { m = -24, b = 10, h = 10 }, { m = -4, b = 10, h = 10 } })
		-- Innen-Spiegelwand (dunkle Scheiben, keine echten Spiegel!) blockiert Sicht vom Ring zu den Umziehplätzen
		w.wand("z", 66, -26, -2, 0, 12)
		local scheibe = part("Dunkelspiegel", 65.4, 5.2, -20, 0.16, 9, 8, F.spiegel, "Glass", true)
		scheibe.Reflectance = 0.35
		scheibe.Transparency = 0.15
		schild("SpiegelSchild", 43.2, 10.6, -14, 12, 1.8, "SPIEGELKABINETT", "Left", false)
		k.versteck("Spiegelkabine", 79, -26, -k.pi / 2, F.blauGrau)
		k.versteck("Vorhangnische", 49, 0.5, k.pi, F.rot)
		k.mark("Chipplatz", 56, -14, 3, { Attraktion = "Spiegelkabinett" })
		-- 2 Umziehplätze hinter der Spiegelwand X = 66
		k.mark("Umziehplatz", 75, -18, 3)
		k.mark("Umziehplatz", 75, -8, 3)
		zettel(77, -28, 0.14, 4)
		k.pappfigur(11, 56, -24, 1.6)
		k.pappfigur(12, 74, -2, -1.5)
		k.mark("MonsterWeg", 54, -24, 3)
		k.mark("MonsterWeg", 54, -4, 3)
		k.mark("MonsterWeg", 74, -14, 3)
		k.light(w.ei("Spiegellampe1", 56, 10.8, -14, 0.6, 0.6, 0.6, F.gluehKalt, "Neon"), F.gluehKalt, 26, 0.7, false)
		k.light(w.ei("Spiegellampe2", 75, 10.8, -14, 0.6, 0.6, 0.6, F.gluehKalt, "Neon"), F.gluehKalt, 22, 0.55, false)
	end

	-- ================================================================
	-- 6. Autoscooter (X -84..-30, Z 26..66, Höhe 13)
	-- ================================================================
	do
		k.neuesModell("Autoscooter")
		w.kasten("Fahrbahn", -84, -30, -0.5, 0.1, 26, 66, F.eisen, "DiamondPlate")
		dach(-84, -30, 26, 66, 13, F.dunkel, "CorrodedMetal")
		-- Offene Pfeilerhalle mit geschlossener Rückwand hinten (um Umziehplatz vor Blick vom Ring zu schützen!)
		w.wand("z", -84, 26, 66, 0, 13)
		w.wand("x", 66, -84, -30, 0, 13)
		-- Vordere und nördliche Seite mit breiten Durchgängen
		w.wand("z", -30, 26, 66, 0, 13, { { m = 38, b = 12, h = 10 }, { m = 54, b = 12, h = 10 } })
		w.wand("x", 26, -84, -30, 0, 13, { { m = -52, b = 16, h = 10 } })
		-- Kurze Sichtschutz-Trennwand im Westen für Umziehplatz
		w.wand("z", -70, 38, 60, 0, 13)
		-- 4 einfache Scooterwagen (Deko mit Abstand für breite Wege!)
		for _, sc in { { -46, 40 }, { -60, 40 }, { -46, 52 }, { -60, 52 } } do
			part("Scooterwagen", sc[1], 1.3, sc[2], 4.2, 2.2, 6.0, F.rotHell, "SmoothPlastic", false)
		end
		schild("ScooterSchild", -29.2, 11.2, 46, 12, 1.8, "AUTOSCOOTER", "Right", false)
		k.versteck("Scooterhaeuschen", -79, 32, k.pi / 2, F.ocker)
		k.versteck("Fahrerstand", -35, 60.5, k.pi, F.blauGrau)
		k.mark("Chipplatz", -53, 46, 3, { Attraktion = "Autoscooter" })
		k.mark("Umziehplatz", -77, 48, 3)
		zettel(-75, 58, 0.14, 5)
		k.pappfigur(13, -38, 34, 0.7)
		k.mark("MonsterWeg", -38, 38, 3)
		k.mark("MonsterWeg", -38, 54, 3)
		k.mark("MonsterWeg", -66, 36, 3)
		k.light(w.ei("Scooterlampe", -53, 11.6, 46, 0.7, 0.7, 0.7, F.gluehWarm, "Neon"), F.gluehWarm, 30, 0.8, false)
	end

	-- ================================================================
	-- 7. Budengasse (X 30..84, Z 18..62, Höhe 11)
	-- ================================================================
	do
		k.neuesModell("Budengasse")
		w.kasten("Pflaster", 30, 84, -0.5, 0.05, 18, 62, F.kies, "Cobblestone")
		-- 2 Reihen Buden (Nordreihe Z = 22..30, Südreihe Z = 50..58) mit 20 Studs breiter Gasse dazwischen!
		for _, bz in { 26, 54 } do
			for _, bx in { 42, 58, 74 } do
				w.kasten(
					"Bude",
					bx - 5,
					bx + 5,
					0,
					9.2,
					bz - 4,
					bz + 4,
					(bx + bz) % 4 == 0 and F.rot or F.blauGrau,
					"Wood"
				)
			end
		end
		-- Schießbuden-Rückwand als Sichtschutz für Umziehplatz
		w.wand("z", 78, 32, 48, 0, 11)
		schild("SchiessbudeSchild", 58, 8.8, 30.2, 8, 1.4, "SCHIESSBUDE", "Back", false)
		schild("LosbudeSchild", 42, 8.8, 49.8, 8, 1.4, "LOSBUDE", "Front", false)
		schild("ZuckerSchild", 74, 8.8, 30.2, 8, 1.4, "ZUCKERWATTE", "Back", false)
		k.versteck("Losbude", 34.5, 56, k.pi / 2, F.rotHell)
		k.versteck("Zuckerwattestand", 79, 24, -k.pi / 2, F.elfenbein)
		k.mark("Chipplatz", 58, 40, 3, { Attraktion = "Budengasse" })
		k.mark("Umziehplatz", 81, 40, 3)
		zettel(66, 46, 0.14, 6)
		k.pappfigur(14, 34, 40, -1.6)
		k.mark("MonsterWeg", 36, 40, 3)
		k.mark("MonsterWeg", 58, 40, 3)
		k.mark("MonsterWeg", 72, 40, 3)
		k.light(w.ei("Budenlampe", 58, 9.5, 40, 0.6, 0.6, 0.6, F.gluehWarm, "Neon"), F.gluehWarm, 28, 0.8, false)
	end

	-- ================================================================
	-- 8. Zirkuszelt (X 42..74, Z -78..-46, Höhe 26)
	-- ================================================================
	do
		local m = k.neuesModell("Zirkuszelt")
		w.kasten("Boden", 42, 74, -0.5, 0.05, -78, -46, F.kies, "Sand")
		-- Zeltwände mit 2 großen Eingängen (Süd zum Ring: X = 58, West zum Riesenrad: Z = -62)
		w.wand("x", -78, 42, 74, 0, 14)
		w.wand("z", 74, -78, -46, 0, 14)
		w.wand("x", -46, 42, 74, 0, 14, { { m = 58, b = 12, h = 11 } })
		w.wand("z", 42, -78, -46, 0, 14, { { m = -62, b = 12, h = 11 } })
		-- Hohes Kegeldach (Rohbau aus gestuften Zylindern)
		pipe(58, 16, -62, 4, 31, "y", F.rot, "Fabric", true)
		pipe(58, 20.5, -62, 5, 18, "y", F.elfenbein, "Fabric", true)
		pipe(58, 24.2, -62, 3.6, 6, "y", F.rotHell, "Fabric", true)
		-- Bewegliche Scheinwerfer-Stange / Lampe (Dreht = true)
		local sw, alt = k.drehmodell("Scheinwerfer", 58, 11.5, -62, "y", m)
		local gehaeuse = part("Scheinwerferkopf", 58, 11.5, -62, 2.2, 1.8, 3.0, F.eisen, "Metal", true)
		k.light(gehaeuse, F.gluehWarm, 42, 1.3, true, "Bottom", 65)
		k.setzeRaum(alt)
		local _ = sw
		-- Trennwand hinten für Umziehplatz (nicht vom Ring einsehbar)
		w.wand("x", -66, 62, 74, 0, 12)
		schild("ZirkusSchild", 58, 12.2, -45.2, 10, 1.8, "ZIRKUSZELT", "Back", false)
		k.versteck("UnterDerBuehne", 47, -72.5, 0, F.holzAlt)
		k.mark("MonsterStart", 58, -56, 3)
		k.mark("Chipplatz", 58, -62, 3, { Attraktion = "Zirkuszelt" })
		k.mark("Umziehplatz", 68, -72, 3)
		k.pappfigur(15, 50, -54, 0.8)
		k.mark("MonsterWeg", 58, -50, 3)
		k.mark("MonsterWeg", 50, -62, 3)
		k.mark("MonsterWeg", 66, -62, 3)
	end

	-- ================================================================
	-- 9. Wagenburg (X -84..-40, Z -76..-46, Höhe 12)
	-- ================================================================
	do
		k.neuesModell("Wagenburg")
		w.kasten("Boden", -84, -40, -0.5, 0.05, -76, -46, F.kies, "Grass")
		-- Hasans Wohnwagen (Z = -71..-61, X = -78..-52) mit offener Abkürzung rundherum
		w.kasten("Wohnwagen", -78, -52, 1.6, 10.6, -71, -61, F.gruenAlt, "Wood")
		w.kasten("WohnwagenDach", -79, -51, 10.6, 11.6, -72, -60, F.elfenbein, "Metal", true)
		-- Kleiner Nebenwagen im Nordwesten
		w.kasten("Packwagen", -82, -70, 1.2, 8.8, -55, -47, F.holzAlt, "Wood")
		schild("WagenSchild", -65, 8.2, -60.8, 8, 1.4, "WAGENBURG", "Back", false)
		k.mark("MonsterStart", -58, -54, 3)
		-- Umziehplatz hinter dem Wohnwagen (von Ring aus verdeckt!)
		k.mark("Umziehplatz", -72, -75.5, 3)
		zettel(-50, -58, 0.14, 2)
		k.pappfigur(16, -46, -54, 1.1)
		k.mark("MonsterWeg", -46, -56, 3)
		k.mark("MonsterWeg", -62, -56, 3)
		k.mark("MonsterWeg", -46, -68, 3)
		k.light(w.ei("Wagenlampe", -51, 7.6, -62, 0.6, 0.6, 0.6, F.gluehWarm, "Neon"), F.gluehWarm, 24, 0.7, false)
	end
end
