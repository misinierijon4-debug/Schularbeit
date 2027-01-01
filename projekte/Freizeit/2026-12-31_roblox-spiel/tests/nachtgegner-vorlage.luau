-- Realer Client-Koordinator, nur die Rig-Animation ersetzt durch eine Testdarstellung.
-- Die importierte Vorlage erscheint später, bleibt unverändert und darf keinen
-- Ersatz zusätzlich hinterlassen. Ein beschädigter Rig-Pfad wird abgefangen.
local r = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local V = r.Vector3.new
local welt = r.Instance.new("Folder")
local start = luau.load(fs.readFile("src/client/Nacht/Gegnerbild.luau"), {
	debugName = "Gegnerbild",
	environment = {
		workspace = welt,
		Instance = r.Instance,
		Color3 = r.Color3,
		Enum = r.Enum,
		CFrame = r.CFrame,
		Vector3 = r.Vector3,
	},
})()
local karte = r.Instance.new("Folder")
karte.Parent = welt
local vorlage, tick
local spieler = r.Instance.new("Folder")
local takt = {
	Connect = function(_, cb)
		tick = cb
		return {
			Disconnect = function()
				tick = nil
			end,
		}
	end,
}
local fehler = false
local bilder = 0
local function bauen(m)
	assert(m ~= vorlage and m:IsA("Model"))
	if fehler then
		error("Test: kaputtes Rig")
	end
	return function(wurzel)
		m:FindFirstChild("ImportMesh").CFrame = wurzel
		bilder += 1
	end
end
start.binde(karte, spieler, "Roan", takt, function()
	return vorlage
end, bauen)
karte:SetAttribute("Phase", "Mathe")
karte:SetAttribute("RoanOrt", V(1, -117, 4))
karte:SetAttribute("RoanWelt", "Kreide")
spieler:SetAttribute("Welt", "Kreide")
tick(0.1)
local alt = assert(karte:FindFirstChild("RoanSpielbild"))
assert(alt:FindFirstChild("Tafel"), "Langsamer Import darf Gegner nicht unsichtbar machen")
local function neueVorlage()
	local m = r.Instance.new("Model")
	local p = r.Instance.new("Part")
	p.Name = "ImportMesh"
	p.Parent = m
	return m
end
vorlage = neueVorlage()
tick(0.1)
local m = assert(karte:FindFirstChild("RoanSpielbild"))
assert(m ~= alt and alt.Parent == nil and #karte:GetChildren() == 1 and m:FindFirstChild("ImportMesh"))
assert(bilder >= 1 and vorlage.Parent == nil and vorlage:FindFirstChild("ImportMesh").CFrame.Position == V(0, 0, 0))
assert(m:FindFirstChild("ImportMesh").CFrame.Position.Y == -120, "Kreidewelt-Höhe verloren")
spieler:SetAttribute("FilmLaeuft", true)
tick(0.1)
assert(#karte:GetChildren() == 0, "Gameplay-Gegner im Film")
spieler:SetAttribute("FilmLaeuft", false)
tick(0.1)
assert(karte.RoanSpielbild.ImportMesh and #karte:GetChildren() == 1)
fehler = true
vorlage = neueVorlage()
tick(0.1)
assert(karte.RoanSpielbild.Tafel and #karte:GetChildren() == 1)
tick(0.1)
assert(karte.RoanSpielbild.Tafel and #karte:GetChildren() == 1)
fehler = false
vorlage = neueVorlage()
tick(0.1)
assert(karte.RoanSpielbild.ImportMesh and #karte:GetChildren() == 1)
spieler:SetAttribute("Welt", "Schule")
tick(0.1)
assert(#karte:GetChildren() == 0, "Andere Welt")
karte.Parent = nil
tick(0.1)
assert(tick == nil)
print("Roan: spätes Original, Rig-Fehler, Ersatz, Film/Welt/Abbau korrekt (Testdarstellung).")
