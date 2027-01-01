-- Der umzäunte Jahrmarktplatz (X -90..90, Z -80..80), Ringweg, Zaun, Fluchtpfeile und ein paar Laternen.
local r = require("@lune/roblox")
local C = r.CFrame
local rgb = r.Color3.fromRGB

return function(k)
	local part, pipe, w, F = k.part, k.pipe, k.w, k.FARBE
	k.neuesModell("Platz")

	-- Bodenfläche (leicht über -1..0, damit alles exakt auf Y = 0 steht)
	part("Boden", 0, -0.5, 0, 180, 1, 160, F.asphalt, "Slate")

	-- Vorplatz hinter dem Haupttor, nur zum Hinausschauen
	local vorplatz = part("Vorplatz", 0, -0.3, 105, 70, 0.5, 50, F.asphalt, "Slate", true)
	vorplatz.CastShadow = false

	-- Rundweg ums Karussell: altes Kopfsteinpflaster mit Matsch und Pfützen (Zierbelag, man läuft auf „Boden“)
	for i = 0, 7 do
		k.bauteil(
			({ "PflasterA", "PflasterB" })[(i * 3 // 2) % 2 + 1],
			C.new(0, 0.05, 0) * C.Angles(0, i * k.pi / 4, 0),
			function()
				if i == 0 then
					local ring = pipe(0, 0.02, 0, 0.04, 62, "y", F.pflaster, "Cobblestone", true)
					ring.Name = "Ringpflaster"
					ring.CastShadow = false
				end
			end
		)
	end
	-- Hauptwege, sie enden am Rundweg
	for _, weg in
		{
			{ "WegSued", 0, 54.5, 18, 50 },
			{ "WegNord", 0, -42.5, 18, 25 },
			{ "WegOst", 45, -8, 30, 16 },
			{ "WegWest", -45, -8, 30, 16 },
		}
	do
		local p = part(weg[1], weg[2], 0.03, weg[3], weg[4], 0.04, weg[5], F.pflaster, "Cobblestone", true)
		p.CastShadow = false
	end

	-- Loser Boden und Kleinkram vor dem Karussell. Ersatz ist ein flacher Fleck.
	local function lage(x, z, dreh, y)
		return C.new(x, y or 0.04, z) * C.Angles(0, dreh or 0, 0)
	end
	local function fleck(breit, tief, farbe, material)
		return function(_, cf)
			local p = part("Fleck", 0, 0, 0, breit, 0.05, tief, farbe, material, true)
			p.CFrame = cf
			p.CastShadow = false
		end
	end
	local matsch, kies = rgb(34, 26, 20), F.kies
	for _, v in
		{
			{ "Matschspur", 3.4, 37, 0.12 },
			{ "Matschspur", -1.5, 55, -0.1 + k.pi },
			{ "Matschspur", 26, 25, 1.0 },
			{ "Matschspur", -29, -19, 0.8 },
		}
	do
		k.bauteil(v[1], lage(v[2], v[3], v[4]), fleck(7, 17, matsch, "Mud"))
	end
	for _, v in
		{
			{ -7, 33.5, 0.3, 1 },
			{ 12.5, 32, 1.9, 1.05 },
			{ -14, 42, 2.6, 1.1 },
			{ 27, 8, 1.5, 1 },
			{ -28, 12, 4.4, 1.08 },
			{ 11, 46, 4.0, 0.95 },
			{ -24, 31, 5.1, 1 },
		}
	do
		k.bauteil("Kiesfeld", lage(v[1], v[2], v[3], 0.02), fleck(8, 6.5, kies, "Pebble"), v[4])
	end
	for _, v in
		{
			{ -6.2, 17.2, 0.2, 1.1 },
			{ 9.6, 15.6, 1.7, 0.9 },
			{ 14.6, 24.5, 3.1, 1.2 },
			{ -15.8, 23, 4.2, 1 },
			{ -2.5, 30.5, 5.3, 0.8 },
			{ 17.3, 3.5, 2.2, 1 },
			{ -17, -4, 0.9, 1.15 },
			{ 5, -17.5, 3.9, 1 },
			{ -9, -21, 1.1, 1.2 },
		}
	do
		k.bauteil("Laubhaufen", lage(v[1], v[2], v[3], 0.12), fleck(2.4, 2.1, rgb(74, 40, 20), "LeafyGrass"), v[4])
	end
	for _, v in { { -8.5, 25.6, 1.35 }, { 21.5, 12.5, 0.1 } } do
		k.bauteil("Kabelbruecke", lage(v[1], v[2], v[3], 0.12), fleck(5.2, 1.6, F.dunkel, "DiamondPlate"))
	end
	for _, v in { { 3.2, 20.4, 0.7 }, { -4.4, 27.5, 2.9 }, { 7.5, 51, 4.4 } } do
		k.bauteil("Fahrscheine", lage(v[1], v[2], v[3], 0.16), fleck(0.6, 0.3, F.elfenbein, "Fabric"))
	end
	-- Ein einzelner Luftballon, seine Schnur hängt an der Stufe fest
	k.bauteil("Luftballon", C.new(6.6, 3.75, 15.4) * C.Angles(0.06, 0.5, -0.09), function(_, cf)
		local p = cf.Position
		w.ei("Ballon", p.X, p.Y, p.Z, 1.2, 1.5, 1.2, rgb(130, 18, 20), "SmoothPlastic")
		pipe(p.X, p.Y - 2, p.Z, 2.6, 0.05, "y", F.elfenbein, "Fabric", true)
	end)

	-- Hoher umlaufender Zaun (X = +-90, Z = +-80, Höhe 14), Lücke nur am Haupttor (X -10..10, Z=80)
	-- Felder von rund 20 Studs aus altem Wellblech, abwechselnd leicht verschieden hoch. Die Schauseite zeigt nach innen.
	local function zaun(x, z, len, dreh)
		local n = math.round(len / 20)
		for i = 1, n do
			local b = len / n
			local cf = C.new(x, 0, z) * C.Angles(0, dreh, 0) * C.new(-len / 2 + (i - 0.5) * b, 0, 0)
			k.bauteil("Bauzaun", cf, function()
				local p = part("Aussenzaun", 0, 0, 0, b, 14, 1.2, rgb(48, 36, 32), "CorrodedMetal")
				p.CFrame = cf * C.new(0, 7, 0)
			end, { b / 20, 1 + 0.02 * (i * 7 % 3), 1 })
			-- dunkles Blech dicht dahinter, damit man nirgends durch die Ritzen nach draußen sieht
			local hinten = part("Zaunblech", 0, 0, 0, b, 13.4, 0.1, rgb(30, 28, 27), "CorrodedMetal", true)
			hinten.CFrame = cf * C.new(0, 6.7, -0.4)
			for d = 0, 1 do
				local draht = part("Stacheldraht", 0, 0, 0, b, 0.07, 0.07, F.eisen, "Metal", true)
				draht.CFrame = cf * C.new(0, 14.7 + d * 0.5, 0.3) * C.Angles(0, 0, 0.012 * (i % 3 - 1))
			end
		end
	end
	zaun(0, -80, 181, 0) -- Nord
	zaun(-90, 0, 161, k.pi / 2) -- West
	zaun(90, 0, 161, -k.pi / 2) -- Ost
	zaun(-50, 80, 80, k.pi) -- Süd West (X -90..-10)
	zaun(50, 80, 80, k.pi) -- Süd Ost (X 10..90)

	-- Eckpfosten
	for _, x in { -90, 90 } do
		for _, z in { -80, 80 } do
			part("Eckpfeiler", x, 8, z, 2.4, 16, 2.4, F.eisen, "Concrete")
		end
	end

	-- 4 dunkle Platzlaternen am Ring (sparsam mit Lichtern: nur 2 wirklich aktiv, ohne Schatten!)
	for i, pos in { { -24, -22 }, { 24, -22 }, { -24, 24 }, { 24, 24 } } do
		-- Der Ausleger (+X der Skulptur) zeigt zum Karussell; jeder Mast steht ein wenig schief
		local seite = pos[1] < 0 and 1 or -1
		local cf = C.new(pos[1], 0, pos[2])
			* C.Angles(0.02 * (i - 2.5), pos[1] < 0 and 0 or k.pi, 0.025 * ((i * 3) % 4 - 1.5))
		k.bauteil("Lichtmast", cf, function()
			pipe(pos[1], 6, pos[2], 12, 0.55, "y", F.eisen, "CorrodedMetal", false).Name = "Laternenmast"
			part("Ausleger", pos[1] + seite * 1.2, 11.8, pos[2], 2.4, 0.28, 0.28, F.eisen, "Metal", true)
			pipe(pos[1] + seite * 2.1, 11.4, pos[2], 0.4, 1.3, "y", F.rost, "CorrodedMetal", true)
		end)
		local b = (cf * C.new(2.2, 11.08, 0)).Position
		local birne = w.ei("Birne", b.X, b.Y, b.Z, 0.34, 0.44, 0.34, rgb(70, 64, 54), "Glass")
		birne.CastShadow = false
		if i == 1 or i == 4 then
			birne.Material = r.Enum.Material.Neon
			birne.Color = F.gluehWarm
			k.light(birne, F.gluehWarm, 26, 0.7, false)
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

	-- Kistenstapel und Grasbüschel am Rand, weit weg von allen Laufwegen
	for i, ks in { { -86, -42, 0.2 }, { 86, 12, -1.3 }, { 34, -76, 0.5 }, { -32, -74, -0.4 }, { 20, 66, 2.6 } } do
		local cf = lage(ks[1], ks[2], ks[3], 0)
		k.bauteil("Kistenstapel", cf, function()
			local b = part("Holzkiste", 0, 0, 0, 3.6, 2.8, 3.0, F.holzAlt, "WoodPlanks")
			b.CFrame = cf * C.new(0, 1.4, 0)
		end, 0.88 + 0.06 * (i * 2 % 4))
	end
	for i = 1, 16 do
		local seite, t = i % 4, (i * 37 % 100) / 100
		local x = seite == 0 and -88.4 or seite == 1 and 88.4 or -86 + t * 172
		local z = seite < 2 and -74 + t * 148 or seite == 2 and -78.4 or 78.4
		if math.abs(x) > 17 or z < 0 then
			k.bauteil("Grasbueschel", lage(x, z, i * 1.9, 0), nil, 0.8 + 0.15 * (i % 5))
		end
	end
end
