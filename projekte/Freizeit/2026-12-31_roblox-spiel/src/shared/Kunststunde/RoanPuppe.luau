-- PLATZHALTER für Roan. Sein echtes Modell liegt in PR #35 (projekte/Spiel/2027-01-01_roan-3d-modell) und ist noch nicht
-- bei Roblox. Die Puppe ist eine schlichte Gliederfigur mit Tafelkopf. Sie wird ersetzt, sobald das Modell da ist.
-- Alle Maße in Studs. Ursprung am Boden zwischen den Füßen, er schaut nach -Z.
local M = { HOEHE = 9 }
local V = Vector3.new

local MANTEL, HOSE, HAUT, HOLZ, SCHIEFER, HAAR =
	Color3.fromRGB(66, 56, 46),
	Color3.fromRGB(34, 34, 38),
	Color3.fromRGB(176, 160, 142),
	Color3.fromRGB(92, 62, 38),
	Color3.fromRGB(26, 40, 34),
	Color3.fromRGB(28, 24, 22)
-- Name, Größe (bei Gliedern zählt die Länge aus der Haltung), Farbe, Material, rund
M.TEILE = {
	{ "Bauch", V(1.7, 1, 1), MANTEL, "Fabric", true },
	{ "Brust", V(2.3, 1, 1.15), MANTEL, "Fabric", true },
	{ "Hals", V(0.5, 1, 0.5), HAUT, "SmoothPlastic", true },
	{ "Krawatte", V(0.34, 1.7, 0.1), Color3.fromRGB(112, 28, 24), "Fabric" },
	{ "Kragen", V(1.05, 0.34, 0.85), Color3.fromRGB(190, 186, 172), "Fabric", true },
	{ "Rahmen", V(2.15, 1.85, 0.22), HOLZ, "Wood" },
	{ "Gesicht", V(1.85, 1.55, 0.26), SCHIEFER, "Slate" },
	{ "Haar1", V(2, 0.5, 0.7), HAAR, "Fabric", true },
	{ "Haar2", V(0.8, 0.8, 0.6), HAAR, "Fabric", true },
	{ "Schwamm", V(1.5, 0.55, 0.9), Color3.fromRGB(206, 172, 84), "Fabric" },
}
for _, s in { "L", "R" } do
	for _, t in
		{
			{ "Oberschenkel", V(0.85, 1, 0.9), HOSE, "Fabric" },
			{ "Unterschenkel", V(0.62, 1, 0.66), HOSE, "Fabric" },
			{ "Schuh", V(0.7, 0.4, 1.5), Color3.fromRGB(20, 17, 15), "Leather" },
			{ "Schoss", V(1, 1, 1.15), MANTEL, "Fabric" },
			{ "Oberarm", V(0.66, 1, 0.66), MANTEL, "Fabric" },
			{ "Unterarm", V(0.5, 1, 0.5), MANTEL, "Fabric" },
			{ "Hand", V(0.42, 0.62, 0.3), HAUT, "SmoothPlastic" },
			{ "Finger1", V(0.13, 0.95, 0.13), HAUT, "SmoothPlastic" },
			{ "Finger2", V(0.13, 1.05, 0.13), HAUT, "SmoothPlastic" },
			{ "Finger3", V(0.13, 0.95, 0.13), HAUT, "SmoothPlastic" },
		}
	do
		table.insert(M.TEILE, { t[1] .. s, t[2], t[3], t[4], true })
	end
end

-- Kreidegesichter als Linien auf der Kopftafel, Mitte 0/0
local function bogen(x, y, rx, ry, von, bis, n)
	local s = {}
	for i = 0, n do
		local w = von + (bis - von) * i / n
		table.insert(s, { x + rx * math.cos(w), y + ry * math.sin(w) })
	end
	return s
end
local pi = math.pi
M.GESICHTER = {
	Laecheln = {
		{ { -0.42, 0.3 }, { -0.4, 0.16 } },
		{ { 0.42, 0.3 }, { 0.4, 0.16 } },
		bogen(0, 0.02, 0.58, 0.42, -pi * 0.93, -pi * 0.07, 9),
	},
	Strich = {
		{ { -0.42, 0.26 }, { -0.4, 0.14 } },
		{ { 0.42, 0.26 }, { 0.4, 0.14 } },
		{ { -0.55, -0.3 }, { 0, -0.27 }, { 0.55, -0.31 } },
	},
	Staunen = {
		bogen(-0.42, 0.2, 0.22, 0.24, 0, 2 * pi, 9),
		bogen(0.42, 0.2, 0.22, 0.24, 0, 2 * pi, 9),
		bogen(0, -0.4, 0.14, 0.14, 0, 2 * pi, 7),
	},
}

-- Gelenke je Haltung. Links ist gespiegelt, wenn nichts anderes da steht
local function gelenke(art, t, weg, ziel)
	local g = {
		huefte = V(0, 4.3, 0),
		brust = V(0, 6.9, -0.05),
		kopf = V(0, 8.15, -0.2),
		neigung = 0,
		kipp = 0,
		knieR = V(0.5, 2.25, -0.1),
		knieL = V(-0.5, 2.25, -0.1),
		fussR = V(0.55, 0.2, 0),
		fussL = V(-0.55, 0.2, 0),
		ellR = V(1.5, 5.2, 0.35),
		ellL = V(-1.5, 5.2, 0.35),
		handR = V(1.3, 3.6, -0.25),
		handL = V(-1.3, 3.6, -0.25),
		gesicht = "Laecheln",
	}
	-- Der Kopf springt alle 4 Sekunden ein kleines Stück weiter, wie ein Uhrzeiger
	g.kipp = (math.floor(t / 4) % 3 - 1) * 0.1
	if art == "Sitzt" then
		g.huefte, g.brust, g.kopf = V(0, 2.3, 0.1), V(0, 4.9, -0.1), V(0, 6.2, -0.35)
		for s, n in { R = 1, L = -1 } do
			g["knie" .. s] = V(n * 1.1, 3.1, -1.7)
			g["fuss" .. s] = V(n * 1.2, 0.2, -1.9)
			g["ell" .. s] = V(n * 1.8, 3.5, -0.7)
			g["hand" .. s] = V(n * 0.7, 3.3, -2)
		end
	elseif art == "Geht" then
		g.kipp = 0
		for s, n in { R = 1, L = -1 } do
			-- Eine Schrittfolge ist 7 Studs lang. Der Fuß steht, solange er am Boden ist
			local p = (weg / 7 + (n == 1 and 0 or 0.5)) % 1
			local z, y
			if p < 0.5 then
				z, y = -1.75 + 7 * p, 0.2
			else
				local u = (p - 0.5) * 2
				z, y = 1.75 - 3.5 * u, 0.2 + math.sin(u * pi) * 0.7
			end
			g["fuss" .. s] = V(n * 0.5, y, z)
			g["knie" .. s] = V(n * 0.5, 2.3 + (y - 0.2) * 0.9, z * 0.45 - 0.45)
			g["hand" .. s] = V(n * 1.35, 3.6, -0.2 - z * -0.25)
		end
	elseif art == "Wischt" then
		-- Erst hebt er den Schwamm und wartet, dann zieht er ihn einmal quer. ziel zählt von 0 bis 1
		local u = ziel or 0
		g.gesicht = "Strich"
		g.handR, g.ellR = V(1.1 - 3.6 * u, 8 - 3.2 * math.min(u * 4, 1), -2.3), V(1.9 - 1.6 * u, 7 - 1.2 * u, -1)
		g.handL, g.ellL = V(-0.6, 4.2, 0.9), V(-1.7, 5, 0.7) -- die andere Hand auf dem Rücken
	elseif art == "Malt" then
		local z = ziel or V(-1, 6, -2.4)
		g.gesicht = "Laecheln"
		g.handR = z
		g.ellR = V(1.3, 5.6, 0):Lerp(z, 0.45) + V(0.4, -0.5, 0.2)
		g.handL, g.ellL = V(-0.6, 4.2, 0.9), V(-1.7, 5, 0.7)
	elseif art == "Schaut" then
		g.gesicht, g.neigung = "Staunen", 0.35
		g.brust, g.kopf = V(0, 6.7, -0.7), V(0, 7.7, -1.3)
		g.ellR, g.ellL = V(1.7, 5.1, -0.3), V(-1.7, 5.1, -0.3)
		g.handR, g.handL = V(1.1, 3.9, -1.2), V(-1.1, 3.9, -1.2)
	elseif art == "Dahinter" then
		-- Steht gebeugt über euch, die Hände fast auf euren Schultern
		g.neigung, g.brust, g.kopf = 0.3, V(0, 6.8, -0.8), V(0, 7.85, -1.5)
		for s, n in { R = 1, L = -1 } do
			g["ell" .. s] = V(n * 2.3, 5.9, -1.1)
			g["hand" .. s] = V(n * 1.7, 5.3, -2.6)
		end
	end
	return g
end

-- Ein Glied von a nach b. Die Länge steckt im zweiten Wert
local function glied(a, b)
	local weg = b - a
	local quer = math.abs(weg.Unit.X) > 0.95 and V(0, 0, 1) or V(1, 0, 0)
	local oben = weg.Unit
	local tief = quer:Cross(oben).Unit
	local rechts = oben:Cross(tief).Unit
	return CFrame.fromMatrix((a + b) / 2, rechts, oben, tief), weg.Magnitude
end

-- Liefert für jedes Teil die Lage und bei Gliedern die Länge, dazu das Gesicht
function M.haltung(art, t, weg, ziel)
	local g = gelenke(art, t, weg or 0, ziel)
	local lage, lang = {}, {}
	local function setze(name, a, b, mehr)
		lage[name], lang[name] = glied(a, b)
		lang[name] += mehr or 0
	end
	local mitte = g.huefte:Lerp(g.brust, 0.45)
	setze("Bauch", g.huefte - V(0, 0.3, 0), mitte, 0.6)
	setze("Brust", mitte, g.brust, 0.7)
	setze("Hals", g.brust, g.kopf, 0)
	local kopf = CFrame.new(g.kopf) * CFrame.Angles(-g.neigung, 0, g.kipp)
	lage.Rahmen, lage.Gesicht = kopf, kopf * CFrame.new(0, 0, -0.03)
	lage.Haar1, lage.Haar2 = kopf * CFrame.new(0, 0.98, 0.1), kopf * CFrame.new(-0.7, 1.1, 0.05)
	lage.Kragen = CFrame.new(g.brust + V(0, 0.42, -0.05))
	lage.Krawatte = CFrame.new(g.brust + V(0, -0.65, -0.62)) * CFrame.Angles(0.06, 0, 0)
	for s, n in { R = 1, L = -1 } do
		local schulter = g.brust + V(n * 1.1, 0.05, 0)
		local huefte = g.huefte + V(n * 0.45, 0, 0)
		setze("Oberschenkel" .. s, huefte, g["knie" .. s], 0.3)
		setze("Unterschenkel" .. s, g["knie" .. s], g["fuss" .. s], 0.3)
		lage["Schuh" .. s] = CFrame.new(g["fuss" .. s] + V(0, 0, -0.35))
		-- Mantelschoß folgt dem Oberschenkel
		setze("Schoss" .. s, huefte + V(0, 0.2, 0.1), huefte:Lerp(g["knie" .. s], 0.85) + V(0, 0, 0.1), 0.3)
		setze("Oberarm" .. s, schulter, g["ell" .. s], 0.35)
		setze("Unterarm" .. s, g["ell" .. s], g["hand" .. s], 0.3)
		local arm = lage["Unterarm" .. s].UpVector
		local hand = CFrame.new(g["hand" .. s] + arm * 0.35) * lage["Unterarm" .. s].Rotation
		lage["Hand" .. s] = hand
		for i = 1, 3 do
			lage["Finger" .. i .. s] = hand * CFrame.new((i - 2) * 0.15, 0.7, 0) * CFrame.Angles(0, 0, (2 - i) * 0.12)
		end
	end
	lage.Schwamm = lage.HandR * CFrame.new(0, 0.9, 0)
	return lage, lang, g.gesicht
end

return M
