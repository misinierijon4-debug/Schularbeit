-- Alan ist 8,5 Studs hoch: Er muss mit 2 Studs Radius und 9 Studs Höhe überall hinkommen.
-- Außerdem: keine Löcher über Wänden und nichts Großes, durch das man hindurchläuft.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local map = r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik
local function key(x, z)
	return x * 1000 + z
end
local fest, geister, ziele, start = {}, {}, {}, nil
local decken, mauern = {}, {}
local LUFT = { Pfuetze = true, Guss = true, Kesselguss = true, Schutt = true, Bodenplatte = true }
for _, p in map:GetDescendants() do
	if not p:IsA("BasePart") then
		continue
	end
	local pos, s, c = p.CFrame.Position, p.Size / 2, p.CFrame
	local function halb(achse)
		local v = c:VectorToObjectSpace(achse)
		return math.abs(v.X) * s.X + math.abs(v.Y) * s.Y + math.abs(v.Z) * s.Z
	end
	local hx, hy, hz = halb(r.Vector3.xAxis), halb(r.Vector3.yAxis), halb(r.Vector3.zAxis)
	-- Ziele im Anbau liegen auf mehreren Stockwerken, die prüft tests/anbau.luau
	local raum = p
	while raum.Parent ~= map do
		raum = raum.Parent
	end
	local alt = not raum:GetAttribute("Anbau")
	if not alt then
		-- nur als Hindernis merken
	elseif p:HasTag("MonsterWeg") or p:HasTag("MonsterStart") then
		table.insert(ziele, pos)
		start = p:HasTag("MonsterStart") and pos or start
	end
	if alt and p:HasTag("Versteck") then -- hier stellt sich Alan vor den Spind
		table.insert(ziele, pos + r.Vector3.new(0, 0, 4.5))
	end
	local lo, hi = pos.Y - hy, pos.Y + hy
	if p.Name == "Decke" then
		table.insert(decken, { pos.X - hx, pos.X + hx, pos.Z - hz, pos.Z + hz, lo })
	elseif p.Name == "Mauer" then
		table.insert(mauern, { pos.X - hx, pos.X + hx, pos.Z - hz, pos.Z + hz, hi })
	end
	if p.CanCollide and hi > 0.7 and lo < 9 and p.Name ~= "Verriegelt" and p.Name ~= "Riegel" then
		for x = math.ceil(pos.X - hx - 1.99), math.floor(pos.X + hx + 1.99) do
			for z = math.ceil(pos.Z - hz - 1.99), math.floor(pos.Z + hz + 1.99) do
				fest[key(x, z)] = fest[key(x, z)] or p
			end
		end
	elseif not p.CanCollide and p.Transparency < 0.9 and lo < 5 and hi > 1 then
		local gross = math.min(hx, hz) * 2
		-- Schräge Kabel und Stangen haben einen großen Umriss, sind selbst aber dünn
		local masse = { s.X, s.Y, s.Z }
		table.sort(masse)
		gross = math.min(gross, masse[2] * 2)
		if gross > 0.55 and hy > 0.5 and not LUFT[p.Parent.Name] and not p:FindFirstChildOfClass("SpecialMesh") then
			table.insert(geister, { p, hx, hz })
		end
	end
end
-- Decken brauchen an jeder Seite eine Wand, die bis zu ihnen hinaufreicht
for _, d in decken do
	for _, m in mauern do
		local laengsX = m[2] - m[1] > m[4] - m[3]
		local anKante = laengsX and (math.abs(m[3] + 0.5 - d[3]) < 0.1 or math.abs(m[3] + 0.5 - d[4]) < 0.1)
			or not laengsX and (math.abs(m[1] + 0.5 - d[1]) < 0.1 or math.abs(m[1] + 0.5 - d[2]) < 0.1)
		local daneben = laengsX and math.min(m[2], d[2]) - math.max(m[1], d[1]) > 2
			or not laengsX and math.min(m[4], d[4]) - math.max(m[3], d[3]) > 2
		if anKante and daneben then
			assert(m[5] >= d[5] - 0.01, `Loch über der Wand bei {m[1]}/{m[3]}: {m[5]} statt {d[5]} hoch`)
		end
	end
end
local gesehen, liste, i = {}, { { math.round(start.X), math.round(start.Z) } }, 1
while i <= #liste do
	local x, z = table.unpack(liste[i])
	i += 1
	if gesehen[key(x, z)] or fest[key(x, z)] or math.abs(x) > 80 or z < -140 or z > 28 then
		continue
	end
	gesehen[key(x, z)] = true
	for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
		table.insert(liste, { x + d[1], z + d[2] })
	end
end
local fehler = {}
for _, z in ziele do
	local k = key(math.round(z.X), math.round(z.Z))
	if not gesehen[k] then
		table.insert(fehler, `Alan kommt nicht nach {z.X}/{z.Z} (im Weg: {fest[k] and fest[k]:GetFullName()})`)
	end
end
for _, g in geister do
	local p = g[1]
	local x, z = math.round(p.CFrame.Position.X), math.round(p.CFrame.Position.Z)
	local ringsum = false
	for dx = -math.ceil(g[2]), math.ceil(g[2]) do
		for dz = -math.ceil(g[3]), math.ceil(g[3]) do
			ringsum = ringsum or gesehen[key(x + dx, z + dz)]
		end
	end
	if ringsum then
		table.insert(fehler, `{p.Parent.Name}.{p.Name} bei {x}/{z}: man läuft hindurch`)
	end
end
assert(#fehler == 0, table.concat(fehler, "\n"))
print(#ziele, "Ziele für Alan erreichbar, Wände geschlossen, keine Geisterteile im Weg.")
