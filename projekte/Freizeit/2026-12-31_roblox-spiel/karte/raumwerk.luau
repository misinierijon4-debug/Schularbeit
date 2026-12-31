-- Bausteine für die Räume im Stil der Kesselhalle: Hülle, Figuren, Kabel, Möbel.
-- Einzelne Teile mit dem Attribut „Bauteil“ bekommen im Spiel ein 3D-Teil als Haut (siehe Ausstattung.luau).
local r = require("@lune/roblox")
local C, E = r.CFrame, r.Enum
local rgb = r.Color3.fromRGB
local pi, sin, cos = math.pi, math.sin, math.cos
-- Maße der 3D-Teile und ihr Mittelpunkt über dem Aufstellpunkt, ausgegeben von raumteile.py
local MASS = {
	Statueangst = { 2.38, 5, 2.31, C.new(-0.07, 2.5, 0.23) },
	Statuegreift = { 2.32, 4.89, 3.27, C.new(-0.11, 2.45, 0.77) },
	Statuenkopf = { 1.7, 1.93, 1.85 },
	Haende = { 3.42, 3.64, 2.98, C.new(0.18, 1.82, -0.05) },
	Generator = { 19.89, 7.1, 8.1, C.new(0, 3.55, 0) },
	Stuhl = { 2.2, 4.6, 2.28, C.new(0, 2.3, 0) },
	Haengesack = { 2.17, 6.08, 1.96, C.new(0, -3.04, 0) },
	Greifer = { 2.63, 4.26, 3, C.new(0.29, -2.13, 0) },
	Gesicht = { 6, 7.3, 1.9, C.new(0, 0, 0.95) },
	Kinderform = { 3.94, 7.42, 1.1, C.new(0, -3.71, 0) },
}

return function(b, w)
	local part, pipe = b.part, b.pipe
	local zufall, ton, ei, schmutz, strecke = w.zufall, w.ton, w.ei, w.schmutz, w.strecke
	local ROST, STAHL, DUNKEL, BETON, KAKAO = w.ROST, w.STAHL, w.DUNKEL, w.BETON, w.KAKAO
	local HOLZ = rgb(66, 45, 30)
	local a = {}

	function a.haut(p, name)
		p:SetAttribute("Bauteil", name)
		return p
	end
	local function setze(name, lage, bauen, gross)
		local m, g = MASS[name], gross or 1
		local mitte = m[4].Position * g
		w.bauteil(name, lage, m[1] * g, m[2] * g, m[3] * g, bauen, C.new(mitte.X, mitte.Y, mitte.Z))
	end
	-- Lage an einer Innenwand, +Z zeigt in den Raum. q läuft längs der Wand, tief ist der Abstand.
	function a.wand(raum, seite, q, y, tief)
		if seite == "W" then
			return C.new(raum.x - raum.b / 2 + tief, y, q) * C.Angles(0, pi / 2, 0)
		elseif seite == "O" then
			return C.new(raum.x + raum.b / 2 - tief, y, q) * C.Angles(0, -pi / 2, 0)
		elseif seite == "N" then
			return C.new(q, y, raum.z - raum.t / 2 + tief)
		end
		return C.new(q, y, raum.z + raum.t / 2 - tief) * C.Angles(0, pi, 0)
	end
	local ANSICHT = { W = "Right", O = "Left", N = "Back", S = "Front" }
	function a.wandfleck(raum, seite, q, y, breit, hoch, farbe, durch, tief)
		for _, t in raum.tueren do
			if t[1] == seite and math.abs(q - t[2]) < (t[3] or 4.6) + breit / 2 and y - hoch / 2 < 12 then
				return
			end
		end
		local p = a.wand(raum, seite, q, y, tief or 0.64).Position
		schmutz(p.X, p.Y, p.Z, breit, hoch, ANSICHT[seite], farbe, durch)
	end

	-- Boden, Decke, Lampen, Rohre und Schmutz
	function a.huelle(raum)
		local x0, z0 = raum.x - raum.b / 2, raum.z - raum.t / 2
		local h = raum.h
		local pw, pt = raum.b / raum.nx, raum.t / raum.nz
		for i = 1, raum.nx do
			for j = 1, raum.nz do
				local viertel = math.floor(zufall(0, 4))
				local quer = viertel % 2 == 1
				local p = part(
					"Platte",
					0,
					0,
					0,
					(quer and pt or pw) - 0.03,
					0.12,
					(quer and pw or pt) - 0.03,
					ton(raum.boden or BETON, 0.16),
					"Concrete",
					true
				)
				p.CFrame = C.new(x0 + (i - 0.5) * pw, 0.06, z0 + (j - 0.5) * pt) * C.Angles(0, viertel * pi / 2, 0)
				a.haut(p, "Bodenplatte")
			end
		end
		for i = 1, raum.flecken or 8 do
			local f = i * 2.399
			schmutz(
				raum.x + cos(f) * (raum.b / 2 - 7) * (0.4 + (i % 4) * 0.2),
				0.14 + i * 0.001,
				raum.z + sin(f) * (raum.t / 2 - 7) * (0.4 + (i % 3) * 0.3),
				zufall(8, 13),
				zufall(8, 13),
				"Top",
				rgb(15, 11, 8),
				0.08
			)
		end
		for _, i in { -1, 0, 1 } do
			w.traeger(
				"Deckenträger",
				raum.x + i * 15,
				h - 0.75,
				raum.z,
				raum.t - 1.2,
				1.1,
				"z",
				rgb(46, 50, 48),
				"Metal"
			)
		end
		for _, i in { -1, 1 } do
			w.traeger(
				"Querträger",
				raum.x,
				h - 0.45,
				raum.z + i * raum.t * 0.27,
				raum.b - 1.2,
				0.7,
				"x",
				rgb(62, 50, 42),
				"Metal"
			)
			local rx = raum.x + i * (raum.b / 2 - 2.6)
			pipe(rx, h - 1.7, raum.z, raum.t - 1, 0.9, "z", ROST)
			pipe(rx - i * 1, h - 1.5, raum.z, raum.t - 1, 0.4, "z", STAHL)
			for k = -1, 1 do
				w.flansch(rx, h - 1.7, raum.z + k * raum.t * 0.31, 1.4, "z")
			end
		end
		-- Sechs alte Leuchten an Ketten, manche hängen schief
		local tief = raum.lampen or h - 1.7
		for i = -1, 1 do
			for _, k in { -12, 12 } do
				local x, z = raum.x + i * 15, raum.z + k
				local schief = zufall(0, 1) > 0.65 and zufall(-0.3, 0.3) or 0
				local lage = C.new(x, tief, z) * C.Angles(0, 0, schief)
				local dach = part("Schirm", 0, 0, 0, 3.6, 0.22, 1.1, rgb(38, 48, 43), "CorrodedMetal", true)
				dach.CFrame = lage * C.new(0, 0.2, 0)
				local rohr = part("Röhre", 0, 0, 0, 3, 0.22, 0.24, rgb(150, 146, 128), "Metal", true)
				rohr.CFrame = lage * C.new(0, -0.08, 0)
				b.light(rohr, false)
				for _, s in { -1.5, 1.5 } do
					local o = lage * C.new(s, 0.3, 0)
					strecke("Seil", o.X, o.Y, o.Z, x + s, h - 0.1, z, 0.07, DUNKEL, nil, true)
				end
			end
		end
		for _, v in { { "W", raum.t }, { "O", raum.t }, { "N", raum.b }, { "S", raum.b } } do
			local mitte = (v[1] == "W" or v[1] == "O") and raum.z or raum.x
			for i = -1, 1 do
				a.wandfleck(
					raum,
					v[1],
					mitte + i * v[2] * 0.31 + zufall(-2, 2),
					zufall(2.5, 5),
					zufall(8, 12),
					zufall(7, 10),
					rgb(12, 9, 7),
					0
				)
				a.wandfleck(
					raum,
					v[1],
					mitte + i * v[2] * 0.36 + zufall(-3, 3),
					h - zufall(3.5, 5),
					zufall(3, 6),
					zufall(6, 8),
					i == 0 and rgb(64, 28, 14) or rgb(14, 10, 8),
					0.08,
					0.63
				)
			end
		end
	end

	function a.kabel(x1, y1, z1, x2, y2, z2, durchhang, dick, teile)
		local n = teile or 4
		local vx, vy, vz = x1, y1, z1
		for i = 1, n do
			local t = i / n
			local x, z = x1 + (x2 - x1) * t, z1 + (z2 - z1) * t
			local y = math.max(y1 + (y2 - y1) * t - durchhang * 4 * t * (1 - t), 0.2)
			strecke("Kabel", vx, vy, vz, x, y, z, dick or 0.2, DUNKEL, "SmoothPlastic", true)
			vx, vy, vz = x, y, z
		end
	end
	function a.handabdruck(lage, gross)
		local g = gross or 1
		local function druck(x, y, breit, hoch, dreh)
			local p = ei("Handabdruck", 0, 0, 0, breit * g, hoch * g, 0.05, rgb(34, 19, 11))
			p.CFrame = lage * C.new(x * g, y * g, 0) * C.Angles(0, 0, dreh or 0)
		end
		druck(0, 0, 0.68, 0.7)
		for k = -1, 2 do
			druck(-0.09 + k * 0.175, 0.5 - math.abs(k - 0.4) * 0.07, 0.19, 0.5, -(k - 0.5) * 0.13)
		end
		druck(-0.4, 0.08, 0.2, 0.46, 0.85)
	end

	-- Mensch aus Schokolade. Der Kopf ist ein eigenes Teil, damit er sich drehen kann.
	function a.figur(art, lage, fest)
		setze(art, lage, function(an)
			if fest ~= false then
				local kern = part("Kern", 0, 2.4, 0.1, 1.5, 4.6, 1.3, KAKAO)
				kern.Transparency = 1
				an(kern)
			end
			an(ei("Rumpf", 0, 3.1, 0.1, 1.35, 2.2, 0.95))
			for _, i in { -1, 1 } do
				an(ei("Bein", i * 0.32, 1.2, 0, 0.55, 2.6, 0.6))
				local arm = ei("Arm", 0, 0, 0, 0.42, 1.9, 0.42)
				arm.CFrame = C.new(i * 0.8, 3.3, 0.55) * C.Angles(art == "Statueangst" and -2.4 or -1.2, 0, i * 0.2)
				an(arm)
			end
			an(ei("Fuß", 0, 0.14, 0, 1.9, 0.26, 1.7))
		end)
		local m = MASS.Statuenkopf
		local kopf = part("Kopf", 0, 0, 0, m[1], m[2], m[3], KAKAO, "SmoothPlastic", fest == false)
		kopf.CFrame = lage * C.new(0, 5.2, art == "Statueangst" and 0.1 or 0.3)
		local form = b.neu("SpecialMesh", "Form", kopf)
		form.MeshType = E.MeshType.Sphere
		a.haut(kopf, "Statuenkopf")
		for _, v in { { -0.32, 0.12, 0.34 }, { 0.32, 0.12, 0.34 }, { 0, -0.45, 0.42 } } do
			local loch = ei("Höhle", 0, 0, 0, v[3], v[3] * 1.2, 0.2, rgb(12, 7, 4))
			loch.CFrame = kopf.CFrame * C.new(v[1], v[2], 0.82)
			loch.Parent = kopf
		end
		return kopf
	end
	function a.haende(x, z, dreh, y)
		setze("Haende", C.new(x, y or 0.12, z) * C.Angles(0, dreh, 0), function(an)
			an(ei("Pfütze", 0, 0.05, 0, 3.2, 0.2, 2.8))
			for _, v in { { -0.7, 2.6, -0.12 }, { 0.15, 3.3, 0.05 }, { 0.95, 1.9, 0.3 } } do
				local arm = ei("Arm", 0, 0, 0, 0.45, v[2], 0.45)
				arm.CFrame = C.new(v[1], v[2] / 2, 0) * C.Angles(0, 0, -v[3])
				an(arm)
			end
		end)
	end
	-- Gesicht, das aus der Wand drückt
	function a.gesicht(lage, gross)
		setze("Gesicht", lage, function(an)
			an(ei("Masse", 0, 0, 0.2, 5.8, 6.8, 0.8))
			an(ei("Gesicht", 0, 0.6, 0.6, 3.2, 4.2, 2))
			for _, v in { { -0.7, 1, 0.8 }, { 0.7, 1, 0.8 }, { 0, -0.5, 1 } } do
				an(ei("Höhle", v[1], v[2], 1.5, v[3], v[3] * 1.2, 0.5, rgb(12, 7, 4)))
			end
		end, gross)
	end
	function a.stuhl(lage, fest)
		setze("Stuhl", lage, function(an)
			local sitz = part("Sitz", 0, 2.1, 0, 2.2, 0.2, 2.1, HOLZ, "Wood", fest == false)
			an(sitz)
			an(part("Lehne", 0, 3.6, -1, 2.1, 1.8, 0.14, HOLZ, "Wood", true))
			for _, i in { -0.9, 0.9 } do
				an(part("Bein", i, 1, 0.9, 0.2, 2, 0.2, HOLZ, "Wood", true))
				an(part("Bein", i, 2.2, -0.95, 0.2, 4.4, 0.2, HOLZ, "Wood", true))
			end
		end)
	end
	-- Sack an einem Seil, oben ist das Ende des Seils
	function a.haengesack(x, oben, z, seil, dreh)
		strecke("Seil", x, oben, z, x, oben - seil, z, 0.13, rgb(74, 58, 40), "Fabric", true)
		setze("Haengesack", C.new(x, oben - seil, z) * C.Angles(0, dreh or 0, 0.04), function(an)
			an(ei("Sack", 0, -4.1, 0, 2.1, 4, 1.9, rgb(92, 72, 48), "Fabric"))
			an(ei("Sack", 0, -1.6, 0, 0.9, 3.2, 0.9, rgb(92, 72, 48), "Fabric"))
		end)
	end
	function a.greifer(x, oben, z, dreh)
		setze("Greifer", C.new(x, oben, z) * C.Angles(0, dreh or 0, 0), function(an)
			an(pipe(0, -0.6, 0, 1.2, 1.2, "y", STAHL))
			for i = 0, 2 do
				local f = part("Finger", 0, 0, 0, 0.3, 3, 0.3, ROST, "CorrodedMetal", true)
				f.CFrame = C.Angles(0, i * 2.094, 0) * C.new(1, -2.6, 0) * C.Angles(0, 0, -0.25)
				an(f)
			end
		end)
	end
	function a.gussform(lage)
		setze("Kinderform", lage, function(an)
			an(part("Form", 0, -4, -0.1, 3.6, 6.6, 0.8, rgb(112, 106, 94), "CorrodedMetal"))
			an(ei("Mulde", 0, -2.2, 0.28, 1.3, 1.5, 0.2, DUNKEL))
			an(ei("Mulde", 0, -4.4, 0.28, 1.7, 3.4, 0.2, DUNKEL))
		end)
	end
	function a.kiste(lage, breit, hoch, tief, fest)
		local p = part("Kiste", 0, 0, 0, breit, hoch, tief, ton(HOLZ, 0.25), "WoodPlanks", not fest)
		p.CFrame = lage
		return a.haut(p, "Kiste")
	end
	function a.sack(lage, fest)
		local p = ei("Kakaosack", 0, 0, 0, 3.5, 1.5, 2.1, ton(rgb(104, 82, 56), 0.18), "Fabric")
		p.CFrame = lage
		p.CanCollide = fest == true
		return a.haut(p, "Sack")
	end
	function a.fliesen(raum, seite, q, y, breit, hoch)
		local p = part("Fliesen", 0, 0, 0, breit or 10, hoch or 10, 0.19, rgb(118, 116, 100), "Marble", true)
		p.CFrame = a.wand(raum, seite, q, y or 5, 0.7)
		return a.haut(p, "Fliesenwand")
	end
	function a.zapfen(x, oben, z, breit, lang, dreh)
		local p = part("Eiszapfen", 0, 0, 0, breit, lang, 0.7, rgb(150, 178, 192), "Ice", true)
		p.CFrame = C.new(x, oben - lang / 2, z) * C.Angles(0, dreh or 0, 0)
		p.Transparency = 0.25
		return a.haut(p, "Eiszapfen")
	end
	function a.schrift(lage, breit, hoch, text, farbe, durch)
		local p = part("Schrift", 0, 0, 0, breit, hoch, 0.05, DUNKEL, nil, true)
		p.CFrame = lage
		p.Transparency = 1
		b.sign(p, text)
		p.Aufschrift.Text.TextColor3 = farbe or rgb(52, 27, 14)
		p.Aufschrift.Text.TextTransparency = durch or 0
		return p
	end
	-- Senkrechtes Rohr, aus dem Schokolade läuft
	function a.leck(x, z, decke)
		pipe(x, (decke + 6.6) / 2, z, decke - 6.6, 1.5, "y", ROST).CanCollide = true
		w.flansch(x, 7.2, z, 2.4, "y")
		w.flansch(x, 11, z, 2.4, "y")
		w.guss(x, 6.7, z, 1.15)
		w.pfuetze(x, z, 7.5, 6.4)
	end
	return a
end
