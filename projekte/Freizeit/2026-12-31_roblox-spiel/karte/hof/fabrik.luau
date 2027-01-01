-- Aufzug 1, Choco-Alans Fabrik: ein rostiger Lastenaufzug mit Seilrad und Gegengewicht. Schokolade läuft über die
-- Schwelle bis in den Hof. Ergebnis: Teile, die sich in den Pfützen spiegeln.
local r = require("@lune/roblox")
local C, E, rgb = r.CFrame, r.Enum, r.Color3.fromRGB
local pi, sin, cos = math.pi, math.sin, math.cos
local ROST, ALT, EISEN = rgb(126, 68, 42), rgb(88, 52, 38), rgb(66, 66, 64)
local KAKAO, DUNKEL, GELB = rgb(74, 48, 29), rgb(22, 20, 19), rgb(190, 132, 34)

return function(h, x, FZ)
	local zier, part, pipe, ei, dreh = h.zier, h.part, h.pipe, h.ei, h.dreh
	local w, a, zufall, ton = h.w, h.a, h.zufall, h.ton
	local spiegel = {}
	local function merke(p)
		table.insert(spiegel, p)
		return p
	end
	local VORN = FZ + 2.6 -- Ebene des Stahlgerüsts
	local OBEN = 16.6

	-- Gerüst aus genieteten Trägern, steht vor der Mauer
	for _, i in { -1, 1 } do
		local sx = x + i * 6.1
		merke(part("Stütze", sx, OBEN / 2, VORN, 0.34, OBEN, 1.3, ROST, "CorrodedMetal"))
		for _, k in { -1, 1 } do
			merke(zier("Flansch", sx, OBEN / 2, VORN + k * 0.66, 1.25, OBEN, 0.16, ton(ROST, 0.12), "CorrodedMetal"))
		end
		for k = 0, 9 do
			for _, q in { -0.42, 0.42 } do
				ei("Niete", sx + q, 0.9 + k * 1.72, VORN + 0.76, 0.24, 0.24, 0.16, rgb(140, 92, 62), "Metal")
			end
		end
		part("Fundament", sx, 0.35, VORN, 2.3, 0.7, 2.5, rgb(92, 88, 80), "Concrete")
		-- Knotenblech und Strebe zur Mauer
		dreh(zier("Knoten", sx - i * 1, 10.7, VORN + 0.62, 2.3, 2.3, 0.14, ALT, "CorrodedMetal"), 0, 0, pi / 4)
		w.strecke("Strebe", sx, 15.8, VORN, sx, 11.8, FZ, 0.3, ALT, "CorrodedMetal")
		-- Warnstreifen unten am Pfosten, abgewetzt
		for k = 0, 3 do
			zier(
				"Warnstreifen",
				sx,
				1.25 + k * 0.62,
				VORN + 0.76,
				1.27,
				0.6,
				0.05,
				k % 2 == 0 and ton(GELB, 0.15) or DUNKEL,
				"CorrodedMetal"
			)
		end
	end
	for _, v in { { 11.5, 0.5 }, { OBEN, 0.7 } } do
		merke(zier("Querträger", x, v[1], VORN, 13.6, v[2] * 0.4, 1.4, ROST, "CorrodedMetal"))
		merke(zier("Querträger", x, v[1], VORN + 0.3, 13.4, v[2] * 1.9, 0.16, ton(ROST, 0.1), "CorrodedMetal"))
	end
	for _, i in { -1, 1 } do
		w.strecke("Kreuz", x - i * 5.9, 12.2, VORN - 0.2, x + i * 5.9, 16, VORN - 0.2, 0.34, ALT, "CorrodedMetal")
	end

	-- Seilrad mit Speichen auf dem Gerüst
	local RY = OBEN + 2.5
	local function rad(rx, ry, rz, radius)
		merke(pipe(rx, ry, rz, 0.5, radius * 2, "z", ROST))
		pipe(rx, ry, rz + 0.22, 0.2, radius * 1.66, "z", DUNKEL).Material = E.Material.Metal
		for k = 0, 3 do
			dreh(zier("Speiche", rx, ry, rz + 0.36, radius * 1.8, 0.3, 0.12, ALT, "CorrodedMetal"), 0, 0, k * pi / 4)
		end
		pipe(rx, ry, rz + 0.3, 0.5, radius * 0.5, "z", EISEN)
	end
	rad(x - 1.6, RY, VORN, 2.2)
	rad(x - 6.9, RY - 0.9, VORN, 1.3)
	for _, i in { -1, 1 } do
		w.strecke("Bock", x - 1.6 + i * 1.5, OBEN, VORN - 0.5, x - 1.6, RY, VORN - 0.5, 0.35, ALT, "CorrodedMetal")
	end
	w.strecke("Seil", x - 1.6, RY + 2.2, VORN, x - 6.9, RY + 0.4, VORN, 0.13, DUNKEL, "Metal", true)
	w.strecke("Seil", x - 8.15, RY - 0.9, VORN, x - 8.15, 8.2, VORN, 0.13, DUNKEL, "Metal", true)
	w.strecke("Seil", x + 0.6, RY, VORN, x + 0.6, 11.6, VORN, 0.13, DUNKEL, "Metal", true)
	-- Gegengewicht hängt links
	for k = 0, 3 do
		zier("Gegengewicht", x - 8.15, 5 + k * 0.86, VORN, 1.7, 0.8, 1.3, ton(EISEN, 0.25), "CorrodedMetal")
	end
	zier("Gewichtsrahmen", x - 8.15, 6.3, VORN, 0.3, 4, 1.5, ALT, "CorrodedMetal")

	-- Kabine: genietete Bleche, offenes Scherengitter an der Seite
	local HINTEN = FZ - 11
	for k = -2, 2 do
		zier("Wandrippe", x + k * 2.3, 5.5, HINTEN + 0.1, 0.35, 11, 0.25, rgb(70, 48, 38), "CorrodedMetal")
	end
	for _, i in { -1, 1 } do
		for k = 0, 4 do
			for _, s in { -1, 1 } do
				dreh(
					zier("Schere", x + i * 4.45, 1.4 + k * 2, FZ - 0.4 - (s + 1) * 0.06, 0.14, 2.1, 0.07, EISEN),
					0,
					0,
					s * 0.35
				)
			end
		end
		w.kette(x + i * 4.2, 11, FZ - 1.6, 1)
	end
	for k = 0, 9 do
		local gelb = k % 2 == 0
		zier("Schwelle", x - 4.5 + k, 0.06, FZ + 0.35, 1, 0.12, 0.9, gelb and ton(GELB, 0.2) or DUNKEL, "CorrodedMetal")
	end

	-- Warnleuchte neben dem Seilrad
	pipe(x + 4.4, OBEN + 0.5, VORN + 0.9, 0.7, 0.9, "y", EISEN)
	local leuchte =
		merke(ei("Warnleuchte", x + 4.4, OBEN + 1.3, VORN + 0.9, 0.95, 1.2, 0.95, rgb(255, 120, 20), "Neon"))
	leuchte.CastShadow = false
	h.licht(leuchte, "PointLight", rgb(255, 150, 70), 1.8, 18)
	-- Arbeitslampe unter dem Träger, damit man die Schokolade sieht
	local lampe = zier("Arbeitslampe", x + 2.6, 11, VORN + 1.3, 1.1, 0.3, 0.7, rgb(255, 214, 160), "Neon")
	h.licht(lampe, "PointLight", rgb(255, 196, 132), 1.7, 17)
	zier("Lampenschirm", x + 2.6, 11.25, VORN + 1.25, 1.5, 0.2, 1.1, EISEN, "CorrodedMetal")

	-- Schokolade: aus der Decke, über den Träger, aus der Kabine in den Hof
	local function guss(name, gx, gy, gz, gw, gh, gd, glanz)
		local p = ei(name, gx, gy, gz, gw, gh, gd, KAKAO)
		p.Reflectance = glanz or 0.12
		p.CastShadow = gh > 0.8
		return p
	end
	for k = 0, 10 do
		local gx = x - 5.2 + k * 1.02 + zufall(-0.2, 0.2)
		merke(guss("Guss", gx, 12.35, VORN + 0.35, zufall(1.3, 1.9), zufall(0.7, 1.2), 1.5))
		local lang = ({ 1.1, 2.9, 0.7, 1.8, 3.6, 1.2, 0.8, 2.3, 1, 3.2, 1.5 })[k + 1]
		local dick = zufall(0.24, 0.44)
		local strang = pipe(gx, 12.2 - lang / 2, VORN + 0.95, lang, dick, "y", KAKAO)
		strang.Material, strang.Reflectance = E.Material.SmoothPlastic, 0.1
		merke(strang)
		guss("Tropfen", gx, 12.2 - lang, VORN + 0.95, dick * 1.6, dick * 2.6, dick * 1.6)
	end
	-- Zunge über die Schwelle: viele flache Hügel, damit der Rand lebt
	for _, v in
		{
			{ -0.4, -2.6, 8.4, 0.5, 9 },
			{ 0.3, 2.2, 8.2, 0.56, 9.6 },
			{ 0.9, 4.2, 6.6, 0.5, 9 },
			{ -2.4, 4.4, 4.4, 0.42, 6.4 },
			{ 2.9, 6.4, 3.8, 0.38, 6.4 },
			{ 0.2, 7.4, 2.8, 0.36, 5.4 },
			{ -3.7, 6.6, 1.9, 0.3, 4 },
			{ 4.1, 9.6, 2, 0.26, 2.9 },
			{ 0.6, 10.1, 1.7, 0.24, 2.4 },
			{ 4.3, 1.9, 2.6, 0.3, 2.2 },
			{ -4.5, 1.4, 2.2, 0.3, 1.9 },
		}
	do
		guss("Zunge", x + v[1], 0.04, FZ + v[2], v[3], v[4], v[5], 0.16)
	end
	for _ = 1, 16 do
		local f, s = zufall(0, pi), zufall(0.18, 0.55)
		guss("Spritzer", x + cos(f) * zufall(4, 6.6), 0.05, FZ + 4 + sin(f) * zufall(3, 9), s, 0.12, s * 0.8)
	end
	-- Handabdrücke: einer hat sich am Pfosten festgehalten, einer wurde zurückgezogen
	a.handabdruck(C.new(x + 6.1, 5.6, VORN + 0.78) * C.Angles(0, 0, -0.35), 1.25)
	a.handabdruck(C.new(x + 6, 4.1, VORN + 0.78) * C.Angles(0, 0, 0.2), 1.25)
	a.handabdruck(C.new(x - 6.05, 6.4, VORN + 0.78) * C.Angles(0, 0, 0.5), 1.25)
	a.handabdruck(C.new(x - 1.9, 6.2, HINTEN + 0.28) * C.Angles(0, 0, 0.3), 1.7)
	a.handabdruck(C.new(x + 1.4, 5.3, HINTEN + 0.28) * C.Angles(0, 0, -0.25), 1.7)
	for k = 0, 3 do -- verwischte Finger nach unten
		local p = zier("Wischer", x + 0.95 + k * 0.3, 3.5 - k * 0.15, HINTEN + 0.26, 0.2, 2.6, 0.04, rgb(34, 19, 11))
		p.Material = E.Material.SmoothPlastic
	end
	-- Rostfahnen
	for _, i in { -1, 1 } do
		h.schmutz(x + i * 6.1, 7.5, VORN + 0.77, 1.2, 9, "Back", rgb(60, 26, 12), 0.25)
	end

	h.kabine.Hoflicht.Range = 22
	h.kabine:SetAttribute("Hell", 2.4)
	-- Anzeige: Name auf Blech, darunter Zahl und Zeit
	h.anzeige({ x = x, y = 14.1, z = VORN + 0.55, breit = 10.4, grund = rgb(46, 32, 26), schrift = rgb(255, 196, 110) })
	return spiegel
end
