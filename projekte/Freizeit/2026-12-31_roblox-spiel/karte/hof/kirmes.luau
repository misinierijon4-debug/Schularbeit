-- Aufzug 2, Hasans Kirmes: ein gestreiftes Zeltdach mit kaputten Glühbirnen, Kassenhäuschen und einem Zylinder am Haken.
-- Ergebnis: Teile, die sich in den Pfützen spiegeln.
local r = require("@lune/roblox")
local C, E, V, rgb = r.CFrame, r.Enum, r.Vector3.new, r.Color3.fromRGB
local pi, sin, cos = math.pi, math.sin, math.cos
local ROT, WEISS = rgb(150, 26, 22), rgb(206, 192, 164)
local GOLD, HOLZ, DUNKEL = rgb(190, 142, 60), rgb(84, 54, 34), rgb(20, 17, 17)
local AN, AUS = rgb(255, 196, 104), rgb(58, 48, 38)

return function(h, x, FZ)
	local zier, part, pipe, ei, dreh = h.zier, h.part, h.pipe, h.ei, h.dreh
	local w, zufall, ton = h.w, h.zufall, h.ton
	local spiegel = {}
	local function merke(p)
		table.insert(spiegel, p)
		return p
	end
	local function streifen(i, k)
		return ton(i % 2 == 0 and ROT or WEISS, k or 0.1)
	end
	-- Glühbirne mit Fassung. an = nil heißt zersprungen
	local function birne(bx, by, bz, an, gross)
		local g = gross or 0.42
		zier("Fassung", bx, by + g * 0.55, bz, g * 0.5, g * 0.5, g * 0.5, DUNKEL)
		if an == nil then
			ei("Scherbe", bx, by + g * 0.12, bz, g * 0.6, g * 0.4, g * 0.6, rgb(90, 84, 76), "Glass")
			return
		end
		local p = merke(ei("Glühbirne", bx, by, bz, g, g * 1.2, g, an and AN or AUS, an and "Neon" or "Glass"))
		p.CastShadow = false
		return p
	end

	------------------------------------------------------------------ Zeltdach
	local VORN = FZ + 5.6
	local N, BREIT = 13, 13.6
	local profil = { { FZ - 0.1, 16.1 }, { FZ + 2.3, 13.7 }, { VORN, 12.3 } }
	local s = BREIT / N
	for i = 0, N - 1 do
		local sx = x - BREIT / 2 + (i + 0.5) * s
		local hang = 0.35 * sin((i + 0.5) / N * pi) -- die Plane hängt in der Mitte durch
		for k = 1, 2 do
			local p, q = profil[k], profil[k + 1]
			if i == 9 and k == 2 then
				-- Hier ist die Bahn gerissen und hängt herunter
				local fetzen = zier("Fetzen", sx, 11.9, FZ + 2.8, s, 3.2, 0.1, streifen(i), "Fabric")
				dreh(fetzen, 0.25, 0, 0.08)
				continue
			end
			local von = V(sx, p[2] - (k == 2 and hang or 0), p[1])
			local bis = V(sx, q[2] - (k == 1 and hang or 0), q[1])
			local bahn = zier("Zeltbahn", 0, 0, 0, s + 0.02, 0.12, (bis - von).Magnitude + 0.1, streifen(i), "Fabric")
			bahn.CFrame = C.lookAt((von + bis) / 2, bis)
			merke(bahn)
		end
		-- Zacken vorn, unten rund
		local lang = zufall(0.9, 1.25)
		merke(zier("Volant", sx, 12.3 - lang / 2, VORN + 0.05, s - 0.03, lang, 0.1, streifen(i), "Fabric"))
		local rund = pipe(sx, 12.3 - lang, VORN + 0.05, 0.1, s - 0.03, "z", streifen(i))
		rund.Material = E.Material.Fabric
		merke(rund)
	end
	merke(zier("Goldkante", x, 12.35, VORN + 0.1, BREIT + 0.3, 0.3, 0.3, GOLD, "Metal"))
	for _, i in { -1, 1 } do
		-- Seitenwand unter dem Dach und herabhängende Plane
		local keil = h.neu("WedgePart", "Giebel", h.raum())
		keil.Size = V(0.1, 3.8, 5.6)
		keil.CFrame = C.new(x + i * 6.75, 14.2, FZ + 2.8) * C.Angles(0, pi, 0)
		keil.Anchored, keil.CanCollide, keil.CanTouch, keil.CanQuery = true, false, false, false
		keil.Color, keil.Material = ROT, E.Material.Fabric
		zier("Seitenplane", x + i * 6.75, 11.6, FZ + 2.8, 0.1, 1.6, 5.5, WEISS, "Fabric")
		-- Zeltstange mit Spirale und goldener Kugel
		local stange = pipe(x + i * 6.75, 6.6, VORN, 13.2, 0.5, "y", WEISS)
		stange.Material, stange.CanCollide = E.Material.Wood, true
		merke(stange)
		for k = 0, 6 do
			local band = pipe(x + i * 6.75, 1.1 + k * 1.75, VORN, 0.5, 0.56, "y", ROT)
			band.Material = E.Material.Fabric
			dreh(band, 0, 0.22, 0)
		end
		merke(ei("Kugel", x + i * 6.75, 13.5, VORN, 0.9, 0.9, 0.9, GOLD, "Metal"))
		-- Abspannseil bis zum Hering im Hof
		w.strecke("Seil", x + i * 6.75, 12.2, VORN, x + i * 8.1, 0.2, VORN + 4, 0.09, rgb(120, 104, 78), "Fabric", true)
		dreh(zier("Hering", x + i * 8.1, 0.35, VORN + 4, 0.18, 1, 0.18, HOLZ, "Wood"), 0.4, 0, 0)
	end

	------------------------------------------------------------------ Tafel mit Glühbirnen über dem Dach
	local TZ = VORN - 0.6
	local bogen = merke(pipe(x, 15.1, TZ - 0.1, 0.3, 6.4, "z", rgb(88, 20, 20)))
	bogen.Material = E.Material.WoodPlanks
	merke(pipe(x, 15.1, TZ - 0.2, 0.2, 7, "z", GOLD)).Material = E.Material.Metal
	h.anzeige({
		x = x,
		y = 14.9,
		z = TZ + 0.15,
		breit = 9.6,
		grund = rgb(74, 16, 18),
		rand = GOLD,
		schrift = rgb(255, 214, 128),
		stoff = "WoodPlanks",
	})
	for k = 0, 8 do -- Birnen auf dem Bogen, einige sind tot
		local f = pi * (0.12 + 0.76 * k / 8)
		local an: boolean? = k ~= 2 and k ~= 6
		if k == 5 then
			an = nil
		end
		birne(x + cos(f) * 3.28, 15.1 + sin(f) * 3.28, TZ + 0.2, an, 0.5)
	end
	-- Lichterkette am Dachrand, das rechte Ende ist abgerissen
	local vx, vy
	for k = 0, 10 do
		local bx = x - 6.4 + k * 1.16
		local by = 11.1 - 0.55 * math.abs(sin(k * pi / 3.34))
		if vx then
			w.strecke("Kabel", vx, vy + 0.35, VORN + 0.4, bx, by + 0.35, VORN + 0.4, 0.06, DUNKEL, "SmoothPlastic")
		end
		local an: boolean? = ({ [1] = true, [3] = true, [4] = true, [6] = true, [8] = true })[k] or false
		if k == 2 or k == 7 then
			an = nil
		end
		birne(bx, by, VORN + 0.4, an)
		vx, vy = bx, by
	end
	for k, v in
		{
			{ 5.9, 8.9, 0.5 },
			{ 6.1, 6.2, 0.9 },
			{ 5.8, 3.4, 1.4 },
			{ 6.6, 0.5, 2.3 },
			{ 7.7, 0.3, 3.8 },
			{ 7.2, 0.3, 5.6 },
		}
	do
		local bx, by, bz = x + v[1], v[2], VORN + v[3]
		w.strecke("Kabel", vx, vy + 0.35, VORN + (k == 1 and 0.4 or 0), bx, by + 0.2, bz, 0.06, DUNKEL, "SmoothPlastic")
		birne(bx, by, bz, k == 4 or k == 6)
		vx, vy = bx, by
	end

	------------------------------------------------------------------ Kassenhäuschen links
	local kx, kz = x - 4.1, FZ + 2.2
	part("Kasse", kx, 1.9, kz, 3.4, 3.8, 3.2, rgb(112, 24, 22), "WoodPlanks")
	merke(zier("Kassenrückwand", kx, 6, kz - 1.5, 3.4, 4.6, 0.2, rgb(70, 24, 22), "WoodPlanks"))
	for _, i in { -1, 1 } do
		merke(zier("Kassenpfosten", kx + i * 1.6, 6, kz + 1.45, 0.3, 4.6, 0.3, GOLD, "Wood"))
		zier("Kassenseite", kx + i * 1.62, 6, kz, 0.12, 4.4, 2.8, rgb(96, 24, 22), "WoodPlanks")
		for k = 0, 2 do -- weiße Felder vorn
			zier("Feldleiste", kx + i * 1.5, 0.75 + k * 1.15, kz + 1.64, 0.16, 1, 0.1, WEISS, "Wood")
		end
	end
	for k = 0, 4 do
		local leiste =
			zier("Kassenstreifen", kx - 1.3 + k * 0.65, 1.85, kz + 1.63, 0.32, 2.9, 0.08, WEISS, "WoodPlanks")
		leiste.Color = ton(WEISS, 0.15)
	end
	zier("Tresen", kx, 3.9, kz + 0.4, 3.9, 0.22, 3.2, HOLZ, "Wood")
	for k = 0, 4 do -- kleines Dach, gestreift
		local sx = kx - 1.56 + k * 0.78
		merke(dreh(zier("Kassendach", sx, 8.75, kz + 0.5, 0.78, 0.14, 4.4, streifen(k + 1), "Fabric"), 0.24, 0, 0))
		merke(zier("Kassenvolant", sx, 7.9, kz + 2.62, 0.76, 0.6, 0.1, streifen(k + 1), "Fabric"))
	end
	h.schrift(
		zier("Kassenschild", kx, 7.15, kz + 1.66, 2.9, 0.85, 0.12, rgb(44, 14, 14), "Wood"),
		"KASSE",
		"Back",
		rgb(255, 214, 128)
	)
	-- Drin: Rollladen halb herunter, Kartenrolle, Klingel, eine Hand breit Dunkel
	zier("Rollladen", kx, 6, kz + 1.35, 2.9, 1.5, 0.1, rgb(96, 84, 64), "WoodPlanks")
	zier("Kassendunkel", kx, 4.7, kz + 0.9, 2.9, 1.6, 0.1, rgb(6, 4, 4), "SmoothPlastic")
	pipe(kx - 0.9, 4.3, kz + 1.6, 0.5, 0.6, "x", rgb(214, 168, 120)).Material = E.Material.Fabric
	local zunge = { { 0, 3.3, 0.25 }, { 0.1, 2.3, 0.32 }, { -0.05, 1.3, 0.3 } }
	for _, v in zunge do -- die Karten hängen bis zum Boden
		dreh(
			zier("Karten", kx - 0.9 + v[1], v[2], kz + 1.7 + v[3], 0.34, 1.05, 0.03, rgb(214, 168, 120), "Fabric"),
			v[1],
			0,
			v[1]
		)
	end
	ei("Klingel", kx + 0.9, 4.15, kz + 1.5, 0.55, 0.42, 0.55, GOLD, "Metal")

	------------------------------------------------------------------ Hinter dem Gitter: Vorhang und ein stilles Karussellpferd
	for _, i in { -1, 1 } do
		for k = 0, 4 do
			local falte = pipe(
				x + i * (4.9 - k * 0.55),
				5.4,
				FZ - 2.2 - (k % 2) * 0.3,
				10.8,
				0.8,
				"y",
				ton(rgb(108, 16, 20), 0.2)
			)
			falte.Material = E.Material.Fabric
		end
	end
	zier("Vorhangkante", x, 10.4, FZ - 2, 10, 1.3, 0.5, rgb(96, 14, 18), "Fabric")
	for k = 0, 8 do
		zier("Zeltwand", x - 4.9 + k * 1.22, 5.5, FZ - 10.6, 1.22, 11, 0.1, streifen(k, 0.05), "Fabric")
	end
	local px, pz = x + 0.9, FZ - 5.6
	merke(pipe(px, 5.5, pz, 11, 0.24, "y", GOLD)).Material = E.Material.Metal
	local FELL = rgb(126, 116, 104)
	merke(ei("Pferd", px, 4.1, pz, 3.5, 1.5, 1.2, FELL))
	dreh(merke(ei("Pferd", px - 1.6, 5.2, pz, 1, 2.5, 0.8, FELL)), 0, 0, 0.5)
	dreh(merke(ei("Pferd", px - 2.5, 6, pz, 1.7, 0.75, 0.65, FELL)), 0, 0, 0.5)
	for k, v in { { -1.2, -0.3, 0.7 }, { -0.9, 0.3, -0.5 }, { 1.2, -0.3, -0.6 }, { 1.4, 0.3, 0.45 } } do
		dreh(ei("Pferd", px + v[1], 2.9 - k % 2 * 0.1, pz + v[2], 0.45, 1.9, 0.45, FELL), 0, 0, v[3])
	end
	dreh(ei("Schweif", px + 2, 3.9, pz, 0.5, 2, 0.4, rgb(50, 34, 28)), 0, 0, 0.5)
	for k = 0, 3 do
		dreh(ei("Mähne", px - 1.15 - k * 0.22, 4.9 + k * 0.42, pz, 0.6, 0.7, 0.35, rgb(50, 34, 28)), 0, 0, 0.5)
	end
	zier("Sattel", px + 0.1, 4.8, pz, 1.2, 0.35, 1.25, ROT, "Fabric")

	------------------------------------------------------------------ Der Zylinder am Haken. Der Client dreht ihn
	local hx, hy, hz = x + 3.9, 8.2, VORN - 1.3
	w.strecke("Haken", hx, 12.4, hz, hx, hy + 1.5, hz, 0.1, rgb(60, 56, 52), "Metal", true)
	local hut = h.neu("Model", "Zylinder", h.raum())
	local vorher = h.raum()
	h.raum(hut)
	local SAMT = rgb(52, 46, 60)
	local krempe = pipe(hx, hy, hz, 0.14, 2.7, "y", SAMT)
	ei("Hutkante", hx, hy + 0.02, hz, 2.9, 0.26, 2.5, SAMT, "Fabric")
	pipe(hx, hy + 1, hz, 1.9, 1.6, "y", SAMT)
	pipe(hx, hy + 1.95, hz, 0.12, 1.74, "y", SAMT)
	pipe(hx, hy + 0.35, hz, 0.45, 1.66, "y", ROT)
	dreh(
		zier("Karte", hx + 0.5, hy + 0.75, hz + 0.72, 0.55, 0.85, 0.04, rgb(226, 214, 186), "SmoothPlastic"),
		-0.1,
		0.6,
		-0.25
	)
	for _, o in hut:GetChildren() do
		if o.ClassName == "Part" and o.Name == "Rohr" then
			o.Material = E.Material.Fabric
		end
		merke(o)
	end
	hut.PrimaryPart = krempe
	hut:SetAttribute("Rolle", "Hut")
	h.raum(vorher)

	------------------------------------------------------------------ Was in den Hof quillt: Konfetti, Karten, ein Ball, eine Plane
	local BUNT = { ROT, GOLD, rgb(36, 92, 112), WEISS, rgb(60, 110, 62) }
	for k = 1, 44 do
		local f, d = zufall(-0.2, pi + 0.2), zufall(1, 9)
		local p = zier(
			"Konfetti",
			x + cos(f) * d,
			0.09,
			VORN + 0.5 + sin(f) * d * 0.75,
			0.26,
			0.03,
			0.2,
			ton(BUNT[k % 5 + 1], 0.2),
			"SmoothPlastic"
		)
		dreh(p, zufall(-0.25, 0.25), zufall(0, 6), zufall(-0.25, 0.25))
		p.CastShadow = false
	end
	for _ = 1, 7 do
		local p = zier(
			"Eintrittskarte",
			x + zufall(-5, 6),
			0.1,
			VORN + zufall(0.5, 6),
			0.75,
			0.03,
			0.36,
			rgb(214, 168, 120),
			"Fabric"
		)
		dreh(p, zufall(-0.1, 0.1), zufall(0, 6), zufall(-0.1, 0.1))
	end
	local bx, bz = x + 5, VORN + 3
	merke(ei("Ball", bx, 0.85, bz, 1.7, 1.7, 1.7, WEISS, "SmoothPlastic"))
	for k = 0, 2 do
		dreh(
			ei("Ballstreifen", bx, 0.85, bz, 0.55, 1.74, 1.74, k == 1 and rgb(36, 92, 112) or ROT, "SmoothPlastic"),
			0.3,
			k * pi / 3,
			0.2
		)
	end
	-- Warmes Licht unter dem Dach
	local kern = h.kabine
	kern.Size, kern.CFrame, kern.Color = V(0.5, 0.5, 0.5), C.new(x + 0.8, 11.3, FZ + 3.4), AN
	kern.Hoflicht.Color, kern.Hoflicht.Range = rgb(255, 172, 110), 22
	kern:SetAttribute("Hell", 2.1)
	return spiegel
end
