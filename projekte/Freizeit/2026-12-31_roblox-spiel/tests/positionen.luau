-- Raster in Studs mit 3 Studs Breite, 5.5 Höhe und ohne Sprünge.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local map = r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik
local groups = {}
local blocked = {}
local obstacles = {}
local openRoute = {}
local function key(x, z)
	return x * 1000 + z
end
local steps = { [-19] = {}, [19] = {} }
local n, neu = 0, 0 -- alte Fabrik und Anbau werden getrennt gezählt
-- Der Anbau hat mehrere Stockwerke, seine Wege prüft tests/anbau.luau
local function imAnbau(p)
	local raum = p
	while raum.Parent ~= map do
		raum = raum.Parent
	end
	return raum:GetAttribute("Anbau") == true
end
for _, p in map:GetDescendants() do
	for _, tag in p:GetTags() do
		groups[tag] = groups[tag] or {}
		table.insert(groups[tag], p)
	end
	if not p:IsA("BasePart") then
		continue
	end
	if imAnbau(p) then
		neu += 1
	else
		n += 1
	end
	assert(p.Anchored, p.Name)
	local pos, s = p.CFrame.Position, p.Size / 2
	local c = p.CFrame
	local function radius(v)
		return math.abs(v.X) * s.X + math.abs(v.Y) * s.Y + math.abs(v.Z) * s.Z
	end
	local h = radius(c:VectorToObjectSpace(r.Vector3.yAxis))
	if p.Name == "Stufe" then
		local j = p:GetAttribute("Stufe")
		assert(math.abs(pos.Y + s.Y - j * 0.5) < 0.01 and math.abs(pos.Z + 78.5 + j) < 0.01 and s.X >= 4 and s.Z >= 0.5)
		steps[pos.X][j] = true
	end
	if p.Name ~= "Boden" and p.Name ~= "Vorplatz" and not imAnbau(p) then
		assert(pos.Y - h >= -0.015, p.Name .. " unter Boden")
	end
	if not p.CanCollide or pos.Y + h < 0.01 then
		continue
	end
	local dx = radius(c:VectorToObjectSpace(r.Vector3.xAxis)) + 1.49
	local dz = radius(c:VectorToObjectSpace(r.Vector3.zAxis)) + 1.49
	for x = math.ceil(pos.X - dx), math.floor(pos.X + dx) do
		for z = math.ceil(pos.Z - dz), math.floor(pos.Z + dz) do
			local k = key(x, z)
			if pos.Y - h < 5.5 then
				blocked[k] = true
				if p.Name ~= "Verriegelt" and p.Name ~= "Riegel" then
					openRoute[k] = true
				end
			end
			if pos.Y - h < 20 then
				obstacles[k] = obstacles[k] or {}
				table.insert(obstacles[k], { p.Name, pos.Y - h, pos.Y + h })
			end
		end
	end
end
-- 9.000 Teile für die ganze Karte, davon höchstens 4.000 im Anbau
assert(n + neu < 9000 and neu <= 4000)
local counts = {
	Alarm = 29,
	Fallgitter = 19,
	Fallhebel = 38,
	Dampfventil = 14,
	Raum = 15,
	Spindtuer = 30,
	Kaltluft = 2,
	Schatten = 12,
	SpielerStart = 4,
	Taschenlampe = 4,
	SicherungPlatz = 13,
	Sicherungskasten = 1,
	Ausgang = 1,
	Versteck = 30,
	ZutatPlatz = 15,
	Kessel = 1,
	Schluessel = 1,
	Statue = 8,
	Blut = 10,
	Flucht = 1,
	TorTeil = 4,
	Gold = 3,
	Schokolade = 1,
	MonsterStart = 1,
	MonsterWeg = 68,
	Lampe = 81,
	Band = 2,
	Tafel = 10,
	Tropfen = 1,
}
for tag, num in counts do
	assert(groups[tag] and #groups[tag] == num, `{tag}: {groups[tag] and #groups[tag]} statt {num}`)
end
local queue = { groups.SpielerStart[1].CFrame.Position }
local seen = {}
local function free(x, z)
	return x > -80 and x < 80 and z > -140 and z < 30 and (z < -20 or x > -30) and not blocked[key(x, z)]
end
local i = 1
while i <= #queue do
	local p = queue[i]
	i += 1
	local x, z = math.round(p.X), math.round(p.Z)
	if seen[key(x, z)] or not free(x, z) then
		continue
	end
	seen[key(x, z)] = true
	for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
		table.insert(queue, r.Vector3.new(x + d[1], 0, z + d[2]))
	end
end
local function check(x, z, name)
	assert(seen[key(math.round(x), math.round(z))], `{name} unerreichbar ({x}/{z})`)
end
local function overhead(x, z, y)
	for _, v in obstacles[key(x, z)] or {} do
		if v[1] ~= "Stufe" and not (v[1] == "Steg" and y >= 13.5 and v[3] <= 14.01) then
			assert(v[3] <= y + 0.01 or v[2] >= y + 5.5, `{v[1]} bei {x}/{z} blockiert Steg`)
		end
	end
end
for z = 26, 36 do
	assert(not openRoute[key(0, z)], "Tor bleibt versperrt")
end
local lockers = 0
for tag, items in groups do
	for _, p in items do
		if not p:IsA("BasePart") or imAnbau(p) then
			continue
		end
		local x, z = p.CFrame.Position.X, p.CFrame.Position.Z
		if tag == "Raum" then
			continue
		elseif tag == "Kessel" then
			assert(p.CFrame.Position.Y > 14 and map["Kesselhalle"].Steg.CFrame.Position.Y > 13)
			for a, row in steps do
				check(a, -76, "Treppenanfang")
				assert(#row == 28)
				for j = 1, 28 do
					assert(row[j])
					overhead(a, -79 - j, j * 0.5)
				end
				for z = -111, -107 do
					overhead(a, z, 14)
				end
			end
			continue
		elseif tag == "Schluessel" then
			x += 4
		elseif
			tag == "Flucht"
			or tag == "Statue"
			or tag == "Blut"
			or tag == "Gold"
			or tag == "TorTeil"
			or tag == "Schokolade"
		then
			continue
		elseif tag == "Versteck" then
			z += 4.5
			if p.Parent.Name == "Umkleide" then
				lockers += 1
			end
		elseif tag == "Taschenlampe" then
			z += 4
		elseif tag == "Sicherungskasten" then
			x -= 5
		elseif tag == "Ausgang" then
			z -= 4
		elseif tag == "Kurbel" then
			z -= 2.4 -- dort steht, wer sie dreht (server/Kurbeln.luau)
		elseif tag == "Kurbelrad" then
			continue
		elseif tag == "Fallhebel" or tag == "Dampfventil" then
			-- Man steht davor im Raum, nicht in der Wand
			-- (ein Pult davor stört nicht, der Hebel reicht 16 Studs weit)
			local l = p.CFrame.LookVector
			local weit = seen[key(math.round(x + l.X * 2.4), math.round(z + l.Z * 2.4))] and 2.4 or 3.8
			x, z = x + l.X * weit, z + l.Z * weit
		elseif tag == "Lampe" or tag == "Band" or tag == "Tafel" or tag == "Tropfen" then
			continue
		end
		check(x, z, tag)
	end
end
assert(lockers == 6)
local deck = map.Kesselhalle.Steg
assert(math.abs(deck.CFrame.Position.Y + deck.Size.Y / 2 - 14) < 0.01 and deck.Size.X >= 46 and deck.Size.Z >= 8)
for x = -19, 19 do
	overhead(x, -112, 14)
end
assert((groups.Kessel[1].CFrame.Position - r.Vector3.new(0, 17, -112)).Magnitude < 7)
for _, room in map:GetChildren() do
	local ways = 0
	for _, p in groups.MonsterWeg do
		if p.Parent == room then
			ways += 1
		end
	end
	assert(ways >= 3, room.Name)
end
for _, d in
	{
		{ 0, -20 },
		{ 30, 5 },
		{ 55, -20 },
		{ 30, -45 },
		{ 0, -70 },
		{ 55, -70 },
		{ -30, -45 },
		{ 30, -105 },
		{ -30, -105 },
		{
			-55,
			-70,
		},
	}
do
	check(d[1], d[2], "Tür")
end
assert(blocked[key(0, 30)])
local ingredients = { Kakao = 0, Milch = 0, Zucker = 0 }
for _, v in groups.ZutatPlatz do
	ingredients[v:GetAttribute("Zutat")] += 1
end
for _, count in ingredients do
	assert(count == 5)
end
print(n, "alte Teile, 10 Innentüren, zwei Treppen und alle Fundorte geprüft.")
