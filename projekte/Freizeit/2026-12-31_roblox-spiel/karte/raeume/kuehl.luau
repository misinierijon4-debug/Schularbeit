-- Kühlraum. Hingucker: Acht erstarrte Menschen auf Podesten, alle schauen zur Tür.
local r = require("@lune/roblox")
local C, rgb, pi = r.CFrame, r.Color3.fromRGB, math.pi
return function(b, w, a)
	local part, pipe, strecke = b.part, b.pipe, w.strecke
	local raum = {
		x = -55,
		z = -105,
		b = 50,
		t = 70,
		h = 12,
		nx = 4,
		nz = 6,
		boden = rgb(84, 90, 92),
		flecken = 6,
		tueren = { { "O", -105 }, { "S", -55 } },
	}
	local REIF = rgb(168, 190, 202)
	for _, z in { -134.4, -124.4, -114.4, -104.4, -94.4, -84.4, -75.6 } do
		a.fliesen(raum, "W", z, 5, z == -75.6 and 7.6 or 10)
	end
	for _, z in { -132, -120.5, -86, -76 } do
		a.fliesen(raum, "O", z)
	end
	for i = 0, 4 do
		a.fliesen(raum, "N", -75 + i * 10)
	end
	a.huelle(raum)

	for i, x in { -70, -43 } do
		for k, z in { -129, -114, -96, -81 } do
			part("Podest", x, 0.5, z, 5, 1, 5, rgb(66, 74, 78), "Marble")
			part("Podestkante", x, 0.96, z, 5.3, 0.22, 5.3, w.STAHL, "CorrodedMetal", true)
			local nr = part("Nummer", x, 0.46, z + 2.56, 2, 0.55, 0.06, w.DUNKEL, nil, true)
			b.sign(nr, `Nr. {(i - 1) * 4 + k}`)
			local zurTuer = math.atan2(-55 - x, -66 - z) + w.zufall(-0.12, 0.12)
			local kopf =
				a.figur((i + k) % 2 == 0 and "Statueangst" or "Statuegreift", C.new(x, 1, z) * C.Angles(0, zurTuer, 0))
			kopf:AddTag("Statue")
			w.schmutz(x, 1.09, z, 5.4, 5.4, "Top", REIF, 0.45)
		end
	end
	-- Hängeschiene mit Säcken in der Mitte des Raums, hoch genug zum Durchgehen
	for _, x in { -77.4, -37 } do
		w.traeger("Schiene", x, 11, -105, 66, 0.5, "z", w.STAHL)
	end
	for i, v in { { -77.2, -121.6 }, { -77.1, -88.4 }, { -37, -123 }, { -36.8, -117.2 } } do
		a.haengesack(v[1], 10.8, v[2], 1.2 + (i % 2) * 0.5, i * 1.3)
	end

	-- Verdampfer mit Eis, darunter kriecht der kalte Nebel
	for _, x in { -68, -43 } do
		local duese = part("Bodendüse", x, 0.4, -135, 6, 0.5, 1, w.STAHL, "CorrodedMetal")
		local mist = b.neu("Smoke", "Kaltluft", duese)
		mist:AddTag("Kaltluft")
		mist.Color = rgb(164, 199, 228)
		mist.Opacity = 0.32
		mist.RiseVelocity = 1
		mist.Size = 12
		part("Verdampfer", x, 8, -138, 13, 4.6, 2.6, rgb(78, 88, 90), "Metal")
		for i = -5, 5 do
			part("Lamelle", x + i * 1.1, 8, -136.62, 0.16, 4, 0.2, w.DUNKEL, nil, true)
		end
		for _, i in { -3.2, 3.2 } do
			pipe(x + i, 8, -136.6, 0.24, 3.4, "z", w.STAHL)
			for k = 0, 1 do
				local fluegel = part("Flügel", x + i, 8, -136.4, 3, 0.6, 0.08, w.ROST, "CorrodedMetal", true)
				fluegel.CFrame *= C.Angles(0, 0, 0.5 + k * pi / 2)
			end
		end
		for i = -1, 1 do
			a.zapfen(x + i * 4.2, 5.9, -136.9, 4.1, w.zufall(2, 3.6))
		end
		w.schmutz(x, 0.3, -133.4, 14, 9, "Top", REIF, 0.4)
	end
	-- Eiszapfen an den Trägern und Rohren
	for _, v in
		{
			{ -70, -121, 2.6, 1 },
			{ -70, -100, 2, 1 },
			{ -55, -124, 2.2, 1 },
			{ -55, -96, 1.8, 1 },
			{ -55, -85, 2.4, 1 },
			{ -40, -111, 2.2, 1 },
			{ -40, -90, 2.7, 1 },
			{ -62, -123.9, 2, 0 },
			{ -48, -123.9, 2.6, 0 },
			{ -63, -86.1, 2.4, 0 },
			{ -47, -86.1, 1.9, 0 },
		}
	do
		a.zapfen(v[1], 10.9, v[2], 5.4, v[3], v[4] * pi / 2)
	end
	-- Reif an Wänden und Boden
	for i = 0, 5 do
		a.wandfleck(raum, "W", -135 + i * 12, w.zufall(1.5, 3.5), 11, 7, REIF, 0.55, 0.86)
		w.schmutz(-55 + (i % 2 == 0 and -3 or 4), 0.17 + i * 0.002, -134 + i * 11.6, 13, 13, "Top", REIF, 0.6)
	end
	a.wandfleck(raum, "N", -55, 5, 12, 10, REIF, 0.5, 0.86)
	-- Milchkannen
	for _, v in { { -33.4, -74 }, { -35.8, -73.2 }, { -33, -77 }, { -56.6, -137.6 }, { -54.4, -138 } } do
		pipe(v[1], 1.5, v[2], 2.8, 1.8, "y", rgb(112, 118, 120)).CanCollide = true
		pipe(v[1], 3.1, v[2], 0.7, 1.1, "y", rgb(98, 104, 106))
		pipe(v[1], 3.5, v[2], 0.22, 1.4, "y", w.STAHL)
	end
	-- Zerrissener Streifenvorhang hinter der Tür zur Kesselhalle
	for i = 0, 7 do
		if i ~= 3 and i ~= 4 then
			local lang = i < 2 and 7 or w.zufall(3.5, 6.5)
			local streif = part(
				"Streifen",
				-31.2,
				9.9 - lang / 2,
				-108.6 + i * 1.03,
				0.05,
				lang,
				0.95,
				rgb(120, 134, 128),
				"SmoothPlastic",
				true
			)
			streif.Transparency = 0.45
		end
	end
	strecke("Stange", -31.2, 9.95, -109.4, -31.2, 9.95, -100.6, 0.2, w.STAHL, "Metal", true)
	a.schrift(a.wand(raum, "N", -55, 7.4, 0.88), 9, 2.2, "SIE FRIEREN NICHT", rgb(40, 22, 13), 0.05)
end
