-- Lager. Hingucker: Über den Gängen hängen große Säcke. In einem steckt etwas mit Händen.
local r = require("@lune/roblox")
local C, rgb, pi = r.CFrame, r.Color3.fromRGB, math.pi
return function(b, w, a)
	local part, strecke = b.part, w.strecke
	local raum = {
		x = 55,
		z = -105,
		b = 50,
		t = 70,
		h = 20,
		nx = 4,
		nz = 6,
		lampen = 17.2,
		tueren = { { "W", -105 }, { "S", 55 } },
	}
	local HOLZ = rgb(58, 41, 28)
	a.huelle(raum)
	for i, v in { { 42, -123, 22 }, { 42, -88, 18 }, { 55, -109, 36 }, { 69, -126, 16 }, { 69, -92, 30 } } do
		local x, z, d = table.unpack(v)
		local kern = part("Regal", x, 7.5, z, 5, 15, d, w.DUNKEL)
		kern.Transparency = 1
		kern.CastShadow = false
		for _, k in { -1, 1 } do
			for _, s in { -1, 1 } do
				part("Holm", x + s * 2.6, 8, z + k * (d / 2 - 0.2), 0.36, 16, 0.4, rgb(74, 48, 38), "Metal", true)
			end
			strecke(
				"Strebe",
				x - 2.6,
				1,
				z + k * (d / 2 - 0.2),
				x + 2.6,
				8,
				z + k * (d / 2 - 0.2),
				0.18,
				w.ROST,
				"CorrodedMetal",
				true
			)
			strecke(
				"Strebe",
				x + 2.6,
				8,
				z + k * (d / 2 - 0.2),
				x - 2.6,
				15,
				z + k * (d / 2 - 0.2),
				0.18,
				w.ROST,
				"CorrodedMetal",
				true
			)
		end
		local plaetze = math.floor(d / 5)
		local feld = d / plaetze
		for e = 0, 3 do
			local y = 0.55 + e * 4.1
			part("Regalboden", x, y, z, 5.1, 0.22, d - 0.1, w.ton(HOLZ, 0.15), "WoodPlanks", true)
			for _, s in { -1, 1 } do
				part("Traverse", x + s * 2.6, y - 0.12, z, 0.22, 0.5, d - 0.06, rgb(70, 50, 40), "Metal", true)
			end
			for k = 1, plaetze do
				local wahl = w.zufall(0, 1)
				local pz = z - d / 2 + (k - 0.5) * feld
				if e == 0 and wahl < 0.12 or wahl < 0.06 then
					continue -- leeres Fach, man sieht hindurch
				elseif wahl > 0.78 then
					for s = 0, 1 do
						a.sack(
							C.new(x + w.zufall(-0.3, 0.3), y + 0.85 + s * 1.15, pz + s * 0.3)
								* C.Angles(0, w.zufall(-0.15, 0.15), 0)
						)
					end
				else
					local h, dreh = w.zufall(2.5, 3.4), w.zufall(-0.07, 0.07)
					a.kiste(
						C.new(x + w.zufall(-0.2, 0.2), y + 0.11 + h / 2, pz) * C.Angles(0, dreh, 0),
						w.zufall(4.1, 4.9),
						h,
						feld - w.zufall(0.7, 1.2)
					)
				end
			end
		end
		local schild = part("Fach", x, 8, z + d / 2 + 0.12, 3, 1.5, 0.12, rgb(40, 54, 48), "CorrodedMetal", true)
		b.sign(schild, "K  /  0" .. i)
	end
	-- Säcke an der Decke, der größte Teil hängt über den Gängen
	for i, v in
		{
			{ 48.4, -98, 5.4 },
			{ 48.6, -116, 6.8 },
			{ 62, -106, 6 },
			{ 61.6, -97.4, 7.4 },
			{ 62.2, -119, 5 },
			{ 35.4, -98, 6.4 },
			{ 35.6, -116.6, 7 },
			{ 75.4, -120.6, 6 },
			{ 55, -86.4, 5.8 },
		}
	do
		a.haengesack(v[1], 19.4, v[2], v[3], i * 1.9)
	end
	-- Ein Sack ist gerissen: Darunter ragen Hände aus der ausgelaufenen Schokolade
	a.haende(75.4, -135.4, 2.4)
	w.pfuetze(74, -134.6, 8, 6)

	-- Umgestürzte Kisten, Säcke, Sackkarre
	for _, v in
		{
			{ 76.6, -100.6, 0.3, 0 },
			{ 77, -96, -0.1, 0 },
			{ 76.8, -98.3, 0.2, 3 },
			{ 45.6, -72.9, 0.1, 0 },
			{ 34.2, -73.4, 0, 0 },
		}
	do
		a.kiste(C.new(v[1], 1.57 + v[4], v[2]) * C.Angles(0, v[3], 0), 4.2, 3, 3.6, true)
	end
	for i, v in { { 32, -121, 0.1 }, { 32.1, -117, -0.1 }, { 66, -73, 1.5 }, { 69.8, -73.2, 1.7 } } do
		a.sack(C.new(v[1], 0.88, v[2]) * C.Angles(0, v[3] + (i < 3 and pi / 2 or 0) + pi / 2, 0), true)
	end
	for _, z in { -80.6, -79 } do
		strecke("Karre", 77.6, 0.7, z, 79.2, 6, z, 0.2, w.ROST, "CorrodedMetal", true)
	end
	for i = 0, 3 do
		strecke(
			"Karre",
			77.7 + i * 0.4,
			1 + i * 1.35,
			-80.6,
			77.7 + i * 0.4,
			1 + i * 1.35,
			-79,
			0.14,
			w.ROST,
			"CorrodedMetal",
			true
		)
	end
	-- Kratzer und Schrift an der Rückwand
	a.schrift(a.wand(raum, "N", 55.5, 6.6, 0.72), 11, 2.8, "ZÄHL DIE SÄCKE", nil, 0.05)
	a.handabdruck(a.wand(raum, "N", 60.4, 4.4, 0.64) * C.Angles(0, 0, 0.3), 1.6)
	w.schutt(48.6, -137.2, 4)
	w.fass(77, -73.2)
	w.fass(74, -73)
end
