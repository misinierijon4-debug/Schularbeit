-- Echte Roblox-Objekte mit simuliertem Client-Bildtakt, ohne hochgeladene Modelle.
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
local function nacht(name)
	local karte = r.Instance.new("Folder")
	karte.Parent = welt
	local spieler = r.Instance.new("Folder")
	local callback
	local takt = {
		Connect = function(_, cb)
			assert(not callback)
			callback = cb
			return {
				Disconnect = function()
					callback = nil
				end,
			}
		end,
	}
	local function tick()
		callback(0.1)
	end
	start.binde(karte, spieler, name, takt)
	karte:SetAttribute(name .. "Ort", V(5, 3, 10))
	karte:SetAttribute("Phase", if name == "Hasan" then "Fahrt" else "Mathe")
	karte:SetAttribute("RoanWelt", "Schule")
	spieler:SetAttribute("Welt", "Kreide")
	tick()
	assert(#karte:GetChildren() == 0, "Niemals Rolle oder andere Welt verraten")
	if name == "Hasan" then
		karte:SetAttribute("Phase", "Finale")
	else
		spieler:SetAttribute("Welt", "Schule")
	end
	tick()
	local m = assert(karte:FindFirstChild(name .. "Spielbild"))
	local schuh = assert(m:FindFirstChild("Schuh"))
	local jacke = assert(m:FindFirstChild("Jacke"))
	assert(m:FindFirstChild(if name == "Hasan" then "Zylinder" else "Tafel"))
	for _, part in m:GetChildren() do
		assert(
			part:IsA("BasePart") and part.Anchored and not part.CanCollide and not part.CanTouch and not part.CanQuery
		)
		assert((part.CFrame.Position - V(5, 3, 10)).Magnitude < 8)
	end
	local schuhLokal = jacke.CFrame:ToObjectSpace(schuh.CFrame)
	karte:SetAttribute(name .. "Ort", V(5, 3, 9))
	tick()
	assert(jacke.CFrame.Position.Z < 9.5 and jacke.CFrame.Position.Z >= 9)
	assert(
		(schuhLokal.Position - jacke.CFrame:ToObjectSpace(schuh.CFrame).Position).Magnitude > 0.05,
		"Schuhe gleiten nur"
	)
	for _ = 1, 8 do
		tick()
	end
	assert(#karte:GetChildren() == 1, "Keine Doppelgänger")
	karte:SetAttribute("Phase", "Ende")
	tick()
	assert(#karte:GetChildren() == 0 and m.Parent == nil, "Rundenende räumt auf")
	karte.Parent = nil
	tick()
	assert(callback == nil, "Kartenwechsel trennt Bildtakt")
end
nacht("Hasan")
nacht("Roan")
print(
	"Hasan/Roan: Sichtbarkeit, Rollen-/Welttrennung, laufende Glieder, Position, Kollisionsfreiheit und Abbau geprüft."
)
