-- Eingang mit Empfang und Vorplatz. Hingucker: Hinter dem Tresen steht noch jemand.
local r = require("@lune/roblox")
local C, rgb, pi = r.CFrame, r.Color3.fromRGB, math.pi
return function(b, w, a)
	local part, pipe, strecke = b.part, b.pipe, w.strecke
	local raum = {
		x = 0,
		z = 5,
		b = 60,
		t = 50,
		h = 16,
		nx = 5,
		nz = 4,
		lampen = 12.6,
		tueren = { { "N", 0 }, { "O", 5 }, { "S", 0, 7.6 } },
	}
	local HOLZ, ALT = rgb(60, 38, 25), rgb(150, 134, 102)
	a.huelle(raum)

	-- Tresen mit Kassetten, Messingleiste und einer Pfütze auf der Platte
	part("Empfang", -9, 1.65, 5, 18, 3.3, 3, HOLZ, "Wood")
	part("Tresen", -9, 3.5, 5, 19, 0.4, 3.5, rgb(88, 78, 66), "Marble")
	for i = 0, 5 do
		part("Kassette", -16.5 + i * 3, 1.75, 6.56, 2.5, 2.4, 0.1, rgb(46, 28, 18), "Wood", true)
	end
	for _, y in { 0.35, 3.1 } do
		part("Leiste", -9, y, 6.62, 18.2, 0.35, 0.2, HOLZ, "Wood", true)
	end
	local tafel = part("Messing", -9, 1.85, 6.7, 9.5, 1.3, 0.1, w.MESSING, "Metal", true)
	b.sign(tafel, "KAKAOWERK 13")
	tafel.Aufschrift.Text.TextColor3 = rgb(30, 20, 13)
	w.schmutz(-11, 1.9, 6.78, 6, 3.4, "Back", rgb(20, 12, 8), 0.1)
	for i = 1, 7 do
		w.tropfen(-12.6 + i * 1.05, 3.45, 6.72, w.zufall(0.4, 2.2), w.zufall(0.12, 0.26))
	end
	w.ei("Guss", -9.4, 3.72, 5.4, 6.8, 0.2, 2.4)
	-- Klingel und aufgeschlagenes Dienstbuch
	w.ei("Klingel", -1.4, 3.85, 5.6, 0.55, 0.4, 0.55, w.MESSING, "Metal")
	local buch = part("Dienstbuch", -17, 3.76, 5.2, 1.7, 0.12, 1.2, ALT, "Fabric", true)
	buch.CFrame *= C.Angles(0, 0.3, 0)
	w.schmutz(-17, 3.84, 5.2, 1.4, 1.2, "Top", rgb(40, 20, 10), 0.1)

	-- Der Empfangschef hat sich nie wieder bewegt
	a.figur("Statuegreift", C.new(-9.6, 0.12, 1.2))
	a.stuhl(C.new(-14.5, 1.3, 0.5) * C.Angles(0, 0.6, 0) * C.Angles(-pi / 2, 0, 0))

	-- Stechuhr mit Kartenfächern
	part("Brett", -28.95, 5, 0, 1, 7, 13, HOLZ, "Wood")
	for i = -2, 2 do
		for j = 1, 3 do
			local z, y = i * 2.4, 1.2 + j * 1.75
			part("Fach", -28.3, y, z, 0.35, 0.75, 2, w.STAHL, "CorrodedMetal", true)
			if (i * 2 + j) % 5 ~= 0 then
				local karte =
					part("Stempelkarte", -28.36, y + 0.65, z, 0.06, 1.2, 1.5, w.ton(ALT, 0.2), "SmoothPlastic", true)
				karte.CFrame *= C.Angles(w.zufall(-0.09, 0.09), 0, 0)
			end
		end
	end
	a.wandfleck(raum, "W", 1, 4.6, 10, 7, rgb(26, 14, 8), 0.2, 1.62)
	pipe(-29, 10.4, 0, 0.9, 3.5, "x", w.STAHL)
	pipe(-28.6, 10.4, 0, 0.2, 3.1, "x", rgb(124, 112, 86)).Material = r.Enum.Material.SmoothPlastic
	for i = 0, 11, 3 do
		local strich = part("Strich", 0, 0, 0, 0.04, 0.32, 0.08, w.DUNKEL, nil, true)
		strich.CFrame = C.new(-28.48, 10.4, 0) * C.Angles(i * pi / 6, 0, 0) * C.new(0, 1.28, 0)
	end
	for _, v in { { 1.45, 0.9, 0.14 }, { 1.38, 1.2, 0.08 } } do -- 3:13 Uhr
		local zeiger = part("Zeiger", 0, 0, 0, 0.05, v[2], v[3], w.DUNKEL, nil, true)
		zeiger.CFrame = C.new(-28.42, 10.4, 0) * C.Angles(-v[1], 0, 0) * C.new(0, v[2] / 2, 0)
	end
	for i = 0, 3 do
		w.tropfen(-28.45, 9.1 - (i % 2) * 0.2, -0.7 + i * 0.45, w.zufall(0.5, 2), 0.13)
	end

	-- Suchplakate neben der Produktionstür
	for i, v in
		{ { 9.5, 6.6, 0.05 }, { 14.6, 7.2, -0.07 }, { 19.9, 6.4, 0.03 }, { -11.5, 6.8, -0.05 }, { -17, 6.3, 0.08 } }
	do
		local lage = a.wand(raum, "N", v[1], v[2], 0.72) * C.Angles(0, 0, v[3])
		local blatt = part("Plakat", 0, 0, 0, 4.2, 5.8, 0.06, w.ton(rgb(134, 121, 94), 0.15), "SmoothPlastic", true)
		blatt.CFrame = lage
		local kopf = a.schrift(lage * C.new(0, 2.2, 0.05), 3.8, 0.95, "VERMISST", rgb(70, 18, 12))
		kopf.Name = "Druck"
		a.schrift(lage * C.new(0, -2.3, 0.05), 3.6, 0.7, `NACHTSCHICHT {i * 7 + 3}`, rgb(44, 32, 22)).Name = "Druck"
		-- Auf jedem Bild ist nur noch ein dunkler Umriss zu erkennen
		w.schmutz(v[1], v[2] + 0.6, raum.z - 25 + 0.8, 1.9, 2.1, "Back", rgb(18, 11, 7), 0.2)
		w.schmutz(v[1], v[2] - 0.9, raum.z - 25 + 0.79, 3, 1.8, "Back", rgb(18, 11, 7), 0.15)
	end
	a.handabdruck(a.wand(raum, "N", 14.9, 6.1, 0.82) * C.Angles(0, 0, 0.3), 1.3)

	-- Wartestühle, alle zur Wand gedreht. Neben dem Tor bleibt Platz für die Kurbel (karte/duo.luau)
	for i, x in { 20.45, 14.2, 17.4, 23.5 } do
		a.stuhl(C.new(x, 0.12, 26.6) * C.Angles(0, i == 3 and 0.5 or w.zufall(-0.1, 0.1), 0))
	end
	a.stuhl(C.new(-20, 1.3, 17) * C.Angles(0, 0.8, 0) * C.Angles(0, 0, pi / 2))
	part("Teppich", 0, 0.14, 5, 7, 0.04, 34, rgb(52, 20, 17), "Fabric", true)
	w.schmutz(0, 0.18, 10, 9, 16, "Top", rgb(12, 7, 5), 0)
	w.schmutz(0, 0.181, -6, 8, 14, "Top", rgb(12, 7, 5), 0.1)

	-- Schild und grünes Notlicht über dem Tresen
	b.sign(
		part("Wegweiser", -9, 9, 4.9, 11, 1.4, 0.35, rgb(22, 44, 36), "Metal", true),
		"NOTAUSGANG   ↘",
		"Back",
		true
	)
	b.light(part("Notlicht", -9, 8.1, 5.2, 0.35, 0.35, 0.35, rgb(60, 120, 92), "Neon", true), true)
	for _, x in { -14, -4 } do
		strecke("Seil", x, 9.6, 4.9, x, 15.9, 4.9, 0.1, w.DUNKEL, nil, true)
	end

	-- Neben dem Tor: gesprengte Kette, das Schloss liegt am Boden. Vor dem Tor selbst hängt nichts,
	-- weil es bei der Flucht verschwindet.
	w.kette(-8.1, 10.4, 29, 1)
	w.kette(8.1, 9.4, 29, 1)
	local schloss = part("Schloss", 8.8, 0.36, 27.6, 1.1, 0.45, 1.3, w.MESSING, "CorrodedMetal", true)
	schloss.CFrame *= C.Angles(0, 0.7, 0)
	for _, v in { { -10.6, 3.4, 0.3 }, { -9.6, 3, -0.2 }, { 10.2, 2.6, 0.1 } } do
		a.handabdruck(a.wand(raum, "S", v[1], v[2], 0.62) * C.Angles(0, 0, v[3]), 1.15)
	end

	w.schutt(26.5, -16, 5)
	w.schutt(-27, 26, 5)
	w.pfuetze(-6, 9.5, 5, 3.6)
	w.pfuetze(20, 11, 7, 5)
	w.fass(-26.6, -16.6)
	w.fass(-23.4, -17)
	for i = 0, 6 do
		w.tropfen(18 + i * 0.6, 16, 11 + math.sin(i) * 0.7, w.zufall(0.8, 3.4), w.zufall(0.14, 0.3))
	end

	-- Vorplatz: hohe Mauer, Pfeiler, Draht und eine erloschene Laterne
	part("Vorplatz", 0, -0.5, 39, 20, 1, 18, rgb(48, 48, 46), "Cobblestone")
	for _, x in { -10, 10 } do
		part("Zaun", x, 6, 39, 1, 12, 18, rgb(70, 48, 40), "Brick")
		for _, z in { 33.5, 46.6 } do
			part("Pfeiler", x * 0.92, 6.4, z, 1.6, 12.8, 1.6, rgb(58, 42, 36), "Brick")
		end
		for k = 0, 2 do
			strecke("Draht", x, 12.4 + k * 0.5, 30.5, x, 12.4 + k * 0.5, 48, 0.07, w.STAHL, nil, true)
		end
	end
	part("Zaun", 0, 6, 48, 20, 12, 1, rgb(70, 48, 40), "Brick")
	for i = -4, 4 do
		part("Torstab", i * 0.9, 5, 47.2, 0.22, 10, 0.22, w.DUNKEL, "CorrodedMetal", true)
	end
	for _, y in { 1, 8.8 } do
		part("Torstab", 0, y, 47.15, 8.2, 0.35, 0.3, w.DUNKEL, "CorrodedMetal", true)
	end
	pipe(6.6, 5.4, 45, 10.8, 0.4, "y", w.DUNKEL).CanCollide = true
	w.ei("Laterne", 6.6, 11, 45, 1.2, 1.5, 1.2, rgb(52, 56, 54), "Glass")
	w.schmutz(-3, 0.05, 38, 11, 12, "Top", rgb(12, 10, 9), 0)
	w.schutt(-6.6, 44.5, 4)
end
