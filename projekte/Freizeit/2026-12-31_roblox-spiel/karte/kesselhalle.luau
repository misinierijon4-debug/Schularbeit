-- Kesselhalle: Musterraum für den realistischen Stil. Wird von bauen.luau aufgerufen.
-- Gruppen mit dem Attribut „Bauteil“ zeigen einfache Ersatzteile. Sind die 3D-Teile aus
-- modelle_fabrik/Fabrikteile.glb importiert, tauscht src/server/Ausstattung.luau sie beim Start aus.
local r = require("@lune/roblox")
local C, E, V = r.CFrame, r.Enum, r.Vector3.new
local rgb = r.Color3.fromRGB
local pi, sin, cos = math.pi, math.sin, math.cos

local ROST, STAHL, DUNKEL = rgb(104, 68, 50), rgb(58, 62, 60), rgb(24, 23, 22)
local BETON, KAKAO, MESSING = rgb(92, 87, 78), rgb(54, 33, 19), rgb(176, 142, 82)
local RAUCH = "rbxasset://textures/particles/explosion01_smoke_main.dds"
local MITTE_X, MITTE_Z = 0, -105

return function(b)
	local part, pipe, neu = b.part, b.pipe, b.neu
	-- Eigener Zufall, damit jeder Bau dieselbe Karte ergibt
	local samen = 1313
	local function zufall(von, bis)
		samen = (samen * 1103515245 + 12345) % 2147483648
		return von + (bis - von) * samen / 2147483648
	end
	local function ton(farbe, streuung)
		local k = 1 + zufall(-streuung, streuung)
		return r.Color3.new(math.min(farbe.R * k, 1), math.min(farbe.G * k, 1), math.min(farbe.B * k, 1))
	end
	-- Eiförmiger Körper für alles Weiche: Schokolade, Säcke, Nieten
	local function ei(name, x, y, z, w, h, d, farbe, mat)
		local p = part(name, x, y, z, w, h, d, farbe or KAKAO, mat or "SmoothPlastic", true)
		local form = neu("SpecialMesh", "Form", p)
		form.MeshType = E.MeshType.Sphere
		p.CastShadow = h > 0.4
		return p
	end
	-- Weicher Schmutzfleck aus einer Textur, die Roblox schon mitbringt
	local function schmutz(x, y, z, w, h, seite, farbe, durch)
		if seite ~= "Top" then
			y = math.max(y, h / 2 + 0.02)
		end
		local senkrecht = seite == "Left" or seite == "Right"
		local liegt = seite == "Top"
		local p = part(
			"Schmutz",
			x,
			y,
			z,
			senkrecht and 0.05 or w,
			liegt and 0.05 or h,
			(senkrecht and w) or (liegt and h) or 0.05,
			farbe,
			nil,
			true
		)
		p.Transparency = 1
		p.CastShadow = false
		for _ = 1, 3 do -- die Textur ist blass, drei Lagen decken gut
			local bild = neu("Decal", "Fleck", p)
			bild.Texture = RAUCH
			bild.Face = E.NormalId[seite]
			bild.Color3 = farbe
			bild.Transparency = durch or 0
		end
		return p
	end
	-- Ersatzteile und ein unsichtbarer Platz für das spätere 3D-Teil
	local function bauteil(name, lage, w, h, d, bauen, versatz)
		local alt = b.raum()
		local gruppe = neu("Model", name, alt)
		gruppe:SetAttribute("Bauteil", name)
		b.raum(gruppe)
		local platz = part("Platz", 0, 0, 0, w, h, d, STAHL, nil, true)
		platz.CFrame = versatz and lage * versatz or lage
		platz.Transparency = 1
		platz.CastShadow = false
		bauen(function(p)
			p.CFrame = lage * p.CFrame
			return p
		end)
		b.raum(alt)
	end
	local function strecke(name, x1, y1, z1, x2, y2, z2, dick, farbe, mat, rund, decor)
		local von, bis = V(x1, y1, z1), V(x2, y2, z2)
		local lang = (bis - von).Magnitude
		local lage =
			C.lookAt((von + bis) / 2, bis, math.abs(x2 - x1) + math.abs(z2 - z1) < 0.001 and V(1, 0, 0) or V(0, 1, 0))
		local p = part(name, 0, 0, 0, rund and lang or dick, dick, rund and dick or lang, farbe, mat, decor ~= false)
		if rund then
			p.Shape = E.PartType.Cylinder
			lage *= C.Angles(0, pi / 2, 0)
		end
		p.CFrame = lage
		return p
	end
	local function traeger(name, x, y, z, lang, hoch, achse, farbe)
		-- Doppel-T aus Steg und zwei Flanschen
		for _, t in { { 0, hoch, 0.16 }, { hoch / 2, 0.14, hoch * 0.7 }, { -hoch / 2, 0.14, hoch * 0.7 } } do
			if achse == "x" then
				part(name, x, y + t[1], z, lang - 0.08, t[2], t[3], farbe, "CorrodedMetal", true)
			elseif achse == "z" then
				part(name, x, y + t[1], z, t[3], t[2], lang, farbe, "CorrodedMetal", true)
			else
				part(name, x, y, z + t[1], t[3], lang, t[2], farbe, "CorrodedMetal", true)
			end
		end
	end
	local function flansch(x, y, z, durchmesser, achse)
		local lage = C.new(x, y, z)
			* C.Angles(achse == "z" and pi / 2 or 0, 0, achse == "x" and pi / 2 or 0)
			* C.Angles(0, zufall(0, 1), 0)
		bauteil("Flansch", lage, durchmesser, durchmesser * 0.2, durchmesser, function(an)
			for _, i in { -1, 1 } do
				an(pipe(0, i * durchmesser * 0.052, 0, durchmesser * 0.09, durchmesser, "y", i == 1 and STAHL or ROST))
			end
			for i = 1, durchmesser > 2 and 6 or 0 do
				local w = i * pi / 3
				local a = durchmesser * 0.42
				an(
					part(
						"Bolzen",
						a * cos(w),
						0,
						a * sin(w),
						durchmesser * 0.07,
						durchmesser * 0.27,
						durchmesser * 0.07,
						DUNKEL,
						nil,
						true
					)
				)
			end
		end)
	end
	-- Handrad, Achse zeigt nach +Z der Lage
	local function ventil(lage, breite)
		bauteil("Ventilrad", lage, breite, breite, breite * 0.42, function(an)
			local a = breite * 0.44
			for i = 0, 7 do
				local w = i * pi / 4
				local p = part(
					"Radkranz",
					0,
					0,
					0,
					breite * 0.38,
					breite * 0.1,
					breite * 0.1,
					rgb(112, 34, 24),
					"CorrodedMetal",
					true
				)
				p.CFrame = C.Angles(0, 0, w) * C.new(0, a, breite * 0.12)
				an(p)
			end
			for i = 0, 2 do
				local p = part(
					"Speiche",
					0,
					0,
					0,
					breite * 0.85,
					breite * 0.07,
					breite * 0.05,
					rgb(94, 32, 24),
					"CorrodedMetal",
					true
				)
				p.CFrame = C.new(0, 0, breite * 0.12) * C.Angles(0, 0, i * pi / 3)
				an(p)
			end
			an(pipe(0, 0, 0, breite * 0.42, breite * 0.18, "z", STAHL))
		end)
	end
	local function kette(x, oben, z, laengen)
		for k = 1, laengen do
			bauteil("Kette", C.new(x, oben - 8 * k + 4, z), 0.56, 8, 0.56, function(an)
				for i = 0, 7 do
					local quer = i % 2 == 0
					an(
						part(
							"Glied",
							0,
							3.5 - i,
							0,
							quer and 0.5 or 0.14,
							1.2,
							quer and 0.14 or 0.5,
							DUNKEL,
							"CorrodedMetal",
							true
						)
					)
				end
			end)
		end
	end
	local function pfuetze(x, z, w, d, drehung)
		bauteil("Pfuetze", C.new(x, 0.11, z) * C.Angles(0, drehung or zufall(0, 6), 0), w, 0.14, d, function(an)
			an(ei("Pfütze", 0, 0, 0, w * 0.78, 0.13, d * 0.7))
			for i = 1, 6 do
				local a = i * pi / 3 + zufall(-0.4, 0.4)
				local s = zufall(0.22, 0.46)
				an(ei("Pfütze", cos(a) * w * 0.33, -0.01, sin(a) * d * 0.3, w * s, 0.11, d * s * zufall(0.7, 1.2)))
			end
		end)
		for _ = 1, 4 do
			local a, s = zufall(0, 2 * pi), zufall(0.12, 0.5)
			ei("Spritzer", x + cos(a) * w * 0.58, 0.09, z + sin(a) * d * 0.6, s, 0.07, s * 0.8)
		end
	end
	-- Schokolade, die frei aus einem Rohr fällt
	local function guss(x, oben, z, breite)
		local hoch = oben - 0.1
		bauteil("Guss", C.new(x, hoch / 2 + 0.1, z), breite * 2.6, hoch, breite * 2.6, function(an)
			an(pipe(0, hoch * 0.1, 0, hoch * 0.8, breite * 0.52, "y", KAKAO)).Material = E.Material.SmoothPlastic
			for i = 1, 5 do
				local a, l = i * 1.26, hoch * zufall(0.12, 0.6)
				local s = breite * zufall(0.14, 0.26)
				local fx, fz = cos(a) * breite * 0.34, sin(a) * breite * 0.34
				an(pipe(fx, hoch / 2 - l / 2, fz, l, s, "y", KAKAO)).Material = E.Material.SmoothPlastic
				an(ei("Tropfen", fx, hoch / 2 - l, fz, s * 1.5, s * 2.6, s * 1.5))
			end
			an(ei("Guss", 0, hoch / 2 - 0.1, 0, breite * 1.15, breite * 0.9, breite * 1.15))
			an(ei("Guss", 0, -hoch / 2 + 0.3, 0, breite * 2.5, 0.75, breite * 2.4))
			an(ei("Guss", 0, -hoch / 2 + 0.6, 0, breite * 1.2, 1.3, breite * 1.2))
		end)
	end
	-- Einzelner Tropfen an einer Kante
	local function tropfen(x, y, z, lang, dick)
		pipe(x, y - lang / 2, z, lang, dick, "y", KAKAO).Material = E.Material.SmoothPlastic
		ei("Tropfen", x, y - lang, z, dick * 1.45, dick * 2.3, dick * 1.45)
	end
	local function fass(x, z, liegt)
		local lage = liegt and C.new(x, 1.45, z) * C.Angles(0, liegt, pi / 2)
			or C.new(x, 2.1, z) * C.Angles(0, zufall(0, 6), 0)
		bauteil("Fass", lage, 2.9, 4.1, 2.9, function(an)
			local farbe = ton(zufall(0, 1) > 0.5 and rgb(52, 74, 66) or ROST, 0.2)
			local rumpf = pipe(0, 0, 0, 4, 2.7, "y", farbe)
			rumpf.CanCollide = true
			an(rumpf)
			for _, y in { -1.95, 0, 1.95 } do
				an(pipe(0, y, 0, 0.14, 2.86, "y", STAHL))
			end
			an(pipe(0.7, 2.02, 0, 0.12, 0.4, "y", DUNKEL))
		end)
	end
	local function schutt(x, z, breite)
		bauteil("Schutt", C.new(x, 0.55, z) * C.Angles(0, zufall(0, 6), 0), breite, 1.1, breite * 0.8, function(an)
			for i = 1, 9 do
				local a, l = i * 2.4, breite * 0.42 * math.sqrt(i / 9)
				local p = part("Ziegel", 0, 0, 0, 0.95, 0.32, 0.46, ton(rgb(104, 60, 46), 0.25), "Brick", true)
				local k = i < 5 and 0.3 or 0.08
				p.CFrame = C.new(cos(a) * l, i < 5 and 0.02 or -0.3, sin(a) * l * 0.8)
					* C.Angles(zufall(-k, k), zufall(0, 6), zufall(-k, k))
				an(p)
			end
		end)
	end
	local function lampe(p, art, hell, weite, farbe, winkel, schatten)
		local l = neu(art, winkel and "Strahler" or "Licht", p)
		l.Brightness = hell
		l.Range = weite
		l.Color = farbe
		l.Enabled = false
		l.Shadows = schatten == true
		if winkel then
			l.Angle = winkel
			l.Face = E.NormalId.Bottom
		end
		l:AddTag("Lampe")
	end

	-- Boden: gesprungene Platten, jede etwas anders
	for i = 0, 5 do
		for j = 0, 6 do
			local x, z = -25 + i * 10, -135 + j * 10
			if math.abs(x) == 5 and z == -105 then
				continue
			end
			bauteil(
				"Bodenplatte",
				C.new(x, 0.06, z) * C.Angles(0, math.floor(zufall(0, 4)) * pi / 2, 0),
				10,
				0.12,
				10,
				function(an)
					an(part("Platte", 0, -0.03, 0, 9.9, 0.06, 9.9, ton(BETON, 0.16), "Concrete", true))
					local a, px, pz = zufall(0, 6), zufall(-3, 3), zufall(-3, 3)
					for _ = 1, (i + j) % 3 == 0 and 0 or 4 do
						local l = zufall(0.9, 2.4)
						local nx, nz = px + cos(a) * l, pz + sin(a) * l
						if math.abs(nx) > 4.8 or math.abs(nz) > 4.8 then
							break
						end
						an(strecke("Riss", px, 0.003, pz, nx, 0.003, nz, 0.07, DUNKEL, "Concrete")).Size =
							V(zufall(0.05, 0.13), 0.02, l + 0.05)
						px, pz = nx, nz
						a += zufall(-0.9, 0.9)
					end
				end
			)
		end
	end
	for i = 1, 16 do
		local a = i * 2.399
		local l = 14 + (i % 5) * 4
		schmutz(
			math.clamp(cos(a) * l, -25, 25),
			0.14 + i * 0.001,
			MITTE_Z + sin(a) * l * 1.25,
			zufall(8, 14),
			zufall(8, 14),
			"Top",
			rgb(16, 11, 8),
			0.1
		)
	end
	-- Abflussrinne vor dem Kessel
	part("Rinne", 0, 0.13, -88.5, 28, 0.02, 1.3, DUNKEL, nil, true)
	for i = 0, 23 do
		part("Rost", -13.8 + i * 1.2, 0.16, -88.5, 0.4, 0.08, 1.3, STAHL, "CorrodedMetal", true)
	end
	for _, z in { -89.2, -87.8 } do
		part("Rost", 0, 0.16, z, 28, 0.09, 0.16, STAHL, "CorrodedMetal", true)
	end

	-- Kessel Nr. 13: genietete Platten auf einem Betonring
	local kern = pipe(MITTE_X, 5.6, MITTE_Z, 11.2, 23, "y", ROST)
	kern.CanCollide = true
	kern.CanQuery = true
	local sockel = pipe(MITTE_X, 0.3, MITTE_Z, 0.6, 25.4, "y", BETON)
	sockel.Material = E.Material.Concrete
	sockel.CanCollide = true
	local function amKessel(w, y, abstand)
		return C.new(MITTE_X + sin(w) * abstand, y, MITTE_Z + cos(w) * abstand) * C.Angles(0, w, 0)
	end
	for i = 0, 15 do
		local w = i * pi / 8
		bauteil("Kesselplatte", amKessel(w, 5.75, 11.62), 4.72, 10.9, 0.66, function(an)
			for k, y in { -2.7, 2.75 } do
				an(
					part(
						"Platte",
						0,
						y,
						0,
						4.68,
						k == 1 and 5.4 or 5.4,
						0.3 + k * 0.04,
						ton(ROST, 0.22),
						"CorrodedMetal",
						true
					)
				)
			end
			an(part("Stoß", -2.32, 0, 0.12, 0.62, 10.9, 0.3, ton(STAHL, 0.15), "CorrodedMetal", true))
			for k = 0, 6 do
				an(ei("Niete", -2.32, -4.5 + k * 1.5, 0.3, 0.3, 0.3, 0.22, rgb(96, 70, 56), "CorrodedMetal"))
			end
		end)
	end
	for _, y in { 0.85, 5.75, 10.75 } do
		pipe(MITTE_X, y, MITTE_Z, 0.62, 24.5, "y", STAHL)
		for i = 1, y < 10 and 24 or 0 do
			local w = (i + 0.5) * pi / 12
			local n = ei("Niete", 0, 0, 0, 0.32, 0.32, 0.24, rgb(110, 84, 66), "CorrodedMetal")
			n.CFrame = amKessel(w, y, 12.26)
		end
	end
	local kakao = pipe(MITTE_X, 11.24, MITTE_Z, 0.14, 22.8, "y", KAKAO)
	kakao.Material = E.Material.SmoothPlastic
	kakao:AddTag("Schokolade")
	for _ = 1, 12 do
		local a, l, s = zufall(0, 6.3), zufall(2, 9.5), zufall(0.4, 1.5)
		ei("Blase", MITTE_X + cos(a) * l, 11.3, MITTE_Z + sin(a) * l, s, s * 0.6, s)
	end
	local dampf = neu("Smoke", "Dampf", kakao)
	dampf.Color = rgb(120, 96, 78)
	dampf.Opacity = 0.07
	dampf.RiseVelocity = 2
	dampf.Size = 9
	-- Übergelaufene Schokolade am Rand
	for i = 0, 7 do
		local w = i * pi / 4
		bauteil("Kesselguss", amKessel(w, 7.6, 11.2), 10.4, i == 0 and 2.8 or 5.96, 2.56, function(an)
			for k = 0, 4 do
				local q = (k - 2) * pi / 20
				local kurz = i == 0
				local l = kurz and zufall(0.7, 1.7) or zufall(1, 1.8) + zufall(0, 1) ^ 2 * 5.4
				local s = zufall(0.4, 1.05)
				local function setze(p, y, abstand)
					p.CFrame = C.new(sin(q) * abstand, y, cos(q) * abstand - 11.2) * C.Angles(0, q, 0)
					return an(p)
				end
				local wulst = ei("Wulst", 0, 0, 0, 2.3, zufall(0.7, 1.1), 1.5)
				setze(wulst, 3.75, 12)
				local lauf = pipe(0, 0, 0, l, s, "y", KAKAO)
				lauf.Material = E.Material.SmoothPlastic
				lauf.CFrame = C.new(sin(q) * 12.22, 3.7 - l / 2, cos(q) * 12.22 - 11.2) * C.Angles(0, 0, pi / 2)
				an(lauf)
				setze(ei("Tropfen", 0, 0, 0, s * 1.4, s * 2.4, s * 1.35), 3.7 - l, 12.24)
				setze(ei("Zunge", 0, 0, 0, s * 2.4, l * 0.8, 0.5), 3.5 - l * 0.25, 12.1)
			end
		end, C.new(0, i == 0 and 2.73 or 1.15, 0.17))
	end
	-- Feuerloch mit Glut
	local function feuerloch(richtung)
		local z = MITTE_Z + richtung * 12.35
		part("Ofenrahmen", 0, 2.75, z, 6.2, 3.9, 0.6, STAHL, "CorrodedMetal", true)
		local glut = part("Glut", 0, 2.6, z + richtung * 0.27, 4.5, 2.3, 0.14, rgb(236, 66, 10), "Metal", true)
		lampe(glut, "PointLight", 2.1, 21, rgb(255, 104, 34), nil, richtung == 1)
		for i = 0, 8 do
			part("Gitter", -2.2 + i * 0.55, 2.6, z + richtung * 0.42, 0.26, 2.5, 0.2, DUNKEL, "CorrodedMetal", true)
		end
		for _, y in { 1.2, 2.2, 3.3, 4 } do
			part("Riegel", 0, y, z + richtung * 0.48, 5.2, 0.2, 0.18, STAHL, "CorrodedMetal", true)
		end
		for i = 1, 14 do
			local s = zufall(0.2, 0.6)
			ei(
				"Asche",
				zufall(-2.8, 2.8),
				0.72,
				z + richtung * zufall(0.1, 0.6),
				s,
				s * 0.6,
				s,
				i % 4 == 0 and rgb(70, 24, 12) or DUNKEL,
				"Slate"
			)
		end
	end
	feuerloch(1)
	feuerloch(-1)
	-- Verwitterte Aufschrift direkt auf dem Blech
	local zahl = part("Nummer", 0, 8.15, MITTE_Z + 12.26, 4.2, 3.7, 0.05, ROST, nil, true)
	zahl.Transparency = 1
	b.sign(zahl, "13")
	zahl.Aufschrift.Text.TextTransparency = 0.35
	zahl.Aufschrift.Text.TextColor3 = rgb(160, 142, 108)
	schmutz(0.9, 7.6, MITTE_Z + 12.34, 3.2, 3.6, "Back", rgb(60, 28, 16), 0.15)
	local tafel = part("Typenschild", 0, 5.75, MITTE_Z + 12.42, 5.2, 0.86, 0.12, MESSING, "Metal", true)
	b.sign(tafel, "KESSEL Nº 13  ·  NICHT ÖFFNEN")
	tafel.Aufschrift.Text.TextColor3 = rgb(35, 24, 16)
	-- Druckanzeigen
	for _, i in { -1, 1 } do
		local lage = amKessel(i * pi / 8, 7.7, 12.2)
		local function an(p, tief)
			p.CFrame = lage * C.new(0, 0, tief) * p.CFrame
		end
		an(pipe(0, 0, 0, 0.5, 2.3, "z", DUNKEL), 0.1)
		an(pipe(0, 0, 0, 0.12, 2.5, "z", MESSING), 0.3)
		local blatt = pipe(0, 0, 0, 0.1, 2.1, "z", rgb(122, 108, 80))
		blatt.Material = E.Material.SmoothPlastic
		an(blatt, 0.34)
		for k = 0, 8 do
			local strich = part("Skala", 0, 0, 0, 0.05, 0.2, 0.03, k > 6 and rgb(140, 20, 12) or DUNKEL, nil, true)
			strich.CFrame = C.Angles(0, 0, 2.1 - k * 0.525) * C.new(0, 0.82, 0)
			an(strich, 0.4)
		end
		local zeiger = part("Zeiger", 0, 0, 0, 0.08, 0.85, 0.04, rgb(110, 16, 10), nil, true)
		zeiger.CFrame = C.Angles(0, 0, i == 1 and -1.75 or 0.6) * C.new(0, 0.32, 0)
		an(zeiger, 0.43)
		schmutz(lage.Position.X, 7.4, lage.Position.Z + 0.75, 2, 2.2, "Back", rgb(40, 22, 12), 0.35)
	end
	-- Kleine Hände haben sich am Kessel abgestützt
	for _, h in { { -0.62, 3.9, 0.3 }, { -0.7, 3.4, -0.2 }, { 0.68, 4.1, -0.35 } } do
		local lage = amKessel(h[1], h[2], 12.02) * C.Angles(0, 0, h[3])
		local function druck(x, y, w, hoch, dreh)
			local p = ei("Handabdruck", 0, 0, 0, w, hoch, 0.05, rgb(34, 19, 11))
			p.CFrame = lage * C.new(x, y, 0) * C.Angles(0, 0, dreh or 0)
		end
		druck(0, 0, 0.68, 0.7)
		druck(-0.12, -0.16, 0.44, 0.5)
		for k = -1, 2 do
			druck(-0.09 + k * 0.175, 0.5 - math.abs(k - 0.4) * 0.07, 0.19, 0.5, -(k - 0.5) * 0.13)
		end
		druck(-0.4, 0.08, 0.2, 0.46, 0.85)
		druck(0.05, -0.55, 0.12, 0.7)
	end
	-- Kinderschuhe aus Schokolade führen vom Kessel zur Tür
	for i = 0, 15 do
		local z = -90.6 + i * 1.15
		local x = -5.4 + i * 0.31 + (i % 2 == 0 and 0.34 or -0.34)
		local dreh = C.Angles(0, -0.25 + zufall(-0.12, 0.12), 0)
		for _, t in { { 0, 0.16, 0.38, 0.74 }, { 0, -0.36, 0.3, 0.38 } } do
			local p = ei("Fußspur", 0, 0, 0, t[3], 0.05, t[4], rgb(40, 18, 10))
			p.CFrame = C.new(x, 0.135, z) * dreh * C.new(t[1], 0, t[2])
			p.Transparency = i * 0.045
		end
	end

	-- Zulaufrohre in den Kessel
	for _, i in { -1, 1 } do
		pipe(i * 7, 26.2, -102, 27.6, 1.9, "y", ROST)
		for _, y in { 13, 19, 25, 31.5, 38 } do
			flansch(i * 7, y, -102, 2.8, "y")
		end
		pipe(i * 7, 11.9, -102, 1.2, 1.35, "y", KAKAO).Material = E.Material.SmoothPlastic
		for k = 0, 4 do
			ei(
				"Strudel",
				i * 7,
				11.32 - k * 0.012,
				-102,
				1.9 + k * 0.95,
				0.42 - k * 0.05,
				1.9 + k * 0.95,
				rgb(68 - k * 3, 42 - k * 2, 24)
			)
		end
		strecke("Rohr", i * 7, 22, -102, i * 28.4, 22, -102, 1.1, ROST, "CorrodedMetal", true)
		flansch(i * 16, 22, -102, 1.7, "x")
		flansch(i * 9, 22, -102, 1.7, "x")
		ventil(C.new(i * 12.5, 22, -101.1), 2)
	end

	-- Rohre, Kabel und Ventile an den Längswänden
	for _, i in { -1, 1 } do
		local w = i * 28.4
		for _, v in { { 13.2, 1, ROST }, { 14.7, 0.6, STAHL }, { 15.7, 0.4, rgb(96, 60, 44) }, { 22, 1.1, ROST } } do
			pipe(i * (29.2 - v[2] / 2), v[1], MITTE_Z, 68, v[2], "z", v[3])
		end
		for z = -135, -75, 12 do
			flansch(i * 28.7, 13.2, z, 1.6, "z")
			part("Schelle", i * 29.1, 14.6, z + 3, 0.7, 3.4, 0.3, DUNKEL, "CorrodedMetal", true)
			part("Schelle", i * 28.9, 21.3, z + 3, 1.2, 0.2, 0.4, DUNKEL, "CorrodedMetal", true)
		end
		for k, z in { -74.5, -115.5, -122, -134 } do
			local unten = k == 1 and 5.5 or 0.1
			local rohr = pipe(w, (13.2 + unten) / 2, z, 13.2 - unten, 0.8, "y", ton(ROST, 0.2))
			rohr.CanCollide = k ~= 1
			ei("Bogen", w, 13.2, z, 1.25, 1.25, 1.25, STAHL, "CorrodedMetal")
			flansch(w, 10.6, z, 1.4, "y")
			if k ~= 1 then
				flansch(w, 0.45, z, 1.6, "y")
				pipe(w, 5, z, 1.7, 1.25, "y", STAHL)
				ventil(C.new(w - i * 0.95, 5, z) * C.Angles(0, -i * pi / 2, 0), 1.7)
			end
		end
	end
	-- Zwei gebrochene Rohre, aus denen Schokolade läuft
	for _, v in { { -1, -74.5, 8.9 }, { 1, -128, 11 } } do
		local i, z, y = v[1], v[2], v[3]
		local x = i * 24.6
		strecke("Rohr", i * 29.4, y, z, x + i * 0.7, y, z, 1.6, ROST, "CorrodedMetal", true)
		flansch(i * 27.4, y, z, 2.4, "x")
		ei("Bogen", x + i * 0.3, y, z, 1.9, 1.8, 1.75, STAHL, "CorrodedMetal")
		pipe(x, y - 0.75, z, 0.9, 1.75, "y", ROST)
		guss(x, y - 1, z, 1.25)
		pfuetze(x - i * 0.6, z + (i == 1 and 0.4 or -0.6), 9, 7.4)
	end
	for _, v in
		{
			{ -9, -92, 9, 5 },
			{ 8, -90.8, 7, 5 },
			{ 12.5, -98, 5, 7 },
			{ -13, -110, 5, 8 },
			{ 4, -119, 9, 5 },
			{ -17, -131, 7, 6 },
			{ 13, -77, 5, 4 },
		}
	do
		pfuetze(v[1], v[2], v[3], v[4])
	end

	-- Treppen: Stufen und Maße bleiben, dazu Wangen, Knieleiste und Stützen
	for _, i in { -1, 1 } do
		local x = i * 19
		for j = 1, 28 do
			local stufe = part("Stufe", x, j * 0.5 - 0.25, -78.5 - j, 8, 0.5, 1, ton(STAHL, 0.18), "DiamondPlate")
			stufe:SetAttribute("Stufe", j)
			part("Kante", x, j * 0.5 - 0.08, -78.05 - j, 7.9, 0.14, 0.09, rgb(118, 92, 44), "CorrodedMetal", true)
		end
		for _, k in { -1, 1 } do
			local s = x + k * 4.05
			strecke("Wange", s, 0.62, -79, s, 14.12, -106, 0.3, ROST, "CorrodedMetal").Size =
				V(0.3, 1.1, math.sqrt(13.5 ^ 2 + 27 ^ 2))
			for j = 0, 28, 4 do
				pipe(s, j * 0.5 + 1.6, -79 - j, 3.2, 0.2, "y", ROST)
			end
			for _, h in { 1.7, 3.1 } do
				strecke("Handlauf", s, h, -79, s, 14 + h, -107, h > 2 and 0.26 or 0.16, ROST, "CorrodedMetal", true)
			end
			-- Unsichtbare Sperre, damit niemand durchs Geländer fällt
			local sperre = strecke("Handlauf", s, 1.75, -79, s, 15.75, -107, 0.2, STAHL, "Metal", false, false)
			sperre.Size = V(0.2, 2.6, sperre.Size.Z)
			sperre.Transparency = 1
			for _, z in { -93, -104 } do
				local hoch = (-78.5 - z) * 0.5 - 0.6
				pipe(s, hoch / 2, z, hoch, 0.4, "y", STAHL).CanCollide = true
				part("Fußplatte", s, 0.2, z, 1.1, 0.16, 1.1, STAHL, "CorrodedMetal", true)
			end
		end
		strecke("Strebe", x - 4, 0.4, -104, x + 4, 11.5, -104, 0.22, ROST, "CorrodedMetal", true, false)
		strecke("Strebe", x + 4, 0.4, -104, x - 4, 11.5, -104, 0.22, ROST, "CorrodedMetal", true, false)
		schmutz(x, 0.15, -92, 11, 26, "Top", rgb(10, 8, 7), 0)
		local tafelchen = part("Aufstieg", x, 10.2, -84, 6, 1.1, 0.16, rgb(44, 66, 56), "CorrodedMetal", true)
		b.sign(tafelchen, "↑  KESSEL 13")
		for _, a in { -2.6, 2.6 } do
			strecke("Seil", x + a, 10.6, -84, x + a, 31, -84, 0.08, DUNKEL, nil, true)
		end
	end

	-- Steg über dem Kessel
	part("Steg", 0, 13.65, -111, 46, 0.7, 8, STAHL, "DiamondPlate")
	for _, z in { -114.7, -107.3 } do
		traeger("Stegträger", 0, 12.9, z, 46, 1, "x", ROST)
		local w = z < -110 and 46 or 30
		for x = -w / 2, w / 2, w / 10 do
			pipe(x, 15.6, z, 3.2, 0.2, "y", ROST)
		end
		for _, y in { 15.6, 17.1 } do
			strecke("Geländer", -w / 2, y, z, w / 2, y, z, y > 16 and 0.28 or 0.17, ROST, "CorrodedMetal", true)
		end
		part("Fußleiste", 0, 14.25, z, w, 0.5, 0.08, rgb(112, 88, 42), "CorrodedMetal", true)
		local sperre = part("Geländer", 0, 15.6, z, w, 3.2, 0.2, STAHL)
		sperre.Transparency = 1
	end
	for x = -20, 20, 5 do
		part("Querträger", x, 13.1, -111, 0.25, 0.5, 7.2, STAHL, "CorrodedMetal", true)
	end
	for _, x in { -23, 23 } do
		for _, y in { 15.6, 17.1 } do
			strecke("Geländer", x, y, -115, x, y, -107, 0.24, ROST, "CorrodedMetal", true)
		end
		local sperre = part("Geländer", x, 15.6, -111, 0.2, 3.2, 8, STAHL)
		sperre.Transparency = 1
		part("Säule", x, 6.6, -114, 0.9, 13.2, 0.9, STAHL, "CorrodedMetal")
		part("Fußplatte", x, 0.25, -114, 2, 0.24, 2, STAHL, "CorrodedMetal", true)
		strecke("Strebe", x, 9, -114, x - math.sign(x) * 4, 12.6, -114, 0.35, ROST, "CorrodedMetal")
	end
	for i = 1, 11 do
		local x = -10.5 + i * 1.8 + zufall(-0.5, 0.5)
		tropfen(x, 13.4, i % 2 == 0 and -107 or -114.95, zufall(0.5, 2.6), zufall(0.14, 0.34))
	end
	-- Einfülltrichter
	local trichter = part("Einfüllung", 0, 15.45, -108.1, 5, 2.9, 2, rgb(58, 78, 70), "CorrodedMetal")
	trichter:AddTag("Kessel")
	part("Trichterrand", 0, 16.95, -108.1, 5.5, 0.3, 2.5, STAHL, "CorrodedMetal", true)
	part("Trichterschacht", 0, 17.02, -108.1, 4.4, 0.22, 1.4, DUNKEL, nil, true)
	for _, x in { -2.2, 2.2 } do
		for _, y in { 14.4, 15.4, 16.4 } do
			ei("Niete", x, y, -109.14, 0.24, 0.24, 0.18, MESSING, "Metal")
		end
	end
	b.sign(part("Schild", 0, 15.5, -109.16, 3.6, 0.9, 0.08, DUNKEL, nil, true), "ZUTATEN", "Front")
	for i = 1, 5 do
		ei("Kleckser", -2.6 + i, 16.6 - (i % 2) * 0.5, -109.1, 0.7, 1.4 + (i % 3) * 0.5, 0.24)
	end

	-- Dach: Fachwerk, Kranbahn, Gießkelle
	for _, z in { -78, -92, -118, -132 } do
		traeger("Dachbinder", 0, 30.5, z, 59, 0.9, "x", STAHL)
		traeger("Dachbinder", 0, 38.4, z, 59, 0.9, "x", STAHL)
		for i = -4, 3 do
			local a, c = i * 7.2, (i + 1) * 7.2
			local hoch = i % 2 == 0
			strecke("Strebe", a, hoch and 31 or 38, z, c, hoch and 38 or 31, z, 0.36, ROST, "CorrodedMetal")
		end
	end
	for _, x in { -26.5, 26.5 } do
		traeger("Kranbahn", x, 27.4, MITTE_Z, 68, 1.3, "z", ROST)
	end
	traeger("Kran", 0, 28.6, -97, 54, 1.7, "x", rgb(118, 88, 38))
	part("Laufkatze", 3, 27.1, -97, 3, 1.6, 2.4, STAHL, "CorrodedMetal", true)
	kette(3, 26.4, -97, 1)
	kette(3.9, 26.4, -97, 1)
	pipe(3.4, 18, -97, 0.7, 1.4, "z", STAHL)
	local kelle = pipe(3.4, 15.4, -97, 3, 3.6, "y", ROST)
	kelle.CFrame = C.new(3.4, 15.4, -97) * C.Angles(0, 0, 0.16) * C.Angles(0, 0, pi / 2)
	for _, y in { 14.1, 16.8 } do
		local ring = pipe(0, 0, 0, 0.3, 3.9, "y", STAHL)
		ring.CFrame = C.new(3.4, 15.4, -97) * C.Angles(0, 0, 0.16) * C.new(0, y - 15.4, 0) * C.Angles(0, 0, pi / 2)
	end
	for _, z in { -98.9, -95.1 } do
		strecke("Bügel", 3.4, 18, -97 + (z + 97) * 0.4, 3.4, 15.6, z, 0.22, STAHL, "CorrodedMetal", true)
	end
	for i = 0, 6 do
		local a = i * 0.9
		tropfen(3.4 + cos(a) * 1.8, 14.2 + cos(a) * 0.3, -97 + sin(a) * 1.8, zufall(0.4, 1.9), zufall(0.16, 0.34))
	end
	for _, v in
		{
			{ -11, 30, -78, 2 },
			{ -13.4, 30, -78, 1 },
			{ 10.5, 30, -92, 2 },
			{ -24, 30, -118, 2 },
			{ 13, 30, -132, 2 },
			{ 15.5, 30, -132, 1 },
			{ -5, 30, -132, 2 },
		}
	do
		kette(v[1], v[2], v[3], v[4])
	end

	-- Hohe Fenster mit fehlenden Scheiben
	local function fenster(x, z, seite)
		local function setze(name, quer, y, tief, w, h, d, farbe, mat)
			if seite then
				return part(name, x - seite * tief, y, z + quer, d, h, w, farbe, mat, true)
			end
			return part(name, x + quer, y, z + tief, w, h, d, farbe, mat, true)
		end
		setze("Fensterloch", 0, 30, 0.04, 8, 9.6, 0.06, rgb(7, 8, 10), "SmoothPlastic")
		for i = -0.5, 0.5 do
			for j = 0, 2 do
				if zufall(0, 1) > 0.2 then
					local glas = setze(
						"Scheibe",
						i * 4,
						26.8 + j * 3.2,
						0.12,
						3.8,
						3,
						0.06,
						ton(rgb(30, 40, 52), 0.35),
						"SmoothPlastic"
					)
					glas.CastShadow = false
				end
			end
		end
		for i = -1, 1 do
			setze("Sprosse", i * 4, 30, 0.2, 0.24, 9.9, 0.27, STAHL, "CorrodedMetal")
		end
		for j = 0, 3 do
			setze("Sprosse", 0, 25.2 + j * 3.2, 0.2, 8, 0.2, 0.22, STAHL, "CorrodedMetal")
		end
		setze("Fensterbank", 0, 24.9, 0.4, 9, 0.5, 0.9, BETON, "Concrete")
		if seite then
			schmutz(x - seite * 0.1, 20.5, z, 8, 9, seite == 1 and "Left" or "Right", rgb(14, 10, 8), 0.05)
		else
			schmutz(x, 20.5, z + 0.1, 8, 9, "Back", rgb(14, 10, 8), 0.05)
		end
	end
	for _, x in { -18, 0, 18 } do
		fenster(x, -139.5)
	end
	for _, i in { -1, 1 } do
		fenster(i * 29.5, -85, i)
		fenster(i * 29.5, -125, i)
	end
	local mond = part("Mondlicht", 17, 35, -138.4, 0.2, 0.2, 0.2, STAHL, nil, true)
	mond.Transparency = 1
	mond.CFrame = C.lookAt(V(17, 35, -138.4), V(-7, 0, -96))
	local schein = neu("SpotLight", "Mond", mond)
	schein.Face = E.NormalId.Front
	schein.Angle = 38
	schein.Range = 60
	schein.Brightness = 0.25
	schein.Color = rgb(120, 156, 205)

	-- Wandpfeiler, Ruß und Rostfahnen
	for _, i in { -1, 1 } do
		for _, z in { -72, -95, -112, -138.5 } do
			traeger("Wandpfeiler", i * 29, 20, z, 40, 0.9, "y", STAHL)
			local kern = part("Wandpfeiler", i * 29, 6, z, 0.9, 12, 0.9, STAHL)
			kern.Transparency = 1
			part("Fußplatte", i * 29, 0.6, z, 1, 1.2, 1.6, BETON, "Concrete", true)
		end
		for k = 0, 6 do
			local z = -136 + k * 10.5
			schmutz(
				i * 29.36,
				zufall(2, 5),
				z,
				zufall(9, 14),
				zufall(8, 13),
				i == 1 and "Left" or "Right",
				rgb(12, 9, 7),
				0
			)
			schmutz(
				i * 29.34,
				zufall(10, 19),
				z + 4,
				zufall(3, 6),
				zufall(10, 16),
				i == 1 and "Left" or "Right",
				k % 2 == 0 and rgb(64, 28, 14) or rgb(12, 9, 7),
				0.1
			)
		end
	end
	for k = 0, 7 do
		schmutz(-26 + k * 7.5, zufall(2, 6), -139.3, zufall(8, 13), zufall(9, 14), "Back", rgb(12, 9, 7), 0)
		schmutz(-26 + k * 7.5, zufall(12, 20), -139.28, zufall(3, 6), zufall(9, 16), "Back", rgb(58, 26, 14), 0.1)
		if k ~= 3 and k ~= 4 then
			schmutz(-26 + k * 7.5, zufall(2, 6), -70.64, zufall(8, 12), zufall(9, 14), "Front", rgb(12, 9, 7), 0)
		end
	end
	-- Schokolade sickert aus der Rückwand und der Eingangswand
	for _, v in { { -9, -139.4, 13 }, { 21, -139.4, 17 }, { 15, -70.6, 12 } } do
		for k = 1, 7 do
			local l = zufall(2, v[3] - 1)
			tropfen(v[1] + (k - 4) * 0.5 + zufall(-0.15, 0.15), v[3], v[2], l, zufall(0.18, 0.5))
		end
		ei("Austritt", v[1], v[3], v[2], 4.2, 1.1, 0.7)
	end

	-- Schaltschrank neben der Tür
	part("Schaltschrank", 11.5, 3.9, -71.6, 6, 7.6, 1.8, rgb(56, 70, 64), "CorrodedMetal")
	part("Schranktür", 10, 3.9, -72.55, 2.8, 7.1, 0.12, rgb(62, 78, 70), "CorrodedMetal", true)
	part("Schrankloch", 13, 3.9, -72.52, 2.7, 7, 0.06, DUNKEL, nil, true)
	for k = 0, 3 do
		for m = 0, 2 do
			part(
				"Relais",
				12.2 + m * 0.8,
				6.6 - k * 1.35,
				-72.6,
				0.6,
				0.85,
				0.3,
				rgb(38, 34, 30),
				"SmoothPlastic",
				true
			)
		end
	end
	for k = 1, 6 do
		strecke(
			"Kabel",
			12 + k * 0.32,
			2.2,
			-72.6,
			11.7 + k * 0.4 + zufall(-0.3, 0.3),
			zufall(0.4, 1.2),
			-73.2,
			0.08,
			k % 2 == 0 and rgb(96, 24, 16) or DUNKEL,
			"SmoothPlastic",
			true
		)
	end
	schmutz(12.8, 4.8, -72.78, 4.4, 6, "Front", rgb(6, 5, 5), 0)
	for _, x in { 9.6, 10.4 } do
		strecke("Leitung", x, 7.7, -71.2, x, 29.5, -71.2, 0.22, STAHL, "Metal", true)
	end

	-- Fässer, Säcke, Leiter und Schutt in den Ecken
	for _, v in
		{
			{ -26.6, -137.4 },
			{ -23.3, -137.6 },
			{ -26.4, -130.6 },
			{ 26.6, -136.6 },
			{ 23.2, -137.7 },
			{ 26.6, -73 },
			{ 23.5, -72.6 },
			{ -11.8, -72.9, 0.2 },
			{ 19, -134, -0.7 },
		}
	do
		fass(v[1], v[2], v[3])
	end
	for i, v in
		{
			{ -15, 0.87, 0 },
			{ -12.2, 0.87, 0.2 },
			{ -9.6, 0.87, -0.2 },
			{ -13.6, 2, 0.1 },
			{ -10.9, 2, 0 },
			{ -12.4, 3.2, 0.2 },
		}
	do
		local sack = ei("Kakaosack", v[1], v[2], -137.4 + v[3], 3, 1.7, 2.3, ton(rgb(112, 88, 60), 0.18), "Fabric")
		sack.CanCollide = i <= 3
		ei("Zipfel", v[1] + 1.4, v[2] + 0.15, -137.3 + v[3], 0.7, 0.6, 0.5, rgb(84, 64, 42), "Fabric")
	end
	for _, x in { 8, 9.6 } do
		pipe(x, 12.5, -138.7, 25, 0.16, "y", ROST)
	end
	for k = 1, 20 do
		strecke("Sprosse", 8, k * 1.2, -138.7, 9.6, k * 1.2, -138.7, 0.12, ROST, "CorrodedMetal", true)
	end
	for _, v in { { -27, -90, 4 }, { 27, -118.5, 4 }, { 4, -137.5, 6 }, { -6.5, -72.6, 4 }, { 27, -80, 3.4 } } do
		schutt(v[1], v[2], v[3])
	end

	-- Zehn Leuchten, sie gehen mit dem Strom an
	local warm = rgb(255, 208, 156)
	for _, v in { { 0, 23, -81 }, { 0, 25.5, -117 }, { -24.5, 19, -104 }, { 24.5, 19, -104 } } do
		strecke("Kabel", v[1], v[2] + 1.6, v[3], v[1], 38, v[3], 0.1, DUNKEL, nil, true)
		for k = 0, 4 do
			pipe(v[1], v[2] + 0.25 + k * 0.26, v[3], 0.28, 3.4 - k * 0.62, "y", rgb(42, 56, 50))
		end
		local birne = ei("Birne", v[1], v[2] - 0.05, v[3], 1.1, 0.7, 1.1, rgb(255, 214, 160), "Metal")
		birne.CastShadow = false
		lampe(birne, "SpotLight", 5, 46, warm, 112, true)
	end
	for _, v in { { -13, 9.5, -139 }, { 13.5, 9.5, -139 }, { -8.5, 9.2, -71 } } do
		part("Wandarm", v[1], v[2] + 0.5, v[3], 0.5, 0.3, 0.8, STAHL, "CorrodedMetal", true)
		local birne = ei("Birne", v[1], v[2], v[3], 0.6, 0.85, 0.6, rgb(255, 190, 120), "Metal")
		birne.CastShadow = false
		lampe(birne, "PointLight", 1.4, 19, rgb(255, 150, 74))
		for k = 0, 2 do
			part("Lampenkorb", v[1], v[2] - 0.35 + k * 0.35, v[3], 0.8, 0.06, 0.8, DUNKEL, nil, true)
		end
	end
	local schimmer = part("Schimmer", 0, 12.4, -103, 0.2, 0.2, 0.2, KAKAO, nil, true)
	schimmer.Transparency = 1
	lampe(schimmer, "PointLight", 1, 15, rgb(255, 128, 56))
end
