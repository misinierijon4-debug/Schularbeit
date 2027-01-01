-- Baut die Lobby: der Hof vor dem Personaleingang von Werk 13, nachts nach dem Regen (Plan: plan-lobby-und-duo.md).
-- Eigenes Modell „Lobby“, weit weg von der Fabrik. Vier Lastenaufzüge sind die Portale: Ihr Boden trägt das
-- Attribut „Portal“ (1 bis 4), daran erkennt src/server/Lobby.luau, wer im Aufzug steht. Das Attribut „Rolle“ sagt
-- src/client/Lobby.luau, was sich verändert. Keine Marken (Tags) benutzen, die gehören der Fabrik.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local werkzeug = require("./werkzeug")
local raumwerk = require("./raumwerk")
local Naechte = require("../src/shared/Naechte")
local C, E, V, rgb = r.CFrame, r.Enum, r.Vector3.new, r.Color3.fromRGB
local pi, sin, cos = math.pi, math.sin, math.cos
local ORT = V(0, 0, 800)

local ZIEGEL, STAHL, ROST = rgb(104, 62, 48), rgb(62, 66, 65), rgb(112, 66, 46)
local MESSING, CREME, GRUEN = rgb(186, 146, 78), rgb(214, 196, 160), rgb(52, 82, 72)
local BETON, DUNKEL, KAKAO = rgb(96, 91, 82), rgb(24, 23, 22), rgb(54, 33, 19)
local BERNSTEIN = rgb(255, 176, 74)

------------------------------------------------------------------ Bauhelfer (dieselbe Form wie in bauen.luau)
local function neu(klasse, name, eltern)
	local o = r.Instance.new(klasse)
	o.Name = name
	o.Parent = eltern
	return o
end
local lobby = neu("Model", "Lobby")
local raum
local function abschnitt(name)
	raum = neu("Model", name, lobby)
	return raum
end
local function part(name, x, y, z, w, h, d, farbe, stoff, bild)
	local p = neu("Part", name, raum)
	p.Size = V(w, h, d)
	p.CFrame = C.new(x, y, z)
	p.Anchored = true
	p.Color = farbe
	p.Material = E.Material[stoff or "Metal"]
	p.TopSurface = E.SurfaceType.Smooth
	p.BottomSurface = E.SurfaceType.Smooth
	if bild then
		p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	end
	return p
end
-- Zierteil ohne Kollision
local function zier(name, x, y, z, w, h, d, farbe, stoff)
	return part(name, x, y, z, w, h, d, farbe, stoff, true)
end
local function pipe(x, y, z, lang, dick, achse, farbe)
	local p = zier("Rohr", x, y, z, lang, dick, dick, farbe or ROST, "CorrodedMetal")
	p.Shape = E.PartType.Cylinder
	p.CFrame *= C.Angles(0, achse == "z" and pi / 2 or 0, achse == "y" and pi / 2 or 0)
	return p
end
local function dreh(p, x, y, z)
	p.CFrame *= C.Angles(x, y, z)
	return p
end
local function schrift(p, text, seite, farbe, leuchtet, art)
	local gui = neu("SurfaceGui", "Aufschrift", p)
	gui.Face = E.NormalId[seite or "Back"]
	local breit = p.Size.X > p.Size.Z and p.Size.X or p.Size.Z
	gui.CanvasSize = r.Vector2.new(600, math.floor(600 * p.Size.Y / breit))
	gui.LightInfluence = leuchtet and 0 or 0.8
	local l = neu("TextLabel", "Text", gui)
	l.Size = r.UDim2.fromScale(0.92, 0.88)
	l.Position = r.UDim2.fromScale(0.04, 0.06)
	l.BackgroundTransparency = 1
	l.TextScaled = true
	l.TextWrapped = true
	l.TextColor3 = farbe or CREME
	l.FontFace = r.Font.fromEnum(E.Font[art or "Oswald"])
	l.Text = text
	return l
end
local function licht(p, art, farbe, hell, weite, werte)
	local l = neu(art, "Hoflicht", p)
	l.Color, l.Brightness, l.Range = farbe, hell, weite
	for k, v in werte or {} do
		l[k] = v
	end
	return l
end
local function rolle(p, name, nr)
	p:SetAttribute("Rolle", name)
	p:SetAttribute("Nr", nr)
	return p
end
local bau = {
	part = part,
	pipe = pipe,
	neu = neu,
	sign = function(p, text)
		schrift(p, text)
	end,
	raum = function(ziel)
		raum = ziel or raum
		return raum
	end,
}
local w = werkzeug(bau, 1313, true)
local a = raumwerk(bau, w)
local zufall, ton, ei, schmutz = w.zufall, w.ton, w.ei, w.schmutz

-- Maße: Hof x -42 bis 42, z -30 (Fassade) bis 26 (Gitter). Man kommt vorn an und schaut nach -z auf die Fassade.
local AUFZUEGE = { -30, -13, 13, 30 }
local BREIT, TIEF, HOCH = 10, 11, 11 -- lichte Maße eines Aufzugs, Alans Größe passt auch hier
local FZ = -30

------------------------------------------------------------------ Hof
abschnitt("Hof")
local hof = {
	part = part,
	zier = zier,
	pipe = pipe,
	dreh = dreh,
	neu = neu,
	licht = licht,
	rolle = rolle,
	schrift = schrift,
	raum = bau.raum,
	zufall = zufall,
	ton = ton,
	ei = ei,
	schmutz = schmutz,
	w = w,
	a = a,
}
local pflaster = require("./hof/pflaster")(hof)
pflaster.boden(
	{ -43, 43, -31, 27 },
	{ { -20.5, -16.5, 11, 6.3 }, { -32.5, -12.5, 7, 4.2 }, { -7.5, -14.5, 5.4, 3.5 }, { 0.6, 5.5, 10.5, 6.6 } }
)
-- Vor den rechten Aufzügen liegen Platten, damit man den Weg gleich sieht
for i = 7, 13 do
	for k = 0, 1 do
		local p = zier("Platte", -39 + i * 6, 0.03, -27 + k * 6, 5.9, 0.08, 5.9, ton(BETON, 0.14), "Concrete")
		a.haut(p, "Bodenplatte")
	end
end
for _, i in { 0, 1, 2, 5 } do -- Weg vom Startplatz zur Tür, dazwischen steht das Wasser
	local p = zier("Platte", 0, 0.03, -15 + i * 6, 5.9, 0.08, 5.9, ton(BETON, 0.14), "Concrete")
	a.haut(p, "Bodenplatte")
end
for _, v in { { 15, -8, 7, 6 }, { -31, 5, 8, 6 }, { 27, 12, 9, 7 }, { -9, 17, 6, 4 } } do
	local p = ei("Pfütze", v[1], 0.02, v[2], v[3], 0.12, v[4], rgb(34, 40, 50), "Glass")
	p.Reflectance = 0.35
	p.CastShadow = false
	local rand = ei(
		"Pfütze",
		v[1] + v[3] * 0.36,
		0.02,
		v[2] + v[4] * 0.3,
		v[3] * 0.5,
		0.1,
		v[4] * 0.5,
		rgb(34, 40, 50),
		"Glass"
	)
	rand.Reflectance = 0.35
end
for i = 1, 9 do
	schmutz(
		zufall(-36, 36),
		0.09 + i * 0.002,
		zufall(-24, 20),
		zufall(8, 14),
		zufall(8, 14),
		"Top",
		rgb(14, 12, 11),
		0.25
	)
end

------------------------------------------------------------------ Fassade
abschnitt("Fassade")
local function mauer(x1, x2, y1, y2, z, farbe)
	return part("Mauer", (x1 + x2) / 2, (y1 + y2) / 2, z or FZ - 0.75, x2 - x1, y2 - y1, 1.5, farbe or ZIEGEL, "Brick")
end
for _, v in { { -43, -35 }, { -25, -18 }, { -8, -3 }, { 3, 8 }, { 18, 25 }, { 35, 43 } } do
	mauer(v[1], v[2], 0, HOCH)
	zier("Sockel", (v[1] + v[2]) / 2, 1.3, FZ + 0.1, v[2] - v[1], 2.6, 0.5, BETON, "Concrete")
	zier("Sockelkante", (v[1] + v[2]) / 2, 2.7, FZ + 0.16, v[2] - v[1] + 0.1, 0.25, 0.7, rgb(120, 112, 98), "Concrete")
end
mauer(-3, 3, 9.4, HOCH)
mauer(-43, 43, HOCH, 27)
zier("Gesims", 0, 15.4, FZ + 0.15, 86, 0.6, 0.9, rgb(120, 112, 98), "Concrete")
zier("Gesims", 0, 26.6, FZ + 0.3, 87, 1.1, 1.6, rgb(92, 86, 76), "Concrete")
zier("Dachrinne", 0, 27.4, FZ + 0.9, 87, 0.5, 0.7, ROST, "CorrodedMetal")
for _, x in { -42, -21.5, 21.5, 42 } do
	zier("Pfeiler", x, 19.2, FZ + 0.25, 2.2, 14.6, 1, ton(ZIEGEL, 0.12), "Brick")
end
-- Fenster im Obergeschoss. Hinter dem mittleren steht jemand.
for i = -3, 3 do
	local x = i * 11.2 + (i == 0 and 0 or i > 0 and 1 or -1)
	if math.abs(i) ~= 2 then
		local hell = i == 0
		local glas = zier(
			"Fenster",
			x,
			20.6,
			FZ + 0.08,
			6,
			8,
			0.2,
			hell and rgb(150, 74, 30) or i == 3 and rgb(74, 48, 26) or rgb(20, 26, 36),
			(hell or i == 3) and "Neon" or "Glass"
		)
		if hell then
			rolle(glas, "Fenster")
		end
		for _, q in { -1, 1 } do
			zier("Rahmen", x + q * 3.15, 20.6, FZ + 0.3, 0.4, 8.6, 0.5, DUNKEL)
			zier("Rahmen", x, 20.6 + q * 4.15, FZ + 0.3, 6.6, 0.4, 0.5, DUNKEL)
			zier("Sprosse", x + q, 20.6, FZ + 0.34, 0.16, 8, 0.16, DUNKEL)
		end
		zier("Sprosse", x, 22, FZ + 0.34, 6, 0.16, 0.16, DUNKEL)
		zier("Sims", x, 16.2, FZ + 0.5, 7.2, 0.4, 1.1, BETON, "Concrete")
	end
end
-- Der Riese am Fenster: nur ein Schatten vor dem Licht. Die Augen schaltet der Client an.
for _, v in
	{
		{ 0, 17.6, 3, 4.4 }, -- Rumpf
		{ 0, 19.2, 3.7, 1.1 }, -- Schultern
		{ 0, 19.9, 0.9, 1.4 }, -- Hals
		{ 0, 21.3, 1.8, 2.5 }, -- Kopf
		{ -0.95, 21.2, 0.35, 0.75 },
		{ 0.95, 21.2, 0.35, 0.75 },
		{ -1.95, 19.9, 0.6, 2.4, 0.18 }, -- Arme, die Hände liegen an der Scheibe
		{ 1.95, 19.9, 0.6, 2.4, -0.18 },
		{ -2.15, 21.3, 0.8, 0.9 },
		{ 2.15, 21.3, 0.8, 0.9 },
		{ -2.42, 21.85, 0.18, 0.8, 0.25 },
		{ -2.15, 21.95, 0.18, 0.9 },
		{ -1.88, 21.85, 0.18, 0.8, -0.2 },
		{ 2.42, 21.85, 0.18, 0.8, -0.25 },
		{ 2.15, 21.95, 0.18, 0.9 },
		{ 1.88, 21.85, 0.18, 0.8, 0.2 },
	}
do
	local p = dreh(ei("Schatten", v[1], v[2], FZ + 0.2, v[3], v[4], 0.12, rgb(9, 6, 5)), 0, 0, v[5] or 0)
	p.CastShadow = false
	rolle(p, "Schatten")
end
for _, i in { -1, 1 } do
	local p = ei("Auge", i * 0.4, 21.5, FZ + 0.29, 0.24, 0.2, 0.06, rgb(20, 8, 6), "Neon")
	rolle(p, "Auge")
end
-- In der Pfütze neben dem Weg sieht man vom Start aus sein Fenster
do
	local gespiegelt = {}
	for _, o in raum:GetChildren() do
		local rollenname = o:GetAttribute("Rolle")
		if rollenname or o.Name == "Sprosse" and math.abs(o.CFrame.Position.X) < 4 then
			table.insert(gespiegelt, o)
		end
	end
	pflaster.spiegel(gespiegelt, true)
end
-- Leuchtschrift über dem Eingang
for _, i in { -1, 1 } do
	zier("Halter", i * 4.2, 14.8, FZ + 0.6, 0.25, 2.6, 0.9, DUNKEL)
end
local werk = zier("Werkschild", 0, 13.3, FZ + 0.9, 12, 2.9, 0.4, DUNKEL, "CorrodedMetal")
schrift(werk, "WERK 13", "Back", rgb(255, 206, 138), true)
licht(werk, "SpotLight", rgb(255, 184, 104), 1.6, 30, { Angle = 110, Face = E.NormalId.Bottom })
-- Schmutzfahnen und Fallrohre
for _, v in { { -39, 8 }, { -21.5, 9 }, { 21.5, 8 }, { 39, 9 } } do
	schmutz(v[1], 7, FZ + 0.05, v[2], 12, "Back", rgb(14, 10, 8), 0.15)
end
for i = -3, 3 do
	schmutz(i * 11 + zufall(-2, 2), 23, FZ + 0.06, 9, 9, "Back", rgb(16, 11, 9), 0.2)
end
for _, i in { -1, 1 } do
	pipe(i * 36.6, 13.5, FZ + 0.6, 27, 0.8, "y", ROST)
	for _, y in { 4, 12, 20 } do
		w.flansch(i * 36.6, y, FZ + 0.6, 1.5, "y")
	end
	w.ventil(C.new(i * 36.6, 5.8, FZ + 1.3), 2)
end

------------------------------------------------------------------ Personaltür in der Mitte, für immer zu
abschnitt("Personaltür")
part("Tür", 0, 4.5, FZ - 0.5, 6, 9, 0.5, rgb(44, 60, 53), "CorrodedMetal")
zier("Türfuge", 0, 4.5, FZ - 0.22, 0.12, 9, 0.1, DUNKEL)
for _, i in { -1, 1 } do
	zier("Zarge", i * 3.15, 4.7, FZ + 0.1, 0.5, 9.4, 0.8, STAHL)
	zier("Bandeisen", i * 1.5, 2, FZ - 0.2, 2.7, 0.4, 0.12, ROST)
	zier("Bandeisen", i * 1.5, 7.9, FZ - 0.2, 2.7, 0.4, 0.12, ROST)
	zier("Bullauge", i * 1.5, 6.1, FZ - 0.2, 1.3, 1.6, 0.1, rgb(28, 20, 14), "Glass")
	zier("Griff", i * 0.5, 4, FZ, 0.16, 1.3, 0.2, MESSING)
end
zier("Zarge", 0, 9.3, FZ + 0.1, 6.8, 0.5, 0.8, STAHL)
zier("Querbalken", 0, 3.4, FZ + 0.1, 7.4, 0.6, 0.3, rgb(80, 50, 32), "WoodPlanks").CFrame *= C.Angles(0, 0, 0.05)
schrift(zier("Türschild", 0, 10.4, FZ + 0.2, 7, 1.2, 0.2, rgb(40, 62, 54)), "PERSONALEINGANG", "Back", CREME)
a.handabdruck(C.new(1.5, 5.1, FZ - 0.14) * C.Angles(0, 0, -0.2), 0.8)
a.handabdruck(C.new(-1.2, 3.1, FZ - 0.14) * C.Angles(0, 0, 0.3), 0.7)
-- Schokolade drückt unter der Tür hervor
w.pfuetze(0.4, FZ + 2, 6.4, 4.2, 0.4)
for i, v in { { -1.6, 4.4 }, { 0.8, 5.4 }, { 2.3, 3.6 } } do
	ei("Rinnsal", v[1], 0.05, FZ + v[2] - 1, 1 + i * 0.2, 0.16, v[2], KAKAO).Reflectance = 0.1
end

------------------------------------------------------------------ Vier Lastenaufzüge
local HINTEN = FZ - TIEF
local THEMEN = { require("./hof/fabrik"), require("./hof/kirmes") }
local gitter = require("./hof/gitter")
for nr, x in AUFZUEGE do
	local modell = abschnitt("Aufzug" .. nr)
	part("Boden", x, -0.5, FZ - TIEF / 2, BREIT + 1, 1, TIEF + 1, rgb(70, 72, 72), "DiamondPlate")
	part("Rückwand", x, HOCH / 2, HINTEN - 0.3, BREIT + 1.2, HOCH, 0.6, rgb(74, 66, 58), "CorrodedMetal")
	part("Decke", x, HOCH + 0.4, FZ - TIEF / 2 - 0.4, BREIT + 1.2, 0.8, TIEF, rgb(46, 46, 44), "CorrodedMetal")
	for k = -2, nr <= 2 and -3 or 2 do
		zier("Wandrippe", x + k * 2.3, HOCH / 2, HINTEN + 0.1, 0.35, HOCH, 0.25, rgb(52, 48, 44), "Metal")
	end
	for _, i in { -1, 1 } do
		local sx = x + i * (BREIT / 2 + 0.3)
		part("Seitenwand", sx, HOCH / 2, FZ - TIEF / 2 - 0.8, 0.6, HOCH, TIEF - 1.4, rgb(66, 58, 52), "CorrodedMetal")
		if nr <= 2 then
			continue -- eigenes Bühnenbild in karte/hof/
		end
		zier("Handlauf", sx - i * 0.5, 3.4, FZ - TIEF / 2 - 0.6, 0.2, 0.3, TIEF - 2, MESSING)
		zier("Rammschutz", sx - i * 0.36, 1, FZ - TIEF / 2 - 0.6, 0.2, 1, TIEF - 2, rgb(76, 52, 34), "WoodPlanks")
		-- Portalrahmen aus genietetem Stahl
		local rx = x + i * (BREIT / 2 + 0.35)
		zier("Rahmen", rx, HOCH / 2 + 0.3, FZ + 0.25, 0.9, HOCH + 0.6, 1, STAHL, "CorrodedMetal")
		for k = 0, 4 do
			local n = ei("Niete", rx, 1.4 + k * 2.3, FZ + 0.78, 0.3, 0.3, 0.2, MESSING, "Metal")
			n.CastShadow = false
		end
		-- Offenes Scherengitter, zur Seite geschoben
		for k = 0, 4 do
			for _, s in { -1, 1 } do
				local g = zier(
					"Schere",
					x + i * (BREIT / 2 - 0.55),
					1.4 + k * 2,
					FZ - 0.35 - (s + 1) * 0.06,
					0.14,
					2.1,
					0.06,
					rgb(92, 88, 78)
				)
				dreh(g, 0, 0, s * 0.35)
			end
		end
		w.kette(x + i * (BREIT / 2 - 0.2), HOCH, FZ - 1.4, 1)
	end
	if nr > 2 then
		zier("Rahmen", x, HOCH + 0.35, FZ + 0.3, BREIT + 1.6, 0.9, 1.1, STAHL, "CorrodedMetal")
	end
	-- Warnstreifen an der Schwelle
	for k = 0, nr <= 2 and -1 or 9 do
		zier(
			"Warnstreifen",
			x - 4.5 + k,
			0.06,
			FZ + 0.35,
			1,
			0.1,
			0.9,
			k % 2 == 0 and rgb(196, 140, 40) or DUNKEL,
			"Metal"
		)
	end
	-- Leuchtfeld am Boden: Wer hier steht, zählt mit
	local feld = rolle(zier("Feld", x, 0.05, FZ - TIEF / 2, 8, 0.1, 8.4, BERNSTEIN, "Neon"), "Feld", nr)
	feld.Transparency = 0.82
	feld.CastShadow = false
	for _, i in { -1, 1 } do
		rolle(zier("Leuchtrand", x + i * 4.1, 0.09, FZ - TIEF / 2, 0.3, 0.14, 8.8, BERNSTEIN, "Neon"), "Rand", nr)
		rolle(zier("Leuchtrand", x, 0.09, FZ - TIEF / 2 + i * 4.3, 8.4, 0.14, 0.3, BERNSTEIN, "Neon"), "Rand", nr)
	end
	-- Der Server misst an diesem unsichtbaren Teil, wer im Aufzug steht
	local bereich = zier("Bereich", x, 5, FZ - TIEF / 2 - 0.2, 9.6, 12, 10, STAHL)
	bereich.Transparency = 1
	bereich.CastShadow = false
	bereich:SetAttribute("Portal", nr)
	-- Lampe an der Decke
	zier("Lampenkorb", x, HOCH - 0.2, FZ - 5, 2.6, 0.4, 1.3, DUNKEL)
	local lampe = zier("Kabinenlampe", x, HOCH - 0.5, FZ - 5, 2.1, 0.25, 0.8, rgb(255, 204, 140), "Neon")
	rolle(lampe, "Kabine", nr)
	licht(lampe, "PointLight", rgb(255, 186, 112), 1.5, 19)
	hof.kabine = lampe
	-- Anzeige: Name der Nacht, darunter Zahl und Zeit, dazu vier Birnen für vier Plätze
	function hof.anzeige(o)
		local tiefe = o.z
		zier("Kasten", o.x, o.y, tiefe, o.breit, 3, 0.5, o.grund, o.stoff or "CorrodedMetal")
		for _, i in { -1, 1 } do
			zier("Kastenrand", o.x, o.y + i * 1.5, tiefe + 0.1, o.breit + 0.3, 0.22, 0.6, o.rand or STAHL, "Metal")
			zier("Kastenrand", o.x + i * o.breit / 2, o.y, tiefe + 0.1, 0.22, 3.2, 0.6, o.rand or STAHL, "Metal")
		end
		local name =
			zier("Nachtname", o.x, o.y + 0.75, tiefe + 0.28, o.breit - 0.5, 1.2, 0.1, o.grund, o.stoff or "Metal")
		schrift(name, Naechte.LISTE[nr].name, "Back", o.schrift, true)
		local tafel = zier(
			"Anzeigetafel",
			o.x,
			o.y - 0.4,
			tiefe + 0.3,
			o.breit - 1.2,
			0.95,
			0.12,
			rgb(12, 10, 8),
			"SmoothPlastic"
		)
		rolle(tafel, "Anzeige", nr)
		local offen = Naechte.offen(nr)
		schrift(
			tafel,
			offen and "FREI" or "BALD GEÖFFNET",
			"Back",
			offen and BERNSTEIN or rgb(150, 110, 84),
			true,
			"RobotoMono"
		)
		for k = 1, 4 do
			local birne =
				ei("Birne", o.x - 2 + k * 0.8, o.y - 1.17, tiefe + 0.34, 0.36, 0.36, 0.26, rgb(52, 36, 20), "Neon")
			birne.CastShadow = false
			rolle(birne, "Platz" .. k, nr)
		end
	end
	local spiegelbild
	if nr <= 2 then
		spiegelbild = THEMEN[nr](hof, x, FZ)
	else
		hof.anzeige({ x = x, y = 13.6, z = FZ + 0.55, breit = 8.6, grund = rgb(36, 44, 40), schrift = CREME })
		local schild = zier("Nummer", x - (BREIT / 2 + 0.35), 9.2, FZ + 0.86, 1.3, 1.3, 0.12, MESSING)
		schrift(schild, tostring(nr), "Back", DUNKEL)
		for _, i in { -1, 1 } do
			pipe(x + i * 1.1, HOCH / 2 + 5.4, FZ - 5, 1, 0.12, "y", DUNKEL)
		end
	end
	lampe.Hoflicht.Brightness = lampe:GetAttribute("Hell") or 1.5
	if not Naechte.offen(nr) then
		gitter(hof, { x = x, z = FZ - 0.5, breit = BREIT, hoch = 9.6, schild = nr == 2 and { 1.9, 5.4 } or nil })
		for _, o in modell:GetChildren() do
			if o.Name == "Leuchtrand" or o.Name == "Feld" then
				o.Transparency = 1
			end
		end
	end
	if spiegelbild then
		pflaster.spiegel(spiegelbild)
	end
	modell:SetAttribute("Aufzug", nr)
end

------------------------------------------------------------------ Aushänge zwischen den Aufzügen
abschnitt("Aushang")
for _, v in
	{
		{ -21.5, "SO GEHT ES LOS\nGeht zusammen in einen Aufzug.\nWartet, bis er losfährt." },
		{ 21.5, "BIS ZU 4 PERSONEN\nAllein: 30 Sekunden\nZu zweit: 10 Sekunden\nZu viert: 5 Sekunden" },
	}
do
	zier("Tafelrahmen", v[1], 6.6, FZ + 0.12, 5.2, 5.6, 0.3, rgb(66, 45, 30), "WoodPlanks")
	local p = zier("Tafel", v[1], 6.6, FZ + 0.32, 4.7, 5.1, 0.1, rgb(34, 52, 46), "SmoothPlastic")
	schrift(p, v[2], "Back", CREME)
	zier("Tafelschirm", v[1], 9.8, FZ + 0.8, 4.6, 0.2, 1.3, DUNKEL)
	local birne = zier("Tafellicht", v[1], 9.6, FZ + 0.9, 3.4, 0.16, 0.3, rgb(255, 220, 170), "Neon")
	licht(birne, "SpotLight", rgb(255, 214, 160), 1.6, 12, { Angle = 120, Face = E.NormalId.Bottom })
end
local zettel = dreh(zier("Zettel", -5.6, 5.6, FZ + 0.06, 2.9, 3.8, 0.05, rgb(206, 194, 164), "Fabric"), 0, 0, 0.05)
schrift(
	zettel,
	"NACHTWACHE\nGESUCHT\n\nEine Nacht.\nGutes Geld.\nKeine Fragen\nzu Kessel 13.\n\nGez. A.",
	"Back",
	rgb(34, 24, 18),
	false,
	"SpecialElite"
)
for i, v in { { 5.1, 6.7, -0.08 }, { 6.3, 4.5, 0.1 } } do
	local p = dreh(
		zier("Suchzettel", v[1], v[2], FZ + 0.06 + i * 0.01, 1.9, 2.5, 0.05, rgb(190, 176, 146), "Fabric"),
		0,
		0,
		v[3]
	)
	schrift(p, "VERMISST", "Back", rgb(90, 24, 16), false, "SpecialElite").Size = r.UDim2.fromScale(0.9, 0.3)
	-- Schwarzer Umriss statt eines Fotos
	ei("Umriss", v[1], v[2] - 0.55, FZ + 0.12 + i * 0.01, 1.1, 0.8, 0.05, rgb(40, 28, 20), "Fabric")
	ei("Umriss", v[1], v[2] - 0.02, FZ + 0.12 + i * 0.01, 0.6, 0.7, 0.05, rgb(40, 28, 20), "Fabric")
end

------------------------------------------------------------------ Dach, Schornstein und Nacht dahinter
abschnitt("Dahinter")
for i = -2, 2 do
	local p = neu("WedgePart", "Sheddach", raum)
	p.Size = V(16.6, 7, 12)
	p.CFrame = C.new(i * 17, 30.4, FZ - 9) * C.Angles(0, pi, 0)
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p.Color, p.Material = rgb(34, 34, 38), E.Material.Metal
end
part("Dachkasten", 0, 19.5, FZ - 12.6, 86, 15, 1, rgb(40, 34, 32), "Brick", true)
for k = 0, 3 do
	pipe(-27, 30 + k * 10, FZ - 17, 10, 6.4 - k * 0.7, "y", ton(rgb(80, 46, 38), 0.1)).Material = E.Material.Brick
end
pipe(-27, 65.4, FZ - 17, 1.4, 5.2, "y", rgb(50, 44, 40)).Material = E.Material.Concrete
local warnlicht = ei("Warnlicht", -27, 66.6, FZ - 17, 0.9, 0.9, 0.9, rgb(255, 50, 30), "Neon")
rolle(warnlicht, "Warnlicht")
pipe(9, 33.5, FZ - 8, 86, 1.6, "x", ROST)

------------------------------------------------------------------ Mauern, Gitter und Tor zur Straße
abschnitt("Grenze")
for _, i in { -1, 1 } do
	part("Hofmauer", i * 42.75, 5, -2, 1.5, 10, 57, ton(ZIEGEL, 0.1), "Brick")
	zier("Mauerkrone", i * 42.75, 10.2, -2, 2.1, 0.5, 57.4, BETON, "Concrete")
	zier("Mauersockel", i * 41.95, 1.2, -2, 0.4, 2.4, 57, BETON, "Concrete")
	for k = 0, 3 do
		local z = -23 + k * 15
		if i == -1 and k == 2 and Naechte.offen(5) then
			continue -- hier ist die Testtür
		end
		zier("Pfeiler", i * 41.9, 5, z, 0.9, 10, 2.2, ton(ZIEGEL, 0.12), "Brick")
	end
	for k = 0, 2 do
		schmutz(i * 41.7, 6, -15 + k * 15, 9, 9, i < 0 and "Right" or "Left", rgb(14, 10, 8), 0.2)
	end
	-- Wandlampen, damit die Seiten des Hofs nicht im Schwarz verschwinden
	for _, z in { -15.5, 14.5 } do
		local lampe = zier("Wandlampe", i * 41.2, 8.2, z, 0.5, 0.6, 1.6, rgb(255, 204, 140), "Neon")
		licht(lampe, "PointLight", rgb(255, 180, 104), 1.6, 26)
		zier("Lampendach", i * 41.2, 8.7, z, 1.3, 0.2, 2.2, DUNKEL)
	end
	-- Vorn: niedrige Mauer mit Gitterstäben, in der Mitte das Tor
	part("Vormauer", i * 25.5, 1.2, 26, 34, 2.4, 1.2, ton(ZIEGEL, 0.1), "Brick")
	zier("Vorkrone", i * 25.5, 2.5, 26, 34.2, 0.3, 1.6, BETON, "Concrete")
	for k = 0, 16 do
		pipe(i * (9.5 + k * 2), 5.7, 26, 6.2, 0.22, "y", DUNKEL)
	end
	zier("Gitterholm", i * 25.5, 8, 26, 34, 0.25, 0.25, DUNKEL)
	zier("Gitterholm", i * 25.5, 3.6, 26, 34, 0.25, 0.25, DUNKEL)
	part("Torpfeiler", i * 7.6, 5.5, 26, 2.2, 11, 2.2, ton(ZIEGEL, 0.1), "Brick")
	zier("Pfeilerkopf", i * 7.6, 11.2, 26, 2.8, 0.6, 2.8, BETON, "Concrete")
	for k = 0, 5 do
		pipe(i * (0.55 + k * 1.1), 4.8, 26, 9, 0.24, "y", DUNKEL)
	end
	for _, y in { 0.6, 4.6, 9 } do
		zier("Torholm", i * 3.3, y, 26, 6.4, 0.3, 0.35, DUNKEL)
	end
end
for k = 0, 5 do -- Kette mit Schloss am Tor
	dreh(
		zier("Glied", -0.9 + k * 0.36, 4.4 - math.abs(k - 2.5) * -0.12, 25.75, 0.42, 0.14, 0.14, STAHL),
		k % 2 * 0.8,
		0,
		0.2
	)
end
zier("Schloss", 0.1, 3.9, 25.7, 0.7, 0.8, 0.3, MESSING)
local sperre = part("Sperre", 0, 8, 26.4, 86, 16, 0.6, DUNKEL)
sperre.Transparency, sperre.CastShadow = 1, false
-- Straße und kahle Bäume im Dunst
part("Straße", 0, -0.7, 46, 150, 1, 40, rgb(34, 35, 40), "Asphalt", true)
for i, v in { { -34, 36 }, { -19, 41 }, { 21, 38 }, { 37, 43 }, { 8, 52 }, { -47, 48 } } do
	local h = zufall(9, 14)
	pipe(v[1], h / 2, v[2], h, 0.9, "y", rgb(22, 19, 18)).Material = E.Material.Wood
	for k = 1, 6 do
		local richt = k * 2.1 + i
		local y = h * (0.5 + k * 0.08)
		local l = zufall(3, 5.5)
		w.strecke(
			"Ast",
			v[1],
			y,
			v[2],
			v[1] + cos(richt) * l,
			y + l * 0.7,
			v[2] + sin(richt) * l * 0.6,
			0.28,
			rgb(22, 19, 18),
			"Wood",
			true
		)
	end
end

------------------------------------------------------------------ Testtür in der linken Hofmauer, nur solange sie offen ist
abschnitt("Testtür")
if Naechte.offen(5) then
	require("./hof/testtuer")(hof, 5, -42, 7.5)
end

------------------------------------------------------------------ Laternen
abschnitt("Laternen")
for nr, v in { { -13.5, -10 }, { 13.5, -10 }, { -21.5, 16 }, { 21.5, 16 } } do
	local x, z = v[1], v[2]
	pipe(x, 0.5, z, 1, 1.5, "y", DUNKEL)
	local mast = pipe(x, 6, z, 11, 0.45, "y", DUNKEL)
	mast.Material, mast.CanCollide = E.Material.Metal, true
	-- Die Lampe hängt an einem Arm zur Hofmitte, sonst steht der Mast im eigenen Licht
	local arm = x < 0 and 1.9 or -1.9
	zier("Ausleger", x + arm / 2, 11.5, z, 2.4, 0.22, 0.22, DUNKEL)
	pipe(x + arm, 11.25, z, 0.4, 1.9, "y", DUNKEL).Material = E.Material.Metal
	local glas = ei("Laternenglas", x + arm, 10.7, z, 1.1, 1.2, 1.1, rgb(255, 210, 150), "Neon")
	glas.CastShadow = false
	rolle(glas, "Laterne", nr)
	pflaster.spiegel({ glas })
	licht(glas, "PointLight", rgb(255, 184, 110), 2.4, 34, { Shadows = nr <= 2 })
end
for _, i in { -1, 1 } do
	a.kabel(i * 13.5, 12.2, -10, i * 21.5, 12, 16, 1.4, 0.12, 6)
end
a.kabel(-13.5, 12, -10, 13.5, 12, -10, 1.8, 0.12, 8)
local mond = zier("Mond", 26, 42, 20, 0.2, 0.2, 0.2, DUNKEL)
mond.CFrame = C.lookAt(V(20, 31, 20), V(-4, 0, -12))
mond.Transparency = 1
licht(mond, "SpotLight", rgb(126, 156, 214), 2.2, 60, { Angle = 110, Face = E.NormalId.Front })

------------------------------------------------------------------ Was hier herumsteht
abschnitt("Lagergut")
for _, v in { { 37.6, -21 }, { 39, -17.8 }, { 36.4, -18.4 }, { -38.6, 21 }, { -35.4, 22 } } do
	w.fass(v[1], v[2])
end
w.fass(-37, 17.4, 0.7)
for _, v in
	{
		{ 36.8, 2, 3.4, 0.1, 1.7 },
		{ 37.2, 6, 3.4, -0.15, 1.7 },
		{ 37, 3.9, 3, 0.3, 4.9 },
		{ 33.4, 4, 2.6, 0.5, 1.3 },
		{ -37.4, -9.4, 3.4, 0.08, 1.7 },
		{ -37.2, -13.2, 3.2, -0.2, 1.6 },
	}
do
	a.kiste(C.new(v[1], v[5], v[2]) * C.Angles(0, v[4], 0), v[3], v[3], v[3], true)
end
for _, v in { { 36.6, 11, 0.8, 0 }, { 37.4, 14.2, 0.8, 0.4 }, { 36.8, 12.5, 2.2, 0.2 }, { -37, -11.4, 4.1, 1.3 } } do
	a.sack(C.new(v[1], v[3], v[2]) * C.Angles(0, v[4], 0), true)
end
w.schutt(-36, -2, 5)
w.schutt(33, 21.5, 4)
-- Zwei, die es nicht hinaus geschafft haben: Der eine greift nach dem Tor, der andere duckt sich an der Mauer
a.figur("Statuegreift", C.new(-11.5, 0.05, 22.4) * C.Angles(0, 0.7, 0))
a.figur("Statueangst", C.new(38.6, 0.05, -10.6) * C.Angles(0, -1.9, 0))
w.pfuetze(-11.5, 22, 6, 4.6, 1)
-- Spuren aus Schokolade führen von der Personaltür zum linken inneren Aufzug und hören dort auf
for i = 0, 6 do
	local t = i / 6
	local x, z = -1 - t * 9, FZ + 6 + sin(t * pi) * 4
	local p = ei("Fußspur", x, 0.1, z + (i % 2) * 1.5, 1.7, 0.1, 0.95, KAKAO)
	p.Reflectance = 0.1
	p.CastShadow = false
end

------------------------------------------------------------------ Startpunkte
abschnitt("Start")
for i = 0, 7 do
	local s = neu("SpawnLocation", "Lobbystart", raum)
	s.Size = V(3, 0.2, 3)
	s.CFrame = C.new(-7.5 + i % 4 * 5, 0.15, 9 + math.floor(i / 4) * 5)
	s.Transparency = 1
	s.Anchored, s.CanCollide, s.CanTouch, s.CanQuery = true, false, false, false
	s.Neutral = true
	s.Duration = 0
end

local anzahl = 0
for _, p in lobby:GetDescendants() do
	if p:IsA("BasePart") then
		p.CFrame += ORT
		anzahl += 1
	end
end
assert(anzahl <= 2500, anzahl .. " Teile sind zu viele")
fs.writeFile("karte/Lobby.rbxm", r.serializeModel({ lobby }))
print(anzahl, "Teile in der Lobby.")
