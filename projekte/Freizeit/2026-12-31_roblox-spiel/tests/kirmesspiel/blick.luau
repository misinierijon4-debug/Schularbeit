local s = require("./welt").neu({ "A", "B" })
local V = require("@lune/roblox").Vector3.new
local Blick = s.welt.lade("src/server/Kirmes/Blick")
local p = s.leute[1]
local w = p.Character.PrimaryPart
local z = { lampe = true }
s.setze(p, V(0, 3, 55), V(0, 0, -1))
local function sieht(d, t, f)
	return Blick.sieht(z, w, V(0, 4.5, 55 - d), t or 1, f or function()
		return true
	end)
end
for _, v in { false, {}, 1, V(0, 0, 0), V(0, 0, -2), V(0 / 0, 0, -1) } do
	Blick.melde(z, v, 1)
	assert(not sieht(10))
end
Blick.melde(z, V(0, 0, -1), 1)
assert(sieht(45) and not sieht(45.1) and not sieht(3, 1.5))
assert(not sieht(12, 1, function()
	return false
end))
z.lampe = false
assert(sieht(20) and not sieht(21))
Blick.melde(z, V(0.8, 0, -0.6), 2)
assert(sieht(10, 2))
Blick.melde(z, V(0, 0, 1), 3)
assert(not sieht(-10, 3), "Blick durch den Hinterkopf")
s.start()
local h = s.welt.workspace.Hasan
local function hin()
	s.hin(p, s.hasan() + V(0, 1.9, 0))
end
s.laufe(5.25, hin)
local ort = s.hasan()
assert(ort.Z == 28 and h:GetAttribute("Still"))
s.welt.blockiert = function(_, _, filter)
	if not filter.RespectCanCollide then
		return { Instance = s.karte }
	end
end
s.laufe(0.06, hin)
local sprung = (ort - s.hasan()).Magnitude
assert(sprung >= 2 and sprung <= 4, "Ein einzelner Sichtschatten muss reichen")
s.laufe(0.36, hin)
assert((ort - s.hasan()).Magnitude > 3, "Kein Vorrücken im Sichtschatten")
s.welt.blockiert = nil
s.laufe(0.15, hin)
local cf, zeit = h.PrimaryPart.CFrame, h:GetAttribute("Schrittzeit")
s.laufe(0.45, hin)
assert(h:GetAttribute("Still") and h.PrimaryPart.CFrame == cf and h:GetAttribute("Schrittzeit") == zeit)
s.laufe(2, hin)
assert(h.PrimaryPart.CFrame == cf and not s.a("Dunkel"), "Kein Zwangsschritt bei der Lampe")
s.laufe(1.6, function()
	s.hin(p, V(0, 4, 70))
end)
assert(s.hasan().Z > 36, "Wegschauen zeigt die Regel")
-- Gegen die wirklich gebauten Sichtkörper: Strahl am Südrand durch den Bauch des ersten Pferdes.
local werk = s.karte.Karussell.Kurbelwerk
local function verdeckt()
	for _, teil in werk:GetChildren() do
		if teil.Name ~= "Sicht" then
			continue
		end
		for i = 0, 65 do
			local punkt = teil.CFrame:PointToObjectSpace(V(0, 4, 14 - i * 0.1))
			local a = teil.Size / 2
			if math.abs(punkt.X) < a.X and math.abs(punkt.Y) < a.Y and math.abs(punkt.Z) < a.Z then
				assert(teil.CanQuery and not teil.CanCollide)
				return true
			end
		end
	end
	return false
end
assert(verdeckt())
s.laufe(6.2)
s.setze(p, V(0, 3, 19), V(0, 0, -1))
s.laufe(0.12)
s.laufe(0.9, function()
	s.hin(p, V(0, 3, 15.8))
	s.sage(p, "Halten", "Kurbeln")
end)
assert(not verdeckt() and s.a("Winkel") > 0.34)
local anzahl = 0
for _, teil in s.karte:GetDescendants() do
	if teil:IsA("BasePart") then
		anzahl += 1
	end
end
assert(anzahl <= 9000)
assert(werk.Pult.CanCollide and werk.Reling.CanCollide and s.karte.Karussell.KarussellScheibe.Pferd_1.Platz)
print("Blick, Stillstand der Pose, Wand, drehendes Pferd, Lampe und Budget", anzahl)
