-- Zettel: Jeder liegt frei am Boden im richtigen Raum, ist erreichbar und zählt nur einmal.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local g = require("./gelaende")
local Zettel = require("../src/shared/Zettel")
local V = r.Vector3.new
local map = r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik
local start
for _, p in map:GetDescendants() do
	start = start or p:HasTag("SpielerStart") and p.CFrame.Position
end
local wege = g.laufen(g.spalten(g.teile(map, { Verriegelt = true, Riegel = true }), 1.49), V(start.X, 0, start.Z), 5.5)
for nr, z in Zettel do
	local x, y, zz = z.ort[1], z.ort[2] - 0.06, z.ort[3]
	assert(map:FindFirstChild(z.raum), z.raum)
	assert(wege.bei(x, zz, y), `Zettel {nr} ({z.raum}) ist nicht erreichbar`)
	assert(utf8.len(z.text) <= 130, `Zettel {nr} ist zu lang`)
	-- Der Boden darunter gehört zum Raum, und nichts liegt darüber
	local boden
	for _, p in map[z.raum]:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			local d = p.CFrame:PointToObjectSpace(V(x, y, zz))
			local s = p.Size / 2
			if math.abs(d.X) <= s.X and math.abs(d.Y) <= s.Y + 0.1 and math.abs(d.Z) <= s.Z then
				boden = p
			end
			local o = p.CFrame:PointToObjectSpace(V(x, y + 0.5, zz))
			assert(
				math.abs(o.X) > s.X or math.abs(o.Y) > s.Y or math.abs(o.Z) > s.Z,
				`Zettel {nr} steckt unter {p.Name}`
			)
		end
	end
	assert(boden, `Unter Zettel {nr} ist kein Boden aus {z.raum}`)
end

local welt = require("./attrappe").neu()
local karte = welt.neu("Model", { Name = "Fabrik" })
karte.Parent = welt.workspace
local duo, server = welt.lade("src/server/Duo"), welt.lade("src/server/Zettel")
local geschickt, lies = {}, {}
duo.an = function(p, name, nr)
	table.insert(geschickt, { p, name, nr })
end
server.start({
	map = karte,
	prompt = function(_, _, _, fn)
		table.insert(lies, fn)
	end,
})
assert(#lies == #Zettel and karte:GetAttribute("Zettel") == 0)
local a, b = welt.spieler("A", 0, 0), welt.spieler("B", 0, 0)
lies[1](a)
lies[1](a)
lies[1](b)
assert(karte:GetAttribute("Zettel") == 1 and #geschickt == 3 and geschickt[3][1] == b and geschickt[3][3] == 1)
for _, f in lies do
	f(b)
end
assert(karte:GetAttribute("Zettel") == #Zettel)
print(`{#Zettel} Zettel liegen frei, sind erreichbar und zählen einmal.`)
