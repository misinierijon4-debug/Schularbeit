-- Baut die Karte der Kunststunde: Klassenzimmer 1a (Maße wie in der Schule), zwei Abschnitte Kreidewelt und Roan als
-- Platzhalter. Ergebnis: karte/kunststunde/Kunststunde.rbxm. Start: lune run karte/kunststunde/bauen
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local lade = require("../../tests/kunststunde/laden").lade
local Z = lade("Zahlen")
local Strich = lade("Kreidestrich")
local Puppe = lade("RoanPuppe")
local Bewegung = lade("Bewegung")
local werkzeug = require("../werkzeug")
local V, C, E, rgb = r.Vector3.new, r.CFrame, r.Enum, r.Color3.fromRGB
local pi = math.pi

local map = r.Instance.new("Model")
map.Name = Z.Karte
local raum
local function neu(art, name, eltern)
	local o = r.Instance.new(art)
	o.Name = name
	o.Parent = eltern
	return o
end
local function part(name, x, y, z, b, h, t, farbe, mat, zier)
	local p = neu("Part", name, raum)
	p.Size, p.CFrame, p.Anchored = V(b, h, t), C.new(x, y, z), true
	p.Material, p.Color = E.Material[mat or "Concrete"], farbe
	p.TopSurface, p.BottomSurface = E.SurfaceType.Smooth, E.SurfaceType.Smooth
	if zier then
		p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	end
	return p
end
local function pipe(x, y, z, lang, dick, achse, farbe)
	local p = part("Rohr", x, y, z, lang, dick, dick, farbe or rgb(70, 72, 68), "Metal", true)
	p.Shape = E.PartType.Cylinder
	p.CFrame *= C.Angles(0, achse == "z" and pi / 2 or 0, achse == "y" and pi / 2 or 0)
	return p
end
local function schild(p, text, seite, farbe)
	local gui = neu("SurfaceGui", "Aufschrift", p)
	gui.Face = E.NormalId[seite]
	gui.SizingMode = E.SurfaceGuiSizingMode.FixedSize
	local breit = math.max(p.Size.X, p.Size.Z)
	gui.CanvasSize = r.Vector2.new(600, math.floor(600 * p.Size.Y / breit))
	gui.LightInfluence = 0.85
	local l = neu("TextLabel", "Text", gui)
	l.Size, l.BackgroundTransparency = r.UDim2.fromScale(1, 1), 1
	l.TextColor3, l.TextScaled, l.TextWrapped, l.Text = farbe, true, true, text
end
local function marke(tag, x, y, z)
	local p = part(tag, x, y, z, 0.4, 0.4, 0.4, rgb(200, 190, 160), "SmoothPlastic", true)
	p.Transparency, p.CastShadow = 1, false
	p:AddTag(tag)
	return p
end
local w = werkzeug({
	part = part,
	pipe = pipe,
	neu = neu,
	map = map,
	raum = function(ziel)
		raum = ziel or raum
		return raum
	end,
}, 4711)
local zufall, ton, schmutz = w.zufall, w.ton, w.schmutz
-- Kreidelinien: ebene zeigt mit Z zum Betrachter
local function linien(name, ebene, liste, dick, farbe, mat, wackeln, zackig)
	local m = neu("Model", name, raum)
	for _, punkte in liste do
		for _, s in Strich.stuecke(punkte, 1.2, wackeln or 0.04, zackig) do
			local cf, g = Strich.teil(ebene, s, dick)
			local p = part("Strich", 0, 0, 0, g.X, g.Y, g.Z, farbe or Strich.WEISS, mat or "SmoothPlastic", true)
			p.CFrame, p.CastShadow, p.Parent = cf, false, m
		end
	end
	return m
end

local HOLZ, HOLZ_D, HOLZ_H = rgb(98, 72, 46), rgb(62, 42, 28), rgb(108, 80, 52)
local PUTZ, SOCKEL, STAHL, TAFEL = rgb(132, 126, 108), rgb(48, 68, 58), rgb(52, 58, 56), rgb(28, 48, 38)
local PAPIER, MESSING = rgb(182, 174, 152), rgb(154, 124, 66)

------------------------------------------------------------------ Klassenzimmer 1a: X -62 bis -34, Z 0 bis 34, Höhe 14
raum = neu("Model", "Klassenzimmer 1a", map)
part("Boden", -48, -0.5, 17, 30, 1, 36, rgb(70, 50, 34), "WoodPlanks")
for i = 0, 6 do
	part("Diele", -60 + i * 4, 0.02, 17, 3.88, 0.04, 33.6, ton(rgb(88, 62, 40), 0.16), "WoodPlanks", true)
end
part("Decke", -48, 14.5, 17, 30, 1, 36, rgb(108, 104, 92))
for _, z in { 7, 17, 27 } do
	part("Deckenbalken", -48, 13.6, z, 28, 0.8, 0.9, rgb(86, 82, 72), "Concrete", true)
end
-- Wände. Oberkante Sockel bei 4,2
local function wand(name, x, z, b, t, y1, y2)
	local function stueck(n, von, bis, farbe)
		if bis > von then
			part(n, x, (von + bis) / 2, z, b, bis - von, t, farbe)
		end
	end
	stueck("Sockel", y1, math.min(y2, 4.2), SOCKEL)
	stueck(name, math.max(y1, 4.2), y2, PUTZ)
end
wand("Nordwand", -48, -0.5, 30, 1, 0, 14)
wand("Südwand", -48, 34.5, 30, 1, 0, 14)
-- Ostwand mit der vernagelten vorderen und der hinteren Tür, dazwischen die leere Wand für die gemalte Tür
for _, s in { { 1.5, 3 }, { 17, 12 }, { 32.5, 3 } } do
	wand("Ostwand", -33.5, s[1], 1, s[2], 0, 14)
end
for _, z in { 7, 27 } do
	wand("Ostwand", -33.5, z, 1, 8, 10, 14)
	part("Türzarge", -33.9, 10.15, z, 0.6, 0.4, 8.4, HOLZ_D, "Wood", true)
	for _, s in { -1, 1 } do
		part("Türzarge", -33.9, 5, z + s * 4.05, 0.6, 10, 0.4, HOLZ_D, "Wood", true)
	end
end
-- Westwand mit drei hohen Fenstern
local function fenster(z)
	wand("Westwand", -62.5, z, 1, 8, 0, 3.6)
	wand("Westwand", -62.5, z, 1, 8, 11.4, 14)
	local glas = part("Glas", -62.5, 7.5, z, 0.15, 7.8, 8, rgb(70, 88, 112), "Glass")
	glas.Transparency, glas.CastShadow = 0.72, false
	part("Fensterbank", -61.9, 3.6, z, 1.5, 0.3, 8.4, HOLZ_D, "Wood", true)
	for _, dz in { -4, -1.35, 1.35, 4 } do
		part("Sprosse", -62.3, 7.5, z + dz, 0.4, 7.8, 0.28, HOLZ_D, "Wood", true)
	end
	for _, y in { 6.4, 9, 11.4 } do
		part("Sprosse", -62.3, y, z, 0.4, 0.24, 8, HOLZ_D, "Wood", true)
	end
	-- Heizkörper darunter
	part("Heizkern", -61.1, 1.7, z, 0.5, 2.2, 6, rgb(112, 108, 98), "Metal", true)
	for k = -5, 5 do
		part("Heizrippe", -61.05, 1.7, z + k * 0.55, 0.85, 2.5, 0.26, rgb(122, 118, 106), "CorrodedMetal", true)
	end
	pipe(-61.1, 0.2, z, 7.4, 0.2, "z", STAHL)
end
for _, z in { 7.5, 17, 26.5 } do
	fenster(z)
end
for _, s in { { 1.25, 4.5 }, { 12.25, 1.5 }, { 21.75, 1.5 }, { 32.25, 3.5 } } do
	wand("Westwand", -62.5, s[1], 1, s[2], 0, 14)
end
-- Mond: zwei schmale Streifen Licht durch die Fenster
for _, z in { 9, 24 } do
	local mond = part("Mond", -72, 15, z, 0.4, 0.4, 0.4, rgb(150, 172, 210), "SmoothPlastic", true)
	mond.Transparency, mond.CastShadow = 1, false
	mond.CFrame = C.lookAt(V(-72, 15, z), V(-55, 0, z + 2))
	local l = neu("SpotLight", "Mondlicht", mond)
	l.Face, l.Angle, l.Range, l.Brightness = E.NormalId.Front, 46, 46, 0.9
	l.Color, l.Shadows = rgb(132, 158, 208), true
end
-- Leisten
for _, z in { 0.1, 33.9 } do
	part("Leiste", -48, 4.25, z, 28, 0.25, 0.2, HOLZ_D, "Wood", true)
end
part("Leiste", -34.1, 4.25, 17, 0.2, 0.25, 12, HOLZ_D, "Wood", true)

-- Podest und Tafel
part("Podest", -48, 0.16, 2.7, 20, 0.32, 4.6, rgb(70, 48, 32), "WoodPlanks")
part("Podestkante", -48, 0.16, 5.05, 20.2, 0.34, 0.2, HOLZ_D, "Wood", true)
local t = Z.Tafel
local tafel = part("Tafel", t.X, t.Y, t.Z - 0.1, t.Breite, t.Hoehe, 0.2, TAFEL, "SmoothPlastic")
tafel:AddTag("Tafel")
tafel:SetAttribute("Raum", "Klassenzimmer 1a")
part("Tafelrücken", t.X, t.Y, 0.45, t.Breite + 0.5, t.Hoehe + 0.5, 0.9, HOLZ_D, "Wood")
for _, s in { -1, 1 } do
	part("Rahmen", t.X + s * (t.Breite / 2 + 0.15), t.Y, 1, 0.3, t.Hoehe + 0.6, 0.34, HOLZ, "Wood", true)
	part("Rahmen", t.X, t.Y + s * (t.Hoehe / 2 + 0.15), 1, t.Breite, 0.3, 0.34, HOLZ, "Wood", true)
end
-- Kreideablage mit Resten und Schwamm
part("Ablage", t.X, 3.3, 1.35, t.Breite, 0.14, 0.7, HOLZ, "Wood", true)
for i, x in { -52.4, -51.2, -49, -46.3, -44.9 } do
	local k = pipe(x, 3.45, 1.35, zufall(0.3, 0.7), 0.15, "x", rgb(222, 220, 206))
	k.CFrame *= C.Angles(0, i * 0.7, 0)
	k.Material = E.Material.SmoothPlastic
end
for _ = 1, 6 do
	schmutz(
		t.X + zufall(-4.5, 4.5),
		t.Y + zufall(-1.4, 1.4),
		1.02,
		zufall(3, 6),
		zufall(1.5, 3),
		"Back",
		rgb(150, 166, 152),
		0.9
	)
end
schmutz(t.X, 0.36, 2.2, 10, 2.2, "Top", rgb(196, 194, 184), 0.7)
-- Seitenflügel mit dem Strafsatz, immer wieder
for _, s in { -1, 1 } do
	local lage = C.new(t.X + s * 6.1, t.Y, 1.1) * C.Angles(0, -s * 0.24, 0) * C.new(s * 1.75, 0, 0)
	part("Flügel", 0, 0, 0, 3.4, 4.9, 0.16, TAFEL, "SmoothPlastic", true).CFrame = lage
	part("Flügelrahmen", 0, 0, 0, 3.7, 5.2, 0.12, HOLZ, "Wood", true).CFrame = lage * C.new(0, 0, -0.06)
	local zeilen = {}
	for _ = 1, 9 do
		table.insert(zeilen, "Ich male nicht im Unterricht.")
	end
	schild(raum:GetChildren()[#raum:GetChildren() - 1], table.concat(zeilen, "\n"), "Back", rgb(186, 184, 170))
end
-- Kreidewelt als Streifen unten auf der Tafel: Boden links und rechts vom Loch
local function streifen(x)
	local k = Z.Kreidewelt
	return Z.Streifen.X1 + (x - k.X1) / (k.X2 - k.X1) * (Z.Streifen.X2 - Z.Streifen.X1) - t.X
end
do
	local y = Z.Streifen.Y - t.Y
	local ebene = C.new(t.X, t.Y, t.Z + 0.04)
	local a, b = streifen(Z.Kreidewelt.Loch[1]), streifen(Z.Kreidewelt.Loch[2])
	linien("Streifen", ebene, {
		{ { streifen(-79), y }, { a, y }, { a + 0.1, y - 0.8 } },
		{ { b - 0.1, y - 0.8 }, { b, y }, { streifen(-31), y } },
		-- links das Fenster, rechts der Türgriff
		{ { streifen(-78.6), y }, { streifen(-78.6), y + 0.9 }, { streifen(-76), y + 0.9 }, { streifen(-76), y } },
	}, 0.05, nil, nil, 0.012)
end

-- Maltuer: Hier geht die gemalte Tür auf
local maltuer = marke("Maltuer", Z.Maltuer.X, Z.Maltuer.Hoehe / 2, Z.Maltuer.Z)
maltuer.CFrame = C.new(Z.Maltuer.X, Z.Maltuer.Hoehe / 2, Z.Maltuer.Z) * C.Angles(0, -pi / 2, 0)
schmutz(-34.06, 5, 17, 8, 8, "Left", rgb(32, 28, 22), 0.6)

-- Vordere Tür: vernagelt. Hintere Tür: der Ausgang, ihr fehlt der Griff
local function tuerblatt(z, name)
	local m = neu("Model", name, raum)
	local alt = raum
	raum = m
	local blatt = part("Türblatt", -33.9, 5, z, 0.35, 9.9, 7.8, rgb(74, 54, 36), "Wood")
	for _, y in { 2.6, 7.2 } do
		part("Füllung", -34.12, y, z, 0.1, 3.6, 5.6, rgb(58, 42, 28), "Wood", true)
	end
	part("Schlossblech", -34.14, 4.8, z + 3, 0.08, 1.2, 0.5, MESSING, "Metal", true)
	part("Loch", -34.2, 4.9, z + 3, 0.06, 0.26, 0.26, rgb(8, 7, 6), "SmoothPlastic", true)
	m.PrimaryPart = blatt
	raum = alt
	return m
end
tuerblatt(7, "Vordertür")
for _, v in { { 3.2, 0.14 }, { 5.4, -0.1 }, { 7.6, 0.06 } } do
	local b = part("Brett", -34.35, v[1], 7, 0.3, 0.9, 9, ton(HOLZ_H, 0.15), "WoodPlanks")
	b.CFrame *= C.Angles(v[2], 0, 0)
end
local ausgang = tuerblatt(Z.Ausgang.Z, "Ausgangstuer")
ausgang:SetAttribute("Dreht", true)
local angel = part("Drehpunkt", -33.9, 5, Z.Ausgang.Z - 3.9, 0.2, 9.9, 0.2, STAHL, "Metal", true)
angel.Transparency, angel.Parent = 1, ausgang
ausgang.PrimaryPart = angel
marke("Ausgang", Z.Ausgang.X, 4.9, Z.Ausgang.Z + 2)
-- Dahinter ein Stück dunkler Flur, damit die offene Tür nicht ins Nichts führt
part("Flurboden", -29, -0.5, 27, 8, 1, 12, rgb(74, 72, 64))
part("Flurwand", -25.5, 5, 27, 1, 10, 12, PUTZ)
part("Flurwand", -29, 5, 32.5, 8, 10, 1, PUTZ)
part("Flurwand", -29, 5, 21.5, 8, 10, 1, PUTZ)
part("Flurdecke", -29, 10.5, 27, 8, 1, 12, rgb(90, 88, 78))

-- Möbel
local function stuhl(x, z, dreh, lehnt)
	local lage = C.new(x, 0, z) * C.Angles(0, dreh, 0) * (lehnt or C.new())
	part("Sitz", 0, 0, 0, 1.8, 0.16, 1.7, HOLZ_H, "Wood").CFrame = lage * C.new(0, 1.75, 0)
	part("Lehne", 0, 0, 0, 1.8, 1.1, 0.14, HOLZ_H, "Wood", true).CFrame = lage * C.new(0, 3.1, 0.85)
	for _, s in { -0.75, 0.75 } do
		part("Bein", 0, 0, 0, 0.13, 1.75, 0.13, STAHL, "Metal", true).CFrame = lage * C.new(s, 0.87, -0.7)
		part("Bein", 0, 0, 0, 0.13, 3.6, 0.13, STAHL, "Metal", true).CFrame = lage * C.new(s, 1.8, 0.8)
	end
end
local function tisch(x, z, leer)
	part("Tischplatte", x, 2.75, z, 5.2, 0.18, 2.3, ton(HOLZ, 0.12), "Wood")
	part("Tischkante", x, 2.66, z + 1.16, 5.24, 0.26, 0.08, HOLZ_D, "Wood", true)
	part("Tischfach", x, 2.2, z, 4.7, 0.08, 1.9, STAHL, "Metal", true)
	for _, a in { -2.35, 2.35 } do
		for _, b in { -0.95, 0.95 } do
			part("Tischbein", x + a, 1.36, z + b, 0.16, 2.72, 0.16, STAHL, "Metal")
		end
		part("Kufe", x + a, 0.1, z, 0.18, 0.16, 2.1, STAHL, "Metal", true)
	end
	if leer then
		return
	end
	for _, s in { -1, 1 } do
		local blatt =
			part("Blatt", x + s * 1.2, 2.86, z + zufall(-0.2, 0.3), 1.2, 0.02, 1.6, ton(PAPIER, 0.1), "Fabric", true)
		blatt.CFrame *= C.Angles(0, zufall(-0.3, 0.3), 0)
		stuhl(x + s * 1.3, z + 1.95, zufall(-0.2, 0.2))
		-- Auf den Blättern: dasselbe Haus, immer wieder
		linien("Kinderbild", blatt.CFrame * C.new(0, 0.02, 0) * C.Angles(-pi / 2, 0, 0), {
			{ { -0.3, -0.4 }, { -0.3, 0.05 }, { 0, 0.35 }, { 0.3, 0.05 }, { 0.3, -0.4 }, { -0.3, -0.4 } },
		}, 0.035, rgb(46, 40, 60), nil, 0.01)
	end
	pipe(x, 2.88, z - 0.6, 0.7, 0.07, "x", rgb(172, 134, 42))
end
tisch(-55.2, 12.2)
tisch(-46.4, 12.2)
tisch(-55.2, 20.6)
tisch(-46.4, 20.6)
-- Die letzte Reihe. Hier sitzt er.
tisch(-55.2, 28.2, true)
stuhl(-55.2, 30.4, 0)
part("Klassenbuch", -56.6, 2.9, 28.1, 1.5, 0.16, 1.1, rgb(84, 26, 22), "Leather", true)
-- Lehrerpult links vorn, die Bühne für das Strichmännchen
part("Pult", -59.5, 1.5, 4.6, 2.8, 2.9, 5.4, rgb(70, 48, 32), "Wood")
part("Pultplatte", -59.5, 3.05, 4.6, 3.2, 0.24, 5.8, HOLZ, "Wood")
for _, z in { 3, 6.2 } do
	for _, y in { 0.9, 1.9 } do
		part("Schublade", -58.05, y, z, 0.1, 0.8, 2.2, HOLZ_H, "Wood", true)
		part("Knauf", -57.95, y, z, 0.16, 0.16, 0.4, MESSING, "Metal", true)
	end
end
-- Staffelei und Wasserbecken machen daraus den Kunstunterricht
local function staffelei(x, z, dreh, malt)
	local lage = C.new(x, 0, z) * C.Angles(0, dreh, 0)
	for _, s in { -1, 1 } do
		local b = part("Staffelei", 0, 0, 0, 0.18, 6.6, 0.18, HOLZ_H, "Wood", true)
		b.CFrame = lage * C.new(s * 1, 3.2, 0) * C.Angles(-0.14, 0, s * 0.1)
	end
	part("Staffelei", 0, 0, 0, 0.18, 6.4, 0.18, HOLZ_H, "Wood", true).CFrame = lage
		* C.new(0, 3.1, -1.2)
		* C.Angles(0.24, 0, 0)
	part("Leiste", 0, 0, 0, 3, 0.16, 0.5, HOLZ, "Wood", true).CFrame = lage * C.new(0, 2.6, 0.3)
	local brett = lage * C.new(0, 4.5, 0.1) * C.Angles(-0.14, 0, 0)
	part("Leinwand", 0, 0, 0, 3, 3.6, 0.14, PAPIER, "Fabric", true).CFrame = brett
	linien("Gemälde", brett * C.new(0, 0, 0.1), malt, 0.08, rgb(40, 34, 32), nil, 0.03)
end
local function koepfe(k, y)
	local kasten =
		{ { -0.5 * k, y }, { -0.5 * k, y + 0.9 * k }, { 0.5 * k, y + 0.9 * k }, { 0.5 * k, y }, { -0.5 * k, y } }
	return {
		kasten,
		{ { -0.28 * k, y + 0.34 * k }, { 0, y + 0.2 * k }, { 0.28 * k, y + 0.34 * k } },
		{ { 0, y }, { 0, y - 0.5 * k } },
		{ { -0.7 * k, y - 1.1 * k }, { -0.4 * k, y - 0.4 * k }, { 0.4 * k, y - 0.4 * k }, { 0.7 * k, y - 1.1 * k } },
	}
end
-- Zwei Bilder von ihm. Auf dem zweiten ist er näher
staffelei(-44.5, 31.2, pi - 0.25, koepfe(0.8, 0.2))
staffelei(-49.3, 32, pi + 0.15, koepfe(1.7, -0.2))
-- Pinnwand an der Südwand, Lampen an der Decke (aus), Papier am Boden
part("Pinnwand", -42, 7.4, 33.9, 7, 4, 0.14, rgb(112, 84, 56), "Fabric", true)
for i = 0, 2 do
	local blatt = part(
		"Kinderbild",
		-44 + i * 2.1,
		7.4 + zufall(-0.4, 0.4),
		33.8,
		1.5,
		1.9,
		0.04,
		ton(PAPIER, 0.1),
		"Fabric",
		true
	)
	blatt.CFrame *= C.Angles(0, pi, zufall(-0.1, 0.1))
	linien(
		"Kinderbild",
		blatt.CFrame * C.new(0, 0, 0.04),
		Strich.form(({ "Sonne", "Tuer", "Strichmann" })[i + 1], 1.3),
		0.05,
		rgb(50, 46, 84),
		nil,
		0.01
	)
end
for _, z in { 10, 24 } do
	part("Leuchte", -48, 12.6, z, 5, 0.3, 1, rgb(120, 120, 112), "Metal", true)
	pipe(-48, 12.4, z, 4.6, 0.22, "x", rgb(150, 152, 146)).Material = E.Material.Glass
	for _, s in { -2, 2 } do
		pipe(-48 + s, 13.2, z, 1.2, 0.08, "y", STAHL)
	end
end
for _ = 1, 9 do
	local b = part("Blatt", zufall(-59, -37), 0.06, zufall(8, 32), 0.9, 0.02, 1.2, ton(PAPIER, 0.2), "Fabric", true)
	b.CFrame *= C.Angles(0, zufall(0, 6), 0)
end
for _ = 1, 9 do
	schmutz(
		zufall(-59, -37),
		0.06 + zufall(0, 0.02),
		zufall(6, 31),
		zufall(5, 9),
		zufall(5, 9),
		"Top",
		rgb(26, 21, 16),
		0.72
	)
end
-- Startplätze. Roblox braucht dafür echte SpawnLocations
for _, s in Z.Start do
	local p = neu("SpawnLocation", "SpielerStart", raum)
	p.Size, p.CFrame, p.Anchored = V(2, 0.1, 2), C.new(s[1], 0.05, s[2]), true
	p.Transparency, p.CanCollide, p.CanTouch, p.CanQuery = 1, false, false, false
	p.Neutral, p.Enabled, p.Duration, p.CastShadow = true, true, 0, false
	p:AddTag("SpielerStart")
end

------------------------------------------------------------------ Kreidewelt
raum = neu("Model", "Kreidewelt", map)
local K = Z.Kreidewelt
local Y = K.Y
local SCHIEFER = rgb(13, 15, 15)
part("Schiefer", -55, Y + 6, -4.6, 120, 70, 1, SCHIEFER, "Slate", true).CastShadow = false
local function boden(name, x1, x2)
	part(name, (x1 + x2) / 2, Y - 6, 0, x2 - x1, 12, 8, SCHIEFER, "Slate").CastShadow = false
end
boden("Boden", K.X1 - 12, K.Loch[1])
boden("Boden", K.Loch[2], K.X2 + 12)
local function unsichtbar(name, x1, x2, y1, y2, z1, z2)
	local p =
		part(name, (x1 + x2) / 2, (y1 + y2) / 2, (z1 + z2) / 2, x2 - x1, y2 - y1, z2 - z1, SCHIEFER, "SmoothPlastic")
	p.Transparency, p.CastShadow = 1, false
	return p
end
-- Alles spielt sich auf einem schmalen Streifen ab, wie in einem Bilderbuch
unsichtbar("Vorn", K.X1 - 2, K.X2 + 2, Y - 2, Y + 16, 1.6, 2.6)
unsichtbar("Hinten", K.X1 - 2, K.X2 + 2, Y - 2, Y + 16, -2.6, -1.6)
unsichtbar("Anfang", K.X1 - 2, K.X1, Y, Y + 16, -3, 3)
unsichtbar("Ende", K.X2, K.X2 + 2, Y, Y + 16, -3, 3)
-- Ohne Brücke steht an beiden Kanten eine Wand, niemand kann stürzen
unsichtbar("Kante", K.Loch[1] - 0.6, K.Loch[1], Y, Y + 16, -3, 3)
unsichtbar("Kante", K.Loch[2], K.Loch[2] + 0.6, Y, Y + 16, -3, 3)
local bahn = unsichtbar("Fahrbahn", K.Loch[1], K.Loch[2], Y - 1, Y, -2, 2)
bahn.CanCollide = false

local WEISS, GRAU = Strich.WEISS, rgb(120, 122, 116)
-- vorn: auf der Kante des Bodens. hinten: auf der Schieferwand
local vorn, hinten = C.new(0, Y, 4.05), C.new(0, Y, -4.05)
linien("Bodenlinie", vorn, {
	{ { K.X1 - 12, 0 }, { K.Loch[1], 0 }, { K.Loch[1] + 0.5, -3 }, { K.Loch[1] - 0.2, -6 }, { K.Loch[1] + 0.6, -10 } },
	{ { K.Loch[2] - 0.6, -10 }, { K.Loch[2] + 0.2, -6 }, { K.Loch[2] - 0.5, -3 }, { K.Loch[2], 0 }, { K.X2 + 12, 0 } },
}, 0.16, WEISS, "Neon", 0.06)
-- Schraffur im Boden
do
	local liste = {}
	for x = K.X1 - 10, K.X2 + 10, 2.2 do
		if x < K.Loch[1] - 1.6 or x > K.Loch[2] + 1 then
			table.insert(liste, { { x, -0.7 - zufall(0, 0.4) }, { x - 0.8, -1.8 - zufall(0, 0.9) } })
		end
	end
	linien("Schraffur", vorn, liste, 0.09, GRAU, "Neon", 0.05)
end
-- Das Fenster zurück ins Klassenzimmer: eine Tafel von hinten, warm beleuchtet
do
	local x1, x2 = -79.2, -75.4
	local licht = part("Fensterlicht", (x1 + x2) / 2, Y + 3.6, -3.9, x2 - x1, 6.2, 0.1, rgb(150, 112, 58), "Neon", true)
	licht.Transparency = 0.35
	linien("Fenster", C.new(0, Y, -3.8), {
		{ { x1, 0.4 }, { x1, 6.8 }, { x2, 6.8 }, { x2, 0.4 }, { x1, 0.4 } },
		{ { x1, 3.6 }, { x2, 3.6 } },
		{ { (x1 + x2) / 2, 0.4 }, { (x1 + x2) / 2, 6.8 } },
	}, 0.2, WEISS, "Neon", 0.05)
	-- Pfeil zurück
	linien(
		"Pfeil",
		hinten,
		{ { { -69.5, 4 }, { -73.6, 4 } }, { { -72.6, 4.9 }, { -73.6, 4 }, { -72.6, 3.1 } } },
		0.16,
		GRAU,
		"Neon"
	)
end
-- Kulisse: schiefe Häuser, Mond, Wolken, kahle Bäume, eine Reihe Kinder ohne Gesichter
local function kreis(x, y, rad, n)
	local s = {}
	for i = 0, n or 12 do
		local a = i * 2 * pi / (n or 12)
		table.insert(s, { x + rad * math.cos(a), y + rad * math.sin(a) })
	end
	return s
end
local function haus(x, b, h, schief)
	local d = h * schief
	local function f(px, py)
		return { { px, py }, { px, py + 1.3 }, { px + 1, py + 1.3 }, { px + 1, py }, { px, py } }
	end
	linien("Haus", hinten, {
		{ { x, 0 }, { x + d, h }, { x + b / 2 + d * 1.3, h + 2.6 }, { x + b + d, h }, { x + b, 0 } },
		{ { x + d, h }, { x + b + d, h } },
		f(x + b * 0.2 + d * 0.5, h * 0.5),
		f(x + b * 0.62 + d * 0.5, h * 0.5),
	}, 0.13, GRAU, "Neon", 0.06)
end
haus(-68.6, 5, 7, 0.1)
haus(-47.4, 4.4, 6.4, 0.14)
haus(-88, 6, 8, 0.05)
local function baum(x, h)
	linien("Baum", hinten, {
		{ { x, 0 }, { x + 0.3, h } },
		{ { x + 0.15, h * 0.5 }, { x - 1.5, h * 0.85 }, { x - 2.1, h * 0.8 } },
		{ { x + 0.2, h * 0.65 }, { x + 1.7, h * 1.02 }, { x + 2.5, h } },
		{ { x + 0.25, h * 0.85 }, { x - 0.5, h * 1.2 } },
	}, 0.14, GRAU, "Neon", 0.07)
end
baum(-60.2, 6.4)
baum(-32, 7)
linien(
	"Mond",
	hinten,
	{ kreis(-53, 11.2, 1.5, 14), kreis(-52.5, 11.5, 0.3, 7), kreis(-53.6, 10.8, 0.2, 6) },
	0.15,
	WEISS,
	"Neon",
	0.03
)
for _, v in { { -71, 11.6 }, { -43, 10.8 }, { -61.5, 12.6 } } do
	local s = {}
	for i = 0, 3 do
		for k = 0, 4 do
			local a = pi - k * pi / 4
			table.insert(
				s,
				{ v[1] + i * 1.3 + 0.75 * math.cos(a), v[2] + 0.5 * math.sin(a) * (i % 2 == 0 and 1 or 1.5) }
			)
		end
	end
	linien("Wolke", hinten, { s }, 0.12, GRAU, "Neon", 0.03)
end
for i = 0, 2 do -- die Klasse, die er vergessen hat
	local x = -40.6 + i * 1.7
	linien("Kind", hinten, {
		kreis(x, 2.7, 0.45, 9),
		{ { x, 2.25 }, { x, 1.1 } },
		{ { x - 0.6, 1.5 }, { x, 2 }, { x + 0.6, 1.5 } },
		{ { x - 0.4, 0 }, { x, 1.1 }, { x + 0.4, 0 } },
	}, 0.1, GRAU, "Neon", 0.02)
end
-- Tiefe im Loch
linien("Tiefe", C.new(0, Y, 0), {
	{ { -57, -7 }, { -55, -6.6 }, { -53, -7.1 }, { -51, -6.6 }, { -49, -7 } },
	{ { -56.6, -8.4 }, { -54, -8 }, { -52, -8.5 }, { -49.6, -8.1 } },
}, 0.1, rgb(70, 74, 72), "Neon", 0.05)
-- Blasse Brücke als Hinweis, nur zu sehen, solange die echte fehlt
do
	local liste = {}
	for _, s in Strich.form("Bruecke", 0, 11) do
		for _, q in Strich.stuecke(s, 0.55, 0) do
			table.insert(liste, { { q[1], q[2] }, { (q[1] + q[3]) / 2, (q[2] + q[4]) / 2 } })
		end
	end
	linien("Hinweis", C.new(-53, Y - 1.85, 2.2), liste, 0.1, rgb(92, 96, 92), "Neon", 0)
end
-- Sockel mit dem Türgriff
linien(
	"Sockel",
	C.new(K.Griff, Y, -3.9),
	{ { { -1, 0 }, { -0.7, 1.9 }, { 0.7, 1.9 }, { 1, 0 } }, { { -0.95, 1.9 }, { 0.95, 1.9 } } },
	0.13,
	WEISS,
	"Neon",
	0.02
)
marke("Kreideort", K.Griff, Y + 3, 0)

-- Modelle entstehen um 0/0/0 und kommen dann an ihren Platz
local function versetze(m, cf)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.CFrame = cf * p.CFrame
		end
	end
end

-- Der Türgriff: Messing mit Kreiderand, Bild.luau bewegt ihn
raum = map
local griff = neu("Model", "Griff", map)
do
	local alt = raum
	raum = griff
	local kern = part("Kern", 0, 0, 0, 0.3, 0.3, 0.3, MESSING, "Metal", true)
	kern.Transparency = 1
	griff.PrimaryPart = kern
	pipe(0, 0, 0, 0.5, 0.42, "z", MESSING)
	pipe(0.62, 0, 0.3, 1.5, 0.3, "x", MESSING)
	part("Blech", 0, -0.1, -0.24, 0.5, 1.5, 0.08, MESSING, "Metal", true)
	w.ei("Ende", 1.38, 0, 0.3, 0.42, 0.42, 0.42, MESSING, "Metal")
	raum = alt
end
versetze(griff, C.new(K.Griff, Y + 3, 0))

-- Roans Schwamm in der Kreidewelt: rot und zackig umrandet, also seiner
local schwamm = neu("Model", "Schwamm", map)
raum = schwamm
do
	local kern = part("Kern", 0, 0, 0, 8, 3.8, 1.2, rgb(70, 58, 34), "Fabric", true)
	schwamm.PrimaryPart = kern
	linien(
		"Rand",
		C.new(0, 0, 0.75),
		{ { { -4, -1.9 }, { -4, 1.9 }, { 4, 1.9 }, { 4, -1.9 }, { -4, -1.9 } } },
		0.2,
		Strich.ROT,
		"Neon",
		0.1,
		true
	)
	-- Lange Finger greifen von oben darum
	for i = 0, 3 do
		local x = -2.4 + i * 1.6
		linien(
			"Finger",
			C.new(0, 0, 0.9),
			{ { { x - 0.35, 5 }, { x - 0.35, 0.6 }, { x, 0 }, { x + 0.35, 0.6 }, { x + 0.35, 5 } } },
			0.16,
			Strich.ROT,
			"Neon",
			0.06,
			true
		)
	end
end
versetze(schwamm, C.new(-50, Y - 60, 0))
neu("Folder", "Gemaltes", map)

------------------------------------------------------------------ Roan, PLATZHALTER
local roan = neu("Model", "RoanPlatzhalter", map)
roan:SetAttribute("Platzhalter", "Das echte Modell liegt in PR #35 und ist noch nicht bei Roblox")
raum = roan
do
	local ort, blick = Bewegung.roan("Sitz", "Sitz", 0)
	local wurzel = C.lookAt(ort, ort + blick)
	local lage, lang, gesicht = Puppe.haltung("Sitzt", 0)
	local kern = part("Wurzel", 0, 0, 0, 0.4, 0.4, 0.4, STAHL, "SmoothPlastic", true)
	kern.Transparency, kern.CFrame = 1, wurzel
	roan.PrimaryPart = kern
	for _, v in Puppe.TEILE do
		local g = v[2]
		local p = part(v[1], 0, 0, 0, g.X, lang[v[1]] or g.Y, g.Z, v[3], v[4], true)
		if v[5] then
			neu("SpecialMesh", "Form", p).MeshType = E.MeshType.Sphere
		end
		p.CFrame = wurzel * lage[v[1]]
		p.CastShadow = not string.find(v[1], "Finger")
		if v[1] == "Schwamm" then
			p.Transparency = 1
		end
	end
	for name, liste in Puppe.GESICHTER do
		local m = linien(
			name,
			wurzel * lage.Gesicht * C.new(0, 0, -0.15) * C.Angles(0, pi, 0),
			liste,
			0.07,
			rgb(226, 223, 208),
			nil,
			0.01
		)
		for _, p in m:GetChildren() do
			p.Transparency = name == gesicht and 0 or 1
		end
	end
end

fs.writeFile(`karte/kunststunde/{Z.Karte}.rbxm`, r.serializeModel({ map }))
local teile, lichter = 0, 0
for _, o in map:GetDescendants() do
	if o:IsA("BasePart") then
		teile += 1
	elseif o:IsA("Light") then
		lichter += 1
	end
end
print(`{Z.Karte}.rbxm gebaut: {teile} Teile, {lichter} Lichter.`)
