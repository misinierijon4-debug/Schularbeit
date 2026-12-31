-- Gemeinsame Bauhelfer für den Anbau: Wände mit Öffnungen, Rampen, Lüftungen, Bauteile, Schmutz.
local r = require("@lune/roblox")
local C, E, V = r.CFrame, r.Enum, r.Vector3.new
local rgb = r.Color3.fromRGB
local pi = math.pi
local RAUCH = "rbxasset://textures/particles/explosion01_smoke_main.dds"

return function(b)
	local part, pipe, neu = b.part, b.pipe, b.neu
	local w = {
		ROST = rgb(104, 68, 50),
		STAHL = rgb(58, 62, 60),
		DUNKEL = rgb(24, 23, 22),
		BETON = rgb(92, 87, 78),
		KAKAO = rgb(54, 33, 19),
		MESSING = rgb(150, 116, 62),
	}
	local samen = 4711
	function w.zufall(von, bis)
		samen = (samen * 1103515245 + 12345) % 2147483648
		return von + (bis - von) * samen / 2147483648
	end
	function w.ton(farbe, streuung)
		local k = 1 + w.zufall(-streuung, streuung)
		return r.Color3.new(math.min(farbe.R * k, 1), math.min(farbe.G * k, 1), math.min(farbe.B * k, 1))
	end
	-- Quader aus Grenzen statt Mitte und Größe
	function w.kasten(name, x1, x2, y1, y2, z1, z2, farbe, mat, decor)
		return part(
			name,
			(x1 + x2) / 2,
			(y1 + y2) / 2,
			(z1 + z2) / 2,
			math.abs(x2 - x1),
			math.abs(y2 - y1),
			math.abs(z2 - z1),
			farbe,
			mat,
			decor
		)
	end
	function w.ei(name, x, y, z, a, h, d, farbe, mat)
		local p = part(name, x, y, z, a, h, d, farbe or w.KAKAO, mat or "SmoothPlastic", true)
		neu("SpecialMesh", "Form", p).MeshType = E.MeshType.Sphere
		p.CastShadow = h > 0.4
		return p
	end
	function w.strecke(name, x1, y1, z1, x2, y2, z2, dick, farbe, mat, rund, decor)
		local von, bis = V(x1, y1, z1), V(x2, y2, z2)
		local lang = (bis - von).Magnitude
		local hoch = math.abs(x2 - x1) + math.abs(z2 - z1) < 0.001 and V(1, 0, 0) or V(0, 1, 0)
		local lage = C.lookAt((von + bis) / 2, bis, hoch)
		local p = part(name, 0, 0, 0, rund and lang or dick, dick, rund and dick or lang, farbe, mat, decor ~= false)
		if rund then
			p.Shape = E.PartType.Cylinder
			lage *= C.Angles(0, pi / 2, 0)
		end
		p.CFrame = lage
		return p
	end
	-- Weicher Schmutzfleck. `seite` ist die sichtbare Fläche: Top, Front, Back, Left oder Right
	function w.schmutz(x, y, z, a, h, seite, farbe, durch, lagen)
		local quer = seite == "Left" or seite == "Right"
		local liegt = seite == "Top"
		local tief = (quer and a) or (liegt and h) or 0.05
		local p = part("Schmutz", x, y, z, quer and 0.05 or a, liegt and 0.05 or h, tief, farbe, nil, true)
		p.Transparency = 1
		p.CastShadow = false
		for _ = 1, lagen or 2 do
			local bild = neu("Decal", "Fleck", p)
			bild.Texture = RAUCH
			bild.Face = E.NormalId[seite]
			bild.Color3 = farbe
			bild.Transparency = durch or 0
		end
		return p
	end
	-- Ersatzteile und ein unsichtbarer Platz für das 3D-Teil (siehe src/server/Ausstattung.luau)
	function w.bauteil(name, lage, breit, hoch, tief, bauen)
		local alt = b.raum()
		local gruppe = neu("Model", name, alt)
		gruppe:SetAttribute("Bauteil", name)
		b.raum(gruppe)
		local platz = part("Platz", 0, 0, 0, breit, hoch, tief, w.STAHL, nil, true)
		platz.CFrame = lage
		platz.Transparency = 1
		platz.CastShadow = false
		bauen(function(p)
			p.CFrame = lage * p.CFrame
			return p
		end)
		b.raum(alt)
		return gruppe
	end
	-- Unsichtbares Hindernis: hält Spieler und Alan auf, ohne dass man etwas sieht
	function w.sperre(p)
		p.Transparency = 1
		p.CastShadow = false
		return p
	end

	-- Wand mit Öffnungen. `achse` ist die Laufrichtung, `lage` die Mitte der 1 dicken Mauer.
	-- offen: { m = Mitte, b = Breite, u = Unterkante, h = Höhe, fenster = true }
	-- minus, plus: Verkleidung zur kleineren bzw. größeren Seite hin
	--   { unten = { Farbe, Material }, oben = { Farbe, Material }, leiste = Farbe, y = Boden, hoch = Höhe der Sockelzone, bis = Decke }
	function w.wand(achse, lage, von, bis, y0, y1, offen, minus, plus)
		offen = offen or {}
		table.sort(offen, function(p, q)
			return p.m < q.m
		end)
		local function block(name, a1, a2, u, o, tief, versatz, farbe, mat, decor)
			local t1, t2 = lage + versatz - tief / 2, lage + versatz + tief / 2
			if achse == "x" then
				return w.kasten(name, a1, a2, u, o, t1, t2, farbe, mat, decor)
			end
			return w.kasten(name, t1, t2, u, o, a1, a2, farbe, mat, decor)
		end
		local function belag(a1, a2, u, o)
			for seite, art in { [-1] = minus, [1] = plus } do
				local boden, decke = art.y or y0, art.bis or y1
				local knick = boden + (art.hoch or 4)
				for i, v in { { boden, knick, art.unten }, { knick, decke, art.oben } } do
					local lo, hi = math.max(u, v[1]), math.min(o, v[2])
					if hi - lo > 0.05 and v[3] then
						local dick = i == 1 and 0.16 or 0.08
						block("Verkleidung", a1, a2, lo, hi, dick, seite * (0.5 + dick / 2), v[3][1], v[3][2], true)
					end
				end
				if art.leiste and u < knick and o > knick then
					block(
						"Leiste",
						a1,
						a2,
						knick - 0.15,
						knick + 0.2,
						0.3,
						seite * 0.65,
						art.leiste[1],
						art.leiste[2],
						true
					)
				end
			end
		end
		local function mauer(name, a1, a2, u, o)
			if a2 - a1 > 0.01 and o - u > 0.01 then
				block(name, a1, a2, u, o, 1, 0, rgb(88, 58, 46), "Brick")
				belag(a1, a2, u, o)
			end
		end
		local a = von
		for _, v in ipairs(offen) do
			v.b, v.h, v.u = v.b or 8, v.h or 10, v.u or y0
			mauer(offen.name or "Mauer", a, v.m - v.b / 2, y0, y1)
			mauer("Sturz", v.m - v.b / 2, v.m + v.b / 2, v.u + v.h, y1)
			mauer("Brüstung", v.m - v.b / 2, v.m + v.b / 2, y0, v.u)
			if not v.roh then
				-- Zarge auf der Mauer, damit die lichte Breite bleibt
				for _, i in { -1, 1 } do
					local k = v.m + i * (v.b / 2 + 0.3)
					block("Zarge", k - 0.3, k + 0.3, v.u, v.u + v.h + 0.5, 1.5, 0, w.ROST, "CorrodedMetal", true)
				end
				block(
					"Zarge",
					v.m - v.b / 2,
					v.m + v.b / 2,
					v.u + v.h,
					v.u + v.h + 0.5,
					1.5,
					0,
					w.ROST,
					"CorrodedMetal",
					true
				)
			end
			a = v.m + v.b / 2
		end
		mauer(offen.name or "Mauer", a, bis, y0, y1)
	end
	-- Schild über einer Tür: Blech mit schwach leuchtender Schrift, dazu ein kleines Notlicht
	function w.tuerschild(achse, lage, m, y, textMinus, textPlus)
		for i, text in { [-1] = textMinus, [1] = textPlus } do
			local x = achse == "x" and m or lage + i * 0.86
			local z = achse == "x" and lage + i * 0.86 or m
			local lang = achse == "x"
			local p = part(
				"Schild",
				x,
				y,
				z,
				lang and 6.6 or 0.12,
				1.25,
				lang and 0.12 or 6.6,
				rgb(36, 52, 46),
				"Metal",
				true
			)
			b.sign(p, text, lang and (i == 1 and "Back" or "Front") or (i == 1 and "Right" or "Left"), true)
			p.Aufschrift.Text.TextColor3 = rgb(128, 158, 134)
			if i == 1 then
				local l = neu("PointLight", "Licht", p)
				l.Color, l.Range, l.Brightness = rgb(153, 219, 182), 15, 0.5
				local alarm = neu("PointLight", "Alarm", p)
				alarm.Enabled = false
				alarm.Color, alarm.Range, alarm.Brightness = rgb(255, 53, 17), 18, 3
				alarm:AddTag("Alarm")
			end
		end
	end

	-- Massiver Keil: schräge Ebene von (a1, y1) nach (a2, y2) entlang der Achse
	function w.keil(name, achse, a1, y1, a2, y2, quer, breit, farbe, mat)
		if y1 > y2 then
			a1, y1, a2, y2 = a2, y2, a1, y1
		end
		local p = neu("WedgePart", name, b.raum())
		local lang, hoch = math.abs(a2 - a1), y2 - y1
		p.Size = V(breit, hoch, lang)
		p.Anchored = true
		p.Color = farbe
		p.Material = E.Material[mat]
		-- Beim Keil liegt die hohe Seite bei +Z
		local x, z, dreh = quer, (a1 + a2) / 2, a2 > a1 and 0 or pi
		if achse == "x" then
			x, z, dreh = (a1 + a2) / 2, quer, a2 > a1 and pi / 2 or -pi / 2
		end
		p.CFrame = C.new(x, (y1 + y2) / 2, z) * C.Angles(0, dreh, 0)
		return p
	end
	-- Sichtbare Stufen auf einem Keil, man läuft auf der glatten Schräge darunter
	function w.stufen(achse, a1, y1, a2, y2, quer, breit, farbe, mat)
		local n = math.floor(math.abs(y2 - y1) / 0.5 + 0.5)
		local s, h = (a2 - a1) / n, (y2 - y1) / n
		for i = 0, n - 1 do
			local a, y = a1 + s * (i + 0.5), y1 + h * (i + 0.5)
			local lang = math.abs(s) + 0.12
			local x, z = a, quer
			if achse == "z" then
				x, z = quer, a
			end
			part(
				"Trittstufe",
				x,
				y - 0.1,
				z,
				achse == "x" and lang or breit,
				math.abs(h) + 0.1,
				achse == "x" and breit or lang,
				w.ton(farbe, 0.16),
				mat,
				true
			)
		end
	end
	-- Geländer: Pfosten, zwei Holme und eine unsichtbare Sperre
	function w.gelaender(x1, y1, z1, x2, y2, z2)
		local lang = V(x2 - x1, 0, z2 - z1).Magnitude
		local n = math.max(1, math.floor(lang / 4 + 0.5))
		for i = 0, n do
			local t = i / n
			pipe(x1 + (x2 - x1) * t, y1 + (y2 - y1) * t + 1.6, z1 + (z2 - z1) * t, 3.2, 0.2, "y", w.ROST)
		end
		for _, h in { 1.7, 3.2 } do
			w.strecke("Handlauf", x1, y1 + h, z1, x2, y2 + h, z2, h > 2 and 0.26 or 0.16, w.ROST, "CorrodedMetal", true)
		end
		local p = w.sperre(w.strecke("Sperre", x1, y1 + 1.7, z1, x2, y2 + 1.7, z2, 0.2, w.STAHL, "Metal", false, false))
		p.Size = V(0.2, 3.2, p.Size.Z)
	end
	-- Lüftung nur für Spieler: innen 5 breit und 6,4 hoch, gerade oder schräg entlang einer Achse
	function w.lueftung(achse, a1, y1, a2, y2, quer, boden)
		if a1 > a2 then
			a1, y1, a2, y2 = a2, y2, a1, y1
		end
		local HOCH, HALB = 6.4, 2.5
		local function kiste(name, p, q, u, o, s, t, farbe)
			if achse == "x" then
				return w.kasten(name, p, q, u, o, s, t, farbe, "CorrodedMetal")
			end
			return w.kasten(name, s, t, u, o, p, q, farbe, "CorrodedMetal")
		end
		local lang = a2 - a1
		local n = math.max(1, math.floor(lang / 3 + 0.5))
		if y1 == y2 then
			n = 1
		end
		for i = 1, n do
			local p, q = a1 + lang * (i - 1) / n, a1 + lang * i / n
			local u, o = y1 + (y2 - y1) * (i - 1) / n, y1 + (y2 - y1) * i / n
			if u > o then
				u, o = o, u
			end
			for _, s in { -1, 1 } do
				local k = quer + s * (HALB + 0.3)
				kiste("Schachtwand", p, q, u, o + HOCH + 0.9, k - 0.3, k + 0.3, w.ton(w.STAHL, 0.12))
			end
		end
		if y1 ~= y2 then
			w.keil("Schachtboden", achse, a1, y1, a2, y2, quer, 5, w.STAHL, "DiamondPlate")
			local hoch = HOCH + 0.62
			local decke = achse == "x"
					and w.strecke(
						"Schachtdecke",
						a1 - 0.2,
						y1 + hoch,
						quer,
						a2 + 0.2,
						y2 + hoch,
						quer,
						0.6,
						w.STAHL,
						"CorrodedMetal",
						false,
						false
					)
				or w.strecke(
					"Schachtdecke",
					quer,
					y1 + hoch,
					a1 - 0.2,
					quer,
					y2 + hoch,
					a2 + 0.2,
					0.6,
					w.STAHL,
					"CorrodedMetal",
					false,
					false
				)
			decke.Size = V(5.02, 1.1, decke.Size.Z)
		else
			kiste("Schachtdecke", a1, a2, y1 + HOCH, y1 + HOCH + 0.5, quer - 2.5, quer + 2.5, w.STAHL)
			if boden then
				kiste("Schachtboden", a1, a2, y1 - 0.5, y1, quer - 2.5, quer + 2.5, w.STAHL)
			end
		end
	end
	-- Deckenlampe, geht mit dem Strom an (siehe Runde.luau)
	function w.lampe(x, y, z, decke, farbe)
		local p = w.ei("Birne", x, y, z, 0.8, 0.9, 0.8, rgb(150, 126, 92), "Metal")
		p.CastShadow = false
		pipe(x, y + 0.6, z, 0.5, 1.6, "y", w.DUNKEL)
		if decke - y > 1.4 then
			w.strecke("Kabel", x, y + 0.8, z, x, decke, z, 0.08, w.DUNKEL, nil, true)
		end
		local l = neu("PointLight", "Licht", p)
		l.Color, l.Range, l.Brightness, l.Enabled = farbe or rgb(255, 192, 123), 26, 1.4, false
		l:AddTag("Lampe")
		return p
	end
	function w.spind(x, y, z)
		-- Gleicher Spind wie in bauen.luau: Das Türblatt wird gegen das 3D-Teil getauscht
		local p = part("Spind", x, y + 3.9, z, 4, 7.8, 3.6, rgb(38, 50, 44), "Metal")
		p:AddTag("Versteck")
		local alt = b.raum()
		local tuer = neu("Model", "Türblatt", p)
		b.raum(tuer)
		local blatt = part("Tür", x, y + 3.9, z + 1.98, 3.75, 7.45, 0.4, rgb(48, 66, 58), "CorrodedMetal", true)
		blatt:SetAttribute("Bauteil", "Spindblatt")
		tuer.PrimaryPart = blatt
		tuer:AddTag("Spindtuer")
		for j = 0, 1 do
			part("Lüftung", x, y + 6 + j * 0.6, z + 2.19, 2.4, 0.11, 0.04, w.DUNKEL, nil, true).Parent = blatt
		end
		part("Griff", x + 1.3, y + 3.8, z + 2.24, 0.16, 0.9, 0.16, w.MESSING, nil, true).Parent = blatt
		local nummer = part("Nummer", x, y + 5.35, z + 2.22, 1.1, 0.5, 0.05, rgb(118, 96, 58), nil, true)
		b.sign(nummer, tostring(math.abs(math.floor(x + z * 3))))
		nummer.Aufschrift.Text.TextColor3 = w.DUNKEL
		b.raum(alt)
	end
	-- Unsichtbare Marke. `ziel` {x, z} dreht die Vorderseite dorthin
	function w.marke(tag, x, z, y, ziel)
		local p = b.mark(tag, x, z, y)
		p:SetAttribute("Raum", b.raum().Name)
		if ziel then
			p.CFrame = C.lookAt(V(x, y, z), V(ziel[1], y, ziel[2]))
		end
		return p
	end
	return w
end
