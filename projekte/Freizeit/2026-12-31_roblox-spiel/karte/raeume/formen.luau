-- Formenraum. Hingucker: Gussformen in Kindergröße hängen an einer Schiene.
local r = require("@lune/roblox")
local C, rgb, pi = r.CFrame, r.Color3.fromRGB, math.pi
return function(b, w, a)
	local part, pipe, strecke = b.part, b.pipe, w.strecke
	local raum = {
		x = -55,
		z = -45,
		b = 50,
		t = 50,
		h = 12,
		nx = 4,
		nz = 4,
		tueren = { { "O", -45 }, { "N", -55 } },
	}
	a.huelle(raum)
	for _, z in { -57, -33 } do
		for _, x in { -65, -45 } do
			part("Gusstisch", x, 3, z, 12, 0.45, 5, w.STAHL, "DiamondPlate")
			for _, i in { -5, 5 } do
				for _, k in { -2, 2 } do
					pipe(x + i, 1.4, z + k, 2.8, 0.45, "y", w.ROST).CanCollide = true
				end
			end
			strecke("Strebe", x - 5, 0.9, z, x + 5, 0.9, z, 0.3, w.ROST, "CorrodedMetal")
			for k = -4, 4, 4 do
				local blech = part("Form", x + k, 3.5, z, 3.6, 0.56, 4.3, rgb(104, 98, 86), "CorrodedMetal", true)
				blech.CFrame *= C.Angles(0, w.zufall(-0.05, 0.05), 0)
				a.haut(blech, "Formblech")
			end
			for i = 1, 5 do
				w.tropfen(x - 6 + i * 2 + w.zufall(-0.5, 0.5), 2.85, z + 2.55, w.zufall(0.5, 2.2), w.zufall(0.12, 0.26))
			end
		end
	end

	-- Presse mit vier Säulen, Zylinder und Anzeigen
	local GRUEN = rgb(46, 66, 54)
	part("Presse", -75, 1.65, -45, 7, 3.3, 10, GRUEN, "Metal")
	part("Presskopf", -75, 9, -45, 7, 2.4, 10, GRUEN, "Metal")
	part("Pressplatte", -75, 7.1, -45, 5.6, 0.8, 8.4, w.STAHL, "Metal")
	for _, x in { -78, -72.1 } do
		for _, z in { -49.4, -40.6 } do
			pipe(x, 5.6, z, 5, 0.8, "y", rgb(128, 124, 114))
			w.ei("Mutter", x, 10.4, z, 1.2, 0.8, 1.2, w.STAHL, "CorrodedMetal")
		end
	end
	pipe(-75, 11, -45, 1.8, 3.6, "y", w.ROST)
	w.flansch(-75, 10.4, -45, 4.4, "y")
	w.ventil(C.new(-71.4, 1.9, -48.4) * C.Angles(0, pi / 2, 0), 1.7)
	w.ventil(C.new(-71.4, 1.9, -41.6) * C.Angles(0, pi / 2, 0), 1.7)
	local schild = part("Schild", -71.42, 9, -45, 0.14, 1.3, 7, w.DUNKEL, nil, true)
	b.sign(schild, "04  /  PRESSE", "Right")
	for i = 0, 8 do
		w.tropfen(-71.6, 6.8, -48.8 + i * 0.95, w.zufall(0.4, 1.9), w.zufall(0.12, 0.3))
	end
	w.ei("Masse", -74.6, 3.4, -45, 6, 0.5, 8.6)
	w.schmutz(-69.6, 0.17, -45, 7, 15, "Top", rgb(18, 9, 6), 0)

	-- Hängebahn an der Südwand
	w.traeger("Hängebahn", -58, 11, -22.6, 42, 0.8, "x", w.ROST)
	for i, x in { -75, -69.6, -64.2, -50.2, -44.8 } do
		local dreh = pi + w.zufall(-0.24, 0.24)
		strecke("Haken", x, 11, -22.6, x, 10.6, -22.6, 0.16, w.STAHL, "Metal", true)
		a.gussform(C.new(x, 10.9, -22.6) * C.Angles(0, dreh, i == 2 and 0.05 or 0))
		w.schmutz(x, 0.18 + i * 0.002, -23.6, 4, 4, "Top", w.KAKAO, 0)
	end
	-- Eine Form ist offen, das Ergebnis steht daneben
	a.figur("Statuegreift", C.new(-37.6, 0.12, -24.6) * C.Angles(0, pi + 0.5, 0))
	a.haende(-33.3, -31, 2.6, 4.15) -- greifen aus dem Bottich

	-- Rührbottich
	local bottich = pipe(-33.1, 2, -31.4, 4, 5, "y", w.ROST)
	bottich.CanCollide = true
	pipe(-33.1, 4, -31.4, 0.3, 5.3, "y", w.STAHL)
	pipe(-33.1, 4.18, -31.4, 0.06, 4.6, "y", w.KAKAO).Material = r.Enum.Material.SmoothPlastic
	strecke("Rührstab", -32, 4, -32.4, -31, 7.6, -33, 0.22, rgb(66, 45, 30), "Wood", true)
	w.pfuetze(-36.8, -36, 5, 4)
	-- Zuckersäcke
	for i, v in { { -78, 0.9, -66.6, 0.1 }, { -77.6, 2.2, -66.7, -0.2 }, { -74, 0.9, -67.6, 1.4 } } do
		local sack = a.sack(C.new(v[1], v[2], v[3]) * C.Angles(0, v[4], 0), i ~= 2)
		sack.Color = rgb(120, 112, 96)
	end
	a.schrift(a.wand(raum, "W", -30.5, 6.4, 0.72), 9, 2.4, "HALT STILL", nil, 0.05)
	a.fliesen(raum, "W", -61.5)
	a.fliesen(raum, "N", -38.6)
	w.fass(-66, -67.4)
	w.schutt(-45, -67.4, 3.8)
end
