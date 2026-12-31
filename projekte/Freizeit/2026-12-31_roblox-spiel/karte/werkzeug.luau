-- Gemeinsames Werkzeug für die realistischen Räume: Rohre, Ketten, Schmutz, Schokolade, 3D-Teile.
-- Gruppen mit dem Attribut „Bauteil“ zeigen einfache Ersatzteile. Sind die 3D-Teile aus modelle_fabrik/
-- hochgeladen, tauscht src/server/Ausstattung.luau sie beim Start aus.
local r = require("@lune/roblox")
local C, E, V = r.CFrame, r.Enum, r.Vector3.new
local rgb = r.Color3.fromRGB
local pi, sin, cos = math.pi, math.sin, math.cos

local ROST, STAHL, DUNKEL = rgb(104, 68, 50), rgb(58, 62, 60), rgb(24, 23, 22)
local BETON, KAKAO, MESSING = rgb(92, 87, 78), rgb(54, 33, 19), rgb(176, 142, 82)
local RAUCH = "rbxasset://textures/particles/explosion01_smoke_main.dds"
-- einfach = true spart Ersatzteile, die im Spiel ohnehin durch 3D-Teile ersetzt werden
return function(b, samen, einfach)
	local part, pipe, neu = b.part, b.pipe, b.neu
	-- Eigener Zufall, damit jeder Bau dieselbe Karte ergibt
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
	local function traeger(name, x, y, z, lang, hoch, achse, farbe, mat)
		mat = mat or "CorrodedMetal"
		-- Doppel-T aus Steg und zwei Flanschen
		for _, t in { { 0, hoch, 0.16 }, { hoch / 2, 0.14, hoch * 0.7 }, { -hoch / 2, 0.14, hoch * 0.7 } } do
			if achse == "x" then
				part(name, x, y + t[1], z, lang - 0.08, t[2], t[3], farbe, mat, true)
			elseif achse == "z" then
				part(name, x, y + t[1], z, t[3], t[2], lang, farbe, mat, true)
			else
				part(name, x, y, z + t[1], t[3], lang, t[2], farbe, mat, true)
			end
		end
	end
	local function flansch(x, y, z, durchmesser, achse)
		local lage = C.new(x, y, z)
			* C.Angles(achse == "z" and pi / 2 or 0, 0, achse == "x" and pi / 2 or 0)
			* C.Angles(0, zufall(0, 1), 0)
		bauteil("Flansch", lage, durchmesser, durchmesser * 0.2, durchmesser, function(an)
			for _, i in einfach and { 1 } or { -1, 1 } do
				an(
					pipe(
						0,
						einfach and 0 or i * durchmesser * 0.052,
						0,
						durchmesser * (einfach and 0.18 or 0.09),
						durchmesser,
						"y",
						i == 1 and STAHL or ROST
					)
				)
			end
			for i = 1, durchmesser > 2 and not einfach and 6 or 0 do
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
			if einfach then
				an(pipe(0, 0, breite * 0.12, breite * 0.08, breite * 0.9, "z", rgb(94, 32, 24)))
				return
			end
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
			for i = 1, einfach and 2 or 6 do
				local a = i * pi / (einfach and 1.3 or 3) + zufall(-0.4, 0.4)
				local s = zufall(0.22, 0.46)
				an(ei("Pfütze", cos(a) * w * 0.33, -0.01, sin(a) * d * 0.3, w * s, 0.11, d * s * zufall(0.7, 1.2)))
			end
		end)
		for _ = 1, einfach and 1 or 4 do
			local a, s = zufall(0, 2 * pi), zufall(0.12, 0.5)
			ei("Spritzer", x + cos(a) * w * 0.58, 0.09, z + sin(a) * d * 0.6, s, 0.07, s * 0.8)
		end
	end
	-- Schokolade, die frei aus einem Rohr fällt
	local function guss(x, oben, z, breite)
		local hoch = oben - 0.1
		bauteil("Guss", C.new(x, hoch / 2 + 0.1, z), breite * 2.6, hoch, breite * 2.6, function(an)
			an(pipe(0, hoch * 0.1, 0, hoch * 0.8, breite * 0.52, "y", KAKAO)).Material = E.Material.SmoothPlastic
			for i = 1, einfach and 1 or 5 do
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
			for i = 1, einfach and 4 or 9 do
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
	return {
		zufall = zufall,
		ton = ton,
		ei = ei,
		schmutz = schmutz,
		bauteil = bauteil,
		strecke = strecke,
		traeger = traeger,
		flansch = flansch,
		ventil = ventil,
		kette = kette,
		pfuetze = pfuetze,
		guss = guss,
		tropfen = tropfen,
		fass = fass,
		schutt = schutt,
		lampe = lampe,
		ROST = ROST,
		STAHL = STAHL,
		DUNKEL = DUNKEL,
		BETON = BETON,
		KAKAO = KAKAO,
		MESSING = MESSING,
	}
end
