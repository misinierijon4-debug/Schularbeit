-- Der umzäunte Jahrmarktplatz (X -90..90, Z -80..80), Ringweg, Zaun, Fluchtpfeile und ein paar Laternen.
local r = require("@lune/roblox")
local C = r.CFrame
local rgb = r.Color3.fromRGB

return function(k)
	local part, pipe, w, F = k.part, k.pipe, k.w, k.FARBE
	k.neuesModell("Platz")

	-- Bodenfläche (leicht über -1..0, damit alles exakt auf Y = 0 steht)
	part("Boden", 0, -0.5, 0, 180, 1, 160, F.asphalt, "Slate")

	-- Schmutziger Ringweg um das Karussell (Zierbelag auf Y = 0.02, kein Hindernis)
	local ring = pipe(0, 0.02, 0, 0.04, 62, "y", F.pflaster, "Cobblestone", true)
	ring.Name = "Ringpflaster"
	ring.CastShadow = false
	-- Hauptweg Nord-Süd (Riesenrad <-> Karussell <-> Haupttor)
	local wegNS = part("WegNordSued", 0, 0.03, 12, 18, 0.04, 134, F.pflaster, "Cobblestone", true)
	wegNS.CastShadow = false
	-- Querweg West-Ost (Geisterbahn <-> Karussell <-> Spiegelkabinett)
	local wegOW = part("WegOstWest", 0, 0.03, -8, 120, 0.04, 16, F.pflaster, "Cobblestone", true)
	wegOW.CastShadow = false

	-- Schmutzflecken auf dem Platz
	for i = 1, 10 do
		local a = i * 2.399
		w.schmutz(k.cos(a) * 28, 0.06, k.sin(a) * 26, 12, 12, "Top", rgb(14, 11, 10), 0.25)
	end

	-- Hoher umlaufender Zaun (X = +-90, Z = +-80, Höhe 14), Lücke nur am Haupttor (X -10..10, Z=80)
	local function zaunStueck(x, z, len, quer, mitDraht)
		local dick = 1.2
		part("Aussenzaun", x, 7, z, quer and len or dick, 14, quer and dick or len, rgb(48, 36, 32), "CorrodedMetal")
		if mitDraht then
			for i = 0, 1 do
				w.strecke(
					"Stacheldraht",
					quer and (x - len / 2) or x,
					14.6 + i * 0.6,
					quer and z or (z - len / 2),
					quer and (x + len / 2) or x,
					14.6 + i * 0.6,
					quer and z or (z + len / 2),
					0.1,
					F.eisen,
					"Metal",
					true
				)
			end
		end
	end
	zaunStueck(0, -80, 181, true, true) -- Nord
	zaunStueck(-90, 0, 161, false, true) -- West
	zaunStueck(90, 0, 161, false, true) -- Ost
	zaunStueck(-50, 80, 80, true, true) -- Süd West (X -90..-10)
	zaunStueck(50, 80, 80, true, true) -- Süd Ost (X 10..90)

	-- Eckpfosten
	for _, x in { -90, 90 } do
		for _, z in { -80, 80 } do
			part("Eckpfeiler", x, 8, z, 2.4, 16, 2.4, F.eisen, "Concrete")
		end
	end

	-- 4 dunkle Platzlaternen am Ring (sparsam mit Lichtern: nur 2 wirklich aktiv, ohne Schatten!)
	for i, pos in { { -24, -22 }, { 24, -22 }, { -24, 24 }, { 24, 24 } } do
		pipe(pos[1], 6, pos[2], 12, 0.55, "y", F.eisen, "CorrodedMetal", false).Name = "Laternenmast"
		local arm = part(
			"Ausleger",
			pos[1] + (pos[1] < 0 and 1.2 or -1.2),
			11.8,
			pos[2],
			2.4,
			0.28,
			0.28,
			F.eisen,
			"Metal",
			true
		)
		arm.CastShadow = false
		local schirm =
			pipe(pos[1] + (pos[1] < 0 and 2.1 or -2.1), 11.4, pos[2], 0.4, 1.3, "y", F.rost, "CorrodedMetal", true)
		local birne = w.ei(
			"Birne",
			pos[1] + (pos[1] < 0 and 2.1 or -2.1),
			11.0,
			pos[2],
			0.55,
			0.65,
			0.55,
			F.elfenbein,
			"SmoothPlastic"
		)
		schirm.CastShadow = false
		birne.CastShadow = false
		if i == 1 or i == 4 then
			birne.Material = require("@lune/roblox").Enum.Material.Neon
			birne.Color = F.gluehWarm
			k.light(birne, F.gluehWarm, 24, 0.55, false)
		end
	end

	-- Fluchtpfeile (24 Stück): Riesenrad -> um Karussell (Ost & West) -> Haupttor
	local pfeile = {
		-- Vom Riesenrad nach Süden zum Ring
		{ 0, -44, 0, -36 },
		{ 0, -38, 0, -30 },
		{ 0, -32, 0, -24 },
		{ 0, -26, 0, -18 },
		-- Ostbogen um das Karussell
		{ 7, -23, 16, -18 },
		{ 15, -19, 22, -10 },
		{ 22, -10, 23, 0 },
		{ 23, 0, 22, 10 },
		{ 21, 11, 16, 20 },
		{ 15, 20, 6, 25 },
		-- Westbogen um das Karussell
		{ -7, -23, -16, -18 },
		{ -15, -19, -22, -10 },
		{ -22, -10, -23, 0 },
		{ -23, 0, -22, 10 },
		{ -21, 11, -16, 20 },
		{ -15, 20, -6, 25 },
		-- Zum Haupttor nach Süden
		{ 0, 28, 0, 35 },
		{ 0, 34, 0, 41 },
		{ 0, 40, 0, 47 },
		{ 0, 46, 0, 53 },
		{ 0, 52, 0, 59 },
		{ 0, 58, 0, 65 },
		{ 0, 64, 0, 71 },
		{ 0, 70, 0, 77 },
	}
	for _, pf in pfeile do
		k.fluchtpfeil(pf[1], pf[2], pf[3], pf[4])
	end

	-- Echte Pappfiguren auf dem offenen Platz (Nr. 1 bis 8; Nr. 9..16 stehen in den Attraktionen)
	local figuren = {
		{ 1, -24, -36, 0.4 },
		{ 2, 24, -36, -0.5 },
		{ 3, -34, -18, 1.3 },
		{ 4, 34, -18, -1.3 },
		{ 5, -24, 14, 0.9 },
		{ 6, 22, 34, -0.8 },
		{ 7, -2, 38, 0.2 },
		{ 8, 14, 58, -1.1 },
	}
	for _, f in figuren do
		k.pappfigur(f[1], f[2], f[3], f[4])
	end

	-- Zier-Lichter-Girlanden? Sparsam erst in späteren Bereichen.
	-- Kurze Streifenpunkte auf dem großen Ring (Teil von MonsterWeg)
	for _, pt in
		{
			{ 0, -24 },
			{ 22, -20 },
			{ 26, 0 },
			{ 22, 20 },
			{ 0, 24 },
			{ -22, 20 },
			{ -26, 0 },
			{ -22, -20 },
		}
	do
		k.mark("MonsterWeg", pt[1], pt[2], 3)
	end

	-- Schild neben dem Kassenhaus / Wegweiser? Kommt bei Haupttor/Kassenhaus.
	-- Einfache Dekor-Kisten am Rand, weit weg von allen Laufwegen
	for _, ks in { { -86, -42, 0.2 }, { 86, 12, -0.3 }, { 34, -76, 0.5 }, { -32, -74, -0.4 } } do
		local b = part("Holzkiste", ks[1], 1.4, ks[2], 3.2, 2.8, 3.0, F.holzAlt, "WoodPlanks")
		b.CFrame *= C.Angles(0, ks[3], 0)
	end
end
