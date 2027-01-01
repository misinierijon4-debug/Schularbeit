-- Gemeinsame Bauhelfer für „Roans Nachsitzen“.
-- Nutzt karte/anbauwerkzeug.luau (ohne es zu ändern) und ergänzt Schulelemente:
-- Raumfelder, schwenkbare Türen, Tafeln, Lautsprecher, Sitzplätze, Schulspinde, Marken.
local r = require("@lune/roblox")
local anbauwerkzeug = require("../anbauwerkzeug")
local V, C, E = r.Vector3.new, r.CFrame, r.Enum
local rgb = r.Color3.fromRGB
local pi = math.pi

return function(map)
	local room
	local function neu(kind, name, parent)
		local a = r.Instance.new(kind)
		a.Name = name
		a.Parent = parent
		return a
	end
	local function part(name, x, y, z, w, h, d, color, mat, decor)
		local p = neu("Part", name, room)
		p.Size = V(w, h, d)
		p.CFrame = C.new(x, y, z)
		p.Anchored = true
		p.Material = E.Material[mat or "Concrete"]
		p.Color = color
		p.TopSurface = E.SurfaceType.Smooth
		p.BottomSurface = E.SurfaceType.Smooth
		if decor then
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
		end
		return p
	end
	local function pipe(x, y, z, len, rad, axis, color)
		local p = part("Rohr", x, y, z, len, rad, rad, color or rgb(70, 72, 68), "Metal", true)
		p.Shape = E.PartType.Cylinder
		p.CFrame *= C.Angles(0, axis == "z" and pi / 2 or 0, axis == "y" and pi / 2 or 0)
		return p
	end
	local function sign(p, txt, face, lit)
		local gui = neu("SurfaceGui", "Aufschrift", p)
		gui.Face = E.NormalId[face or "Back"]
		local breit = p.Size.Z > p.Size.X and p.Size.Z or p.Size.X
		gui.CanvasSize = r.Vector2.new(600, math.max(120, math.floor(600 * p.Size.Y / math.max(breit, 0.1))))
		gui.LightInfluence = lit and 0 or 0.85
		local l = neu("TextLabel", "Text", gui)
		l.Size = r.UDim2.fromScale(1, 1)
		l.BackgroundTransparency = 1
		l.TextColor3 = rgb(212, 206, 188)
		l.TextScaled = true
		l.Text = txt
		return l
	end
	local function mark(tag, x, z, y)
		local p = part(tag, x, y or 3, z, 0.3, 0.3, 0.3, rgb(200, 190, 160), "SmoothPlastic", true)
		p.Transparency = 1
		p.CastShadow = false
		p:AddTag(tag)
		return p
	end
	local b = {
		part = part,
		pipe = pipe,
		neu = neu,
		sign = sign,
		mark = mark,
		map = map,
		raum = function(ziel)
			if ziel then
				room = ziel
			end
			return room
		end,
	}
	local w = anbauwerkzeug(b)

	-- Farbpalette einer alten, verlassenen Nachtschule
	local S = {
		b = b,
		w = w,
		-- Schul-Farben
		PUTZ = rgb(138, 134, 118),
		PUTZ_KALT = rgb(124, 130, 122),
		SOCKEL_GRUEN = rgb(52, 74, 62),
		SOCKEL_BLAU = rgb(48, 60, 74),
		SOCKEL_BRAUN = rgb(78, 60, 44),
		HOLZ_DUNKEL = rgb(62, 42, 28),
		HOLZ_HELL = rgb(108, 80, 52),
		HOLZ_PULT = rgb(94, 68, 42),
		TAFEL_GRUEN = rgb(28, 48, 38),
		KREIDE = rgb(214, 212, 200),
		LINOLEUM = rgb(96, 94, 82),
		LINOLEUM_2 = rgb(74, 78, 70),
		FLIESE_FLUR = rgb(104, 100, 90),
		FLIESE_DUNKEL = rgb(64, 66, 62),
		SPIND_BLAU = rgb(52, 68, 80),
		SPIND_GRAU = rgb(66, 72, 74),
		SPIND_ROST = rgb(88, 62, 48),
		MESSING = rgb(154, 124, 66),
		STAHL = rgb(58, 62, 64),
		DUNKEL = rgb(24, 24, 24),
		GLAS = rgb(62, 76, 82),
		PAPIER = rgb(182, 174, 152),
		ROT_LED = rgb(196, 36, 28),
		DECKE = rgb(116, 114, 104),
		BACKSTEIN = rgb(98, 60, 48),
	}

	function S.raum(name)
		local m = neu("Model", name, map)
		room = m
		return m
	end

	-- Boden- und Deckenplatten
	function S.boden(x1, x2, z1, z2, y, farbe, mat)
		return w.kasten("Boden", x1, x2, y - 1, y, z1, z2, farbe or S.LINOLEUM, mat or "Concrete")
	end
	function S.zwischendecke(x1, x2, z1, z2, y1, y2, farbe, mat)
		return w.kasten("Zwischendecke", x1, x2, y1, y2, z1, z2, farbe or S.DECKE, mat or "Concrete")
	end
	function S.decke(x1, x2, z1, z2, y, farbe, mat)
		return w.kasten("Decke", x1, x2, y, y + 1, z1, z2, farbe or S.DECKE, mat or "Concrete")
	end

	-- Unsichtbares Raumfeld für die Flur-Erkennung (plan-nachsitzen.md)
	function S.raumfeld(x1, x2, y1, y2, z1, z2, flur)
		local p = w.kasten("Raumfeld", x1, x2, y1, y2, z1, z2, S.DUNKEL, "SmoothPlastic", true)
		p.Transparency = 1
		p.CastShadow = false
		p:AddTag("Raumfeld")
		p:SetAttribute("Raum", room.Name)
		if flur then
			p:SetAttribute("Flur", true)
		end
		return p
	end

	-- Schulwand mit Zierleiste, Sockelfarbe und Zargen (nutzt w.wand)
	function S.wandStil(sockel, putz, leiste, y, bis, hoch)
		return {
			unten = { sockel or S.SOCKEL_GRUEN, "Concrete" },
			oben = { putz or S.PUTZ, "Concrete" },
			leiste = { leiste or S.HOLZ_DUNKEL, "Wood" },
			hoch = hoch or 4.2,
			y = y,
			bis = bis,
		}
	end

	-- Fenster in einer Wand (mit Glas, Rahmen und Sprossen; CanCollide=true damit dicht)
	function S.fenster(achse, lage, m, u, b, h, rahmenFarbe)
		local rf = rahmenFarbe or S.HOLZ_DUNKEL
		local function stueck(name, a1, a2, y1, y2, t, farbe, mat, decor)
			local t1, t2 = lage - t / 2, lage + t / 2
			if achse == "x" then
				return w.kasten(name, a1, a2, y1, y2, t1, t2, farbe, mat, decor)
			end
			return w.kasten(name, t1, t2, y1, y2, a1, a2, farbe, mat, decor)
		end
		-- Glas dicht (CanCollide = true), leicht durchsichtig
		local glas = stueck("Fensterglas", m - b / 2, m + b / 2, u, u + h, 0.25, S.GLAS, "Glass", false)
		glas.Transparency = 0.72
		glas.CastShadow = false
		-- Rahmen + Fensterbank
		stueck("Fensterbank", m - b / 2 - 0.3, m + b / 2 + 0.3, u - 0.2, u + 0.25, 1.5, rf, "Wood", true)
		stueck("Fensterrahmen", m - b / 2 - 0.2, m + b / 2 + 0.2, u + h - 0.25, u + h + 0.2, 1.3, rf, "Wood", true)
		for _, s in { -1, 1 } do
			stueck("Fensterrahmen", m + s * b / 2 - 0.2, m + s * b / 2 + 0.2, u, u + h, 1.3, rf, "Wood", true)
		end
		-- Sprossen
		local sp = math.max(1, math.floor(b / 4))
		for i = 1, sp - 1 do
			local pos = m - b / 2 + i * (b / sp)
			stueck("Sprosse", pos - 0.1, pos + 0.1, u, u + h, 0.4, rf, "Wood", true)
		end
		stueck("Sprosse", m - b / 2, m + b / 2, u + h * 0.52 - 0.1, u + h * 0.52 + 0.1, 0.4, rf, "Wood", true)
	end

	-- Bewegliches Türblatt als eigenes Model mit Attribut Dreht und PrimaryPart = Drehpunkt.
	-- Steht weit offen (Winkel ~105° in den Raum hinein), damit Durchgang frei bleibt.
	-- achse = "x" (Wand läuft längs X, Durchgang entlang Z) oder "z" (Wand längs Z, Durchgang entlang X)
	-- seite = +1 oder -1 (in welche Raumrichtung die Tür aufschwingt)
	function S.tuer(achse, lage, m, y, b, h, seite, farbe)
		b = b or 8
		h = h or 10
		local alt = room
		local mTuer = neu("Model", "Tür", alt)
		mTuer:SetAttribute("Dreht", true)
		room = mTuer
		-- Scharnier liegt an der Kante der Zarge (m - b/2)
		local scharnierA = m - b / 2 + 0.1
		local off = seite * 0.55
		local px = achse == "x" and scharnierA or lage + off
		local pz = achse == "x" and lage + off or scharnierA
		local drehpunkt = part("Drehpunkt", px, y + h / 2, pz, 0.25, h, 0.25, S.STAHL, "Metal", true)
		drehpunkt.Transparency = 1
		mTuer.PrimaryPart = drehpunkt
		-- Türblatt steht offen an der Innenwand (ca. 95° geöffnet, CanCollide = false damit es nicht klemmt)
		local blattBreite = math.min(b * 0.48, 4.4)
		local blatt = part("Türblatt", 0, 0, 0, blattBreite, h - 0.3, 0.32, farbe or S.HOLZ_HELL, "Wood", true)
		local grundDreh = achse == "x" and 0 or -pi / 2
		-- Offen in Richtung seite (ca. 155 Grad zurück an die Innenwand, damit Sicht und Gang frei bleiben)
		local winkel = seite * (pi * 0.86)
		local lageBlatt = C.new(px, y + h / 2, pz) * C.Angles(0, grundDreh + winkel, 0) * C.new(blattBreite / 2, 0, 0)
		blatt.CFrame = lageBlatt
		-- Sichtfenster in der Klassentür
		local fenster = part("Türglas", 0, 0, 0, blattBreite * 0.55, 3.2, 0.36, S.GLAS, "Glass", true)
		fenster.Transparency = 0.6
		fenster.CFrame = lageBlatt * C.new(0.15, 1.4, 0)
		-- Klinke
		local klinke = part("Klinke", 0, 0, 0, 0.65, 0.16, 0.52, S.MESSING, "Metal", true)
		klinke.CFrame = lageBlatt * C.new(blattBreite / 2 - 0.65, -0.8, 0)
		room = alt
		return mTuer
	end

	-- Schild über einer Schultür (Texte müssen Schlüssel in NachsitzenTexte.luau sein)
	function S.tuerschild(achse, lage, m, y, textMinus, textPlus)
		for i, txt in { [-1] = textMinus, [1] = textPlus } do
			local x = achse == "x" and m or lage + i * 0.82
			local z = achse == "x" and lage + i * 0.82 or m
			local lang = achse == "x"
			local p = part(
				"Türschild",
				x,
				y,
				z,
				lang and 5.2 or 0.12,
				1.05,
				lang and 0.12 or 5.2,
				rgb(36, 46, 42),
				"Metal",
				true
			)
			local lbl = sign(p, txt, lang and (i == 1 and "Back" or "Front") or (i == 1 and "Right" or "Left"), false)
			lbl.TextColor3 = rgb(198, 192, 174)
		end
	end

	-- Lautsprecher an der Wand (14 Stück, mit kleinem rotem Lichtpunkt ohne extra PointLight)
	-- seite: "N", "S", "W", "O" (an welcher Wand er hängt; zeigt in den Raum)
	function S.lautsprecher(x, y, z, seite)
		local dreh = seite == "N" and 0 or (seite == "S" and pi or (seite == "W" and pi / 2 or -pi / 2))
		local lage = C.new(x, y, z) * C.Angles(0, dreh, 0)
		local kasten = part("Lautsprecher", 0, 0, 0, 2.2, 1.5, 0.75, rgb(86, 82, 74), "Metal", true)
		kasten.CFrame = lage
		kasten:AddTag("Lautsprecher")
		kasten:SetAttribute("Raum", room.Name)
		-- Gitter
		local gitter = part("Gitter", 0, 0, 0, 1.7, 1.05, 0.08, S.DUNKEL, "DiamondPlate", true)
		gitter.CFrame = lage * C.new(0, 0, 0.4)
		-- Kleines rotes Licht
		local led = part("Lämpchen", 0, 0, 0, 0.22, 0.22, 0.12, S.ROT_LED, "Neon", true)
		led.CFrame = lage * C.new(0.82, -0.46, 0.4)
		return kasten
	end

	-- Schultafel (8 Stück mit Tag Tafel und Attribut Raum)
	function S.tafel(x, y, z, breit, hoch, seite, aufschrift)
		local dreh = seite == "N" and 0 or (seite == "S" and pi or (seite == "W" and pi / 2 or -pi / 2))
		local lage = C.new(x, y, z) * C.Angles(0, dreh, 0)
		local blatt = part("Tafel", 0, 0, 0, breit, hoch, 0.18, S.TAFEL_GRUEN, "Slate", true)
		blatt.CFrame = lage
		blatt:AddTag("Tafel")
		blatt:SetAttribute("Raum", room.Name)
		-- Holzrahmen
		local rahmen = part("Tafelrahmen", 0, 0, 0, breit + 0.5, hoch + 0.5, 0.14, S.HOLZ_DUNKEL, "Wood", true)
		rahmen.CFrame = lage * C.new(0, 0, -0.05)
		-- Kreideablage
		local ablage = part("Kreideablage", 0, 0, 0, breit + 0.3, 0.18, 0.55, S.HOLZ_HELL, "Wood", true)
		ablage.CFrame = lage * C.new(0, -hoch / 2 - 0.16, 0.24)
		-- Kreide und Schwamm
		for k = 0, 2 do
			local kr = part("Kreide", 0, 0, 0, 0.38, 0.08, 0.08, S.KREIDE, "Concrete", true)
			kr.CFrame = lage * C.new(-breit * 0.25 + k * 0.6, -hoch / 2 - 0.02, 0.32) * C.Angles(0, k * 0.3, 0)
		end
		local schwamm = part("Schwamm", 0, 0, 0, 0.7, 0.32, 0.42, rgb(138, 122, 68), "Fabric", true)
		schwamm.CFrame = lage * C.new(breit * 0.22, -hoch / 2 + 0.08, 0.32)
		if aufschrift then
			local lbl = sign(blatt, aufschrift, "Back", false)
			lbl.TextColor3 = S.KREIDE
		end
		return blatt
	end

	-- Versteck-Schrank / Spind (12 Stück, LookVector zeigt aus der Tür in den Raum)
	-- dreh: 0 = schaut nach -Z (N), pi = schaut nach +Z (S), pi/2 = schaut nach -X (W), -pi/2 = schaut nach +X (O)
	function S.versteck(x, y, z, dreh, farbe, name)
		local lage = C.new(x, y + 3.9, z) * C.Angles(0, dreh, 0)
		local p = part(name or "VersteckSpind", 0, 0, 0, 4, 7.8, 3.4, farbe or S.SPIND_BLAU, "Metal")
		p.CFrame = lage
		p:AddTag("Versteck")
		p:SetAttribute("Raum", room.Name)
		-- Türblatt auf der Vorderseite (-Z im lokalen Raum, weil LookVector = -Z!)
		local alt = room
		local m = neu("Model", "Türblatt", p)
		m:SetAttribute("Dreht", true)
		room = m
		local scharnier = part("Drehpunkt", 0, 0, 0, 0.16, 7.4, 0.16, S.DUNKEL, "Metal", true)
		scharnier.CFrame = lage * C.new(-1.85, 0, -1.78)
		scharnier.Transparency = 1
		m.PrimaryPart = scharnier
		local tuer = part("Tür", 0, 0, 0, 3.7, 7.4, 0.22, farbe or S.SPIND_BLAU, "CorrodedMetal", true)
		tuer.CFrame = lage * C.new(0, 0, -1.78)
		for j = 0, 2 do
			local schlitz = part("Lüftung", 0, 0, 0, 2.2, 0.12, 0.06, S.DUNKEL, "Metal", true)
			schlitz.CFrame = lage * C.new(0, 2.0 + j * 0.42, -1.91)
		end
		local griff = part("Griff", 0, 0, 0, 0.16, 0.85, 0.2, S.MESSING, "Metal", true)
		griff.CFrame = lage * C.new(1.3, 0, -1.96)
		room = alt
		return p
	end

	-- Schulstuhl oder Flurbank mit Tag Sitz
	function S.stuhl(x, y, z, dreh, farbe)
		local lage = C.new(x, y, z) * C.Angles(0, dreh or 0, 0)
		local holz = farbe or S.HOLZ_HELL
		local sitz = part("Sitz", 0, 0, 0, 2.0, 0.18, 1.9, holz, "Wood", true)
		sitz.CFrame = lage * C.new(0, 1.85, 0)
		sitz:AddTag("Sitz")
		sitz:SetAttribute("Raum", room.Name)
		local lehne = part("Lehne", 0, 0, 0, 1.95, 1.45, 0.16, holz, "Wood", true)
		lehne.CFrame = lage * C.new(0, 2.95, 0.88)
		for _, sx in { -0.82, 0.82 } do
			local b1 = part("Stuhlbein", 0, 0, 0, 0.14, 1.85, 0.14, S.STAHL, "Metal", true)
			b1.CFrame = lage * C.new(sx, 0.925, -0.82)
			local b2 = part("Stuhlbein", 0, 0, 0, 0.14, 3.6, 0.14, S.STAHL, "Metal", true)
			b2.CFrame = lage * C.new(sx, 1.8, 0.82)
		end
		return sitz
	end

	function S.flurbank(x, y, z, dreh, laenge)
		local lang = laenge or 6.4
		local lage = C.new(x, y, z) * C.Angles(0, dreh or 0, 0)
		local platte = part("Bank", 0, 0, 0, lang, 0.25, 1.8, S.HOLZ_HELL, "WoodPlanks", false)
		platte.CFrame = lage * C.new(0, 1.75, 0)
		platte:AddTag("Sitz")
		platte:SetAttribute("Raum", room.Name)
		for _, sx in { -lang * 0.38, lang * 0.38 } do
			local fuss = part("Bankfuß", 0, 0, 0, 0.35, 1.65, 1.5, S.STAHL, "Metal", false)
			fuss.CFrame = lage * C.new(sx, 0.825, 0)
		end
		return platte
	end

	-- Deckenlampe (Leuchtstoffröhre). Lichter sind strikt begrenzt (max 40 gesamt, max 12 mit Schatten).
	function S.leuchte(x, y, z, decke, mitLicht, schatten, farbe, schief)
		local lage = C.new(x, y, z) * C.Angles(0, 0, schief or 0)
		local kasten = part("Leuchte", 0, 0, 0, 4.2, 0.24, 0.9, rgb(84, 88, 84), "Metal", true)
		kasten.CFrame = lage * C.new(0, 0.14, 0)
		local roehre = part(
			"Röhre",
			0,
			0,
			0,
			3.8,
			0.18,
			0.22,
			mitLicht and rgb(200, 212, 192) or rgb(118, 122, 114),
			mitLicht and "Neon" or "SmoothPlastic",
			true
		)
		roehre.CFrame = lage * C.new(0, -0.06, 0)
		if decke - y > 0.6 then
			for _, sx in { -1.6, 1.6 } do
				local o = (lage * C.new(sx, 0.24, 0)).Position
				w.strecke("Halter", o.X, o.Y, o.Z, x + sx, decke, z, 0.06, S.DUNKEL, "Metal", true)
			end
		end
		if mitLicht then
			local l = neu("PointLight", "Licht", roehre)
			l.Color = farbe or rgb(214, 228, 206)
			l.Range = 24
			l.Brightness = 0.55
			l.Enabled = true
			l.Shadows = schatten == true
			l:AddTag("Lampe")
		end
		return roehre
	end

	-- Marken-Helfer
	function S.marke(tag, x, y, z, ziel)
		local p = mark(tag, x, z, y)
		p:SetAttribute("Raum", room.Name)
		if ziel then
			p.CFrame = C.lookAt(V(x, y, z), V(ziel[1], y, ziel[2]))
		end
		return p
	end

	function S.monsterwege(liste, y)
		for _, v in liste do
			S.marke("MonsterWeg", v[1], (v[3] or y or 0) + 3, v[2])
		end
	end

	return S
end
