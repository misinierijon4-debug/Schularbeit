-- Umkleide. Hingucker: Aus dem Abfluss der Dusche greifen Hände nach oben.
local r = require("@lune/roblox")
local C, rgb, pi = r.CFrame, r.Color3.fromRGB, math.pi
return function(b, w, a)
	local part, pipe, strecke = b.part, b.pipe, w.strecke
	local raum = {
		x = 55,
		z = -45,
		b = 50,
		t = 50,
		h = 12,
		nx = 4,
		nz = 4,
		tueren = { { "W", -45 }, { "N", 55 }, { "S", 55 } },
	}
	local HOLZ = rgb(64, 44, 30)
	a.huelle(raum)
	for _, z in { -65, -52, -36 } do
		for _, i in { -0.55, 0.55 } do
			part("Bank", 62, 1.7, z + i, 10, 0.3, 0.9, w.ton(HOLZ, 0.2), "Wood")
		end
		for _, x in { 58, 66 } do
			part("Fuß", x, 0.76, z, 0.35, 1.5, 1.7, w.STAHL, "CorrodedMetal")
		end
	end
	-- Kleine Schuhe stehen ordentlich unter der Bank
	for i, x in { 59.4, 60.8, 62.2, 63.6 } do
		for _, k in { -0.2, 0.2 } do
			local schuh =
				w.ei("Schuh", x + k, 0.3, -52, 0.32, 0.36, 0.8, i == 3 and rgb(70, 24, 18) or rgb(36, 26, 20), "Fabric")
			schuh.CFrame *= C.Angles(0, w.zufall(-0.15, 0.15), 0)
		end
	end
	-- Leere Arbeitskittel hängen zwischen den Türen, wie Leute, die zur Wand schauen
	for i = 0, 4 do
		local z = -66.5 + i * 3.3
		local lage = a.wand(raum, "W", z, 6.7, 1.1) * C.Angles(0, w.zufall(-0.25, 0.25), 0)
		local farbe = w.ton(rgb(106, 98, 82), 0.2)
		for _, v in
			{
				{ 0, 0, 1.6, 3.4, 0.8 },
				{ 0, -1.8, 2, 2.4, 0.9 },
				{ -0.95, 0.1, 0.55, 3.1, 0.5 },
				{ 0.95, 0, 0.55, 3.2, 0.5 },
			}
		do
			local stoff = w.ei("Kittel", 0, 0, 0, v[3], v[4], v[5], farbe, "Fabric")
			stoff.CFrame = lage * C.new(v[1], v[2], 0) * C.Angles(0, 0, v[1] * 0.14)
		end
		local p = (lage * C.new(0, 2, 0)).Position
		strecke("Haken", p.X - 0.5, p.Y + 0.1, p.Z, p.X + 0.2, p.Y, p.Z, 0.12, w.STAHL, nil, true)
	end
	part("Hakenleiste", 31, 8.8, -60, 0.25, 0.5, 17, HOLZ, "Wood", true)

	-- Dusche: Kacheln, Trennwand, Brausen und der Abfluss
	for _, z in { -64.4, -54.4 } do
		a.fliesen(raum, "O", z)
	end
	a.fliesen(raum, "N", 74.2)
	local boden = part("Duschboden", 74.2, 0.15, -61.4, 10.4, 0.1, 16, rgb(84, 84, 74), "Marble", true)
	boden.CastShadow = false
	w.schmutz(74.6, 0.23, -61, 11, 15, "Top", rgb(30, 15, 8), 0)
	pipe(74.6, 0.23, -61, 0.08, 1.7, "y", w.DUNKEL)
	pipe(78.8, 9.4, -61, 16, 0.4, "z", w.ROST)
	for _, z in { -66, -61, -56 } do
		local x = z == -61 and 74.7 or 76.4
		pipe((x + 78.8) / 2, 9.4, z, 78.8 - x, 0.32, "x", w.ROST)
		pipe(x, 8.9, z, 1, 0.32, "y", w.ROST)
		pipe(x, 8.3, z, 0.35, 1.3, "y", w.STAHL)
		w.ventil(C.new(78.8, 4, z) * C.Angles(0, -pi / 2, 0), 0.9)
		pipe(79.1, 6.6, z, 5.4, 0.24, "y", w.ROST)
	end
	local tropf = pipe(74.7, 7.9, -61, 0.35, 0.19, "y", w.KAKAO)
	tropf:AddTag("Tropfen")
	a.haende(74.6, -61.6, -1.2)
	for i = 0, 5 do
		w.tropfen(79.05, 8.6 - (i % 3) * 0.7, -63.6 + i * 1, w.zufall(1.4, 5), w.zufall(0.12, 0.3))
	end

	-- Waschbecken unter blinden Spiegeln
	for i, z in { -40, -34.5, -29 } do
		local rand = part("Waschbecken", 78, 3, z, 2.4, 0.5, 3.2, rgb(120, 118, 106), "Marble")
		rand.CanCollide = true
		w.ei("Becken", 77.9, 3.24, z, 1.7, 0.16, 2.4, i == 2 and w.KAKAO or rgb(20, 16, 13))
		pipe(78.6, 1.5, z, 2.8, 0.4, "y", w.ROST)
		strecke("Hahn", 79.2, 4, z, 78.2, 3.9, z, 0.2, w.STAHL, "Metal", true)
		local spiegel = part("Spiegel", 79.3, 6.7, z, 0.12, 4, 3.4, rgb(30, 35, 35), "SmoothPlastic", true)
		spiegel.Reflectance = 0.25
		part("Spiegelrahmen", 79.36, 6.7, z, 0.1, 4.4, 3.8, w.ROST, "CorrodedMetal", true)
		w.schmutz(79.2, 6.2 + i * 0.3, z, 3.2, 3.6, "Left", rgb(24, 14, 9), 0.25)
		if i < 3 then
			local vx, vy = z + 0.3, 7
			for k = 1, 4 do -- Sprünge im Glas
				local wi = k * 1.6
				strecke(
					"Sprung",
					79.22,
					vy,
					vx,
					79.22,
					vy + math.sin(wi) * 1.5,
					vx + math.cos(wi) * 1.4,
					0.05,
					w.DUNKEL,
					nil,
					true
				)
			end
		end
	end
	a.schrift(C.new(79.12, 7, -34.5) * C.Angles(0, -pi / 2, 0.06), 3.2, 2.6, "ER\nHÖRT\nDICH", rgb(60, 26, 12))
	for i = 1, 5 do
		w.tropfen(78.9, 3.1, -35.6 + i * 0.4, w.zufall(0.6, 2.3), 0.15)
	end
	w.pfuetze(76.4, -34, 5, 5)
	w.fass(33.4, -23.2)
	a.stuhl(C.new(76.4, 1.3, -47.6) * C.Angles(0, 0.4, 0) * C.Angles(0, 0, pi / 2))
	w.schutt(76.6, -23, 4.4)
	for _, v in { { -61, 4.4, 0.4 }, { -56.6, 3.4, -0.3 }, { -57.7, 3.9, 0.1 } } do
		a.handabdruck(a.wand(raum, "O", v[1], v[2], 0.85) * C.Angles(0, 0, v[3]), 1.1)
	end
	-- Schleifspur aus Schokolade von der Dusche zum Gang
	for i = 0, 4 do
		local p = w.ei("Spur", 69.5 - i * 2.3, 0.15, -60.5 + i * 0.9, 3, 0.07, 1.3 - i * 0.14, rgb(36, 19, 11))
		p.CFrame *= C.Angles(0, 0.38, 0)
	end
end
