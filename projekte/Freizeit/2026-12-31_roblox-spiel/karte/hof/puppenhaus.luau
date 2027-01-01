-- Aufzug 4, Ritas Puppenhaus: vergilbte Puppenhausfassade mit Giebel, winziger Haustür, Spitzengardine und Licht.
-- Ergebnis: Teile, die sich in den Pfützen spiegeln.
local r = require("@lune/roblox")
local C, E, V, rgb = r.CFrame, r.Enum, r.Vector3.new, r.Color3.fromRGB
local PUTZ, ROSA = rgb(198, 184, 168), rgb(154, 112, 116)
local DACH, HOLZ = rgb(62, 48, 56), rgb(118, 90, 74)
local SPITZE, WARM = rgb(236, 228, 214), rgb(255, 214, 146)
local DUNKEL, GOLD = rgb(36, 28, 30), rgb(196, 158, 90)

return function(h, x, FZ)
	local zier, dreh, rolle = h.zier, h.dreh, h.rolle
	local spiegel = {}
	local function merke(p)
		table.insert(spiegel, p)
		return p
	end

	local TZ = FZ + 0.55
	-- Puppenhausfassade seitlich und oberhalb des Aufzugs
	for _, i in { -1, 1 } do
		merke(zier("Puppenwand", x + i * 6.05, 6.2, TZ, 2.2, 12.4, 0.45, PUTZ, "WoodPlanks"))
		zier("Eckleiste", x + i * 7.15, 6.2, TZ + 0.14, 0.35, 12.6, 0.55, SPITZE, "Wood")
		zier("Türleiste", x + i * 5.05, 5.5, TZ + 0.12, 0.45, 11.2, 0.55, ROSA, "Wood")
	end
	merke(zier("Puppenwand", x, 11.8, TZ, 14.3, 1.8, 0.45, PUTZ, "WoodPlanks"))
	zier("Gesims", x, 12.75, TZ + 0.2, 14.8, 0.4, 0.7, SPITZE, "Wood")
	-- Kleiner Puppenhaus-Giebel oben drauf
	for _, i in { -1, 1 } do
		local keil = h.neu("WedgePart", "Puppendach", h.raum())
		keil.Size = V(0.55, 3.2, 7.6)
		keil.CFrame = C.new(x + i * 3.8, 14.5, TZ + 0.15) * C.Angles(0, i < 0 and math.pi / 2 or -math.pi / 2, 0)
		keil.Anchored, keil.CanCollide, keil.CanTouch, keil.CanQuery = true, false, false, false
		keil.Color, keil.Material = DACH, E.Material.Slate
		merke(keil)
		local ortgang = zier("Dachkante", x + i * 3.8, 14.6, TZ + 0.48, 8.2, 0.32, 0.35, SPITZE, "Wood")
		dreh(ortgang, 0, 0, -i * 0.4)
	end

	-- Viel zu kleine Haustür links an der Fassade (Puppenmaßstab)
	local dx = x - 6.05
	zier("Zwergtür", dx, 2.35, TZ + 0.28, 1.75, 4.3, 0.18, ROSA, "Wood")
	zier("Zwergrahmen", dx, 4.55, TZ + 0.32, 1.95, 0.2, 0.24, SPITZE, "Wood")
	zier("Zwergknauf", dx + 0.55, 2.15, TZ + 0.42, 0.2, 0.2, 0.2, GOLD, "Metal")
	zier("Zwergfenster", dx, 3.45, TZ + 0.39, 0.85, 0.9, 0.08, rgb(42, 34, 38), "Glass")

	-- Fenster mit Spitzengardine und warmem Innenlicht (geht aus, wenn man näher kommt)
	for nr, fx in { x - 6.05, x + 6.05 } do
		local fy = nr == 1 and 8.2 or 6.6
		local glas = merke(zier("Puppenlicht", fx, fy, TZ + 0.26, 1.45, 2.2, 0.12, WARM, "Neon"))
		rolle(glas, "Puppenlicht", nr)
		-- Spitzengardine (zwei geraffte Seitenbahnen + Querband)
		for _, s in { -1, 1 } do
			local gardine = zier("Gardine", fx + s * 0.46, fy + 0.08, TZ + 0.36, 0.48, 2.0, 0.08, SPITZE, "Fabric")
			dreh(gardine, 0, 0, s * 0.08)
		end
		zier("GardineOben", fx, fy + 0.92, TZ + 0.38, 1.48, 0.36, 0.08, SPITZE, "Fabric")
		-- Fensterrahmen und Sprossen
		for _, s in { -1, 1 } do
			zier("Fensterrahmen", fx + s * 0.78, fy, TZ + 0.36, 0.14, 2.38, 0.18, HOLZ, "Wood")
			zier("Fensterrahmen", fx, fy + s * 1.15, TZ + 0.36, 1.7, 0.14, 0.18, HOLZ, "Wood")
		end
		zier("Sprosse", fx, fy, TZ + 0.4, 1.45, 0.08, 0.08, DUNKEL, "Wood")
		zier("Sprosse", fx, fy, TZ + 0.4, 0.08, 2.2, 0.08, DUNKEL, "Wood")
	end

	-- Anzeige mit vergoldetem Puppenhaus-Rahmen
	h.anzeige({
		x = x,
		y = 14.3,
		z = TZ + 0.55,
		breit = 9,
		grund = rgb(72, 46, 54),
		rand = GOLD,
		schrift = SPITZE,
		stoff = "Wood",
	})
	-- Innen: verblasste Blümchentapete (einfarbige Holzleisten)
	for _, i in { -1, 1 } do
		zier("Tapete", x + i * 4.85, 5.5, FZ - 5.5, 0.14, 10.6, 9.6, rgb(124, 96, 102), "Fabric")
	end
	if h.kabine then
		h.kabine:SetAttribute("Hell", 0.55)
		h.kabine.Color = rgb(255, 224, 186)
		h.kabine.Hoflicht.Color = rgb(255, 206, 152)
	end
	return spiegel
end
