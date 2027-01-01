-- Gemeinsame Bauhelfer für Hasans Kirmes.
-- Benutzt die vorhandenen Werkzeuge aus karte/ ohne sie zu ändern.
local r = require("@lune/roblox")
local V, C, E = r.Vector3.new, r.CFrame, r.Enum
local rgb = r.Color3.fromRGB
local pi, sin, cos = math.pi, math.sin, math.cos

return function(map)
	local room

	local FARBE = {
		asphalt = rgb(38, 37, 40),
		kies = rgb(58, 52, 46),
		pflaster = rgb(62, 58, 54),
		rost = rgb(118, 62, 40),
		eisen = rgb(44, 48, 48),
		dunkel = rgb(22, 20, 22),
		holz = rgb(78, 50, 33),
		holzAlt = rgb(56, 38, 28),
		rot = rgb(94, 24, 22),
		rotHell = rgb(128, 36, 30),
		elfenbein = rgb(156, 140, 112),
		messing = rgb(146, 114, 58),
		goldAlt = rgb(164, 130, 64),
		blauGrau = rgb(52, 66, 76),
		ocker = rgb(134, 98, 52),
		gruenAlt = rgb(44, 66, 56),
		maskeHolz = rgb(186, 166, 134),
		maskeDunkel = rgb(14, 11, 10),
		spiegel = rgb(26, 30, 36),
		gluehWarm = rgb(255, 192, 118),
		gluehKalt = rgb(166, 198, 222),
		gluehRot = rgb(210, 68, 48),
		glas = rgb(68, 78, 78),
	}

	local function neu(kind, name, parent)
		local inst = r.Instance.new(kind)
		inst.Name = name
		inst.Parent = parent or room or map
		return inst
	end

	local function setzeRaum(ziel)
		room = ziel or room
		return room
	end

	local function neuesModell(name, parent)
		local m = neu("Model", name, parent or map)
		room = m
		return m
	end

	local function part(name, x, y, z, w, h, d, color, mat, decor)
		local p = neu("Part", name, room)
		p.Size = V(w, h, d)
		p.CFrame = C.new(x, y, z)
		p.Anchored = true
		p.Material = E.Material[mat or "Metal"]
		p.Color = color or FARBE.eisen
		p.TopSurface = E.SurfaceType.Smooth
		p.BottomSurface = E.SurfaceType.Smooth
		if decor then
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
		end
		return p
	end

	local function wedge(name, x, y, z, w, h, d, color, mat, decor)
		local p = neu("WedgePart", name, room)
		p.Size = V(w, h, d)
		p.CFrame = C.new(x, y, z)
		p.Anchored = true
		p.Material = E.Material[mat or "Wood"]
		p.Color = color or FARBE.holz
		if decor then
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
		end
		return p
	end

	local function pipe(x, y, z, len, rad, axis, color, mat, decor)
		local p = part("Rohr", x, y, z, len, rad, rad, color or FARBE.rost, mat or "CorrodedMetal", decor ~= false)
		p.Shape = E.PartType.Cylinder
		p.CFrame *= C.Angles(0, axis == "z" and pi / 2 or 0, axis == "y" and pi / 2 or 0)
		return p
	end

	local function sign(p, txt, face, lit, farbe)
		local gui = neu("SurfaceGui", "Aufschrift", p)
		gui.Face = E.NormalId[face or "Back"]
		local breite = math.max(p.Size.X, p.Size.Z)
		gui.CanvasSize = r.Vector2.new(600, math.max(60, math.floor(600 * p.Size.Y / math.max(breite, 0.1))))
		gui.LightInfluence = lit and 0 or 0.85
		local l = neu("TextLabel", "Text", gui)
		l.Size = r.UDim2.fromScale(1, 1)
		l.BackgroundTransparency = 1
		l.TextColor3 = farbe or FARBE.elfenbein
		l.TextScaled = true
		l.Text = txt
		return gui
	end

	local function light(p, color, range, brightness, schatten, spotSeite, spotWinkel)
		local art = spotSeite and "SpotLight" or "PointLight"
		local l = neu(art, spotSeite and "Strahler" or "Licht", p)
		l.Color = color or FARBE.gluehWarm
		l.Range = range or 24
		l.Brightness = brightness or 1.0
		l.Shadows = schatten == true
		l.Enabled = true
		if spotSeite then
			l.Face = E.NormalId[spotSeite]
			l.Angle = spotWinkel or 75
		end
		return l
	end

	local function mark(tag, x, z, y, attrs)
		local p = part(tag, x, y or 3, z, 0.4, 0.4, 0.4, FARBE.elfenbein, "SmoothPlastic", true)
		p.Transparency = 1
		p.CastShadow = false
		p:AddTag(tag)
		p:SetAttribute("Raum", room and room.Name or "")
		if attrs then
			for k, v in attrs do
				p:SetAttribute(k, v)
			end
		end
		return p
	end

	local bau = {
		part = part,
		pipe = pipe,
		neu = neu,
		sign = sign,
		light = function(p, on)
			return light(p, FARBE.gluehWarm, 24, on and 0.7 or 1.2, false)
		end,
		mark = mark,
		map = map,
		raum = setzeRaum,
	}

	local w = require("../anbauwerkzeug")(bau)
	local rw = require("../raumwerk")(bau, w)

	-- Drehbares Untermodell mit Attribut Dreht = true und gesetztem Drehpunkt (PrimaryPart)
	local function drehmodell(name, x, y, z, achse, parent)
		local alt = room
		local m = neuesModell(name, parent or alt)
		m:SetAttribute("Dreht", true)
		m:SetAttribute("Achse", achse or "y")
		local pivot = part("Drehpunkt", x, y, z, 0.5, 0.5, 0.5, FARBE.eisen, "Metal", true)
		pivot.Transparency = 1
		pivot.CastShadow = false
		m.PrimaryPart = pivot
		return m, alt
	end

	-- Stelle für ein 3D-Teil aus modelle_kirmes/: einfache Ersatzteile und ein unsichtbarer „Platz“ mit Größe und Lage.
	-- `lage` ist der Ursprung der Skulptur. Der Platz stößt nie an, feste Ersatzteile bleiben später als Hindernis stehen.
	local MASSE = require("./masse")
	local function bauteil(name, lage, ersatz, skal, gruppenname)
		local alt = room
		local m = MASSE[name]
		assert(m, "3D-Teil ohne Maße: " .. name)
		skal = skal or 1
		local g = neuesModell(gruppenname or name, alt)
		g:SetAttribute("Bauteil", name)
		local s, o = m.groesse, m.mitte
		local p = part("Platz", 0, 0, 0, s[1] * skal, s[2] * skal, s[3] * skal, FARBE.holzAlt, "Wood", true)
		p.CFrame = lage * C.new(o[1] * skal, o[2] * skal, o[3] * skal)
		p.Transparency = 1
		p.CastShadow = false
		if ersatz then
			ersatz(g, lage)
		end
		room = alt
		return g, p
	end

	-- Echte Pappfigur als Zier-/Deckungsobjekt (Attribut Nr 1..16)
	local function pappfigur(nr, x, z, dreh)
		local alt = room
		local g = neuesModell("Pappfigur_" .. nr, alt)
		local lage = C.new(x, 0, z) * C.Angles(0, dreh or 0, 0)
		local fuss = part("Standfuss", 0, 0.06, 0, 2, 0.12, 1.3, FARBE.holzAlt, "WoodPlanks")
		fuss.CFrame = lage * C.new(0, 0.06, -0.35)
		fuss:AddTag("Pappfigur")
		fuss:SetAttribute("Nr", nr)
		fuss:SetAttribute("Raum", alt and alt.Name or "")
		fuss.CanQuery = true
		-- 3D-Teil aus drei Sorten, leicht verschieden groß; bis zum Hochladen eine einfache Silhouette
		local sorte = ({ "PappMann", "PappKind", "PappFrau" })[nr % 3 + 1]
		bauteil(sorte, lage * C.new(0, 0.02, 0), function()
			-- Pappscheibe (flache Silhouette eines Jahrmarkt-Besuchers mit Maske)
			local koerper = part("Silhouette", 0, 0, 0, 2.0, 3.8, 0.16, w.ton(FARBE.elfenbein, 0.15), "Wood", true)
			koerper.CFrame = lage * C.new(0, 2.1, 0)
			local kopf = part("Kopf", 0, 0, 0, 1.2, 1.35, 0.18, FARBE.maskeHolz, "Wood", true)
			kopf.CFrame = lage * C.new(0, 4.55, 0)
			for _, i in { -1, 1 } do
				local auge = part("Auge", 0, 0, 0, 0.22, 0.26, 0.22, FARBE.maskeDunkel, "SmoothPlastic", true)
				auge.CFrame = lage * C.new(i * 0.26, 4.68, 0.02)
			end
			local mund = part("Mund", 0, 0, 0, 0.56, 0.14, 0.22, FARBE.maskeDunkel, "SmoothPlastic", true)
			mund.CFrame = lage * C.new(0, 4.22, 0.02)
			-- Stütze hinten
			local stuetze = w.strecke("Stuetze", 0, 0, 0, 0, 0, 0, 0.12, FARBE.holzAlt, "Wood", false, true)
			stuetze.Size = V(0.14, 2.6, 0.14)
			stuetze.CFrame = lage * C.new(0, 1.25, -0.55) * C.Angles(0.36, 0, 0)
		end, 0.96 + (nr * 7 % 5) * 0.025)
		room = alt
		return g
	end

	-- Versteck-Häuschen / Schrank im Kirmes-Stil (immer mit Tag Versteck)
	local function versteck(name, x, z, dreh, farbe)
		local alt = room
		local lage = C.new(x, 0, z) * C.Angles(0, dreh or 0, 0)
		local p = part(name or "Versteckbude", 0, 0, 0, 4.2, 7.6, 3.6, farbe or FARBE.rot, "Wood")
		p.CFrame = lage * C.new(0, 3.8, 0)
		p:AddTag("Versteck")
		p:SetAttribute("Raum", alt and alt.Name or "")
		-- Ziertür / Vorhang vorn
		local tuer = part("Vorhang", 0, 0, 0, 3.4, 6.8, 0.2, FARBE.elfenbein, "Fabric", true)
		tuer.CFrame = lage * C.new(0, 3.5, 1.85)
		local dach = part("Dachkappe", 0, 0, 0, 4.8, 0.5, 4.2, FARBE.holzAlt, "Wood", true)
		dach.CFrame = lage * C.new(0, 7.8, 0)
		room = alt
		return p
	end

	-- Fluchtpfeil auf dem Boden, unsichtbar bis zum Finale (die Spielregeln blenden ihn ein, Attribut Finale)
	-- (weist von Riesenrad -> Karussell -> Haupttor)
	local function fluchtpfeil(x, z, zielX, zielZ)
		local lage = C.lookAt(V(x, 0.24, z), V(zielX, 0.24, zielZ))
		local p = part("Fluchtpfeil", x, 0.24, z, 1.4, 0.06, 2.2, FARBE.goldAlt, "SmoothPlastic", true)
		p.CFrame = lage
		p.Transparency = 1
		p.CastShadow = false
		p:SetAttribute("Finale", true)
		p:AddTag("Fluchtpfeil")
		p:SetAttribute("Raum", room and room.Name or "")
		-- Spitze
		local spitze = part("Pfeilspitze", 0, 0, 0, 2.2, 0.06, 0.8, FARBE.goldAlt, "SmoothPlastic", true)
		spitze.CFrame = lage * C.new(0, 0, -0.9)
		spitze.Transparency = 1
		spitze.CastShadow = false
		return p
	end

	-- Geschnitzte, unheimliche Holzmaske (Vorderseite +Z)
	local function holzmaske(lage, skal, schief, parent)
		local alt = room
		if parent then
			room = parent
		end
		local g = skal or 1
		local base = lage * C.Angles(0, 0, schief or 0)
		local holz = rgb(168, 148, 118)
		local schatten = rgb(12, 9, 8)
		-- Schmale ovale Grundplatte + leicht spitzes Kinn
		local kopf = w.ei("Maske", 0, 0, 0, 1.24 * g, 1.72 * g, 0.42 * g, holz, "Wood")
		kopf.CFrame = base
		local kinn = w.ei("Maskenkinn", 0, 0, 0, 0.86 * g, 0.72 * g, 0.38 * g, holz, "Wood")
		kinn.CFrame = base * C.new(0, -0.52 * g, -0.01 * g)
		-- Schmale Nase als geschnitzter Grat
		local nase = part("Maskennase", 0, 0, 0, 0.16 * g, 0.56 * g, 0.22 * g, rgb(146, 126, 98), "Wood", true)
		nase.CFrame = base * C.new(0, -0.04 * g, 0.2 * g) * C.Angles(-0.18, 0, 0)
		-- Tief liegende, leicht schräg gestellte leere Augenhöhlen
		for _, i in { -1, 1 } do
			local auge = w.ei("Maskenauge", 0, 0, 0, 0.32 * g, 0.44 * g, 0.16 * g, schatten, "SmoothPlastic")
			auge.CFrame = base * C.new(i * 0.28 * g, 0.2 * g, 0.18 * g) * C.Angles(0, 0, i * -0.14)
		end
		-- Schmaler geschnitzter Grinsmund
		local mund = part("Maskenmund", 0, 0, 0, 0.62 * g, 0.11 * g, 0.16 * g, schatten, "SmoothPlastic", true)
		mund.CFrame = base * C.new(0, -0.44 * g, 0.18 * g)
		for _, i in { -1, 1 } do
			local ecke = part("Mundwinkel", 0, 0, 0, 0.24 * g, 0.09 * g, 0.15 * g, schatten, "SmoothPlastic", true)
			ecke.CFrame = base * C.new(i * 0.34 * g, -0.37 * g, 0.16 * g) * C.Angles(0, 0, i * 0.48)
		end
		-- Feiner dunkler Riss über die Stirn
		local riss = part("Maskenriss", 0, 0, 0, 0.05 * g, 0.55 * g, 0.12 * g, rgb(58, 44, 34), "Wood", true)
		riss.CFrame = base * C.new(0.18 * g, 0.54 * g, 0.17 * g) * C.Angles(0, 0, 0.24)
		room = alt
		return kopf
	end

	return {
		FARBE = FARBE,
		neu = neu,
		setzeRaum = setzeRaum,
		neuesModell = neuesModell,
		part = part,
		wedge = wedge,
		pipe = pipe,
		sign = sign,
		light = light,
		mark = mark,
		bau = bau,
		w = w,
		rw = rw,
		drehmodell = drehmodell,
		bauteil = bauteil,
		MASSE = MASSE,
		pappfigur = pappfigur,
		versteck = versteck,
		fluchtpfeil = fluchtpfeil,
		holzmaske = holzmaske,
		sin = sin,
		cos = cos,
		pi = pi,
	}
end
