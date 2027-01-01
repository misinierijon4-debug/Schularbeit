local Welt = require("./welt")
local V = require("@lune/roblox").Vector3.new
local function starten(n)
	local s = Welt.neu({ table.unpack({ "A", "B", "C", "D" }, 1, n) })
	s.start()
	s.laufe(59.9)
	for _, p in s.leute do
		assert(not p:GetAttribute("Gefangen"))
	end
	return s
end
local function fang(s)
	local q
	assert(
		s.laufe(22, function()
			for _, p in s.leute do
				if p:GetAttribute("Gefangen") then
					q = p
					return true
				end
			end
			return false
		end),
		"Kein Fang"
	)
	assert(q.Character.Humanoid.Sit and q.Character.PrimaryPart.Anchored and q.Character.Holzmaske)
	assert(q:GetAttribute("Pferd"))
	return q
end
local s = starten(2)
local q = fang(s)
local p = s.leute[1] == q and s.leute[2] or s.leute[1]
local vor = s.ort(q)
s.laufe(0.85)
assert((s.ort(q) - vor).Magnitude > 0.8 and (s.hasan() - vor).Magnitude > 15)
s.sage(q, "Halten", "Glocke")
s.laufe(0.2)
assert(s.post[#s.post].daten.name == "Glocke")
local function rand()
	local x = (s.ort(q) * V(1, 0, 1)).Unit
	s.setze(p, x * 14.1 + V(0, 3, 0), -x)
end
s.sage(p, "Halten", "Retten")
s.laufe(1.6)
assert(q:GetAttribute("Gefangen"), "Fernrettung")
rand()
s.laufe(0.2)
assert(p:GetAttribute("Aktion") == "Retten")
s.halte(p, "Retten", 1.2)
assert(q:GetAttribute("Gefangen"))
s.halte(p, "Retten", 0.55)
assert(not q:GetAttribute("Gefangen") and not q.Character.PrimaryPart.Anchored and not q.Character.Holzmaske)
local gruppe = starten(4)
local gast = fang(gruppe)
gruppe.laufe(14.8, function()
	for _, wache in gruppe.leute do
		if wache ~= gast then
			gruppe.hin(wache, gruppe.hasan() + V(0, 2, 0))
		end
	end
end)
assert(gast:GetAttribute("Gefangen"))
gruppe.laufe(0.4)
assert(not gast:GetAttribute("Gefangen") and gruppe.a("Phase") == "Fahrt")
local duo = starten(2)
fang(duo)
duo.laufe(14.8)
assert(duo.a("Phase") == "Ende" and #duo.geschafft == 1 and not duo.geschafft[1])
local allein = starten(1)
for i = 1, 3 do
	local a = fang(allein)
	allein.laufe(3.8)
	assert(a:GetAttribute("Gefangen"))
	allein.laufe(0.5)
	assert(not a:GetAttribute("Gefangen") and a:GetAttribute("Chancen") == 3 - i)
end
fang(allein)
allein.laufe(0.2)
assert(allein.a("Phase") == "Ende" and not allein.a("Gut"))
local licht = Welt.neu({ "A" })
licht.start()
licht.laufe(55.2)
local a = licht.leute[1]
licht.setze(a, V(-8, 3, 17), V(0, 0, -1))
licht.laufe(0.2)
assert(a:GetAttribute("Aktion") == "Licht")
licht.sage(a, "Halten", "Licht")
licht.laufe(0.2)
local pos = licht.hasan()
licht.laufe(4.5)
assert(licht.a("Strahler") == 1 and pos == licht.hasan())
licht.laufe(1)
assert(licht.a("Strahler") == 0 and a:GetAttribute("Aktion") ~= "Licht" and (licht.hasan() - pos).Magnitude > 1)
print("Maske, Rückzug, Glocke, Rettung, 15 s, dreimal 4 s, Verlust und knapper Strahler")
