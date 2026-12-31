-- Besuchermuseum: fertig ausgebauter Musterraum des Anbaus. Wird von anbau.luau aufgerufen.
-- Die Figuren kommen aus modelle_fabrik/Museumsteile.glb, bis dahin stehen einfache Ersatzteile da.
-- Idee: Von der Tür aus sieht das Riesenei heil aus. Erst von hinten merkt man, dass etwas geschlüpft ist.
local r = require("@lune/roblox")
local C, E, V = r.CFrame, r.Enum, r.Vector3.new
local rgb = r.Color3.fromRGB
local pi, sin, cos = math.pi, math.sin, math.cos

-- Größe und Mitte der 3D-Teile, wie museumsteile.py sie ausgibt
local MASSE = {
	Riesenei = { V(8.82, 11.88, 8.3), V(-0.01, 6, -0.27) },
	Eischale = { V(4.28, 0.7, 3.8), V(-0.03, 0.35, 0.13) },
	Schokohase = { V(2.34, 5.01, 2.58), V(0, 2.51, 0.02) },
	Schulkind = { V(1.7, 4.14, 1.6), V(0.02, 2.07, -0.02) },
	Riesenspur = { V(1.46, 0.09, 2.35), V(0.09, 0.045, 0.05) },
	Kordelpfosten = { V(1.04, 3.31, 1.04), V(0, 1.65, 0) },
	Kordel = { V(4.12, 0.94, 0.21), V(0, -0.39, 0) },
}

return function(b, w)
	local part, pipe = b.part, b.pipe
	local kasten, ei, zufall, ton, schmutz = w.kasten, w.ei, w.zufall, w.ton, w.schmutz
	local HOLZ, KAKAO, DUNKEL, MESSING = rgb(80, 51, 34), w.KAKAO, w.DUNKEL, w.MESSING
	local EI_X, EI_Z = -55, 2

	-- Setzt ein 3D-Teil mit den Füßen auf `lage`, Vorderseite nach +Z
	local function setze(name, lage, gross, bauen)
		local m, mitte = MASSE[name][1] * gross, MASSE[name][2] * gross
		w.bauteil(name, lage * C.new(mitte.X, mitte.Y, mitte.Z), m.X, m.Y, m.Z, function(an)
			bauen(function(p)
				p.CFrame = C.new(-mitte.X, -mitte.Y, -mitte.Z) * p.CFrame
				return an(p)
			end)
		end)
	end
	local function richtung(dx, dz)
		return C.Angles(0, math.atan2(dx, dz), 0)
	end
	local function hase(x, y, z, dreh, g)
		setze("Schokohase", C.new(x, y, z) * dreh, g, function(an)
			an(ei("Bauch", 0, 1.2 * g, 0, 2 * g, 2.5 * g, 1.9 * g))
			an(ei("Kopf", 0, 2.95 * g, 0.2 * g, 1.25 * g, 1.2 * g, 1.3 * g))
			an(ei("Ohr", 0.36 * g, 4.1 * g, 0, 0.45 * g, 1.8 * g, 0.4 * g))
			an(ei("Ohr", -0.34 * g, 3.8 * g, 0, 0.45 * g, 1 * g, 0.4 * g))
		end)
	end
	local function kind(x, y, z, dreh, g)
		setze("Schulkind", C.new(x, y, z) * dreh, g, function(an)
			for _, i in { -1, 1 } do
				an(pipe(i * 0.25 * g, 0.65 * g, 0, 1.2 * g, 0.36 * g, "y", KAKAO)).Material = E.Material.SmoothPlastic
				an(ei("Arm", i * 0.6 * g, 1.9 * g, 0.05, 0.36 * g, 1.2 * g, 0.4 * g))
			end
			an(ei("Mantel", 0, 1.75 * g, 0, 1.25 * g, 1.6 * g, 0.95 * g))
			an(ei("Kopf", 0, 3.1 * g, 0, 1.15 * g, 1.2 * g, 1.1 * g))
			an(ei("Mütze", 0, 3.5 * g, 0, 1.25 * g, 0.8 * g, 1.2 * g))
			an(part("Ranzen", 0, 1.95 * g, -0.55 * g, 0.95 * g, 0.95 * g, 0.45 * g, KAKAO, "SmoothPlastic", true))
			an(ei("Pfütze", 0, 0.04, 0, 1.6 * g, 0.12, 1.5 * g))
		end)
	end
	local function pfosten(x, z)
		setze("Kordelpfosten", C.new(x, 0.05, z), 1, function(an)
			an(pipe(0, 0.1, 0, 0.16, 1.04, "y", MESSING))
			an(pipe(0, 1.6, 0, 2.9, 0.15, "y", MESSING))
			an(ei("Knauf", 0, 3.1, 0, 0.38, 0.38, 0.38, MESSING, "Metal"))
		end)
	end
	local ROT = rgb(74, 20, 20)
	local function kordel(lage, laenge)
		local g = laenge / 4
		setze("Kordel", lage, g, function(an)
			for i = -2, 1 do
				local function hoehe(t)
					return 0.75 * g * ((t / 2) ^ 2 - 1)
				end
				an(w.strecke("Seil", i * g, hoehe(i), 0, (i + 1) * g, hoehe(i + 1), 0, 0.17, ROT, "Fabric", true))
			end
		end)
	end
	local function pfuetze(x, z, breit, tief)
		w.bauteil("Pfuetze", C.new(x, 0.14, z) * C.Angles(0, zufall(0, 6), 0), breit, 0.14, tief, function(an)
			an(ei("Pfütze", 0, 0, 0, breit * 0.78, 0.13, tief * 0.7))
			for i = 1, 6 do
				local a, s = i * pi / 3 + zufall(-0.4, 0.4), zufall(0.22, 0.46)
				an(ei("Pfütze", cos(a) * breit * 0.33, -0.01, sin(a) * tief * 0.3, breit * s, 0.11, tief * s))
			end
		end)
	end
	local function hand(lage, farbe, durch)
		local function druck(x, y, a, h, dreh)
			local p = ei("Handabdruck", 0, 0, 0, a, h, 0.03, farbe or rgb(34, 19, 11), "Slate")
			p.CFrame = lage * C.new(x, y, 0) * C.Angles(0, 0, dreh or 0)
			p.Transparency = durch or 0
		end
		druck(0, 0, 0.5, 0.52)
		for k = -1, 2 do
			druck(-0.07 + k * 0.13, 0.38 - math.abs(k - 0.4) * 0.05, 0.13, 0.38, -(k - 0.5) * 0.13)
		end
		druck(-0.3, 0.06, 0.15, 0.34, 0.85)
	end
	local function text(p, inhalt, seite, farbe)
		b.sign(p, inhalt, seite)
		p.Aufschrift.Text.TextColor3 = farbe or rgb(150, 132, 98)
	end

	-- Boden: alte Fliesen im Schachbrett, einzelne fehlen
	for i = 0, 9 do
		for j = 0, 9 do
			local x, z = -77.5 + i * 5, -17.5 + j * 5
			if zufall(0, 1) > 0.07 then
				local farbe = (i + j) % 2 == 0 and rgb(122, 106, 84) or rgb(58, 34, 28)
				local p = part("Fliese", x, 0.03, z, 4.9, 0.06, 4.9, ton(farbe, 0.2), "Marble", true)
				if zufall(0, 1) > 0.8 then
					p.CFrame *= C.Angles(zufall(-0.012, 0.012), 0, zufall(-0.012, 0.012))
				end
			else
				schmutz(x, 0.05, z, 6, 6, "Top", rgb(12, 9, 7), 0.1)
			end
		end
	end
	for i = 1, 13 do
		local x, z = zufall(-74, -36), zufall(-14, 26)
		schmutz(x, 0.1 + i * 0.001, z, zufall(8, 14), zufall(8, 14), "Top", rgb(14, 10, 8), 0.15)
	end
	-- Roter Läufer von Tür zu Tür, an einer Stelle umgeschlagen
	for i = 0, 9 do
		local p = part("Läufer", -77.5 + i * 5, 0.085, 18, 5, 0.05, 4.4, ton(rgb(98, 26, 24), 0.12), "Fabric", true)
		p.CastShadow = false
	end
	for _, z in { 15.95, 20.05 } do
		part("Borte", -55, 0.115, z, 50, 0.02, 0.18, rgb(104, 78, 38), "Fabric", true)
	end

	-- Decke: dunkle Balken mit Kassetten
	for i = 0, 5 do
		part("Balken", -80 + i * 10, 13.4, 5, 0.9, 1.2, 49, HOLZ, "Wood", true)
	end
	for _, z in { -10, 0, 10, 20 } do
		part("Balken", -55, 13.6, z, 49, 0.8, 0.6, HOLZ, "Wood", true)
	end

	-- Wände: Zierleiste, Flecken, heruntergerissene Tapete
	for _, z in { -19.3, 29.3 } do
		part("Zierleiste", -55, 12.7, z, 49, 0.35, 0.3, rgb(84, 60, 34), "Wood", true)
	end
	for _, x in { -79.3, -30.7 } do
		part("Zierleiste", x, 12.7, 5, 0.3, 0.35, 49, rgb(84, 60, 34), "Wood", true)
	end
	for i = 0, 6 do
		local x = -76 + i * 7.2
		schmutz(x, zufall(4, 9), 29.33, zufall(6, 11), zufall(6, 11), "Front", rgb(14, 8, 7), 0.1)
		if i > 2 then
			schmutz(x, zufall(4, 9), -19.33, zufall(6, 11), zufall(6, 11), "Back", rgb(14, 8, 7), 0.1)
		end
	end
	for i = 0, 4 do
		schmutz(-30.67, zufall(4, 9), -15 + i * 7, zufall(6, 10), zufall(6, 10), "Left", rgb(14, 8, 7), 0.1)
		schmutz(-79.33, zufall(4, 9), -9 + i * 5, zufall(6, 9), zufall(6, 10), "Right", rgb(14, 8, 7), 0.1)
	end
	for _, v in { { -45.5, 9.6, 3.2 }, { -68, 8.6, 2.4 }, { -36.2, 10, 2.8 } } do
		part("Putzloch", v[1], v[2], 29.38, 1.7, v[3], 0.05, rgb(92, 82, 70), "Concrete", true)
		local fetzen = part(
			"Tapetenfetzen",
			v[1] + 0.1,
			v[2] - v[3] * 0.72,
			29.05,
			1.6,
			v[3] * 0.8,
			0.05,
			rgb(70, 22, 20),
			"Fabric",
			true
		)
		fetzen.CFrame *= C.Angles(0.32, 0, zufall(-0.1, 0.1))
	end

	-- Das größte Schokoladen-Ei der Welt
	local sockel = pipe(EI_X, 0.4, EI_Z, 0.8, 11.4, "y", HOLZ)
	sockel.Material = E.Material.Wood
	sockel.CanCollide = true
	pipe(EI_X, 0.82, EI_Z, 0.08, 10.9, "y", rgb(46, 14, 14)).Material = E.Material.Fabric
	pipe(EI_X, 0.72, EI_Z, 0.14, 11.55, "y", MESSING)
	local zumLoch = richtung(-1, 0.45)
	setze("Riesenei", C.new(EI_X, 0.74, EI_Z) * zumLoch, 1, function(an)
		an(ei("Schale", 0, 6, 0, 8.6, 11.9, 8.4))
		an(ei("Loch", 0, 5, 2.4, 5.4, 7.6, 4.2, rgb(9, 5, 3)))
	end)
	-- Hindernis im Inneren des Eis, man kann nicht hineinlaufen
	w.sperre(pipe(EI_X, 6.5, EI_Z, 11, 7.4, "y", KAKAO)).CanCollide = true
	-- Innen: gezählte Tage, in die Schale gekratzt
	for i = 0, 12 do
		local a = 0.34 - (i % 7) * 0.115
		local hoch = 7.7 - math.floor(i / 7) * 1.5
		local p = part("Kratzer", 0, 0, 0, 0.07, 1, 0.04, rgb(118, 78, 50), "SmoothPlastic", true)
		p.CFrame = C.new(EI_X, 0, EI_Z)
			* zumLoch
			* C.Angles(0, pi + a, 0)
			* C.new(0, hoch, 3.62)
			* C.Angles(-0.12, 0, i % 7 == 4 and 1 or zufall(-0.12, 0.12))
	end
	local vorn = C.new(EI_X, 0, EI_Z) * richtung(1, 0.9)
	local pult = part("Pult", 0, 0, 0, 3.4, 0.2, 1.7, HOLZ, "Wood", true)
	pult.CFrame = vorn * C.new(0, 3.1, 6.6) * C.Angles(0.55, 0, 0)
	local fuss = part("Pultfuß", 0, 0, 0, 0.4, 3, 0.4, HOLZ, "Wood", true)
	fuss.CFrame = vorn * C.new(0, 1.55, 6.5)
	local tafel = part("Messingtafel", 0, 0, 0, 3, 1.35, 0.06, rgb(112, 86, 46), "Metal", true)
	tafel.CFrame = vorn * C.new(0, 3.24, 6.68) * C.Angles(0.55 - pi / 2, 0, 0)
	text(tafel, "DAS GRÖSSTE\nSCHOKOLADEN-EI DER WELT\nBitte nicht klopfen!", "Back", rgb(30, 20, 13))
	for _, v in { { -7.6, 5.4, 1, 0.3 }, { -6.6, 1.6, 0.8, 2 }, { -9.6, 7.4, 0.62, 4 } } do
		setze("Eischale", C.new(EI_X + v[1], 0.08, EI_Z + v[2]) * C.Angles(0, v[4], 0), v[3], function(an)
			for i = 1, 7 do
				local a = i * 2.4
				local p = part(
					"Splitter",
					0,
					0,
					0,
					zufall(0.5, 1.5) * v[3],
					0.14,
					zufall(0.4, 1.2) * v[3],
					ton(KAKAO, 0.2),
					"SmoothPlastic",
					true
				)
				p.CFrame = C.new(cos(a) * i * 0.24 * v[3], 0.2, sin(a) * i * 0.22 * v[3])
					* C.Angles(zufall(-0.3, 0.3), zufall(0, 6), zufall(-0.3, 0.3))
				an(p)
			end
		end)
	end
	pfuetze(EI_X - 7.4, EI_Z + 3.4, 6.5, 5.4)
	-- Absperrung mit Kordeln. Vor dem Loch ist sie umgerissen
	local RING, SCHRITT = 7.4, 2 * math.asin(2 / 7.4)
	for i = 0, 8 do
		local a = math.atan2(1, 0.9) - 0.98 + (i - 3) * SCHRITT + 0.7
		pfosten(EI_X + sin(a) * RING, EI_Z + cos(a) * RING)
		if i < 8 then
			local m = a + SCHRITT / 2
			local tief = cos(SCHRITT / 2) * RING
			kordel(C.new(EI_X + sin(m) * tief, 2.98, EI_Z + cos(m) * tief) * C.Angles(0, m, 0), 4)
		end
	end
	for _, v in { { -65.4, 9.2, 0.5 }, { -63.6, -4, 2.2 } } do
		setze(
			"Kordelpfosten",
			C.new(v[1], 0.42, v[2]) * C.Angles(0, v[3], 0) * C.Angles(pi / 2 - 0.12, 0, 0),
			1,
			function(an)
				an(pipe(0, 0.1, 0, 0.16, 1.04, "y", MESSING))
				an(pipe(0, 1.6, 0, 2.9, 0.15, "y", MESSING))
				an(ei("Knauf", 0, 3.1, 0, 0.38, 0.38, 0.38, MESSING, "Metal"))
			end
		)
	end

	-- Riesige nackte Füße gehen vom Ei zur Tür nach Westen
	local gang = V(-79, 0, 18) - V(-63.2, 0, 7)
	local weg = gang.Unit
	for i = 0, 6 do
		local seite = i % 2 == 0 and 0.95 or -0.95
		local x = -63.2 + weg.X * i * 2.65 - weg.Z * seite
		local z = 7 + weg.Z * i * 2.65 + weg.X * seite
		local lage = C.new(x, 0.13, z) * richtung(weg.X, weg.Z)
		setze("Riesenspur", lage, i % 2 == 0 and 1.02 or 0.98, function(an)
			an(ei("Ferse", 0, 0.03, -0.7, 0.8, 0.08, 0.9))
			an(ei("Ballen", 0, 0.03, 0.35, 1, 0.08, 1.1))
			for k = 0, 4 do
				an(ei("Zeh", -0.38 + k * 0.21, 0.03, 1.05 - k * 0.05, 0.3 - k * 0.03, 0.07, 0.3))
			end
		end)
	end

	-- Die Schulklasse steht vor dem Loch. Einer schaut zur Tür, ein Platz ist noch frei
	local KLASSE = {
		{ -68.4, -5.6 },
		{ -68.4, -2.4 },
		{ -68.4, 0.8 },
		{ -68.4, 4, true },
		{ -71.8, -4 },
		{ -71.8, -0.8 },
		{ -71.8, 2.4 },
	}
	for i, v in KLASSE do
		local x, z = v[1], v[2]
		local punkt = pipe(x, 0.09, z, 0.03, 2.1, "y", rgb(150, 138, 110))
		punkt.Material = E.Material.Concrete
		if v[3] then
			local p = part("Platznummer", x, 0.12, z, 1.7, 0.02, 1.1, DUNKEL, nil, true)
			p.Transparency = 1
			p.CFrame *= C.Angles(0, -pi / 2, 0)
			text(p, "kommt\nnoch", "Top", rgb(62, 14, 12))
		else
			local blick = i == 7 and richtung(-1, 2) or richtung(EI_X - x, EI_Z - z + zufall(-2, 2))
			kind(x, 0.09, z, blick, zufall(0.94, 1.1))
			local kern = w.sperre(pipe(x, 2.1, z, 4.2, 1.5, "y", KAKAO))
			kern.CanCollide = true
		end
	end

	-- Kassenhäuschen
	local KX, KZ = -38.6, 7
	w.sperre(part("Kassenkern", KX, 4.6, KZ, 6, 9.2, 6, HOLZ))
	for _, s in { -1, 1 } do
		part("Kassenwand", KX, 1.7, KZ + s * 2.9, 6, 3.4, 0.2, rgb(70, 24, 22), "Wood", true)
		part("Kassenwand", KX + s * 2.9, 1.7, KZ, 0.2, 3.4, 5.6, rgb(70, 24, 22), "Wood", true)
		for _, t in { -1, 1 } do
			part("Eckpfosten", KX + s * 2.85, 4.5, KZ + t * 2.85, 0.4, 9, 0.4, HOLZ, "Wood", true)
		end
		for k = -1, 1 do
			part("Füllung", KX + k * 1.8, 1.7, KZ + s * 3.02, 1.4, 2.3, 0.08, rgb(48, 16, 15), "Wood", true)
			part("Füllung", KX + s * 3.02, 1.7, KZ + k * 1.7, 0.08, 2.3, 1.3, rgb(48, 16, 15), "Wood", true)
		end
		local glas = part("Kassenglas", KX + s * 2.9, 5.7, KZ, 0.06, 4.4, 5.4, rgb(70, 74, 64), "Glass", true)
		glas.Transparency = 0.6
		glas = part("Kassenglas", KX, 5.7, KZ + s * 2.9, 5.4, 4.4, 0.06, rgb(70, 74, 64), "Glass", true)
		glas.Transparency = s == 1 and 0.78 or 0.6
	end
	part("Zahlbrett", KX, 3.5, KZ + 3.1, 6.6, 0.2, 1.3, HOLZ, "Wood", true)
	part("Kassendach", KX, 8.2, KZ, 7, 0.7, 7, HOLZ, "Wood", true)
	for k = 0, 6 do
		local farbe = k % 2 == 0 and rgb(82, 22, 20) or rgb(136, 120, 90)
		local p = part("Markise", KX - 3.3 + k * 1.1, 7.7, KZ + 4, 1.1, 0.08, 2, farbe, "Fabric", true)
		p.CFrame *= C.Angles(0.42, 0, 0)
		ei("Fransen", KX - 3.3 + k * 1.1, 7.24, KZ + 4.9, 1.06, 0.7, 0.1, farbe, "Fabric")
	end
	part("Kassendach", KX, 8.8, KZ, 5.4, 0.6, 5.4, rgb(70, 24, 22), "Wood", true)
	local schild = part("Kassenschild", KX, 9.6, KZ + 2.6, 5.2, 1.3, 0.2, rgb(36, 22, 15), "Wood", true)
	text(schild, "KASSE", "Back", rgb(172, 138, 74))
	local preise = part("Preistafel", KX + 4.1, 2.2, KZ + 4.6, 2.1, 3, 0.12, rgb(26, 32, 29), "Slate", true)
	preise.CFrame *= C.Angles(-0.16, 0.2, 0)
	preise.CanCollide = true
	text(preise, "ERWACHSENE\n3,–\n\nKINDER\nFREI", "Back", rgb(156, 152, 138))
	w.strecke("Aufsteller", KX + 3.4, 0.05, KZ + 3.7, KX + 3.6, 3.4, KZ + 4.3, 0.12, HOLZ, "Wood")
	w.strecke("Aufsteller", KX + 4.8, 0.05, KZ + 3.4, KX + 5, 3.4, KZ + 4, 0.12, HOLZ, "Wood")
	-- Auf dem Kassenplatz sitzt niemand. Es steht jemand hinter der Scheibe
	part("Hocker", KX + 0.3, 0.8, KZ + 1.4, 1.8, 1.6, 1.8, HOLZ, "Wood", true)
	kind(KX + 0.3, 1.6, KZ + 1.5, richtung(0.35, 1), 1.02)
	hand(C.new(KX - 1.2, 5.5, KZ + 2.95), rgb(38, 21, 12))
	hand(C.new(KX + 1.8, 5.2, KZ + 2.95) * C.Angles(0, 0, -0.25), rgb(38, 21, 12), 0.15)
	for k = 0, 4 do
		local p = part(
			"Eintrittskarte",
			KX - 2 + k * 0.62,
			3.63,
			KZ + 3.2 + (k % 2) * 0.2,
			0.5,
			0.02,
			0.26,
			rgb(142, 118, 80),
			"Fabric",
			true
		)
		p.CFrame *= C.Angles(0, k * 0.7, 0)
	end

	-- Vitrinen. `seite` 1 schaut nach +Z, -1 nach -Z
	local function vitrine(x, z, seite, aufschrift, heil, fuellen)
		local lage = C.new(x, 0, z) * C.Angles(0, seite == 1 and 0 or pi, 0)
		local function an(p)
			p.CFrame = lage * p.CFrame
			return p
		end
		an(part("Vitrinensockel", 0, 1.35, 0, 4.6, 2.7, 3, HOLZ, "Wood"))
		an(part("Vitrinenboden", 0, 2.76, 0, 4.4, 0.1, 2.8, rgb(52, 16, 16), "Fabric", true))
		an(part("Sockelleiste", 0, 0.25, 0, 4.8, 0.5, 3.2, rgb(40, 24, 16), "Wood", true))
		an(part("Vitrinendeckel", 0, 7.2, 0, 4.6, 0.35, 3, HOLZ, "Wood", true))
		for _, i in { -1, 1 } do
			for _, k in { -1, 1 } do
				an(part("Vitrinenkante", i * 2.2, 4.95, k * 1.4, 0.16, 4.4, 0.16, MESSING, "Metal", true))
			end
			local glas = an(part("Vitrinenglas", i * 2.22, 4.9, 0, 0.05, 4.2, 2.7, rgb(82, 88, 78), "Glass", true))
			glas.Transparency = 0.74
		end
		an(w.sperre(part("Vitrinenkern", 0, 4.95, 0, 4.4, 4.5, 2.8, DUNKEL)))
		if heil then
			local glas = an(part("Vitrinenglas", 0, 4.9, 1.42, 4.3, 4.2, 0.05, rgb(82, 88, 78), "Glass", true))
			glas.Transparency = 0.8
		else
			for k = 1, 12 do
				local s = an(
					part(
						"Scherbe",
						zufall(-2.1, 2.1),
						0.1,
						zufall(1.8, 3.2),
						zufall(0.3, 0.9),
						0.04,
						zufall(0.2, 0.6),
						rgb(104, 112, 100),
						"Glass",
						true
					)
				)
				s.Transparency = 0.35
				s.CFrame *= C.Angles(zufall(-0.1, 0.1), k, 0)
			end
			-- Spitze Reste im Rahmen: dünne Keile sind rechtwinklige Dreiecke
			for _, v in { { -1.75, 3.3, 1, 0.8 }, { 1.6, 3.4, 1.2, 1 }, { 1.8, 6.5, 1, 0.7 }, { -1.5, 6.4, 1.3, 1.2 } } do
				local s = b.neu("WedgePart", "Scherbe", b.raum())
				s.Size, s.Color, s.Material = V(0.05, v[3], v[4]), rgb(104, 112, 100), E.Material.Glass
				s.Anchored, s.CanCollide, s.CanTouch, s.CanQuery, s.CastShadow = true, false, false, false, false
				s.Transparency = 0.5
				-- Der rechte Winkel des Keils sitzt in der Ecke des Rahmens
				local rechts, oben = v[1] > 0, v[2] > 5
				s.CFrame = C.new(v[1], v[2], 1.42)
					* C.Angles(0, 0, oben and pi or 0)
					* C.Angles(0, (rechts ~= oben) and pi / 2 or -pi / 2, 0)
				an(s)
			end
		end
		text(
			an(part("Messingschild", 0, 1.75, 1.54, 3.7, 0.95, 0.06, rgb(108, 82, 44), "Metal", true)),
			aufschrift,
			"Back",
			rgb(28, 18, 12)
		)
		if fuellen then
			fuellen(lage * C.new(0, 2.82, 0), an)
		end
	end
	local function einHase(g, dreh)
		return function(lage)
			local p = lage.Position
			local _, y = lage:ToOrientation()
			hase(p.X, p.Y, p.Z, C.Angles(0, y + (dreh or 0), 0), g)
		end
	end
	vitrine(-72.5, 27.6, -1, "OSTERHASE\n1931", true, einHase(0.82, 0.3))
	vitrine(-64.5, 27.6, -1, "FAMILIE HASE\n1952", true, function(lage)
		for _, v in { { -1.1, -0.2, 0.52, 0.4 }, { 0.1, 0.3, 0.4, 0 }, { 1.1, -0.1, 0.6, -0.5 } } do
			local p = (lage * C.new(v[1], 0, v[2])).Position
			hase(p.X, p.Y, p.Z, C.Angles(0, pi + v[4], 0), v[3])
		end
	end)
	vitrine(-56.5, 27.6, -1, "DER NEUE\n1988", false, function(_, an)
		-- Leer. Nur ein Abdruck im Staub und Schokolade am Rahmen
		an(ei("Staubrand", 0, 2.84, 0, 2.6, 0.05, 2, rgb(116, 104, 86), "Fabric"))
		an(ei("Abdruck", 0, 2.86, 0, 1.9, 0.05, 1.4, rgb(44, 13, 13), "Fabric"))
		for k = 0, 5 do
			local l = zufall(0.3, 0.8)
			an(pipe(-1.9 + k * 0.72, 2.7 - l / 2, 1.56, l, zufall(0.12, 0.26), "y", KAKAO)).Material =
				E.Material.SmoothPlastic
		end
	end)
	vitrine(-48.5, 27.6, -1, "PRALINEN\nseit 1913", true, function(_, an)
		for i = 0, 2 do
			an(part("Auslage", 0, 3.1 + i * 0.5, 0.7 - i * 0.7, 3.8, 0.6 + i * 0.02, 0.7, HOLZ, "Wood", true))
			for k = 0, 4 do
				if zufall(0, 1) > 0.2 then
					an(ei("Praline", -1.5 + k * 0.75, 3.55 + i * 0.5, 0.7 - i * 0.7, 0.5, 0.4, 0.5, ton(KAKAO, 0.35)))
				end
			end
		end
	end)
	vitrine(-40.5, 27.6, -1, "FUNDSACHEN\nbitte abholen", true, function(_, an)
		for k, farbe in { rgb(86, 32, 26), rgb(30, 46, 64), rgb(72, 66, 34) } do
			local x = -1.4 + (k - 1) * 1.35
			local tasche = an(part("Kindertasche", x, 3.4, -0.2 + (k % 2) * 0.3, 1.1, 1.2, 0.6, farbe, "Fabric", true))
			tasche.CFrame *= C.Angles(0, k * 0.5, k == 2 and 0.3 or 0)
			an(part("Klappe", x, 3.75, 0.12 + (k % 2) * 0.3, 1.14, 0.55, 0.1, ton(farbe, 0.2), "Fabric", true))
		end
		for k = 0, 2 do
			an(ei("Handschuh", -0.8 + k * 0.9, 2.95, 0.95, 0.42, 0.22, 0.6, rgb(104, 60, 40), "Fabric"))
		end
	end)
	vitrine(-59, -17.7, 1, "NIKOLAUSHASE\nmisslungen", true, einHase(0.86, -0.5))
	vitrine(-52, -17.7, 1, "GUSSFORM Nº 13", true, function(_, an)
		for _, i in { -1, 1 } do
			local schale = an(ei("Gussform", i * 1.05, 4.2, 0, 1.7, 2.9, 0.9, rgb(92, 94, 92), "Metal"))
			schale.CFrame *= C.Angles(0, i * 0.25, 0)
			an(ei("Hohlform", i * 1.05, 4.2, 0.24, 1.2, 2.3, 0.7, rgb(22, 18, 16)))
		end
	end)
	hand(C.new(-65.2, 5, 26.13) * C.Angles(0, pi, 0.1), rgb(44, 26, 16), 0.2)
	hand(C.new(-63.6, 4.4, 26.13) * C.Angles(0, pi, -0.2), rgb(44, 26, 16), 0.3)

	-- Geschichte der Fabrik an der Ostwand
	local JAHRE = { "1913\nDie Fabrik öffnet", "1954\nKessel 13 wird gebaut", "1987\nDas Ei wird fertig", "1988" }
	for i, inhalt in JAHRE do
		local z = -16.5 + (i - 1) * 6
		part("Rahmen", -30.75, 7.4, z, 0.2, 5, 4.6, HOLZ, "Wood", true)
		local p = part("Bild", -30.9, 7.4, z, 0.1, 4.4, 4, rgb(116, 98, 70), "Fabric", true)
		if i < 4 then
			text(p, inhalt, "Left", rgb(42, 26, 17))
		else
			p.Color = rgb(96, 80, 58)
			text(p, inhalt .. "\n\n", "Left", rgb(42, 26, 17))
			for k = 1, 9 do
				local kratz = part(
					"Kratzer",
					-30.97,
					6.6 + zufall(-0.7, 0.7),
					z + zufall(-0.9, 0.9),
					0.03,
					zufall(1.4, 2.8),
					0.1,
					rgb(20, 12, 9),
					"SmoothPlastic",
					true
				)
				kratz.CFrame *= C.Angles(0.9 + zufall(-0.35, 0.35) + (k % 3 == 0 and 1.4 or 0), 0, 0)
			end
		end
		schmutz(-30.98, 6, z, 4, 3.4, "Left", rgb(16, 10, 7), 0.35)
	end
	-- Westwand: Führungsplan und Hausordnung
	local ordnung = part("Hausordnung", -79.3, 7.2, 4, 0.12, 6, 5, rgb(112, 96, 70), "Fabric", true)
	text(
		ordnung,
		"HAUSORDNUNG\n\n1. Bleibt bei der Gruppe.\n2. Nichts anfassen.\n3. Zählt euch am Ende\nnoch einmal nach.",
		"Right",
		rgb(44, 26, 17)
	)
	schmutz(-79.2, 5, 3, 5, 5, "Right", rgb(16, 10, 7), 0.3)

	-- Hängendes Willkommensbanner, eine Seite ist abgerissen
	for i = 0, 7 do
		local z = 9 + i * 2.4
		local fall = i < 5 and 0 or (i - 4) ^ 2 * 0.22
		local p = part("Banner", -46, 11.4 - fall, z, 0.07, 1.9, 2.44, ton(rgb(84, 26, 23), 0.1), "Fabric", true)
		p.CFrame *= C.Angles(fall > 0 and (i - 4) * 0.13 or 0, 0, 0)
	end
	local gruss = part("Bannertext", -45.94, 11.4, 14.4, 0.02, 1.6, 12, ROT, nil, true)
	gruss.Transparency = 1
	text(gruss, "WILLKOMMEN IM MUSEUM", "Right", rgb(160, 136, 92))
	for _, z in { 8.2, 18 } do
		w.strecke("Schnur", -46, 12.3, z, -46, 14, z, 0.06, DUNKEL, "Fabric")
	end

	-- Bretterverschlag um den Schacht aus dem Büro
	for k = 0, 9 do
		local x = -79.2 + k * 1.44
		part("Brett", x, 7, -11.27, 1.4, 14, 0.12, ton(rgb(72, 50, 34), 0.25), "WoodPlanks", true)
	end
	kasten("Brett", -65.3, -65, 7, 14, -17.7, -11.2, rgb(66, 46, 31), "WoodPlanks", true)
	kasten("Bretterwand", -65.4, -65, 0, 14, -19.5, -17.6, rgb(66, 46, 31), "WoodPlanks")
	kasten("Brett", -65.4, -64.9, 0, 14, -11.6, -11.1, HOLZ, "Wood", true)
	local verbot = part("Verbotsschild", -64.9, 8.2, -14.5, 0.1, 1.5, 4.6, rgb(120, 104, 76), "Wood", true)
	text(verbot, "NUR FÜR PERSONAL", "Right", rgb(74, 18, 14))
	verbot.CFrame *= C.Angles(0.09, 0, 0)

	-- Kleinkram
	w.bauteil("Schutt", C.new(-76.6, 0.55, 26.6), 4, 1.1, 3.2, function(an)
		for i = 1, 9 do
			local a, l = i * 2.4, 1.68 * math.sqrt(i / 9)
			local p = part("Ziegel", 0, 0, 0, 0.95, 0.32, 0.46, ton(rgb(104, 60, 46), 0.25), "Brick", true)
			p.CFrame = C.new(cos(a) * l, i < 5 and 0.02 or -0.3, sin(a) * l * 0.8) * C.Angles(0, zufall(0, 6), 0.1)
			an(p)
		end
	end)
	for i = 1, 14 do
		local p = part(
			"Prospekt",
			zufall(-74, -34),
			0.13,
			zufall(12, 24),
			0.9,
			0.02,
			1.25,
			ton(rgb(124, 106, 78), 0.2),
			"Fabric",
			true
		)
		p.CFrame *= C.Angles(0, i, 0)
	end

	-- Licht: vier alte Leuchten und ein Strahler auf dem Ei
	for _, v in { { -40, 14 }, { -70, 12 }, { -40, -10 }, { -56, 22 } } do
		w.lampe(v[1], 10.4, v[2], 14, rgb(255, 190, 122))
		for k = 0, 2 do
			pipe(v[1], 11.1 + k * 0.24, v[2], 0.26, 2.4 - k * 0.7, "y", rgb(76, 58, 32))
		end
	end
	local strahler = pipe(EI_X + 3, 13, EI_Z + 5, 0.9, 0.8, "y", DUNKEL)
	local kegel = b.neu("SpotLight", "Strahler", strahler)
	-- Der Zylinder liegt gedreht, seine rechte Seite zeigt nach oben und die linke nach unten
	kegel.Face = E.NormalId.Left
	kegel.Angle, kegel.Range, kegel.Brightness, kegel.Enabled = 80, 26, 1.6, false
	kegel.Color = rgb(255, 214, 160)
	kegel:AddTag("Lampe")

	w.spind(-44, 0, -17.6)
	w.spind(-34, 0, -17.6)
	w.marke("SicherungPlatz", -60, -9.5, 1)
	w.marke("DosenPlatz", -33, 25, 0.5)
	w.marke("BatteriePlatz", -76, -8, 0.5)
	w.marke("Schatten", -48, -11, 2.75)
end
