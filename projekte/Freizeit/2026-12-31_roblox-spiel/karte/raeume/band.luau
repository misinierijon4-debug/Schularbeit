-- Fließband. Hingucker: Ein Greifarm hält eine Figur am Kopf über dem Band.
local r = require("@lune/roblox")
local C, rgb, pi = r.CFrame, r.Color3.fromRGB, math.pi
return function(b, w, a)
	local part, pipe, strecke = b.part, b.pipe, w.strecke
	local raum = {
		x = 0,
		z = -45,
		b = 60,
		t = 50,
		h = 16,
		nx = 5,
		nz = 4,
		lampen = 13.4,
		tueren = { { "W", -45 }, { "O", -45 }, { "N", 0 }, { "S", 0 } },
	}
	a.huelle(raum)
	for _, z in { -56, -34 } do
		for _, x in { -16, -6, 6, 16 } do
			part("Bock", x, 1.55, z, 1.2, 3.1, 4.6, rgb(44, 54, 48), "Metal")
			part("Fußplatte", x, 0.2, z, 2.2, 0.16, 5.6, w.STAHL, "CorrodedMetal", true)
		end
		local band = part("Transport", 0, 3.5, z, 38, 0.8, 6, rgb(26, 25, 24), "Fabric")
		band:AddTag("Band")
		for x = -15, 15, 6 do
			pipe(x, 2.75, z, 6.2, 0.7, "z", w.STAHL)
		end
		for _, i in { -1, 1 } do
			w.traeger("Bandrahmen", 0, 3.45, z + i * 3.3, 39, 1, "x", rgb(52, 62, 54), "Metal")
			pipe(i * 19.2, 3.45, z, 6.3, 1.1, "z", w.ROST)
		end
		for x = -16, 16, 8 do
			local tafel = part("Tafel", x, 4.33, z, 3.76, 0.86, 2.52, w.KAKAO, "SmoothPlastic", true)
			tafel:AddTag("Tafel")
			a.haut(tafel, "Tafel")
			b.neu("WeldConstraint", "Naht", tafel)
		end
		-- Antrieb mit Riemen
		part("Motor", 20.5, 1.4, z + 1.2, 1.9, 2.6, 2.6, rgb(52, 70, 58), "CorrodedMetal")
		pipe(20.5, 1.5, z - 0.6, 1, 1.6, "z", w.STAHL)
		strecke("Riemen", 20.6, 1.6, z - 0.9, 18.7, 3.6, z - 3.5, 0.22, w.DUNKEL, "Fabric")
		for i = 1, 9 do
			w.tropfen(-19 + i * 3.9, 3.05, z + (i % 2 == 0 and 3.72 or -3.72), w.zufall(0.4, 2.4), w.zufall(0.13, 0.28))
		end
		w.schmutz(0, 0.17, z, 40, 12, "Top", rgb(16, 9, 6), 0)

		-- Schiene mit vier Greifarmen
		w.traeger("Greiferschiene", 0, 14.6, z, 58, 1, "x", rgb(96, 74, 34))
		for i, x in { -16, -6, 6, 16 } do
			local haelt = z == -34 and x == 6
			local oben = haelt and 14 or ({ 10.4, 11.6, 9.9, 11 })[i]
			part("Laufwagen", x, 14, z, 1.9, 1, 1.9, w.STAHL, "CorrodedMetal", true)
			if not haelt then
				pipe(x, (oben + 13.6) / 2, z, 13.6 - oben, 0.85, "y", w.ROST)
				pipe(x, oben + 0.5, z, 1, 0.5, "y", rgb(122, 120, 112))
			end
			a.greifer(x, oben, z, w.zufall(0, 6))
			a.kabel(x + 0.6, oben - 0.6, z + 0.5, x + 2.6, 14, z + 0.5, 0.8, 0.13, 3)
		end
	end
	-- Die Figur hängt fest, ihre Füße baumeln über den Tafeln
	a.figur("Statueangst", C.new(6, 5.15, -34) * C.Angles(0, 2.6, 0) * C.Angles(0.05, 0, 0.06), false)

	a.leck(-24, -29, 16)
	a.leck(15, -67, 16)

	-- Kisten mit Ausschuss an den Wänden
	for _, v in { { -18, -68, 0.08 }, { -13.6, -67.9, -0.1 }, { -8.6, -23, 0.1 } } do
		a.kiste(C.new(v[1], 1.32, v[2]) * C.Angles(0, v[3], 0), 4, 2.5, 2.6, true)
	end
	-- Schaltpult mit Tasten
	part("Pult", 28.2, 1.9, -53.6, 2.4, 3.8, 4.4, rgb(52, 62, 56), "CorrodedMetal")
	for i = 0, 3 do
		w.ei(
			"Taste",
			26.96,
			3 + (i % 2) * 0.45,
			-55.1 + i,
			0.2,
			0.32,
			0.32,
			i == 1 and rgb(120, 22, 14) or rgb(88, 80, 60)
		)
	end
	b.sign(part("Schild", 26.96, 2, -53.6, 0.06, 0.9, 3.6, w.DUNKEL, nil, true), "BAND  NIE  STOPPEN", "Left")

	-- Große Hand neben der Tür zu den Formen
	a.handabdruck(a.wand(raum, "W", -51.4, 4.2, 0.62) * C.Angles(0, 0, 0.2), 2.4)
	a.handabdruck(a.wand(raum, "W", -53.8, 6.4, 0.62) * C.Angles(0, 0, -0.25), 2.4)
	for _, i in { -1, 1 } do
		for k = 0, 5 do
			w.tropfen(i * 12 + k * 0.7, 16, -69.35, w.zufall(1, 5), w.zufall(0.15, 0.4))
		end
	end
	w.fass(26.8, -23.2)
	w.fass(23.6, -23)
	w.schutt(-26.6, -66.5, 4)
	w.pfuetze(4, -29.4, 7, 5)
	w.pfuetze(-9, -50.4, 6, 4.4)
end
