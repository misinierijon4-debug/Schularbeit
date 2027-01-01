-- Aufzug 3, Roans Nachsitzen: alte Schultür in einer Tafelwand, Kreidestriche über den Ziegeln, Kinderstuhl davor.
-- Ergebnis: Teile, die sich in den Pfützen spiegeln.
local r = require("@lune/roblox")
local C, E, rgb = r.CFrame, r.Enum, r.Color3.fromRGB
local TAFEL, RAHMEN = rgb(30, 52, 42), rgb(94, 62, 36)
local HOLZ, KREIDE = rgb(116, 78, 44), rgb(232, 232, 224)
local MESSING, DUNKEL = rgb(186, 146, 78), rgb(34, 32, 30)

return function(h, x, FZ)
	local zier, part, pipe, dreh, rolle = h.zier, h.part, h.pipe, h.dreh, h.rolle
	local ton = h.ton
	local spiegel = {}
	local function merke(p)
		table.insert(spiegel, p)
		return p
	end

	-- Tafelwand um die Öffnung, mit Holzrahmen und Kreideablage
	local TZ = FZ + 0.45
	for _, i in { -1, 1 } do
		local sx = x + i * 6.1
		merke(zier("Tafelwand", sx, 6.2, TZ, 2.2, 12.4, 0.35, TAFEL, "Slate"))
		zier("Tafelrahmen", sx + i * 1.15, 6.2, TZ + 0.14, 0.35, 12.8, 0.45, RAHMEN, "Wood")
		-- Alte Schultür-Einfassung innen
		zier("Türrahmen", x + i * 5.15, 5.5, TZ + 0.12, 0.55, 11.2, 0.6, HOLZ, "WoodPlanks")
		zier("Türband", x + i * 4.95, 2.2, TZ + 0.44, 0.45, 0.25, 0.12, MESSING, "Metal")
		zier("Türband", x + i * 4.95, 8.6, TZ + 0.44, 0.45, 0.25, 0.12, MESSING, "Metal")
	end
	merke(zier("Tafelwand", x, 11.8, TZ, 14.4, 1.8, 0.35, TAFEL, "Slate"))
	zier("Tafelrahmen", x, 12.75, TZ + 0.14, 14.9, 0.42, 0.5, RAHMEN, "Wood")
	zier("Türsturz", x, 11.05, TZ + 0.14, 10.9, 0.55, 0.65, HOLZ, "WoodPlanks")
	-- Kreideablage links und rechts mit Schwamm und Kreide
	for _, i in { -1, 1 } do
		local ax = x + i * 6.1
		zier("Kreideablage", ax, 3.1, TZ + 0.45, 2.1, 0.18, 0.55, RAHMEN, "Wood")
		zier("Kreide", ax - 0.3, 3.24, TZ + 0.52, 0.45, 0.1, 0.1, KREIDE, "SmoothPlastic")
	end
	zier("Schwamm", x - 5.6, 3.32, TZ + 0.5, 0.55, 0.28, 0.38, rgb(186, 152, 74), "Fabric")

	-- Kreidestriche, die über Tafel und Ziegel kriechen (wie von einem langen Finger gezogen)
	for i, v in
		{
			{ -7.5, 4.9, 1.6, 0.06 },
			{ -6.2, 5.1, 1.5, -0.04 },
			{ -7.8, 6.8, 1.2, 0.12 },
			{ 6.3, 5.4, 1.6, -0.08 },
			{ 7.6, 5.15, 1.4, 0.05 },
			{ 6.1, 7.3, 1.1, 0.09 },
			{ -2.4, 11.6, 2.2, -0.03 },
			{ 2.1, 11.9, 1.9, 0.04 },
		}
	do
		local strich = zier("Kreidestrich", x + v[1], v[2], TZ + 0.22, v[3], 0.09, 0.05, KREIDE, "SmoothPlastic")
		dreh(strich, 0, 0, v[4])
		strich.Transparency = i <= 6 and 0.15 or 0.25
	end
	-- Zwei lebendige Striche: Sie entstehen, wenn jemand näher kommt (client/Lobby.luau)
	for i, v in { { -6.1, 8.2, 1.5, 0.07 }, { 6.1, 8.6, 1.6, -0.05 } } do
		local lebend = zier("KreidestrichNeu", x + v[1], v[2], TZ + 0.24, v[3], 0.11, 0.05, KREIDE, "SmoothPlastic")
		dreh(lebend, 0, 0, v[4])
		lebend.Transparency = 1
		rolle(lebend, "Kreidestrich", i)
	end

	-- Kleiner Kinderstuhl seitlich vor der Tafel (niedrig, versperrt keine Sicht)
	local sx, sz = x + 6.4, FZ + 2.4
	local sitz = zier("Kinderstuhl", sx, 1.35, sz, 1.45, 0.14, 1.35, ton(HOLZ, 0.08), "Wood")
	dreh(sitz, 0, -0.35, 0)
	local lehne = zier("Stuhllehne", sx + 0.22, 2.3, sz - 0.56, 1.4, 0.72, 0.12, ton(HOLZ, 0.08), "Wood")
	dreh(lehne, 0, -0.35, 0)
	for _, bx in { -0.55, 0.55 } do
		for _, bz in { -0.5, 0.5 } do
			pipe(sx + bx, 0.68, sz + bz, 1.35, 0.12, "y", DUNKEL)
		end
	end
	-- Schiefertafel-Anzeige über dem Sturz
	h.anzeige({
		x = x,
		y = 14.5,
		z = TZ + 0.2,
		breit = 9,
		grund = TAFEL,
		rand = RAHMEN,
		schrift = KREIDE,
		stoff = "Slate",
	})
	-- Innen: dunkle Holzvertäfelung und kleine Kreidespuren
	for _, i in { -1, 1 } do
		zier("Holzsockel", x + i * 4.85, 2.1, FZ - 5.5, 0.16, 4.2, 9.6, HOLZ, "WoodPlanks")
	end
	if h.kabine then
		h.kabine:SetAttribute("Hell", 0.55)
		h.kabine.Color = rgb(220, 232, 214)
		h.kabine.Hoflicht.Color = rgb(206, 224, 198)
	end
	return spiegel
end
