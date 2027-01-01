local n = tonumber(require("@lune/process").args[1])
local V = require("@lune/roblox").Vector3.new
local s = require("./welt").neu({ table.unpack({ "A", "B", "C", "D" }, 1, n) })
local p = s.leute[1]
s.start()
local pult = V(0, 3, 19)
s.halte(p, "Kurbeln", 14)
assert(s.a("Stand") == 0, "Kurbeln aus der Ferne")
s.setze(p, pult, V(0, 0, -1))
s.laufe(0.2)
s.sage(p, "Halten", "Kurbeln")
s.laufe(2)
assert(not s.a("Kurbelt") and s.a("Stand") == 0, "Verlorenes Loslassen")
s.halte(p, "Kurbeln", 21.6)
assert(s.a("Viertel") == 1 and (s.ort(p) - pult).Magnitude < 0.01)
s.sage(p, "Los")
s.laufe(1.5)
assert(s.a("Stand") == 0.25 and not s.a("Kurbelt"))
local wache = s.leute[2] or p
if p ~= wache then
	s.setze(wache, V(7, 3, 16), V(0, 0, -1))
end
local aus, mitte, vorher = false, false, 1
local von = s.welt.zeit
local ziel = s.laufe(55, function()
	if s.a("Phase") == "Ende" then
		return true
	end
	local v = s.a("Viertel")
	assert(v >= vorher)
	vorher = v
	if v == 3 and s.a("Dunkel") then
		aus = true
	end
	if aus and v == 3 and not s.a("Dunkel") and not mitte then
		assert(math.abs((s.hasan() * V(1, 0, 1)).Magnitude - 9.75) < 0.05)
		mitte = true
	end
	s.hin(wache, s.hasan() + V(0, 2, 0))
	s.sage(p, "Halten", "Kurbeln")
end)
assert(ziel and s.a("Gut") and s.a("Stand") == 1 and aus and mitte, "Fahrt hängt " .. s.a("Stand"))
assert(s.welt.zeit - von > 16 and #s.geschafft == 1 and s.geschafft[1])
s.laufe(3.3)
s.sage(p, "Nochmal")
s.laufe(0.4)
assert(s.a("Runde") == 2 and s.a("Phase") == "Ankunft" and s.a("Stand") == 0)
assert(s.post[#s.post].daten.kurz)
print("Gewonnen und neu gestartet mit", n, "Spieler(n)")
