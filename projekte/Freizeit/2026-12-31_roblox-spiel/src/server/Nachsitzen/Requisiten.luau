-- Stellt alles in die Karte „Nachsitzen“, was der Prototyp braucht und was dort noch fehlt:
-- Löcher in der Kreidewelt, Türgriff, Schwamm, Rolltafeln, rote Kreidesperren, Kreide für die Pause.
-- Die Karte selbst bleibt unverändert in karte/, alles hier entsteht erst beim Start der Nacht.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Zahlen = require(ReplicatedStorage.Shared.Nachsitzen.Zahlen)
local Weg = require(ReplicatedStorage.Shared.Nachsitzen.Weg)
local Kunst = require(ReplicatedStorage.Shared.Kunststunde.Zahlen)
local Strich = require(ReplicatedStorage.Shared.Kunststunde.Kreidestrich)
local K, S, T = Kunst.Kreidewelt, Zahlen.Strafe, Zahlen.Tafel
local M = {}
local MESSING, HOLZ, SCHIEFER, STAHL =
	Color3.fromRGB(176, 138, 62), Color3.fromRGB(86, 60, 38), Color3.fromRGB(24, 38, 32), Color3.fromRGB(70, 72, 76)

local function neu(art, name, eltern, werte)
	local o = Instance.new(art)
	o.Name = name
	for k, v in werte or {} do
		o[k] = v
	end
	o.Parent = eltern
	return o
end
local function teil(eltern, name, cf, groesse, farbe, stoff, fest)
	return neu("Part", name, eltern, {
		Anchored = true,
		CanCollide = fest == true,
		CanTouch = false,
		CanQuery = fest == true,
		CastShadow = fest == true,
		Size = groesse,
		Color = farbe,
		Material = stoff or Enum.Material.SmoothPlastic,
		CFrame = cf,
	})
end
M.teil = teil
local function unsichtbar(eltern, name, x1, x2, y1, y2, z1, z2)
	local p = teil(
		eltern,
		name,
		CFrame.new((x1 + x2) / 2, (y1 + y2) / 2, (z1 + z2) / 2),
		Vector3.new(x2 - x1, y2 - y1, z2 - z1),
		SCHIEFER,
		nil,
		true
	)
	p.Transparency, p.CastShadow, p.CanQuery = 1, false, false
	return p
end
-- Kreidelinien auf einer Ebene, rot ist immer zackig
local function linien(eltern, name, ebene, liste, dick, rot)
	local m = neu("Model", name, eltern)
	for _, punkte in liste do
		for _, s in Strich.stuecke(punkte, dick * 7, dick * (rot and 0.6 or 0.22), rot) do
			local cf, groesse = Strich.teil(ebene, s, dick)
			teil(m, "Strich", cf, groesse, rot and Strich.ROT or Strich.WEISS, Enum.Material.Neon)
		end
	end
	return m
end
M.linien = linien

------------------------------------------------------------------ Kreidewelt
local function kreidewelt(map)
	local welt, Y = map.Kreidewelt, K.Y
	local boden = welt.Boden
	local x1, x2 = boden.Position.X - boden.Size.X / 2, boden.Position.X + boden.Size.X / 2
	local function stueck(a, b)
		local p = teil(
			welt,
			"Boden",
			CFrame.new((a + b) / 2, boden.Position.Y, boden.Position.Z),
			Vector3.new(b - a, boden.Size.Y, boden.Size.Z),
			boden.Color,
			boden.Material,
			true
		)
		p.CastShadow = false
	end
	stueck(x1, K.Loch[1])
	stueck(K.Loch[2], S.Loch[1])
	stueck(S.Loch[2], x2)
	boden:Destroy()
	-- Die Bodenlinie der Karte läuft durch. Über den Löchern darf keine stehen
	for _, o in welt:GetChildren() do
		if o:IsA("BasePart") and o.Name == "Kreidestrich" and o.Position.Y < Y + 1.2 then
			for _, l in { K.Loch, S.Loch } do
				if o.Position.X > l[1] - 0.5 and o.Position.X < l[2] + 0.5 then
					o.Transparency = 1
				end
			end
		end
	end
	for i, l in { K.Loch, S.Loch } do
		local bahn = unsichtbar(welt, i == 1 and "Fahrbahn" or "Strafbahn", l[1], l[2], Y - 1, Y, -3.5, 3.5)
		bahn.CanCollide = false
		local kante = i == 1 and "Kante" or "Strafkante"
		unsichtbar(welt, kante, l[1] - 0.6, l[1], Y, Y + 15, -3.5, 3.5)
		unsichtbar(welt, kante, l[2], l[2] + 0.6, Y, Y + 15, -3.5, 3.5)
		for s, x in l do
			local r = s == 1 and 1 or -1
			linien(
				welt,
				"Lochrand",
				CFrame.new(x, Y, 3.4),
				{ { { -6 * r, 0 }, { 0, 0 }, { 0.5 * r, -3 }, { -0.2 * r, -6 }, { 0.5 * r, -9 } } },
				0.16
			)
		end
	end
	-- Der Gang für Erwischte ist vom Gang der Kunststunde getrennt
	unsichtbar(welt, "Ende", K.X2, K.X2 + 1, Y, Y + 15, -3.5, 3.5)
	unsichtbar(welt, "Ende", S.Wand[1] - 1, S.Wand[1], Y, Y + 15, -3.5, 3.5)
	unsichtbar(welt, "Ende", S.Wand[2], S.Wand[2] + 1, Y, Y + 15, -3.5, 3.5)
	local hinweis = {}
	for _, s in Strich.form("Bruecke", 0, 11) do
		for _, q in Strich.stuecke(s, 0.55, 0) do
			table.insert(hinweis, { { q[1], q[2] }, { (q[1] + q[3]) / 2, (q[2] + q[4]) / 2 } })
		end
	end
	local h = linien(welt, "Hinweis", CFrame.new(-53, Y - 1.85, 2.2), hinweis, 0.1)
	linien(welt, "Strafhinweis", CFrame.new((S.Loch[1] + S.Loch[2]) / 2, Y - 1.85, 2.2), hinweis, 0.1)
	for _, m in { h, welt.Strafhinweis } do
		for _, p in m:GetChildren() do
			p.Color = Color3.fromRGB(92, 96, 92)
		end
	end
	linien(welt, "Sockel", CFrame.new(K.Griff, Y, -3.2), {
		{ { -1, 0 }, { -0.7, 1.9 }, { 0.7, 1.9 }, { 1, 0 } },
		{ { -0.95, 1.9 }, { 0.95, 1.9 } },
	}, 0.13)
	-- Ausgänge: ein warmes Fenster aus Kreide
	for _, x in { K.Fenster, S.Fenster } do
		linien(welt, "Fenster", CFrame.new(x, Y + 4.6, -3.3), {
			{ { -2.2, -4.5 }, { -2.2, 4.4 }, { 2.2, 4.4 }, { 2.2, -4.5 }, { -2.2, -4.5 } },
		}, 0.2)
		local schein = teil(
			welt,
			"Schein",
			CFrame.new(x, Y + 4.5, -3.42),
			Vector3.new(4.2, 8.8, 0.05),
			Color3.fromRGB(255, 205, 130)
		)
		schein.Material, schein.Transparency = Enum.Material.Neon, 0.35
		neu("PointLight", "Licht", schein, { Color = Color3.fromRGB(255, 205, 130), Range = 16, Brightness = 1.2 })
	end
	-- Kleine Tafel, an der Erwischte ihre Brücke malen
	-- Hier klopft man, damit draußen die richtige Tafel antwortet
	local x = Zahlen.Gang.Klopfen
	unsichtbar(welt, "Klopfstelle", x - 0.5, x + 0.5, Y + 3, Y + 4, -3.2, -2.2).CanCollide = false
	for i, r in { 0.7, 1.2, 1.7 } do
		local kreis = {}
		for w = 0, 8 do
			table.insert(kreis, { math.cos(w * math.pi / 4) * r, math.sin(w * math.pi / 4) * r })
		end
		linien(welt, "Klopfkreis", CFrame.new(x, Y + 4.6, -3.3), { kreis }, 0.14 - i * 0.02)
	end
	local cf = Weg.STRAFTAFEL
	local platte = teil(welt, "Straftafel", cf, Vector3.new(5, 3.4, 0.12), SCHIEFER, Enum.Material.SmoothPlastic)
	linien(platte, "Rahmen", cf * CFrame.new(0, 0, 0.1), {
		{ { -2.5, -1.7 }, { -2.5, 1.7 }, { 2.5, 1.7 }, { 2.5, -1.7 }, { -2.5, -1.7 } },
	}, 0.12)
end

------------------------------------------------------------------ Türgriff und Schwamm, wie im Prototyp der Kunststunde
local function dinge(map)
	local weit = CFrame.new(-50, K.Y - 60, 0)
	local griff = neu("Model", "Griff", map)
	local kern = teil(griff, "Kern", weit, Vector3.one * 0.3, MESSING, Enum.Material.Metal)
	kern.Transparency = 1
	griff.PrimaryPart = kern
	for _, v in
		{
			{ "Rosette", CFrame.Angles(0, math.pi / 2, 0), Vector3.new(0.5, 0.42, 0.42), "Cylinder" },
			{ "Klinke", CFrame.new(0.62, 0, 0.3), Vector3.new(1.5, 0.3, 0.3), "Cylinder" },
			{ "Blech", CFrame.new(0, -0.1, -0.24), Vector3.new(0.5, 1.5, 0.08), "Block" },
			{ "Ende", CFrame.new(1.38, 0, 0.3), Vector3.one * 0.42, "Ball" },
		}
	do
		teil(griff, v[1], weit * v[2], v[3], MESSING, Enum.Material.Metal).Shape = Enum.PartType[v[4]]
	end
	local schwamm = neu("Model", "Schwamm", map)
	schwamm.PrimaryPart =
		teil(schwamm, "Kern", weit, Vector3.new(8, 3.8, 1.2), Color3.fromRGB(70, 58, 34), Enum.Material.Fabric)
	linien(
		schwamm,
		"Rand",
		weit * CFrame.new(0, 0, 0.75),
		{ { { -4, -1.9 }, { -4, 1.9 }, { 4, 1.9 }, { 4, -1.9 }, { -4, -1.9 } } },
		0.2,
		true
	)
	for i = 0, 3 do
		local x = -2.4 + i * 1.6
		linien(
			schwamm,
			"Finger",
			weit * CFrame.new(0, 0, 0.9),
			{ { { x - 0.35, 5 }, { x - 0.35, 0.6 }, { x, 0 }, { x + 0.35, 0.6 }, { x + 0.35, 5 } } },
			0.16,
			true
		)
	end
	neu("Folder", "Gemaltes", map)
	neu("Folder", "Mathebilder", map)
	neu("Folder", "Pausenkreide", map)
	local zimmer = map["Klassenzimmer 1a"]
	-- Jedes Zimmer hat eine Tafel. Die Kunststunde meint nur die in 1a
	for _, o in map:GetDescendants() do
		if CollectionService:HasTag(o, "Tafel") and o ~= zimmer.Tafel then
			CollectionService:RemoveTag(o, "Tafel")
		end
	end
	CollectionService:AddTag(zimmer.Tafel, "Tafel")
	-- Glatt statt Schiefer: Auf dem rauen Stoff war die Kreide im Spieltest schlecht zu sehen
	zimmer.Tafel.Material = Enum.Material.SmoothPlastic
	local ausgang = unsichtbar(map, "Ausgang", -35.1, -34.1, 4.4, 5.4, 28.5, 29.5)
	ausgang.CanCollide = false
	CollectionService:AddTag(ausgang, "Ausgang")
end

------------------------------------------------------------------ Rolltafeln im Flur oben
local function rolltafeln(map)
	local ordner = neu("Folder", "Rolltafeln", map)
	for nr, cf in Weg.TAFELN do
		local m = neu("Model", tostring(nr), ordner)
		local b, h = T.Breite, T.Hoehe
		local platte = teil(m, "Platte", cf, Vector3.new(b, h, 0.16), SCHIEFER, Enum.Material.SmoothPlastic, true)
		m.PrimaryPart = platte
		for _, s in { -1, 1 } do
			teil(
				m,
				"Rahmen",
				cf * CFrame.new(s * (b / 2 + 0.1), 0, 0),
				Vector3.new(0.2, h + 0.4, 0.3),
				HOLZ,
				Enum.Material.Wood
			)
			teil(
				m,
				"Rahmen",
				cf * CFrame.new(0, s * (h / 2 + 0.1), 0),
				Vector3.new(b, 0.2, 0.3),
				HOLZ,
				Enum.Material.Wood
			)
			local unten = Zahlen.Oben - T.Mitte
			teil(
				m,
				"Bein",
				cf * CFrame.new(s * (b / 2 + 0.3), unten / 2 + 0.2, 0),
				Vector3.new(0.18, -unten - 0.3, 0.18),
				STAHL,
				Enum.Material.Metal
			)
			teil(
				m,
				"Fuss",
				cf * CFrame.new(s * (b / 2 + 0.3), unten + 0.3, 0),
				Vector3.new(0.2, 0.2, 1.5),
				STAHL,
				Enum.Material.Metal
			)
		end
		teil(m, "Ablage", cf * CFrame.new(0, -h / 2 - 0.05, 0.25), Vector3.new(b, 0.1, 0.4), HOLZ, Enum.Material.Wood)
	end
end

------------------------------------------------------------------ Rote Sperren. Zu heißt wirklich zu: eine feste Wand dahinter
-- { Gruppe, x, z, Breite, Achse der Öffnung, Boden }
local SPERREN = {
	{ "Zimmer", -35, 7, 8, "z", 0 },
	{ "Zimmer", -35, 27, 8, "z", 0 },
	{ "Oben", -27, 34, 12.8, "x", 18 },
	{ "Oben", 27, 34, 12.8, "x", 18 },
	{ "Oben", -10, 34, 8, "x", 18 },
	{ "Oben", 10, 34, 8, "x", 18 },
}
for _, z in { 27, 7, -7, -27 } do
	table.insert(SPERREN, { "Oben", -34, z, 8, "z", 18 })
end
for _, z in { 24, -24 } do
	table.insert(SPERREN, { "Oben", 34, z, 8, "z", 18 })
end
M.SPERREN = SPERREN
local function sperren(map)
	local ordner = neu("Folder", "Sperren", map)
	for _, s in SPERREN do
		local b, quer = s[4] / 2, s[5] == "x"
		local hx, hz = quer and b or 0.5, quer and 0.5 or b
		local wand = unsichtbar(ordner, s[1], s[2] - hx, s[2] + hx, s[6], s[6] + 12, s[3] - hz, s[3] + hz)
		-- Zum Flur oder ins Zimmer gedreht, ein Stück vor der Öffnung
		local innen = s[6] == 0 and CFrame.Angles(0, -math.pi / 2, 0)
			or quer and CFrame.Angles(0, math.pi, 0)
			or CFrame.Angles(0, s[2] < 0 and math.pi / 2 or -math.pi / 2, 0)
		local ebene = CFrame.new(s[2], s[6], s[3]) * innen * CFrame.new(0, 0, 0.7)
		linien(wand, "Kreide", ebene, {
			{ { -b + 0.3, 0.6 }, { b - 0.3, 9 } },
			{ { -b + 0.3, 9 }, { b - 0.3, 0.6 } },
			{ { -b + 0.2, 4.8 }, { b - 0.2, 4.8 } },
		}, 0.16, true)
	end
end
-- gruppe: "Zimmer" oder "Oben"
function M.sperre(map, gruppe, zu)
	for _, w in map.Sperren:GetChildren() do
		if w.Name == gruppe then
			w.CanCollide = zu
			for _, o in w.Kreide:GetChildren() do
				o.Transparency = zu and 0 or 1
			end
		end
	end
end

------------------------------------------------------------------ Kreide für die Pause
function M.pausenkreide(map)
	map.Pausenkreide:ClearAllChildren()
	for i, o in Zahlen.Pause.Orte do
		local m = neu("Model", tostring(i), map.Pausenkreide)
		local mitte = CFrame.new(o[1], 0.16, o[2]) * CFrame.Angles(0, i * 1.3, 0)
		for j, v in { { 0, 0, 0 }, { 0.5, 0.3, 0.7 } } do
			local p = teil(
				m,
				"Stueck",
				mitte * CFrame.new(v[1], 0, v[2]) * CFrame.Angles(0, v[3], 0),
				Vector3.new(1.1, 0.28, 0.28),
				Strich.WEISS,
				Enum.Material.Neon
			)
			p.Shape = Enum.PartType.Cylinder
			if j == 1 then
				m.PrimaryPart = p
				neu("PointLight", "Schein", p, { Range = 6, Brightness = 0.7, Color = Strich.WEISS })
			end
		end
	end
end

-- Die Kiste auf dem Spind: Holz, Deckel, ein Schwamm schaut heraus
function M.kiste(map, cf)
	local m = neu("Model", "Kiste", map)
	m.PrimaryPart = teil(m, "Boden", cf, Vector3.new(1.5, 0.12, 1.5), HOLZ, Enum.Material.Wood)
	for _, v in { { 0.7, 0, 0.1, 1.5 }, { -0.7, 0, 0.1, 1.5 }, { 0, 0.7, 1.5, 0.1 }, { 0, -0.7, 1.5, 0.1 } } do
		for hoch = 0, 2 do
			teil(
				m,
				"Latte",
				cf * CFrame.new(v[1], 0.18 + hoch * 0.3, v[2]),
				Vector3.new(v[3], 0.22, v[4]),
				HOLZ,
				Enum.Material.Wood
			)
		end
	end
	teil(
		m,
		"Schwamm",
		cf * CFrame.new(0.1, 0.8, 0) * CFrame.Angles(0.2, 0.5, 0.3),
		Vector3.new(0.9, 0.4, 0.55),
		Color3.fromRGB(206, 176, 74),
		Enum.Material.Fabric
	)
	local zeichen = {}
	for _, s in Strich.form("Sonne", 0.8) do
		table.insert(zeichen, s)
	end
	local innen = cf.Position * Vector3.new(-1, 0, -1)
	innen = math.abs(innen.X) > math.abs(innen.Z) and Vector3.new(innen.X, 0, 0) or Vector3.new(0, 0, innen.Z)
	local vorn = CFrame.lookAt(cf.Position, cf.Position - innen)
	linien(m, "Zeichen", vorn * CFrame.new(0, 0.48, 0.82), zeichen, 0.06)
	neu("PointLight", "Schein", m.PrimaryPart, { Range = 7, Brightness = 0.5, Color = Strich.WEISS })
	return m
end

function M.baue(map)
	kreidewelt(map)
	dinge(map)
	rolltafeln(map)
	sperren(map)
end
return M
