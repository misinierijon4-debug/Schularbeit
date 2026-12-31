-- Alles in der Karte, was man zusammen macht (plan-lobby-und-duo.md). Wird nach dem Anbau gebaut.
-- Die Regeln dazu stehen in src/server/Hebetor.luau, Tresor.luau und Kurbeln.luau.
local r = require("@lune/roblox")
local C = r.CFrame
local rgb = r.Color3.fromRGB

return function(b)
	local part, pipe, neu, map = b.part, b.pipe, b.neu, b.map
	local w = require("./anbauwerkzeug")(b)
	local kasten = w.kasten
	local ROST, STAHL, DUNKEL, BETON = w.ROST, w.STAHL, w.DUNKEL, w.BETON
	local HOLZ = rgb(62, 40, 27)
	local vorher = b.raum()
	local function tag(p, name)
		p:AddTag(name)
		return p
	end
	-- Kette aus kurzen Gliedern, abwechselnd gedreht
	local function kette(x, z, von, bis)
		for y = von, bis, 0.62 do
			local quer = math.floor((y - von) / 0.62 + 0.5) % 2 == 0
			part(
				"Kettenglied",
				x,
				y + 0.31,
				z,
				quer and 0.3 or 0.1,
				0.56,
				quer and 0.1 or 0.3,
				ROST,
				"CorrodedMetal",
				true
			)
		end
	end

	------------------------------------------------------------------ Kammer hinter dem schweren Rolltor
	-- Sie füllt den Hohlraum unter dem Büro. Die Öffnung in der Mauer steht in karte/anbau.luau
	b.raum(map.Treppenhaus)
	local M, Z = -110, 6 -- Mitte der Öffnung
	tag(kasten("Boden", -125, -99.5, -1, 0, -20, 6, rgb(60, 55, 48), "Concrete"), "Kammer")
	w.wand("z", -100, -20, 6, 0, 11, nil, { unten = { rgb(70, 64, 54), "Concrete" }, hoch = 11 }, {})
	local tor =
		tag(kasten("Hebetor", M - 4, M + 4, 0, 10, Z - 0.3, Z + 0.3, rgb(66, 62, 56), "DiamondPlate"), "Hebetor")
	assert(tor.CanCollide)
	for i = 0, 5 do
		local y = 0.9 + i * 1.7
		tag(
			kasten("Lamelle", M - 4, M + 4, y, y + 0.14, Z - 0.38, Z + 0.38, ROST, "CorrodedMetal", true),
			"HebetorTeil"
		)
	end
	tag(
		kasten("Kante", M - 4, M + 4, 0, 0.42, Z - 0.42, Z + 0.42, rgb(122, 92, 28), "CorrodedMetal", true),
		"HebetorTeil"
	)
	-- Innen hat jemand am Tor gekratzt
	for i = 0, 9 do
		local x = M - 2.6 + (i % 5) * 0.34 + math.floor(i / 5) * 3.1
		local lang = w.zufall(1.1, 2.4)
		local p = tag(
			part("Kratzer", x, 3.5 - lang / 2 + 1, Z - 0.32, 0.06, lang, 0.05, rgb(142, 132, 116), "Metal", true),
			"HebetorTeil"
		)
		p.CFrame *= C.Angles(0, 0, w.zufall(-0.1, 0.16))
	end
	-- Kettenzug rechts neben dem Tor: Hier steht, wer es hochhält
	local kx = M + 5.4
	part("Halterung", kx, 10.3, Z + 0.85, 1.7, 0.7, 0.7, STAHL, "CorrodedMetal", true)
	pipe(kx, 10.2, Z + 1.2, 0.35, 1.5, "z", ROST)
	pipe(kx, 10.2, Z + 1.42, 0.12, 0.6, "z", DUNKEL)
	kette(kx - 0.62, Z + 1.2, 2.2, 9.8)
	kette(kx + 0.62, Z + 1.2, 4.4, 9.8)
	tag(
		part("Kettengriff", kx - 0.62, 4.6, Z + 1.2, 0.5, 1.3, 0.5, rgb(150, 116, 62), "CorrodedMetal", true),
		"Kettenzug"
	)
	for i = 0, 2 do
		w.schmutz(kx, 0.03 + i * 0.002, Z + 3.2, 3.4 - i * 0.6, 3.2 - i * 0.5, "Top", rgb(16, 10, 7), 0.1)
	end
	-- Schild mit schwachem Notlicht und Warntafel
	local schild = part("Schild", M, 11.5, Z + 0.86, 6.6, 1.25, 0.12, rgb(36, 52, 46), "Metal", true)
	b.sign(schild, "ERSATZTEILE", "Back", true)
	schild.Aufschrift.Text.TextColor3 = rgb(128, 158, 134)
	local licht = neu("PointLight", "Licht", schild)
	licht.Color, licht.Range, licht.Brightness = rgb(153, 219, 182), 15, 0.5
	local warnung = part("Warntafel", M - 6.4, 5.4, Z + 0.7, 3, 2.2, 0.1, rgb(122, 92, 28), "CorrodedMetal", true)
	b.sign(warnung, "ZU SCHWER\nFÜR EINEN", "Back")
	warnung.Aufschrift.Text.TextColor3 = rgb(24, 17, 12)
	-- Hebel innen, legt das Tor für immer fest
	part("Hebelplatte", kx, 4.2, Z - 0.72, 1.3, 2.6, 0.3, STAHL, "CorrodedMetal", true)
	w.strecke("Hebelarm", kx, 4.2, Z - 0.9, kx, 5.3, Z - 1.7, 0.22, ROST, "Metal", true)
	tag(w.ei("Hebelgriff", kx, 5.35, Z - 1.75, 0.55, 0.55, 0.55, rgb(140, 28, 18), "Metal"), "Torhebel")
	-- Drinnen: Regale mit Ersatzteilen an zwei Wänden
	local function regal(x1, x2, z1, z2)
		w.sperre(kasten("Regalkern", x1, x2, 0, 8, z1, z2, STAHL))
		for _, x in { x1 + 0.1, x2 - 0.1 } do
			for _, z in { z1 + 0.1, z2 - 0.1 } do
				part("Holm", x, 4, z, 0.2, 8, 0.2, ROST, "CorrodedMetal", true)
			end
		end
		local laengsX = x2 - x1 > z2 - z1
		for y = 0.4, 6.4, 2 do
			kasten("Regalboden", x1, x2, y, y + 0.14, z1, z2, HOLZ, "WoodPlanks", true)
			local a, ende = (laengsX and x1 or z1) + 0.3, (laengsX and x2 or z2) - 0.3
			while a < ende - 1.4 do
				local lang = math.min(w.zufall(1.3, 2.6), ende - a)
				if w.zufall(0, 1) > 0.22 then
					local h, farbe = w.zufall(0.8, 1.6), w.ton(rgb(84, 66, 46), 0.3)
					if laengsX then
						kasten(
							"Kiste",
							a,
							a + lang,
							y + 0.14,
							y + 0.14 + h,
							z1 + 0.25,
							z2 - 0.25,
							farbe,
							"Cardboard",
							true
						)
					else
						kasten(
							"Kiste",
							x1 + 0.25,
							x2 - 0.25,
							y + 0.14,
							y + 0.14 + h,
							a,
							a + lang,
							farbe,
							"Cardboard",
							true
						)
					end
				end
				a += lang + 0.25
			end
		end
	end
	regal(-124.3, -122.1, -17.5, 3.5)
	regal(-120.5, -103, -19.4, -17.2)
	-- Strichliste an der Ostwand: Hier war jemand sehr lange eingesperrt
	for gruppe = 0, 5 do
		for i = 0, 4 do
			local z = -12 + (gruppe % 3) * 2.6 + math.min(i, 3) * 0.42
			local y = 5.6 - math.floor(gruppe / 3) * 1.9
			local p = part("Strich", -100.62, y, z, 0.04, 1.2, 0.09, rgb(168, 160, 140), nil, true)
			if i == 4 then
				p.CFrame = C.new(-100.63, y, z - 0.62) * C.Angles(1.1, 0, 0)
				p.Size = r.Vector3.new(0.04, 1.8, 0.09)
			end
		end
	end
	-- Ein kleiner Stuhl steht vor dem Tor, als hätte jemand gewartet
	part("Stuhlsitz", -104.6, 1.5, -6, 1.6, 0.2, 1.6, HOLZ, "Wood")
	part("Stuhllehne", -104.6, 2.7, -6.7, 1.6, 2.2, 0.2, HOLZ, "Wood", true)
	for _, dx in { -0.7, 0.7 } do
		for _, dz in { -0.7, 0.7 } do
			part("Stuhlbein", -104.6 + dx, 0.7, -6 + dz, 0.18, 1.4, 0.18, HOLZ, "Wood", true)
		end
	end
	-- Die Ersatzsicherung liegt im einzigen Lichtschein
	w.ei("Birne", -112, 9.4, -9, 0.6, 0.7, 0.6, rgb(214, 150, 80), "Neon")
	w.strecke("Kabel", -112, 9.7, -9, -112, 11, -9, 0.07, DUNKEL, nil, true)
	local schein = neu("PointLight", "Schein", part("Fassung", -112, 9.9, -9, 0.4, 0.4, 0.4, DUNKEL, nil, true))
	schein.Color, schein.Range, schein.Brightness = rgb(255, 176, 96), 13, 0.55
	part("Palette", -112, 0.2, -9, 3.4, 0.36, 3.4, BETON, "WoodPlanks", true)
	b.mark("Kammerplatz", -112, -9, 1)

	------------------------------------------------------------------ Tresor im Büro des Direktors
	b.raum(map["Büro"])
	local tx, ty = -110, 12
	local STAHLGRUEN, INNEN = rgb(44, 54, 48), rgb(26, 28, 26)
	kasten("Tresorwand", tx - 2.5, tx - 2.1, ty, ty + 6, 2.7, 5.5, STAHLGRUEN, "Metal")
	kasten("Tresorwand", tx + 2.1, tx + 2.5, ty, ty + 6, 2.7, 5.5, STAHLGRUEN, "Metal")
	kasten("Tresorwand", tx - 2.1, tx + 2.1, ty + 5.6, ty + 6, 2.7, 5.5, STAHLGRUEN, "Metal")
	kasten("Tresorwand", tx - 2.1, tx + 2.1, ty, ty + 0.5, 2.7, 5.5, STAHLGRUEN, "Metal")
	kasten("Tresorwand", tx - 2.1, tx + 2.1, ty + 0.5, ty + 5.6, 5.2, 5.5, INNEN, "Metal")
	kasten("Tresorfach", tx - 2.1, tx + 2.1, ty + 1.55, ty + 1.75, 2.9, 5.2, STAHL, "Metal")
	for i = 0, 2 do -- alte Papiere unten im Fach
		local p = part(
			"Akte",
			tx - 1 + i,
			ty + 0.62 + i * 0.05,
			4.1,
			1.2,
			0.16,
			1.5,
			w.ton(rgb(134, 121, 94), 0.2),
			"Fabric",
			true
		)
		p.CFrame *= C.Angles(0, w.zufall(-0.4, 0.4), 0)
	end
	local tuer = neu("Model", "Tresortuer", b.raum())
	b.raum(tuer)
	tuer.PrimaryPart = kasten("Tresorplatte", tx - 2.5, tx + 2.5, ty + 0.05, ty + 5.95, 2.25, 2.68, STAHLGRUEN, "Metal")
	tuer:AddTag("Tresortuer")
	kasten(
		"Tresorrahmen",
		tx - 2.1,
		tx + 2.1,
		ty + 0.5,
		ty + 5.5,
		2.17,
		2.26,
		w.ton(STAHLGRUEN, 0.3),
		"CorrodedMetal",
		true
	)
	pipe(tx, ty + 2.3, 2.05, 0.3, 1.7, "z", w.MESSING)
	pipe(tx, ty + 2.3, 1.9, 0.3, 0.5, "z", DUNKEL)
	for i = 0, 2 do
		local p = part("Speiche", tx, ty + 2.3, 1.82, 0.16, 2.1, 0.16, w.MESSING, "Metal", true)
		p.CFrame *= C.Angles(0, 0, i * math.pi / 3)
	end
	for i = 0, 3 do -- vier Räder für die vier Bilder
		pipe(tx - 1.35 + i * 0.9, ty + 4.5, 2.08, 0.24, 0.72, "z", rgb(120, 108, 82))
		pipe(tx - 1.35 + i * 0.9, ty + 4.5, 1.98, 0.1, 0.4, "z", DUNKEL)
	end
	for _, y in { 1.1, 4.9 } do
		pipe(tx - 2.5, ty + y, 2.3, 0.9, 0.34, "y", ROST)
	end
	b.raum(map["Büro"])
	tag(w.sperre(part("Tresorpunkt", tx, ty + 3, 2, 0.3, 0.3, 0.3, STAHL, nil, true)), "Tresor")
	-- Das Bild hing davor, jetzt lehnt es daneben an der Wand
	local rahmen = part("Bilderrahmen", tx + 5.2, ty + 1.9, 5, 3.4, 3.8, 0.2, w.MESSING, "Wood", true)
	rahmen.CFrame *= C.Angles(-0.13, 0, 0)
	local bild = part("Porträt", tx + 5.2, ty + 1.9, 4.88, 2.9, 3.3, 0.08, rgb(38, 28, 22), "Fabric", true)
	bild.CFrame *= C.Angles(-0.13, 0, 0)
	w.schmutz(tx + 5.2, ty + 2.2, 4.72, 1.7, 2.2, "Front", rgb(150, 120, 90), 0.35)

	------------------------------------------------------------------ Tafel im Labor
	-- Ohne Bilder: Die zeichnet nur der Bildschirm dessen, der davorsteht (client/Tresor.luau)
	b.raum(map.Labor)
	part("Tafelrahmen", -96, 5.6, -90.85, 11.4, 5.4, 0.2, HOLZ, "Wood", true)
	tag(part("Kreidetafel", -96, 5.6, -91, 10.8, 4.8, 0.14, rgb(28, 38, 33), "Slate", true), "Zeichentafel")
	part("Ablage", -96, 3.05, -91.25, 10.8, 0.14, 0.5, HOLZ, "Wood", true)
	for i = 0, 4 do
		pipe(-99 + i * 1.3, 3.2, -91.25, w.zufall(0.3, 0.7), 0.14, "x", rgb(196, 190, 176))
	end

	------------------------------------------------------------------ Drei kleine Plätze mehr am Sicherungskasten
	-- Unsichtbar, solange weniger Spieler da sind. Die drei großen stehen in raeume/strom.luau
	b.raum(map.Stromraum)
	for i = 4, 6 do
		local z = 5 + (i - 5) * 2.5
		part("Reservefach", 77.4, 1.3, z, 0.16, 1.5, 1.9, ROST, "CorrodedMetal", true)
		part("Reserveboden", 77.3, 1.3, z, 0.1, 1.2, 1.6, DUNKEL, nil, true)
		part("Sockel" .. i, 77.05, 1.3, z, 0.6, 1, 1.2, rgb(30, 29, 28), nil, true)
	end

	------------------------------------------------------------------ Zwei Kurbeln am Haupttor
	b.raum(map.Eingang)
	for _, seite in { -1, 1 } do
		local x, y = seite * 8.85, 4.1
		part("Kurbelplatte", x, y, 29.42, 1.9, 3.4, 0.18, STAHL, "DiamondPlate", true)
		part("Getriebe", x, y, 29.12, 1.15, 1.7, 0.5, DUNKEL, "Metal", true)
		pipe(x, y, 28.75, 0.5, 0.36, "z", w.MESSING)
		tag(part("Kurbelnabe", x, y, 28.5, 0.5, 0.5, 0.2, w.MESSING, "Metal", true), "Kurbel")
		-- Rad aus acht Bogenstücken mit vier Speichen und einem Griff
		for i = 0, 7 do
			local a, e = i * math.pi / 4, (i + 1) * math.pi / 4
			local x1, y1 = x + 1.05 * math.cos(a), y + 1.05 * math.sin(a)
			local x2, y2 = x + 1.05 * math.cos(e), y + 1.05 * math.sin(e)
			tag(w.strecke("Radkranz", x1, y1, 28.45, x2, y2, 28.45, 0.2, ROST, "Metal"), "Kurbelrad")
		end
		for i = 0, 1 do
			local p = tag(part("Radspeiche", x, y, 28.45, 0.14, 2.1, 0.14, ROST, "Metal", true), "Kurbelrad")
			p.CFrame *= C.Angles(0, 0, i * math.pi / 2)
		end
		tag(pipe(x + 0.74, y + 0.74, 28.1, 0.7, 0.26, "z", rgb(140, 28, 18)), "Kurbelrad")
		w.schmutz(x, 0.03, 27, 2.8, 2.6, "Top", rgb(16, 10, 7), 0.1)
	end

	b.raum(vorher)
end
