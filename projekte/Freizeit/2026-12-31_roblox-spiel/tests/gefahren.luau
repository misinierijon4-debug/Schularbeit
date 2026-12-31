local fs = require("@lune/fs")
local map = require("@lune/roblox").deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik
local wege = require("../src/shared/Wege")
local c = require("../src/shared/Level/Fabrik").Gefahren
local valid = wege.raster(map)
assert(valid({}))
local n = 0
for i, tuer in c.Tueren do
	for j, andere in c.Tueren do
		if j > i and valid({ tuer, andere }) then
			n += 1
		end
	end
end
print(n, "sichere Türpaare")
local frei, seen = valid({}, { { -14.5, -22, 6, 3 } })
assert(frei)
assert(n >= 20, "Zu wenige sichere Türpaare")
assert(not valid({ c.Tueren[1], c.Tueren[2] }))
local plan, id = wege.wahl(c, valid, 0)
assert(valid(plan))
local _, nextId = wege.wahl(c, valid, id)
assert(id == 0 or id ~= nextId)
assert(#wege.wahl(c, function()
	return false
end, id) == 0)
-- Mit umgekippten Kisten jeden Schritt bis direkt vor das geschlossene Tor prüfen.
for i = 2, #c.Fluchtweg do
	local a, b = c.Fluchtweg[i - 1], c.Fluchtweg[i]
	local steps = math.max(math.abs(a[1] - b[1]), math.abs(a[2] - b[2]))
	for k = 0, steps do
		local x = math.round(a[1] + (b[1] - a[1]) * k / steps)
		local z = math.round(a[2] + (b[2] - a[2]) * k / steps)
		if z < 28 then
			assert(seen[x * 1000 + z], `Fluchtweg blockiert bei {x}, {z}`)
		end
	end
end
local g = require("../src/shared/Gefahren")
assert(g.startbar("Streife", "Rezept") and not g.startbar("Jagd", "Rezept"))
assert(not g.startbar("Suche", "Flucht") and not g.startbar("Horchen", "Tor"))
assert(g.front(c, 12, 12) == -140 and g.front(c, 19, 12) > 30)
assert(g.sicher(c, 0, 3, 0) and g.sicher(c, 19, 17, -111))
assert(not g.sicher(c, 19, 3, -111) and not g.sicher(c, 45, 3, 0))
assert(g.wellenfrei(c, -55, 3, 5) and g.wellenfrei(c, -175, -11, -60) and not g.wellenfrei(c, -55, 3, -45))
assert(g.treffer(c, 5, -10) and g.treffer(c, -2, 4) and not g.treffer(c, -7, -11))
local age, warn, out = g.spind(c, 14, 1, false)
assert(age == 15 and warn and not out)
assert(g.spind(c, age, 23, true) == 15)
assert(select(3, g.spind(c, age, 5, false)))
local progress = 0
for _ = 1, 4 do
	progress = g.licht(c, progress, 0.2, true)
end
assert(g.licht(c, progress, 0.1, false) == 0)
assert(select(2, g.licht(c, progress, 0.2, true)))
assert(not select(2, g.licht(c, 0, 10, true)))
print("Welle, Geist, Spind, Sperren und Fluchtweg geprüft.")
