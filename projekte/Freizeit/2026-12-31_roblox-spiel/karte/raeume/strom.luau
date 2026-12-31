-- Stromraum. Hingucker: Ein riesiges Gesicht aus Schokolade, in dem alle Kabel verschwinden.
local r = require("@lune/roblox")
local C, rgb, pi = r.CFrame, r.Color3.fromRGB, math.pi
return function(b, w, a)
	local part, pipe, strecke = b.part, b.pipe, w.strecke
	local raum = {
		x = 55,
		z = 5,
		b = 50,
		t = 50,
		h = 12,
		nx = 4,
		nz = 4,
		tueren = { { "W", 5 }, { "N", 55 } },
	}
	a.huelle(raum)
	for _, z in { -7, 17 } do
		w.bauteil("Generator", C.new(53, 3.67, z), 19.89, 7.1, 8.1, function(an)
			an(part("Motor", 0, -0.97, 0, 20, 5.4, 8, rgb(44, 62, 50), "CorrodedMetal"))
			an(part("Zylinder", -3.4, 2.4, 0, 11, 1.8, 3.6, w.STAHL, "CorrodedMetal", true))
			for i = 0, 5 do
				an(part("Kühlrippe", -8 + 1.84 * i, 0, 0, 1.2, 5.6, 8.3, w.STAHL, "CorrodedMetal", true))
			end
			an(pipe(6.4, 0, 0, 5, 6.4, "x", w.ROST))
		end)
		-- Auspuff bis zur Decke
		for _, x in { 45.4, 52.8 } do
			pipe(x, 9.2, z, 5.6, 1, "y", w.ROST)
			w.flansch(x, 7.6, z, 1.7, "y")
		end
		w.schmutz(52, 0.17, z, 24, 14, "Top", rgb(6, 5, 5), 0)
		w.pfuetze(z < 0 and 60 or 47, z < 0 and -1.2 or 11.4, 6, 4)
	end

	-- Hauptschalter: offener Schrank mit Hebeln, Anzeigen und Isolatoren
	local feld = part("Schaltfeld", 78.5, 4.5, 5, 2, 8, 10, rgb(50, 60, 54), "Metal")
	feld:AddTag("Sicherungskasten")
	local schild = part("Warnung", 77.44, 7.7, 5, 0.1, 1.1, 7, rgb(120, 92, 30), "CorrodedMetal", true)
	b.sign(schild, "⚡  HAUPTSTROM", "Left")
	schild.Aufschrift.Text.TextColor3 = rgb(24, 17, 12)
	for i = 1, 3 do
		local z = 5 + (i - 2) * 2.5
		part("Sockel" .. i, 76.98, 4, z, 1, 3, 1.4, rgb(30, 29, 28), nil, true)
		part("Rahmen", 77.4, 4, z, 0.16, 3.6, 2, w.ROST, "CorrodedMetal", true)
		for _, y in { 2.2, 5.8 } do
			pipe(77.1, y, z, 0.6, 0.5, "x", rgb(116, 108, 92))
		end
	end
	for _, i in { -1, 1 } do
		-- Aufgerissene Schranktüren
		local tuer = part("Schranktür", 0, 0, 0, 3.6, 7.6, 0.16, rgb(50, 60, 54), "Metal")
		tuer.CFrame = C.new(76.4, 4.5, 5 + i * 6.2) * C.Angles(0, i * 0.6, 0) * C.new(0, 0, 0)
		pipe(77.3, 9.4, 5 + i * 3.4, 0.4, 1.7, "x", w.DUNKEL)
		pipe(77.08, 9.4, 5 + i * 3.4, 0.1, 1.4, "x", rgb(120, 108, 82)).Material = r.Enum.Material.SmoothPlastic
		local zeiger = part("Zeiger", 77, 9.4, 5 + i * 3.4, 0.05, 1, 0.08, rgb(96, 18, 12), nil, true)
		zeiger.CFrame *= C.Angles(i * 0.9, 0, 0)
	end
	strecke("Hebel", 77.4, 1.6, 9.3, 76.2, 3.2, 9.3, 0.2, w.STAHL, "Metal", true)
	w.ei("Griff", 76.1, 3.4, 9.3, 0.5, 0.6, 0.5, rgb(112, 24, 16), "Metal")

	-- Das Gesicht an der Südwand, Kabel hängen aus Mund und Augen
	local fx = 69.5
	a.gesicht(a.wand(raum, "S", fx, 5.6, 0.55), 1.3)
	for i, v in
		{
			{ 2.5, 7.8, 77.6, 8.6, 9 },
			{ 2.7, 6.6, 77.8, 8.4, 7.5 },
			{ -0.7, 6.1, 67.4, 11.8, 23.5 },
			{ -2.6, 6.8, 58, 7, 19 },
			{ 0.2, 3.9, 77.5, 1.2, 8.6 },
			{ -0.2, 3.8, 61.8, 1.4, 19.6 },
			{ 0.8, 6.1, 71.8, 11.8, 23.5 },
			{ 0, 3.7, 77.6, 0.8, 7 },
		}
	do
		a.kabel(fx + v[1] * 1.3, v[2] + 0.5, 27.5, v[3], v[4], v[5], i % 3 == 0 and 1 or 2.4, 0.2 + (i % 3) * 0.08, 4)
	end
	a.wandfleck(raum, "S", fx, 5, 11, 10, rgb(20, 11, 7), 0, 0.66)
	w.pfuetze(fx, 26.4, 7, 4.4)
	-- Kabelbündel unter der Decke
	for i = 0, 3 do
		a.kabel(31, 11 - i * 0.2, -12 + i * 0.5, 78, 10.6, 1 + i, 1.1 + i * 0.25, 0.18, 4)
	end
	for _, v in { { 44, -14 }, { 63, 6 }, { 70, -2 } } do
		strecke("Kabel", v[1], 11.8, v[2], v[1] + 0.3, w.zufall(8.6, 9.6), v[2], 0.13, w.DUNKEL, "SmoothPlastic", true)
	end

	-- Werkbank mit Werkzeug, Ölfässer
	part("Werkbank", 72.5, 2.7, -17.6, 9, 0.4, 3, rgb(60, 42, 28), "Wood")
	for _, x in { 68.6, 76.4 } do
		part("Fuß", x, 1.3, -17.6, 0.5, 2.5, 2.6, w.STAHL, "CorrodedMetal")
	end
	for i = 0, 5 do
		local lang = w.zufall(1, 2)
		strecke(
			"Werkzeug",
			69.6 + i * 1.2,
			6.8,
			-19.2,
			69.6 + i * 1.2,
			6.8 - lang,
			-19.2,
			0.18,
			w.STAHL,
			"CorrodedMetal",
			true
		)
	end
	part("Werkzeugtafel", 72.5, 5.8, -19.34, 8.4, 3.2, 0.12, rgb(50, 34, 23), "Wood", true)
	w.ventil(C.new(75, 3.4, -17.4) * C.Angles(-pi / 2, 0, 0), 1.5)
	for _, v in { { 33.2, -16.8 }, { 36.6, -17.4 }, { 33.4, 26.6 } } do
		w.fass(v[1], v[2])
	end
	w.schutt(76.5, 26.3, 4.4)
	w.schutt(42, 27, 4)
	-- Am Sicherungskasten hat jemand Spuren hinterlassen
	a.handabdruck(C.new(77.42, 3.2, 1.2) * C.Angles(0, -pi / 2, 0.2))
	a.schrift(a.wand(raum, "N", 38, 6, 0.72), 9, 2.4, "NICHT EINSCHALTEN", nil, 0.1)
end
