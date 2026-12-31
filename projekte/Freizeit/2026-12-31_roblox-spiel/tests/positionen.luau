-- Raster in Studs mit 3 Studs Breite, 5.5 Höhe und ohne Sprünge.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local map = r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik
local groups = {}
local blocked = {}
local function key(x, z)
	return x * 1000 + z
end
local n = 0
for _, p in map:GetDescendants() do
	for _, tag in p:GetTags() do
		groups[tag] = groups[tag] or {}
		table.insert(groups[tag], p)
	end
	if not p:IsA("BasePart") then
		continue
	end
	n += 1
	assert(p.Anchored, p.Name)
	local pos, s = p.CFrame.Position, p.Size / 2
	local c = p.CFrame
	local function radius(v)
		return math.abs(v.X) * s.X + math.abs(v.Y) * s.Y + math.abs(v.Z) * s.Z
	end
	local h = radius(c:VectorToObjectSpace(r.Vector3.yAxis))
	if p.Name ~= "Boden" then
		assert(pos.Y - h >= -0.015, p.Name .. " unter Boden")
	end
	if not p.CanCollide or pos.Y + h < 0.01 or pos.Y - h > 5.5 then
		continue
	end
	local dx = radius(c:VectorToObjectSpace(r.Vector3.xAxis)) + 1.49
	local dz = radius(c:VectorToObjectSpace(r.Vector3.zAxis)) + 1.49
	for x = math.ceil(pos.X - dx), math.floor(pos.X + dx) do
		for z = math.ceil(pos.Z - dz), math.floor(pos.Z + dz) do
			blocked[key(x, z)] = true
		end
	end
end
assert(n < 5000)
local counts = {
	SpielerStart = 4,
	Taschenlampe = 4,
	SicherungPlatz = 9,
	Sicherungskasten = 1,
	Ausgang = 1,
	Versteck = 12,
	MonsterStart = 1,
	MonsterWeg = 17,
	Lampe = 24,
	Band = 2,
	Tafel = 10,
	Tropfen = 1,
}
for tag, num in counts do
	assert(groups[tag] and #groups[tag] == num, tag)
end
local queue = { groups.SpielerStart[1].CFrame.Position }
local seen = {}
local function free(x, z)
	return x > -30 and x < 80 and z > -70 and z < 30 and not blocked[key(x, z)]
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
local lockers = 0
for tag, items in groups do
	for _, p in items do
		if not p:IsA("BasePart") then
			continue
		end
		local x, z = p.CFrame.Position.X, p.CFrame.Position.Z
		if tag == "Versteck" then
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
		elseif tag == "Lampe" or tag == "Band" or tag == "Tafel" or tag == "Tropfen" then
			continue
		end
		check(x, z, tag)
	end
end
assert(lockers == 6)
for _, room in map:GetChildren() do
	local ways = 0
	for _, p in groups.MonsterWeg do
		if p.Parent == room then
			ways += 1
		end
	end
	assert(ways >= 3, room.Name)
end
for _, d in { { 0, -20 }, { 30, 5 }, { 55, -20 }, { 30, -45 } } do
	check(d[1], d[2], "Tür")
end
for _, d in { { 0, 30 }, { 0, -70 }, { 55, -70 }, { -30, -45 } } do
	assert(blocked[key(d[1], d[2])])
end
print(n, "Teile. Alle Spielpunkte erreichbar, 4 Durchgänge offen, 4 Tore zu.")
