-- Baut die Kulisse für Vorspann und Schlussbild (Drehbuch: geschichte.md).
-- Sie liegt in ReplicatedStorage und kostet im Spiel nichts. Der Film stellt sich nur eine Kopie auf, weit weg
-- von der Fabrik, und räumt sie danach weg. Keine Marken (Tags) benutzen, sonst findet die Runde diese Teile.
-- Das Attribut "Rolle" sagt src/client/Film/Buehne.luau, was sich im Film bewegt.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local C, E, V, rgb = r.CFrame, r.Enum, r.Vector3.new, r.Color3.fromRGB
local pi, sin, cos = math.pi, math.sin, math.cos

local KAKAO, STAHL, ROST = rgb(48, 26, 14), rgb(62, 66, 65), rgb(112, 66, 46)
local MESSING, CREME, GRUEN = rgb(186, 146, 78), rgb(214, 196, 160), rgb(52, 82, 72)
local ZIEGEL, HOLZ, DUNKEL = rgb(104, 62, 48), rgb(84, 54, 36), rgb(24, 23, 22)

local function neu(klasse, name, eltern)
	local o = r.Instance.new(klasse)
	o.Name = name
	o.Parent = eltern
	return o
end
local kulisse = neu("Model", "Kulisse")
local gruppe
local function abschnitt(name)
	gruppe = neu("Model", name, kulisse)
end
local samen = 1300
local function zufall(von, bis)
	samen = (samen * 1103515245 + 12345) % 2147483648
	return von + (bis - von) * samen / 2147483648
end
local function ton(farbe, streuung)
	local k = 1 + zufall(-streuung, streuung)
	return r.Color3.new(math.min(farbe.R * k, 1), math.min(farbe.G * k, 1), math.min(farbe.B * k, 1))
end
local function teil(name, x, y, z, w, h, d, farbe, stoff)
	local p = neu("Part", name, gruppe)
	p.Size = V(w, h, d)
	p.CFrame = C.new(x, y, z)
	p.Anchored = true
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	p.Color = farbe
	p.Material = E.Material[stoff or "Metal"]
	p.TopSurface = E.SurfaceType.Smooth
	p.BottomSurface = E.SurfaceType.Smooth
	return p
end
local function dreh(p, x, y, z)
	p.CFrame *= C.Angles(x, y, z)
	return p
end
local function rohr(name, x, y, z, lang, dick, achse, farbe, stoff)
	local p = teil(name, x, y, z, lang, dick, dick, farbe, stoff or "CorrodedMetal")
	p.Shape = E.PartType.Cylinder
	return dreh(p, 0, achse == "z" and pi / 2 or 0, achse == "y" and pi / 2 or 0)
end
-- Eiförmiger Körper für alles Weiche, vor allem Schokolade
local function ei(name, x, y, z, w, h, d, farbe, stoff)
	local p = teil(name, x, y, z, w, h, d, farbe or KAKAO, stoff or "SmoothPlastic")
	neu("SpecialMesh", "Form", p).MeshType = E.MeshType.Sphere
	if not farbe then
		p.Reflectance = 0.06
	end
	return p
end
local function rolle(p, name, werte)
	p:SetAttribute("Rolle", name)
	for k, v in werte or {} do
		p:SetAttribute(k, v)
	end
	return p
end
local function schrift(p, seite, text, farbe, art, leuchtet)
	local gui = neu("SurfaceGui", "Aufschrift", p)
	gui.Face = E.NormalId[seite]
	gui.SizingMode = E.SurfaceGuiSizingMode.FixedSize
	local breit = (seite == "Left" or seite == "Right") and p.Size.Z or p.Size.X
	gui.CanvasSize = r.Vector2.new(600, math.floor(600 * p.Size.Y / breit))
	gui.LightInfluence = leuchtet and 0 or 1
	local l = neu("TextLabel", "Text", gui)
	l.Size = r.UDim2.fromScale(0.94, 0.94)
	l.Position = r.UDim2.fromScale(0.03, 0.03)
	l.BackgroundTransparency = 1
	l.TextScaled = true
	l.TextWrapped = true
	l.TextColor3 = farbe
	l.FontFace = r.Font.fromEnum(E.Font[art or "Oswald"])
	l.Text = text
	return gui
end
local function licht(p, art, name, farbe, hell, weite, werte)
	local l = neu(art, name, p)
	l.Color, l.Brightness, l.Range = farbe, hell, weite
	for k, v in werte or {} do
		l[k] = v
	end
	return l
end
-- Gruppen, die ein 3D-Teil aus modelle_fabrik ersetzen kann (macht src/server/Ausstattung.luau, falls vorhanden)
local function bauteil(name, lage, w, h, d, bauen)
	local alt = gruppe
	gruppe = neu("Model", name, alt)
	gruppe:SetAttribute("Bauteil", name)
	local platz = teil("Platz", 0, 0, 0, w, h, d, STAHL)
	platz.CFrame, platz.Transparency, platz.CastShadow = lage, 1, false
	bauen(function(p)
		p.CFrame = lage * p.CFrame
	end)
	gruppe = alt
end

------------------------------------------------------------------ Halle, damals und heute gleich
abschnitt("Halle")
teil("Boden", 0, -0.5, -14, 60, 1, 88, rgb(150, 136, 112), "Concrete")
for i = 0, 9 do
	for j = 0, 13 do
		if (i + j) % 2 == 0 then
			teil("Fliese", -27 + i * 6, 0.02, 27 - j * 6, 5.92, 0.06, 5.92, ton(rgb(74, 46, 34), 0.12), "Marble")
		end
	end
end
teil("Decke", 0, 24.5, -14, 60, 1, 88, rgb(70, 64, 58), "Concrete")
for _, i in { -1, 1 } do
	teil("Wand", i * 30.5, 12, -14, 1, 24, 88, ton(ZIEGEL, 0.05), "Brick")
	teil("Sockelleiste", i * 29.9, 2.2, -14, 0.3, 4.4, 88, GRUEN, "Metal")
	teil("Leiste", i * 29.8, 4.5, -14, 0.5, 0.3, 88, MESSING)
	for k = 0, 4 do
		local z = 20 - k * 17
		teil("Pfeiler", i * 29.6, 12, z + 8.5, 1.4, 24, 2, ton(ZIEGEL, 0.1), "Brick")
		rolle(teil("Fenster", i * 29.95, 13.5, z, 0.2, 9, 8, rgb(24, 34, 52), "Neon"), "Fenster")
		teil("Sprosse", i * 29.75, 13.5, z, 0.3, 9, 0.25, DUNKEL)
		teil("Sprosse", i * 29.75, 14.5, z, 0.3, 0.25, 8, DUNKEL)
	end
	rohr("Leitung", i * 27.6, 20.5, -14, 87, 1.3, "z", ROST)
	rohr("Leitung", i * 25.9, 21.4, -14, 87, 0.7, "z", MESSING, "Metal")
end
teil("Rückwand", 0, 12, -58.5, 62, 24, 1, ZIEGEL, "Brick")
for k = 0, 5 do
	local z = 22 - k * 15
	teil("Binder", 0, 22.8, z, 60, 0.9, 0.7, STAHL)
	for i = -2, 2 do
		dreh(teil("Strebe", i * 9, 23.4, z, 0.3, 2.6, 0.3, STAHL), 0, 0, i % 2 == 0 and 0.8 or -0.8)
	end
end
-- Hängelampen. Im Film gehen sie von hinten nach vorn aus
for nr, v in { { -9, -30 }, { 9, -30 }, { -9, -13 }, { 9, -13 }, { -9, 4 }, { 9, 4 }, { -9, 21 }, { 9, 21 } } do
	rohr("Kabel", v[1], 19.6, v[2], 6, 0.12, "y", DUNKEL, "Metal")
	rohr("Schirm", v[1], 16.8, v[2], 0.5, 1.4, "y", GRUEN, "Metal")
	rohr("Schirm", v[1], 16.4, v[2], 0.45, 3.4, "y", GRUEN, "Metal")
	local birne = ei("Birne", v[1], 16, v[2], 1.1, 1.1, 1.1, rgb(255, 206, 140), "Neon")
	rolle(birne, "Lampe", { Nr = nr })
	licht(birne, "PointLight", "Licht", rgb(255, 188, 112), 2.4, 34, { Shadows = nr > 4 })
end

------------------------------------------------------------------ Kessel 13
abschnitt("Kessel")
local KZ, RADIUS = -40, 10
rohr("Ring", 0, 0.5, KZ, 1, 23, "y", rgb(92, 87, 78), "Concrete")
rohr("Kessel", 0, 7, KZ, 13, RADIUS * 2, "y", rgb(150, 92, 58))
for _, y in { 1.3, 7, 13.2 } do
	rohr("Band", 0, y, KZ, 0.7, RADIUS * 2 + 0.7, "y", y > 10 and MESSING or STAHL, "Metal")
end
for i = 0, 23 do
	local w = i * pi / 12
	local p = ei("Niete", sin(w) * 10.4, 7, KZ + cos(w) * 10.4, 0.5, 0.5, 0.5, MESSING, "Metal")
	p.CastShadow = false
end
rohr("Masse", 0, 13.35, KZ, 0.4, RADIUS * 2 - 1, "y", KAKAO, "SmoothPlastic").Reflectance = 0.1
for i = 1, 16 do
	local w, a, s = i * 2.4, 1.6 + 7 * math.sqrt(i / 16), zufall(1.1, 2.6)
	rolle(ei("Blase", sin(w) * a, 13.5, KZ + cos(w) * a, s, s * 0.7, s), "Blase", { Saat = zufall(0, 1) })
end
schrift(teil("Typenschild", 0, 9.6, KZ + 10.3, 7, 3.4, 0.3, DUNKEL), "Back", "KESSEL 13", MESSING)
for _, x in { -5.4, 5.4 } do
	local z = KZ + math.sqrt(100 - x * x) + 0.4
	rohr("Messgerät", x, 5.4, z, 0.6, 2.8, "z", MESSING, "Metal")
	rohr("Skala", x, 5.4, z + 0.32, 0.1, 2.4, "z", CREME, "SmoothPlastic")
	teil("Rot", x + 0.75, 5.9, z + 0.4, 0.25, 0.8, 0.05, rgb(180, 30, 20), "SmoothPlastic")
	rolle(teil("Zeiger", x, 5.4, z + 0.44, 0.12, 1.1, 0.06, DUNKEL), "Zeiger")
end
for _, i in { -1, 1 } do
	rohr("Zulauf", i * 6, 19, KZ - 2, 10, 2, "y", ROST)
	bauteil("Flansch", C.new(i * 6, 15.6, KZ - 2), 3, 0.6, 3, function(an)
		an(rohr("Flansch", 0, 0, 0, 0.5, 3, "y", STAHL))
	end)
	rohr("Steigrohr", i * 13, 12, KZ, 24, 1.6, "y", ROST)
	bauteil("Ventilrad", C.new(i * 13, 5, KZ + 1.3), 2.6, 2.6, 1.1, function(an)
		for k = 0, 7 do
			local p = teil("Radkranz", 0, 0, 0, 1, 0.26, 0.26, rgb(128, 36, 24), "CorrodedMetal")
			p.CFrame = C.Angles(0, 0, k * pi / 4) * C.new(0, 1.14, 0.3)
			an(p)
		end
		an(rohr("Nabe", 0, 0, 0, 1.1, 0.5, "z", STAHL))
	end)
end
-- Überlaufende Schokolade: dicke Wülste am Rand, Läufe an der Wand hinunter
for i = 0, 12 do
	local w = (i - 6) * pi / 8.5 + zufall(-0.1, 0.1)
	local x, z = sin(w), cos(w)
	local spaet = zufall(0, 0.35)
	rolle(
		ei("Wulst", x * 10, 13.5, KZ + z * 10, 5, 1.5, 2.4),
		"Lauf",
		{ Start = spaet, Lang = 0, Dick = 1, Oben = 13.5 }
	)
	local d = zufall(1.7, 3.6)
	local lauf = ei("Lauf", x * 10.35, 13.5, KZ + z * 10.35, d, 1, 0.9)
	dreh(lauf, 0, w, 0)
	rolle(lauf, "Lauf", { Start = spaet + 0.05, Lang = zufall(0, 1) > 0.45 and 14.5 or zufall(7, 12.5), Oben = 13.8 })
end

-- Dahinter ein geschlossener Mantel aus Schokolade, der langsam nachläuft
local mantel = rohr("Mantel", 0, 13.5, KZ, 1, RADIUS * 2 + 0.5, "y", KAKAO, "SmoothPlastic")
mantel.Reflectance = 0.08
rolle(mantel, "Mantel", { Start = 0.1, Lang = 12.4, Oben = 13.6 })

------------------------------------------------------------------ Bänder und Pressen
abschnitt("Maschinen")
for _, x in { -18, 18 } do
	teil("Band", x, 3.6, -11, 6, 0.5, 44, DUNKEL, "Fabric")
	for _, i in { -1, 1 } do
		teil("Schiene", x + i * 3.2, 3.7, -11, 0.4, 0.9, 44.4, STAHL)
		teil("Zierleiste", x + i * 3.45, 3.7, -11, 0.12, 0.3, 44.4, MESSING)
	end
	for k = 0, 5 do
		for _, i in { -1, 1 } do
			teil("Fuß", x + i * 2.6, 1.7, 9 - k * 8, 0.6, 3.4, 0.6, STAHL)
		end
	end
	for k = 0, 10 do
		local tafel = teil("Tafel", x, 4.15, 9 - k * 4, 3.9, 0.55, 2.6, rgb(96, 52, 26), "SmoothPlastic")
		tafel.Reflectance = 0.05
		rolle(tafel, "Tafel", { Start = k * 4 })
	end
	for k = 0, 1 do
		local z = -4 - k * 18
		for _, i in { -1, 1 } do
			teil("Ständer", x + i * 4.2, 6, z, 1.1, 12, 2.4, GRUEN)
		end
		teil("Joch", x, 11.6, z, 9.6, 1.8, 3.2, GRUEN)
		teil("Leiste", x, 10.6, z + 1.65, 9.6, 0.25, 0.1, MESSING)
		schrift(teil("Schild", x, 11.6, z + 1.68, 4, 1.1, 0.1, DUNKEL), "Back", "WERK 13", MESSING)
		rolle(rohr("Kolben", x, 9, z, 5, 1.3, "y", STAHL, "Metal"), "Presse", { Nr = k })
		rolle(teil("Stempel", x, 6.6, z, 4.6, 1, 3.2, MESSING), "Presse", { Nr = k })
	end
end
for _, v in { { -25, 20 }, { -25.5, 16.6 }, { 25, 19 }, { 24.6, -44 }, { -24, -46 }, { -21, -48 } } do
	bauteil("Fass", C.new(v[1], 2.1, v[2]), 2.9, 4.1, 2.9, function(an)
		an(rohr("Fass", 0, 0, 0, 4, 2.7, "y", ton(GRUEN, 0.2)))
		for _, y in { -1.95, 0, 1.95 } do
			an(rohr("Reif", 0, y, 0, 0.14, 2.86, "y", STAHL))
		end
	end)
end
for i, v in { { 25, 12, 0 }, { 25.4, 8, 0.2 }, { 25.1, 10.2, -0.1 }, { -25, 6, 0.1 }, { -25.2, 10, -0.2 } } do
	local y = i == 3 and 5.1 or 1.7
	dreh(teil("Kiste", v[1], y, v[2], 3.6, 3.4, 3.6, ton(HOLZ, 0.2), "WoodPlanks"), 0, v[3], 0)
end

------------------------------------------------------------------ Sockel mit Alans Namen
abschnitt("Sockel")
local SZ = 12
rohr("Stufe", 0, 0.35, SZ, 0.7, 10, "y", rgb(120, 108, 92), "Marble")
rohr("Sockel", 0, 1.7, SZ, 2.2, 8, "y", rgb(98, 62, 44), "Marble")
rohr("Rand", 0, 2.95, SZ, 0.5, 8.6, "y", rgb(130, 116, 98), "Marble")
rohr("Zierring", 0, 2.6, SZ, 0.2, 8.3, "y", MESSING, "Metal")
local tafel = teil("Namensschild", 0, 1.75, SZ + 4.02, 5, 1.35, 0.25, MESSING)
schrift(tafel, "Back", "CHOCO-ALAN", rgb(46, 26, 14))
-- Flut: runde Schokoladenkissen, die nacheinander aufgehen
for i = 0, 35 do
	local s = i / 35
	local rand = i % 3 - 1
	local x = sin(s * 9) * 2.6 + rand * zufall(2.4, 3.8)
	local z = KZ + 11 + s * (SZ - KZ - 15) + zufall(-1, 1)
	local b = zufall(6, 8.5) + (1 - s) * 5
	local p = ei("Flut", x, 0.02 + i % 4 * 0.012, z, b, 1.0, b * zufall(0.95, 1.3))
	p.Reflectance = 0.12
	rolle(p, "Flut", { Start = s })
	if i % 2 == 0 then
		local f = ei("Zunge", x + zufall(-2.5, 2.5), 0.03, z + b * 0.42, zufall(1.2, 2.2), 0.7, zufall(4, 7))
		f.Reflectance = 0.12
		rolle(f, "Flut", { Start = math.min(1, s + 0.03) })
	end
end
-- Schokolade klettert den Sockel hinauf
for i = 0, 21 do
	local w = i * pi / 11 + zufall(-0.12, 0.12)
	local d = zufall(0.7, 2.1)
	-- Unten breit, oben spitz: Man sieht nur die obere Hälfte eines langen Tropfens
	local p = dreh(ei("Ranke", sin(w) * 3.98, 0.7, SZ + cos(w) * 3.98, d, 1, 0.5), 0, w, 0)
	rolle(p, "Ranke", { Start = zufall(0, 0.45), Lang = zufall(1.5, 2.5) })
	if i % 2 == 0 then
		p = ei("Deckel", sin(w) * 2.9, 3.1, SZ + cos(w) * 2.9, 3.4, 0.5, 3.4)
		rolle(p, "Ranke", { Start = zufall(0.55, 0.8), Lang = 0 })
		p = ei("Fußguss", sin(w) * 5.6, 0.05, SZ + cos(w) * 5.6, 3.6, 0.5, 3)
		rolle(p, "Ranke", { Start = zufall(0, 0.15), Lang = 0 })
	end
end

------------------------------------------------------------------ Torwand, Tor und Vorplatz
abschnitt("Torwand")
for _, i in { -1, 1 } do
	teil("Mauer", i * 18.75, 12, 30.5, 23.5, 24, 1.6, ZIEGEL, "Brick")
	teil("Sockelleiste", i * 18.75, 1.4, 30.5, 23.5, 2.8, 2, rgb(92, 87, 78), "Concrete")
	teil("Zarge", i * 7.3, 6.5, 30.5, 0.9, 13, 2.4, STAHL)
	teil("Laufschiene", i * 6.8, 6.5, 30.5, 0.3, 13, 0.7, MESSING)
	for k = 1, 5 do
		teil(
			"Eckstein",
			i * 8.4,
			k * 2.4 - 0.6,
			30.5,
			k % 2 == 0 and 1.6 or 2.2,
			1.9,
			2.05,
			rgb(126, 114, 98),
			"Concrete"
		)
	end
end
teil("Sturz", 0, 18.5, 30.5, 14, 11, 1.6, ZIEGEL, "Brick")
teil("Balken", 0, 13.6, 30.5, 17, 1.3, 2.6, STAHL)
teil("Schwelle", 0, 0.04, 30.5, 14, 0.1, 2.4, STAHL, "DiamondPlate")
teil("Schildplatte", 0, 17.6, 31.5, 17, 4.4, 0.4, DUNKEL)
rolle(
	schrift(teil("Werk", -2.7, 17.6, 31.75, 10, 3.6, 0.1, DUNKEL), "Back", "WERK", rgb(255, 214, 150), nil, true),
	"Leuchtschrift",
	{ Nr = 1 }
)
rolle(
	schrift(teil("Dreizehn", 5.3, 17.6, 31.75, 5, 3.6, 0.1, DUNKEL), "Back", "13", rgb(255, 214, 150), nil, true),
	"Leuchtschrift",
	{ Nr = 2 }
)
local schein = teil("Schein", 0, 15.6, 34, 1, 0.2, 0.2, DUNKEL)
schein.Transparency = 1
rolle(schein, "Schildlicht")
licht(schein, "PointLight", "Licht", rgb(255, 196, 120), 1, 24)
-- Falltor aus genieteten Stahlplatten
for k = 0, 5 do
	rolle(
		teil("Torplatte", 0, 1.1 + k * 2.17, 30.5, 13.5, 2.1, 0.6, ton(rgb(70, 60, 54), 0.12), "CorrodedMetal"),
		"Tor"
	)
	rolle(teil("Torrippe", 0, 2.12 + k * 2.17, 30.5, 13.5, 0.3, 0.95, STAHL), "Tor")
	for i = -1, 1 do
		local n = ei("Niete", i * 6, 1.1 + k * 2.17, 30.14, 0.34, 0.34, 0.3, ROST, "Metal")
		n.CastShadow = false
		rolle(n, "Tor")
	end
end
rolle(teil("Torkante", 0, 0.2, 30.5, 13.5, 0.4, 1.1, rgb(150, 110, 30), "CorrodedMetal"), "Tor")
for _, i in { -1, 1 } do
	for k = 0, 9 do
		local quer = k % 2 == 0
		local p = teil("Glied", i * 6.1, 12.6 - k * 1.05, 29.6, quer and 0.5 or 0.16, 1.25, quer and 0.16 or 0.5, STAHL)
		rolle(p, "Kette", { Nr = k })
	end
end
-- Drehende Alarmleuchten: zwei am Kessel, eine über dem Tor
for nr, v in { { -11.5, 17.5, -27 }, { 11.5, 17.5, -27 }, { 0, 14.9, 29.2 } } do
	rohr("Alarmfuß", v[1], v[2] + 0.6, v[3], 0.4, 1.2, "y", DUNKEL, "Metal").CastShadow = false
	local kuppel = ei("Alarm", v[1], v[2], v[3], 0.95, 1.1, 0.95, rgb(60, 10, 6), "Neon")
	kuppel.CastShadow, kuppel.Reflectance = false, 0
	rolle(kuppel, "Alarm", { Nr = nr })
	licht(
		kuppel,
		"SpotLight",
		"Licht",
		rgb(255, 34, 14),
		0,
		55,
		{ Angle = 75, Face = E.NormalId.Front, Enabled = false }
	)
end
abschnitt("Vorplatz")
teil("Pflaster", 0, -0.5, 58, 60, 1, 54, rgb(62, 62, 66), "Cobblestone")
for _, i in { -1, 1 } do
	teil("Zaunmauer", i * 24, 3, 58, 1.4, 6, 54, ton(ZIEGEL, 0.1), "Brick")
	for k = 0, 8 do
		rohr("Zaunstab", i * 24, 7.5, 34 + k * 6, 4, 0.25, "y", DUNKEL, "Metal")
	end
	rohr("Laterne", i * 11, 5.5, 42, 11, 0.45, "y", DUNKEL, "Metal")
	ei("Laternenkopf", i * 11, 11.6, 42, 1.5, 1.8, 1.5, DUNKEL, "Metal")
	local glas = ei("Laternenglas", i * 11, 11.1, 42, 1.1, 1.3, 1.1, rgb(255, 214, 160), "Neon")
	rolle(glas, "Laterne", { Nr = i })
	licht(glas, "PointLight", "Licht", rgb(255, 190, 120), 1.2, 22, { Shadows = i == 1 })
end
for i = 1, 9 do
	local p =
		ei("Pfütze", zufall(-9, 9), 0.0, 33 + i * 4.4, zufall(3, 7), 0.09, zufall(2, 5), rgb(26, 30, 36), "Glass")
	p.Reflectance = 0.35
end
local mond = teil("Mond", 14, 26, 66, 0.2, 0.2, 0.2, DUNKEL)
mond.CFrame = C.lookAt(V(16, 27, 70), V(0, 2, 26))
mond.Transparency = 1
rolle(mond, "Mond")
licht(mond, "SpotLight", "Licht", rgb(120, 150, 205), 1.2, 60, { Angle = 70, Shadows = true, Face = E.NormalId.Front })
for i = 1, 64 do
	local p =
		teil("Regen", zufall(-13, 13), 0, zufall(-15, 15), 0.024, zufall(1.4, 2.4), 0.024, rgb(150, 170, 200), "Neon")
	p.Transparency = 0.72
	p.CastShadow = false
	rolle(p, "Regen", { Saat = zufall(0, 1) })
end

------------------------------------------------------------------ Nur damals: alles neu und festlich
abschnitt("Damals")
teil("Banner", 0, 18.4, -3, 27, 4.2, 0.15, rgb(150, 40, 30), "Fabric")
schrift(
	teil("Bannertext", 0, 18.4, -2.88, 26, 3.8, 0.05, rgb(150, 40, 30), "Fabric"),
	"Back",
	"MORGEN ERÖFFNUNG!",
	CREME
)
for _, x in { -13, 13 } do
	rohr("Schnur", x, 21.8, -3, 3, 0.1, "y", CREME, "Fabric")
end
for k = 0, 1 do
	for i = 0, 10 do
		local x = -27.5 + i * 5.5
		local h = 17.6 + ((i - 5) / 5) ^ 2 * 3.4
		local p = teil(
			"Wimpel",
			x,
			h,
			14 - k * 34,
			1.5,
			1.5,
			0.08,
			({ rgb(196, 60, 40), CREME, MESSING })[i % 3 + 1],
			"Fabric"
		)
		dreh(p, 0, 0, pi / 4)
		p.CastShadow = false
	end
end
teil("Teppich", 0, 0.06, 22, 6, 0.06, 13, rgb(140, 32, 26), "Fabric")
for _, i in { -1, 1 } do
	for k = 0, 1 do
		rohr("Pfosten", i * 4, 1.5, 18 + k * 8, 3, 0.3, "y", MESSING, "Metal")
		ei("Knauf", i * 4, 3.1, 18 + k * 8, 0.6, 0.6, 0.6, MESSING, "Metal")
	end
	dreh(rohr("Kordel", i * 4, 2.3, 22, 8, 0.25, "z", rgb(140, 32, 26), "Fabric"), 0, 0, 0)
end

------------------------------------------------------------------ Nur heute: verlassen
abschnitt("Heute")
local banner = teil("Banner", -5.5, 13.8, -3, 27, 4.2, 0.15, rgb(82, 34, 28), "Fabric")
dreh(banner, 0.1, 0.12, -0.62)
schrift(banner, "Back", "MORGEN ERÖFFNUNG!", rgb(130, 116, 96))
for i = 1, 26 do
	local p = teil(
		"Schutt",
		zufall(-13, 13),
		0.15,
		zufall(-26, 28),
		zufall(0.4, 1.6),
		0.3,
		zufall(0.4, 1.3),
		ton(ZIEGEL, 0.3),
		"Brick"
	)
	dreh(p, zufall(-0.3, 0.3), zufall(0, 6), zufall(-0.3, 0.3))
end
for i = 1, 15 do
	local s = zufall(2, 6)
	local p = ei("Kruste", zufall(-6, 6), 0.04, zufall(-24, 6), s, 0.22, s * zufall(0.7, 1.5), rgb(34, 20, 12))
	p.Reflectance = 0.04
end
for i = 0, 11 do
	local w = i * pi / 6
	local d, h = zufall(0.7, 1.7), zufall(1.8, 4.6)
	dreh(ei("Kruste", sin(w) * 4.02, 0.7, SZ + cos(w) * 4.02, d, h, 0.36, rgb(34, 20, 12)), 0, w, 0)
end
-- Zwei leere Abdrücke, wo Alan stand
for _, i in { -1, 1 } do
	local p = ei("Abdruck", i * 0.55, 3.2, SZ + 0.2, 0.9, 0.12, 1.7, rgb(20, 12, 8))
	p.CastShadow = false
end
for _, v in { { -6.1, 21, 0.5 }, { 15, -30, 1.2 } } do
	dreh(teil("Kabel", v[1], 14.5, v[2], 0.12, 7, 0.12, DUNKEL), 0.1, 0, v[3] * 0.2)
end
-- Aushang am Tor, innen Papier mit der Stellenanzeige
teil("Brett", 12.6, 5.5, 31.5, 5.6, 6.6, 0.3, HOLZ, "WoodPlanks")
teil("Dach", 12.6, 9.05, 31.9, 6.4, 0.3, 1.4, STAHL)
local zettel = dreh(teil("Zettel", 12.6, 5.5, 31.7, 3.8, 5, 0.06, rgb(206, 194, 164), "Fabric"), 0, 0, 0.035)
schrift(
	zettel,
	"Back",
	"NACHTWACHE\nGESUCHT\n\nEine Nacht.\nGutes Geld.\nKeine Fragen\nzu Kessel 13.\n\nGez. A.",
	rgb(34, 24, 18),
	"SpecialElite"
)
for _, v in { { 10.95, 7.75 }, { 14.3, 7.8 }, { 10.95, 3.2 }, { 14.25, 3.25 } } do
	ei("Nagel", v[1], v[2], 31.76, 0.22, 0.22, 0.2, ROST, "Metal")
end

------------------------------------------------------------------ Nur im Schlussbild: Spuren vom Sockel nach draußen
abschnitt("Spuren")
for i = 0, 15 do
	local z = 18.5 + i * 2.45
	local seite = i % 2 == 0 and 1 or -1
	local x = seite * 0.85 + sin(i * 0.5) * 0.5
	for _, v in { { 0, 1.15, 1.5 }, { -1.05, 0.95, 0.95 } } do -- Ballen und Absatz
		local p = ei("Spur", x, 0.05, z + v[1], v[2], 0.14, v[3])
		p.Reflectance = 0.12
	end
end

------------------------------------------------------------------ Gang mit Statuen (eigener Platz neben der Halle)
abschnitt("Gang")
local GX = 120
teil("Boden", GX, -0.5, 0, 60, 1, 36, rgb(70, 66, 60), "Concrete")
teil("Rückwand", GX, 9, -15, 60, 18, 1, ZIEGEL, "Brick")
for i = -2, 2 do
	local x = GX + i * 11
	rolle(teil("Mondfenster", x, 9.5, -14.4, 6.4, 12, 0.2, rgb(58, 78, 112), "Neon"), "Mondfenster")
	for a = -1, 1 do
		teil("Sprosse", x + a * 2.1, 9.5, -14.2, 0.25, 12, 0.3, DUNKEL)
		teil("Sprosse", x, 9.5 + a * 3.6, -14.2, 6.4, 0.25, 0.3, DUNKEL)
	end
	if i % 2 == 0 then
		local quelle = teil("Quelle", x, 13, -13.6, 0.2, 0.2, 0.2, DUNKEL)
		quelle.CFrame = C.lookAt(V(x, 13, -13.6), V(x, 1, 8))
		quelle.Transparency = 1
		rolle(quelle, "Mondfenster")
		licht(
			quelle,
			"SpotLight",
			"Licht",
			rgb(130, 160, 215),
			2.6,
			45,
			{ Angle = 80, Shadows = true, Face = E.NormalId.Front }
		)
	end
end
-- Frühere Nachtwachen aus Schokolade: Mantel, Mütze, erstarrte Haltung
local function statue(x, z, dy, haltung)
	local lage = C.new(GX + x, 0, z) * C.Angles(0, dy, 0)
	local K = 0.8 -- Menschen reichen Alan nur bis zur Brust
	local function g(name, a, b, c, w, h, d, rx, rz)
		local p = ei(name, 0, 0, 0, w * K, h * K, d * K, rgb(62, 34, 19))
		p.Reflectance = 0.08
		p.CFrame = lage * C.new(a * K, b * K, c * K) * C.Angles(rx or 0, 0, rz or 0)
	end
	for _, i in { -1, 1 } do
		g("Bein", i * 0.42, 1.25, 0, 0.85, 2.7, 0.9)
		g("Schuh", i * 0.45, 0.25, -0.25, 0.75, 0.55, 1.4)
	end
	g("Mantel", 0, 2.7, 0, 2, 2.5, 1.4)
	g("Rumpf", 0, 3.8, 0, 1.9, 2.4, 1.25)
	g("Schultern", 0, 4.6, 0, 2.3, 0.95, 1.1)
	g("Hals", 0, 5.1, 0, 0.6, 0.7, 0.6)
	g("Kopf", 0, 5.75, -0.05, 1.05, 1.35, 1.15)
	g("Mütze", 0, 6.25, 0, 1.35, 0.6, 1.4)
	g("Schirm", 0, 6.1, -0.7, 1, 0.16, 0.8)
	if haltung == "Abwehr" then -- Hände schützend vor dem Gesicht
		for _, i in { -1, 1 } do
			g("Oberarm", i * 1.05, 4.5, -0.6, 0.55, 0.6, 1.7, 0.35)
			g("Unterarm", i * 0.85, 5.4, -1.3, 0.48, 1.6, 0.5, 0.15, i * 0.2)
			g("Hand", i * 0.66, 6.2, -1.4, 0.5, 0.75, 0.3)
		end
	elseif haltung == "Lampe" then -- hält noch die Taschenlampe
		g("Arm", -1.15, 3.7, 0.05, 0.55, 2.3, 0.6, 0, -0.12)
		g("Oberarm", 1.1, 4.1, -0.45, 0.55, 1.5, 0.6, 0.9)
		g("Unterarm", 1.05, 3.85, -1.4, 0.48, 0.5, 1.6)
		g("Lampe", 1.05, 3.9, -2.4, 0.45, 0.45, 1)
	else -- greift nach jemandem
		g("Arm", -1.15, 3.7, 0, 0.55, 2.3, 0.6, 0, -0.1)
		g("Oberarm", 1.05, 4.75, -0.8, 0.55, 0.6, 1.9, 0.15)
		g("Unterarm", 1, 5, -2.2, 0.46, 0.46, 1.7, 0.2)
		g("Hand", 1, 5.2, -3.1, 0.55, 0.3, 0.7, 0.2)
	end
	for i = 1, 6 do -- Tropfen und Pfütze
		local w = i * 1.1
		g("Tropfen", sin(w) * 0.85, 1.7 - i * 0.1, cos(w) * 0.55, 0.22, zufall(0.7, 1.5), 0.22)
	end
	g("Pfütze", 0, 0.03, 0, 3.8, 0.24, 3.2)
	g("Pfütze", 0.9, 0.02, -0.8, 2.4, 0.2, 2.6)
end
statue(-11, 1, pi - 0.5, "Lampe")
statue(-3.5, 3.4, pi + 0.35, "Abwehr")
statue(4.5, 1.2, pi - 0.2, "Greifen")

local anzahl = 0
for _, p in kulisse:GetDescendants() do
	if p:IsA("BasePart") then
		anzahl += 1
	end
end
assert(anzahl <= 1000, anzahl .. " Teile sind zu viele")
fs.writeFile("karte/Intro.rbxm", r.serializeModel({ kulisse }))
print(anzahl, "Teile in der Filmkulisse.")
