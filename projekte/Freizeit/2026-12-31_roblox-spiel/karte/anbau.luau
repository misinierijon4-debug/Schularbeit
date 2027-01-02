-- Alter Flügel und Schokoladenkeller, Grundriss in anbau-plan.md. Wird von bauen.luau aufgerufen.
-- Fertig ausgebaut ist das Museum (museum.luau). Die übrigen Räume sind begehbare Rohbauten
-- mit einfacher Einrichtung als Platzhalter.
local r = require("@lune/roblox")
local C = r.CFrame
local rgb = r.Color3.fromRGB

return function(b)
	local part, pipe, neu, map = b.part, b.pipe, b.neu, b.map
	local w = require("./anbauwerkzeug")(b)
	local kasten, wand, marke = w.kasten, w.wand, w.marke
	local ROST, STAHL, DUNKEL, BETON, KAKAO = w.ROST, w.STAHL, w.DUNKEL, w.BETON, w.KAKAO
	local HOLZ = rgb(62, 40, 27)
	local KELLER, FLUSS = -14, -14.45
	local vorher = b.raum()

	-- Verkleidungen: Jeder Raum ist an seinen Wänden zu erkennen
	local ALT = {
		unten = { rgb(68, 78, 75), "Concrete" },
		oben = { rgb(108, 65, 50), "Brick" },
		leiste = { rgb(201, 177, 133), "Concrete" },
		hoch = 3.15,
	}
	local function art(basis, y, bis)
		local neuart = table.clone(basis)
		neuart.y, neuart.bis = y, bis
		return neuart
	end
	local MUSEUM = {
		unten = { rgb(74, 48, 33), "Wood" },
		oben = { rgb(118, 40, 34), "Fabric" },
		leiste = { rgb(92, 66, 36), "Wood" },
		hoch = 3.6,
		bis = 14,
	}
	local FLUR = {
		unten = { rgb(44, 66, 56), "Concrete" },
		oben = { rgb(118, 112, 92), "Concrete" },
		leiste = { rgb(30, 42, 37), "Concrete" },
		hoch = 5,
	}
	local BUERO = {
		unten = { HOLZ, "Wood" },
		oben = { rgb(44, 52, 40), "Fabric" },
		leiste = { rgb(84, 56, 32), "Wood" },
		hoch = 5,
		y = 12,
	}
	local PACK = { unten = { rgb(74, 72, 64), "Concrete" }, oben = { rgb(66, 74, 78), "CorrodedMetal" }, hoch = 6 }
	local LABOR = {
		unten = { rgb(150, 152, 140), "Marble" },
		oben = { rgb(118, 122, 112), "Concrete" },
		leiste = { rgb(48, 74, 66), "Marble" },
		hoch = 7,
	}
	local GRUFT = { unten = { rgb(44, 40, 35), "Cobblestone" }, oben = { rgb(58, 50, 43), "Slate" }, hoch = 3 }

	local function raum(name)
		local m = neu("Model", name, map)
		m:SetAttribute("Anbau", true)
		b.raum(m)
		return m
	end
	-- Unsichtbare Fläche, an der Stimmung.luau den Raum erkennt
	local function klima(x1, x2, z1, z2, y, name)
		local p = w.sperre(kasten("Raumfläche", x1, x2, y, y + 0.1, z1, z2, DUNKEL, nil, true))
		p:AddTag("Raum")
		p:SetAttribute("Klima", name)
	end
	local function boden(x1, x2, z1, z2, y, farbe, mat)
		return kasten("Boden", x1, x2, y - 1, y, z1, z2, farbe, mat)
	end
	local function decke(x1, x2, z1, z2, y, farbe, mat)
		return kasten("Decke", x1, x2, y, y + 1, z1, z2, farbe or STAHL, mat or "Concrete")
	end
	local function marken(tag, liste, hoehe)
		for _, v in liste do
			marke(tag, v[1], v[2], (v[3] or 0) + (hoehe or 3))
		end
	end
	local function zutat(name, x, z, y)
		marke("ZutatPlatz", x, z, y + 1.2):SetAttribute("Zutat", name)
	end
	-- Rohrstutzen in der Wand, aus dem später die Schokoladenwelle kommt
	local function wellenrohr(x, y, z, dx, dz)
		marke("WellenRohr", x + dx * 2.2, z + dz * 2.2, y, { x + dx * 9, z + dz * 9 })
		local achse = dx ~= 0 and "x" or "z"
		pipe(x + dx * 0.6, y, z + dz * 0.6, 1.4, 4.4, achse, ROST)
		pipe(x + dx * 1.1, y, z + dz * 1.1, 0.5, 5.2, achse, STAHL)
		pipe(x + dx * 1.36, y, z + dz * 1.36, 0.06, 3.7, achse, rgb(8, 6, 5)).Material = r.Enum.Material.SmoothPlastic
	end

	------------------------------------------------------------------ Museum
	local museum = raum("Museum")
	boden(-80, -30, -20, 30, 0, rgb(66, 50, 40), "Concrete")
	klima(-80, -30, -20, 30, 0, "Museum")
	decke(-80, -30, -20, 30, 14, rgb(52, 44, 38))
	wand("z", -30, -20, 30, 0, 16, { { m = 18 } }, MUSEUM, ALT)
	wand("x", -20, -80, -30, 0, 14, nil, ALT, MUSEUM)
	wand("x", 30, -80, -30, 0, 14, nil, MUSEUM, {})
	wand("z", -80, -20, 30, 0, 24, { { m = -14.5, b = 5, u = 5.8, h = 7, roh = true }, { m = 18 } }, FLUR, MUSEUM)
	w.tuerschild("z", -30, 18, 11.3, "00  /  EMPFANG", "08  /  MUSEUM")
	w.tuerschild("z", -80, 18, 11.3, "08  /  MUSEUM", "09  /  TREPPENHAUS")

	------------------------------------------------------------------ Treppenhaus
	raum("Treppenhaus")
	boden(-160, -80, 6, 30, 0, rgb(82, 78, 66), "Concrete")
	boden(-160, -125, -20, 6, 0, rgb(82, 78, 66), "Concrete")
	klima(-160, -80, 6, 30, 0, "Normal")
	klima(-160, -125, -20, 6, 0, "Normal")
	decke(-160, -80, 6, 30, 24)
	decke(-160, -125, -20, 6, 24)
	wand("x", 30, -160, -80, 0, 24, nil, FLUR, {})
	wand("z", -160, -20, 30, 0, 24, nil, {}, FLUR)
	-- Bei x = -110 liegt die Kammer hinter dem schweren Rolltor (karte/duo.luau)
	wand("x", 6, -125, -80, 0, 24, { { m = -110 }, { m = -88, u = 12 } }, art(BUERO, 12), FLUR)
	wand("z", -125, -20, 6, 0, 24, nil, FLUR, art(BUERO, 12))
	w.tuerschild("x", 6, -88, 23.2, "09  /  TREPPENHAUS", "12  /  DIREKTION")
	-- Treppe an der Südwand, oben ein Podest und eine Brücke zur Bürotür
	w.keil("Treppe", "x", -120, 0, -92, 12, 26, 7.5, BETON, "Concrete")
	w.stufen("x", -120, 0, -92, 12, 26, 7.5, rgb(74, 70, 60), "Concrete")
	kasten("Podest", -92, -84, 11.3, 12, 6.5, 29.5, BETON, "Concrete")
	kasten("Unterzug", -91.6, -91, 10.6, 11.3, 6.5, 29.5, ROST, "CorrodedMetal", true)
	kasten("Unterzug", -85, -84.4, 10.6, 11.3, 6.5, 29.5, ROST, "CorrodedMetal", true)
	w.gelaender(-120, 0, 22.2, -92, 12, 22.2)
	w.gelaender(-92, 12, 22.2, -92, 12, 6.6)
	w.gelaender(-84, 12, 29.4, -84, 12, 6.6)
	for _, x in { -91.6, -84.4 } do
		part("Pfeiler", x, 5.65, 22.4, 0.7, 11.3, 0.7, ROST, "CorrodedMetal")
	end
	-- Garderobe mit Schultaschen
	part("Garderobe", -142, 6.4, 29.2, 30, 0.7, 0.4, HOLZ, "Wood", true)
	for i = 0, 11 do
		local x = -155.6 + i * 2.5
		part("Haken", x, 6.2, 28.9, 0.16, 0.5, 0.5, w.MESSING, nil, true)
		local farbe = ({ rgb(88, 38, 30), rgb(36, 52, 70), rgb(70, 66, 38), rgb(46, 62, 44) })[i % 4 + 1]
		part("Schultasche", x, 4.6, 28.85, 1.5, 1.8, 0.8, w.ton(farbe, 0.2), "Fabric", true).CFrame *= C.Angles(
			0,
			0,
			w.zufall(-0.12, 0.12)
		)
		w.strecke("Riemen", x - 0.4, 5.4, 28.8, x, 6.1, 28.8, 0.1, HOLZ, "Fabric")
		w.strecke("Riemen", x + 0.4, 5.4, 28.8, x, 6.1, 28.8, 0.1, HOLZ, "Fabric")
	end
	part("Bank", -142, 1.3, 27.6, 26, 0.4, 1.8, HOLZ, "WoodPlanks")
	for _, x in { -153, -142, -131 } do
		part("Fuß", x, 0.55, 27.6, 0.5, 1.1, 1.4, STAHL)
	end
	w.spind(-134, 0, -17.6)
	w.spind(-139, 0, -17.6)
	for _, v in { { -148, 17, 18 }, { -110, 17, 14 }, { -88, 21, 14 }, { -143, 17, -8 } } do
		w.lampe(v[1], v[2], v[3], 24)
	end
	marken("SicherungPlatz", { { -125, 9 } }, 1)
	marken("MonsterWeg", { { -148, 14 }, { -112, 14 }, { -148, -10 }, { -88, 14, 12 } })
	marken("DosenPlatz", { { -156, 8 }, { -88, 26 } }, 0.5)
	marken("BatteriePlatz", { { -128, -12 } }, 0.5)
	marken("ZettelPlatz", { { -142, 27.6, 1.5 } }, 0.2)

	------------------------------------------------------------------ Büro des Direktors
	raum("Büro")
	boden(-125, -95, -20, 6, 12, rgb(58, 38, 26), "WoodPlanks")
	boden(-95, -80, -9, 6, 12, rgb(58, 38, 26), "WoodPlanks")
	klima(-125, -80, -20, 6, 12, "Normal")
	decke(-125, -95, -20, 6, 24, rgb(46, 36, 28), "Wood")
	decke(-95, -80, -9, 6, 24, rgb(46, 36, 28), "Wood")
	-- Höhe der Lüftung hinter dem Bücherregal
	wand("z", -95, -20, -9, 11, 24, { { m = -14.5, b = 5, u = 12, h = 6.4, roh = true } }, art(BUERO, 12), {})
	wand("x", -9, -95, -80, 11, 24, nil, {}, art(BUERO, 12))
	kasten("Verkleidung", -80.6, -80.5, 12, 24, -8.5, 5.5, rgb(44, 52, 40), "Fabric", true)
	part("Teppich", -109, 12.03, -6, 18, 0.06, 13, rgb(66, 20, 20), "Fabric", true)
	part("Schreibtisch", -109, 13.6, -7, 9, 3.2, 4, HOLZ, "Wood")
	part("Tischplatte", -109, 15.3, -7, 9.8, 0.3, 4.8, rgb(48, 28, 18), "Wood")
	part("Stuhl", -109, 13.1, -12, 2.6, 2.2, 2.6, rgb(54, 26, 20), "Leather")
	part("Stuhllehne", -109, 15.6, -13.1, 2.6, 3.4, 0.5, rgb(54, 26, 20), "Leather")
	-- Das Regal steht einen Spalt weit neben dem Schacht
	for _, z in { -8.2, -3 } do
		part("Bücherregal", -123.3, 16.5, z + 6, 2, 9, 5, HOLZ, "Wood")
	end
	part("Bücherregal", -96.6, 16.5, -7.6, 2, 9, 4.6, HOLZ, "Wood")
	for i = 0, 3 do
		for k = 0, 8 do
			local farbe = ({ rgb(70, 28, 22), rgb(34, 44, 36), rgb(78, 62, 36) })[(i + k) % 3 + 1]
			part("Buch", -97.7, 13.2 + i * 2.1, -9.5 + k * 0.48, 0.3, w.zufall(1.2, 1.6), 0.4, farbe, "Fabric", true)
		end
	end
	w.spind(-121.9, 12, -17.6)
	w.spind(-83, 12, -6.6)
	w.lampe(-109, 20.5, -6, 24, rgb(255, 170, 96))
	w.lampe(-88, 20.5, 1, 24)
	marken("SicherungPlatz", { { -106, -1, 12 } }, 1)
	marken("MonsterWeg", { { -100, 0, 12 }, { -117, 0, 12 }, { -100, -13, 12 }, { -88, 1, 12 } })
	marken("ZettelPlatz", { { -111, -6.4, 15.45 } }, 0.2)
	marken("BatteriePlatz", { { -92, -5, 12 } }, 0.5)
	marken("DosenPlatz", { { -118, 3.5, 12 } }, 0.5)
	-- Schacht ins Museum
	w.lueftung("x", -95, 12, -65, 0, -14.5)
	marke("Lueftung", -80, -14.5, 9)

	------------------------------------------------------------------ Packhalle
	raum("Packhalle")
	boden(-160, -80, -90, -20, 0, rgb(78, 74, 66), "Concrete")
	klima(-160, -80, -90, -20, 0, "Normal")
	decke(-160, -80, -90, -20, 24)
	wand("x", -20, -160, -125, 0, 24, { { m = -150 } }, PACK, FLUR)
	wand("x", -20, -125, -80, 0, 24, {
		{ m = -113, b = 13, u = 15.5, h = 5.5 },
		{ m = -100, u = 12 },
	}, PACK, art(BUERO, 12))
	kasten("Scheibe", -119.5, -106.5, 15.5, 21, -20.05, -19.95, rgb(54, 62, 60), "Glass").Transparency = 0.72
	for i = 1, 3 do
		kasten("Sprosse", -119.5 + i * 3.25 - 0.1, -119.5 + i * 3.25 + 0.1, 15.5, 21, -20.2, -19.8, HOLZ, "Wood", true)
	end
	wand("z", -80, -70, -20, 0, 24, { { m = -32, b = 5, h = 6.4 } }, PACK, art(ALT, 0, 12))
	wand("z", -80, -90, -70, 0, 24, nil, PACK, art(ALT, 0, 12))
	wand("z", -160, -90, -20, 0, 24, { { m = -55 } }, art(GRUFT, 0, 11), PACK)
	wand("x", -90, -160, -80, 0, 24, { { m = -120 } }, art(LABOR, 0, 12), PACK)
	w.tuerschild("x", -20, -150, 11.3, "09  /  TREPPENHAUS", "10  /  PACKHALLE")
	w.tuerschild("x", -20, -100, 23.2, "12  /  DIREKTION", "10  /  PACKHALLE")
	w.tuerschild("z", -160, -55, 11.3, "10  /  PACKHALLE", "13  /  KELLER")
	w.tuerschild("x", -90, -120, 11.3, "10  /  PACKHALLE", "11  /  LABOR")
	-- Galerie und Treppe unter dem Bürofenster
	w.keil("Treppe", "x", -132, 0, -104, 12, -24.25, 7.5, STAHL, "CorrodedMetal")
	w.stufen("x", -132, 0, -104, 12, -24.25, 7.5, STAHL, "DiamondPlate")
	kasten("Galerie", -104, -96, 11.3, 12, -28, -20.5, STAHL, "DiamondPlate")
	w.gelaender(-132, 0, -28, -104, 12, -28)
	w.gelaender(-104, 12, -28, -96, 12, -28)
	w.gelaender(-96, 12, -28, -96, 12, -20.8)
	part("Pfeiler", -96.4, 5.65, -27.6, 0.7, 11.3, 0.7, ROST, "CorrodedMetal")
	-- Lüftung zum Formenraum, mit einem Knick
	kasten("Schachtwand", -93.1, -80.5, 0, 6.9, -29.5, -28.9, STAHL, "CorrodedMetal")
	kasten("Schachtwand", -93.1, -92.5, 0, 6.9, -50, -29.5, STAHL, "CorrodedMetal")
	kasten("Schachtwand", -87.5, -80.5, 0, 6.9, -35.1, -34.5, STAHL, "CorrodedMetal")
	kasten("Schachtwand", -87.5, -86.9, 0, 6.9, -50, -35.1, STAHL, "CorrodedMetal")
	kasten("Schachtdecke", -92.5, -80.5, 6.4, 6.9, -34.5, -29.5, STAHL, "CorrodedMetal")
	kasten("Schachtdecke", -92.5, -87.5, 6.4, 6.9, -50, -34.5, STAHL, "CorrodedMetal")
	marke("Lueftung", -90, -40, 3)
	-- Regal-Labyrinth, Gänge 7 breit
	for i, v in
		{
			{ -148, -80, -62 },
			{ -148, -53, -36 },
			{ -136, -80, -50 },
			{ -136, -42, -36 },
			{ -124, -80, -70 },
			{ -124, -62, -36 },
			{ -112, -80, -56 },
			{ -112, -47, -36 },
			{ -100, -80, -60 },
		}
	do
		local x, z1, z2 = v[1], v[2], v[3]
		w.sperre(kasten("Regal", x - 2.5, x + 2.5, 0, 16, z1, z2, STAHL, "Metal"))
		for _, sx in { -2.35, 2.35 } do
			for z = z1 + 0.2, z2 - 0.1, (z2 - z1 - 0.4) / math.max(1, math.floor((z2 - z1) / 8)) do
				part("Holm", x + sx, 8, z, 0.3, 16, 0.4, ROST, "CorrodedMetal", true)
			end
		end
		for y = 0.6, 13, 4 do
			kasten("Boden", x - 2.5, x + 2.5, y, y + 0.3, z1, z2, HOLZ, "WoodPlanks", true)
			local z = z1 + 0.4
			while z < z2 - 2 do
				local d = math.min(w.zufall(2.6, 4.6), z2 - 0.3 - z)
				-- Unten dicht, damit niemand durch das Regal schaut; oben fehlen Kartons
				if y < 5 or w.zufall(0, 1) > 0.25 then
					local h = w.zufall(y < 5 and 3.1 or 1.6, 3.5)
					kasten(
						"Karton",
						x - w.zufall(1.9, 2.4),
						x + w.zufall(1.9, 2.4),
						y + 0.3,
						y + 0.3 + h,
						z,
						z + d,
						w.ton(rgb(92, 70, 46), 0.22),
						"Cardboard",
						true
					)
				end
				z += d + 0.15
			end
		end
		b.sign(part("Fach", x, 9.6, z2 + 0.1, 3, 1.6, 0.12, rgb(36, 52, 46), nil, true), "P  /  0" .. i)
	end
	-- Platzhalter für die Folienfiguren: sechs Hasen und Nikoläuse in einer Reihe, der letzte ist zu groß
	for i = 0, 5 do
		local z = -78 + i * 5
		local alan = i == 5
		local farbe = ({ rgb(140, 104, 40), rgb(110, 26, 24) })[i % 2 + 1]
		if alan then
			farbe = rgb(60, 40, 28)
		end
		local h = alan and 8.5 or 7
		pipe(-84, 0.4, z, 0.8, 4, "y", HOLZ).CanCollide = true
		w.sperre(part("Figurkern", -84, h / 2 + 0.8, z, 2.6, h, 2.6, farbe))
		w.ei("Platzhalterfigur", -84, h * 0.33 + 0.8, z, 3.2, h * 0.66, 3, farbe, "Foil")
		w.ei("Platzhalterfigur", -84, h * 0.78 + 0.8, z, 2.2, h * 0.36, 2.2, farbe, "Foil")
	end
	w.spind(-156, 0, -87.6)
	w.spind(-104, 0, -87.6)
	w.spind(-83, 0, -87.6)
	for _, v in
		{
			{ -130, 19, -86 },
			{ -142, 19, -60 },
			{ -118, 19, -52 },
			{ -92, 19, -66 },
			{ -140, 19, -30 },
			{ -100, 20.5, -32 },
		}
	do
		w.lampe(v[1], v[2], v[3], 24)
	end
	zutat("Kakao", -130, -74, 0)
	zutat("Kakao", -94, -80, 0)
	marken(
		"MonsterWeg",
		{ { -154, -72 }, { -154, -32 }, { -130, -32 }, { -118, -66 }, { -130, -86 }, { -94, -66 }, { -142, -58 } }
	)
	marken("DosenPlatz", { { -142, -78 }, { -106, -40 }, { -90, -24 } }, 0.5)
	marken("BatteriePlatz", { { -118, -39 }, { -86, -26 } }, 0.5)
	marken("ZettelPlatz", { { -106, -68 } }, 0.5)
	marken("Schatten", { { -106, -84 } }, 2.75)
	wellenrohr(-159.4, 5, -80, 1, 0)

	------------------------------------------------------------------ Versuchslabor
	raum("Labor")
	boden(-160, -80, -140, -90, 0, rgb(112, 114, 104), "Marble")
	klima(-160, -80, -140, -90, 0, "Labor")
	decke(-160, -80, -140, -90, 12, rgb(96, 98, 90))
	wand("x", -140, -160, -80, 0, 12, nil, {}, LABOR)
	wand("z", -80, -140, -90, 0, 12, { { m = -105 } }, LABOR, ALT)
	wand("z", -160, -140, -90, 0, 12, {
		{ m = -125 },
		{ m = -98, b = 5, h = 6.4 },
	}, art(GRUFT, 0, 11), LABOR)
	w.tuerschild("z", -80, -105, 11.3, "05  /  KÜHLRAUM", "11  /  LABOR")
	w.tuerschild("z", -160, -125, 11.3, "11  /  LABOR", "13  /  KELLER")
	for _, z in { -125, -109 } do
		for _, x in { -139, -103 } do
			part("Labortisch", x, 1.6, z, 16, 3.2, 3.6, rgb(84, 88, 80), "Metal")
			part("Tischplatte", x, 3.3, z, 16.6, 0.25, 4.2, DUNKEL, "Slate")
			part("Aufsatz", x, 6.4, z, 16, 0.2, 1.4, STAHL)
			for _, a in { -7.8, 0, 7.8 } do
				part("Stütze", x + a, 5, z, 0.2, 3.4, 1.4, STAHL, nil, true)
			end
			for k = 1, 7 do
				local h = w.zufall(0.5, 1.2)
				local p = pipe(
					x - 8 + k * 2 + w.zufall(-0.5, 0.5),
					3.42 + h / 2,
					z + w.zufall(-1.4, 1.4),
					h,
					0.5,
					"y",
					w.ton(rgb(96, 78, 52), 0.4)
				)
				p.Material = r.Enum.Material.Glass
				p.Transparency = 0.3
			end
		end
	end
	-- Glastanks an der Nordwand, einer ist zerbrochen
	for i = 0, 4 do
		local x = -146 + i * 13
		local sockel = pipe(x, 0.6, -136.4, 1.2, 5.4, "y", STAHL)
		sockel.CanCollide = true
		pipe(x, 10, -136.4, 1, 5.4, "y", STAHL)
		if i ~= 3 then
			w.sperre(part("Tankkern", x, 5.4, -136.4, 3.7, 8.6, 3.7, STAHL))
			local glas = pipe(x, 5.4, -136.4, 8.4, 4.8, "y", rgb(92, 104, 84))
			glas.Material = r.Enum.Material.Glass
			glas.Transparency = 0.62
			w.ei("Platzhalterprobe", x, 4.6, -136.4, 2.2, 4.4, 2, KAKAO)
		else
			for k = 1, 9 do
				local a = w.zufall(-1, 1)
				local p = part(
					"Scherbe",
					x + a * 2.6,
					0.06,
					-132.8 + w.zufall(-1, 1.6),
					w.zufall(0.3, 1),
					0.05,
					w.zufall(0.2, 0.7),
					rgb(92, 104, 84),
					"Glass",
					true
				)
				p.Transparency = 0.4
				p.CFrame *= C.Angles(0, k, 0)
			end
		end
	end
	for i, text in { "REZEPT 12\nzu weich", "REZEPT 13\nEr hat sich bewegt." } do
		local x = i == 1 and -132.5 or -108 -- links und rechts neben der Tür zur Packhalle
		part("Tafelrahmen", x, 5.6, -90.85, 11.4, 5.4, 0.2, HOLZ, "Wood", true)
		local p = part("Kreidetafel", x, 5.6, -91, 10.8, 4.8, 0.14, rgb(28, 38, 33), "Slate", true)
		b.sign(p, text, "Front")
		p.Aufschrift.Text.TextColor3 = rgb(150, 148, 138)
	end
	w.spind(-156, 0, -137.6)
	w.spind(-84, 0, -137.6)
	for _, v in { { -146, 9.6, -117 }, { -120, 9.6, -117 }, { -94, 9.6, -117 }, { -120, 9.6, -132 } } do
		w.lampe(v[1], v[2], v[3], 12, rgb(206, 230, 200))
	end
	marken("SicherungPlatz", { { -88, -96 } }, 1)
	zutat("Zucker", -120, -109, 0)
	zutat("Zucker", -154, -106, 0)
	marken("MonsterWeg", { { -120, -96 }, { -152, -117 }, { -120, -117 }, { -88, -117 }, { -120, -131 } })
	marken("DosenPlatz", { { -92, -93 }, { -120, -125 } }, 0.5)
	marken("BatteriePlatz", { { -142, -94 } }, 0.5)
	marken("ZettelPlatz", { { -139, -107.6, 3.45 } }, 0.2)
	marken("Schatten", { { -120, -114 } }, 2.75)

	------------------------------------------------------------------ Schokoladenkeller
	raum("Keller")
	klima(-230, -160, -140, -20, KELLER, "Keller")
	local STEIN, NASS = rgb(52, 46, 40), rgb(38, 33, 29)
	boden(-230, -216, -140, -20, KELLER, STEIN, "Cobblestone")
	boden(-206, -190, -140, -20, KELLER, STEIN, "Cobblestone")
	local fluss = kasten("Boden", -216, -206, FLUSS - 1, FLUSS, -140, -20, KAKAO, "SmoothPlastic")
	fluss:SetAttribute("Schokofluss", true)
	fluss.Reflectance = 0.04
	decke(-230, -218, -140, -20, -4, STEIN, "Slate")
	decke(-203, -190, -140, -20, -4, STEIN, "Slate")
	decke(-218, -203, -140, -20, 0, STEIN, "Slate")
	wand("z", -230, -140, -20, KELLER, -3, nil, {}, GRUFT)
	wand("x", -140, -230, -190, KELLER, 1, nil, {}, GRUFT)
	wand("x", -20, -230, -190, KELLER, 1, nil, GRUFT, {})
	wand("z", -218, -140, -20, KELLER, 1, { { m = -130 }, { m = -100 }, { m = -62 }, { m = -30 } }, GRUFT, GRUFT)
	wand("z", -203, -140, -20, KELLER, 1, { { m = -125 }, { m = -78 }, { m = -55 }, { m = -28 } }, GRUFT, GRUFT)
	wand("z", -190, -140, -20, KELLER, 11.5, {
		{ m = -125 },
		{ m = -98, b = 5, h = 6.4 },
		{ m = -86 },
		{ m = -70 },
		{ m = -55 },
		{ m = -42 },
		{ m = -26 },
	}, art(GRUFT, KELLER, -4), GRUFT)
	-- Rampen aus Labor und Packhalle
	for _, z in { -125, -55 } do
		w.keil("Rampe", "x", -160, 0, -190, KELLER, z, 8, NASS, "Cobblestone")
		for i = 1, 14 do
			local t = i / 15
			local p = part("Trittleiste", -160 - 30 * t, 0.05 - 14 * t, z, 0.35, 0.16, 7.6, HOLZ, "Wood", true)
			p.CFrame *= C.Angles(0, 0, math.atan2(14, 30))
		end
		for _, i in { -1, 1 } do
			wand("x", z + i * 4.5, -190, -160, KELLER - 1, 11.5, nil, i == 1 and GRUFT or {}, i == -1 and GRUFT or {})
		end
		decke(-190, -160, z - 5, z + 5, 10.5, STEIN, "Slate")
		w.lampe(-172, 6, z, 10.5)
	end
	-- Rutsche aus dem Labor
	w.lueftung("x", -190, KELLER, -160, 0, -98)
	marke("Lueftung", -175, -98, -4)
	for _, v in { { -129, -121 }, { -100.5, -95.5 }, { -59, -51 } } do
		boden(-190, -160, v[1], v[2], KELLER, STEIN, "Slate")
	end
	-- Pumpenraum und Gewölbe
	for _, v in { { -92, -64 }, { -47, -20 } } do
		boden(-190, -160, v[1], v[2], KELLER, STEIN, "Cobblestone")
		decke(-190, -160, v[1], v[2], -4, STEIN, "Slate")
		wand("x", v[1], -190, -160, KELLER - 1, -3, nil, {}, GRUFT)
		wand("x", v[2], -190, -160, KELLER - 1, -3, nil, GRUFT, {})
		wand("z", -160, v[1], v[2], KELLER - 1, -3, { name = "Grundmauer" }, GRUFT, {})
	end
	for _, x in { -180, -169 } do
		part("Pumpe", x, KELLER + 2.2, -78, 5, 4.4, 6, rgb(48, 60, 54), "CorrodedMetal")
		pipe(x, KELLER + 7.2, -78, 5.6, 2, "y", ROST).CanCollide = true
		pipe(x, KELLER + 4.8, -78, 1.2, 4.2, "y", STAHL)
	end
	pipe(-175, -5.4, -78, 29, 1.2, "x", ROST)
	for _, v in { { -181, -33.5 }, { -170, -33.5 } } do
		part("Gewölbepfeiler", v[1], KELLER + 5, v[2], 3, 10, 3, STEIN, "Cobblestone")
	end
	for i = 0, 3 do
		local p = pipe(-163, KELLER + 1.9, -33.5 + i * 3.1, 3.8, 2.8, "y", w.ton(HOLZ, 0.2))
		p.CanCollide = true
		p.Material = r.Enum.Material.WoodPlanks
	end
	-- Stege: erhöht, an beiden Enden eine Rampe. Rettung vor der späteren Welle
	for i, v in { { -214.8, -94, -68 }, { -206, -117, -84 }, { -206, -49, -34 } } do
		local x, z1, z2 = v[1], v[2], v[3]
		local steg = kasten("Steg", x - 2.4, x + 2.4, KELLER - 1.4, KELLER + 2, z1 + 5, z2 - 5, HOLZ, "WoodPlanks")
		steg:SetAttribute("Steg", i)
		w.keil("Stegrampe", "z", z1, KELLER, z1 + 5, KELLER + 2, x, 4.8, HOLZ, "WoodPlanks")
		w.keil("Stegrampe", "z", z2, KELLER, z2 - 5, KELLER + 2, x, 4.8, HOLZ, "WoodPlanks")
	end
	for z = -132, -28, 13 do
		for _, x in { -218, -203 } do
			local s = x < -210 and 1 or -1
			w.strecke("Gewölberippe", x + s * 0.5, -3.5, z, x + s * 3, -0.3, z, 0.7, STEIN, "Slate")
		end
	end
	w.spind(-227, KELLER, -137.6)
	w.spind(-193.6, KELLER, -137.6)
	w.spind(-227, KELLER, -62)
	w.spind(-163, KELLER, -89.6)
	w.spind(-163, KELLER, -44.6)
	for _, v in
		{
			{ -224, -5.6, -115, -4 },
			{ -224, -5.6, -46, -4 },
			{ -196, -5.6, -104, -4 },
			{ -210.5, -2.4, -76, 0 },
			{ -175, -6.6, -70, -4 },
			{ -175, -5.6, -28, -4 },
		}
	do
		w.lampe(v[1], v[2], v[3], v[4], rgb(255, 160, 84))
	end
	zutat("Milch", -166, -68, KELLER)
	zutat("Milch", -225, -28, KELLER)
	marken("MonsterWeg", {
		{ -224, -124, KELLER },
		{ -224, -82, KELLER },
		{ -224, -32, KELLER },
		{ -210, -125, FLUSS },
		{ -210, -55, FLUSS },
		{ -196, -112, KELLER },
		{ -196, -64, KELLER },
		{ -174, -86, KELLER },
		{ -175, -40, KELLER },
	})
	marken("DosenPlatz", { { -227, -96, KELLER }, { -194, -34, KELLER }, { -187, -67, KELLER } }, 0.5)
	marken("BatteriePlatz", { { -227, -45, KELLER }, { -194, -116, KELLER } }, 0.5)
	marken("ZettelPlatz", { { -165, -28, KELLER } }, 0.5)
	marken("Schatten", { { -210, -98, FLUSS } }, 2.75)
	wellenrohr(-211, KELLER + 5, -139.4, 0, 1)
	wellenrohr(-211, KELLER + 5, -20.6, 0, -1)

	------------------------------------------------------------------ Museum einrichten
	b.raum(museum)
	require("./museum")(b, w)
	marken("MonsterWeg", { { -36, 18 }, { -74, 18 }, { -36, -8 }, { -76, -2 }, { -55, 22 } })

	-- Marken für spätere Features in den alten Räumen
	for name, v in
		{
			Eingang = { DosenPlatz = { 18, 12 }, ZettelPlatz = { 24, 0 } },
			Stromraum = { BatteriePlatz = { 74, 24 } },
			Umkleide = { DosenPlatz = { 74, -36 }, ZettelPlatz = { 34, -30 } },
			["Fließband"] = { BatteriePlatz = { -27, -56 } },
			Formenraum = { DosenPlatz = { -55, -38 } },
			["Kühlraum"] = { BatteriePlatz = { -55, -90 }, WellenRohr = { -33, -118, 5, -55, -118 } },
			Kesselhalle = { ZettelPlatz = { 25, -96 }, DosenPlatz = { -25, -86 } },
			Lager = { BatteriePlatz = { 35, -78 }, DosenPlatz = { 62, -80 } },
		}
	do
		b.raum(map[name])
		for tag, p in v do
			marke(tag, p[1], p[2], p[3] or 0.5, p[4] and { p[4], p[5] })
		end
	end
	b.raum(vorher)
end
