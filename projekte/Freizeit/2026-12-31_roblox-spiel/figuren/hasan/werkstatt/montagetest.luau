-- Führt Studio/Montage.luau mit echten Roblox-Datentypen aus und prüft Gelenke und Schweißnähte.
-- Start im Ordner werkstatt: lune run montagetest
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local Posen = require("../../../src/shared/MonsterPosen")
local Hasan = require("../../../src/shared/HasanPosen")

local Instance, CFrame, Vector3 = roblox.Instance, roblox.CFrame, roblox.Vector3
local masse = serde.decode("json", fs.readFile("../Studio/messung.json"))
local gl = serde.decode("json", fs.readFile("../Studio/Hasan.gltf"))

local spiel = Instance.new("DataModel")
local welt = spiel:GetService("Workspace")
local import = Instance.new("Model")
import.Name = "Import"
import.Parent = welt
for _, knoten in gl.nodes do
	local p = Instance.new("MeshPart")
	p.Name = knoten.name
	p.Parent = import
end
roblox.implementMethod("Model", "GetBoundingBox", function()
	return CFrame.new(0, 4.3, 0), Vector3.new(4, 8.6, 3)
end)

local gewaehlt = { import }
local auswahl = {
	Get = function()
		return gewaehlt
	end,
	Set = function(_, neu)
		gewaehlt = neu
	end,
}
local umgebung = {
	game = {
		GetService = function()
			return auswahl
		end,
	},
	workspace = welt,
	Instance = Instance,
	CFrame = CFrame,
	Vector3 = Vector3,
	Color3 = roblox.Color3,
	Enum = roblox.Enum,
}
luau.load(fs.readFile("../Studio/Montage.luau"), { debugName = "Montage", environment = umgebung })()

local modell = gewaehlt[1]
assert(modell.Name == "Hasan" and modell:GetAttribute("Bewegung") == "Hasan", "Modell nicht fertig")
local zahl, gelenke = {}, {}
for _, o in modell:GetDescendants() do
	zahl[o.ClassName] = (zahl[o.ClassName] or 0) + 1
	if o:IsA("Motor6D") then
		local d = (o.Part0.CFrame * o.C0):Inverse() * (o.Part1.CFrame * o.C1)
		assert(d.Position.Magnitude < 1e-4, o.Name .. ": C0 und C1 passen nicht zusammen")
		gelenke[o.Name] = o
	elseif o:IsA("WeldConstraint") then
		assert(o.Part0 and o.Part1, "Schweißnaht ohne Teil")
	end
end
local anzahl = 0
for _ in masse do
	anzahl += 1
end
assert(zahl.MeshPart == anzahl and zahl.WeldConstraint == anzahl, "Nicht alle Meshes verschweißt")
for _, name in Posen.GELENKE do
	assert(gelenke[name], "Gelenk fehlt: " .. name)
end
for _, name in Hasan.GELENKE do
	assert(gelenke[name], "Zusatzgelenk fehlt: " .. name)
end

-- Dieselben Maße wie Choco-Alan: nur dann stimmen Schrittlänge und Jumpscare-Bild
local wurzel = modell.PrimaryPart
local function ort(name)
	local m = gelenke[name]
	return (wurzel.CFrame:Inverse() * m.Part0.CFrame * m.C0).Position + Vector3.new(0, 2.6, 0)
end
local function gleich(name, soll)
	assert((ort(name) - soll).Magnitude < 1e-3, `{name} liegt bei {ort(name)} statt {soll}`)
end
gleich("RootJoint", Vector3.new(0, 3.55, 0))
gleich("Neck", Vector3.new(0, 6.12, -0.12))
assert(math.abs(ort("Left Hip").Y - 3.6) < 1e-3 and math.abs(ort("Right Hip").Y - 3.6) < 1e-3, "Hüfte nicht auf 3,6")
assert(ort("Left Shoulder").X < 0 and ort("Right Shoulder").X > 0, "links und rechts vertauscht")
local auge = (wurzel.CFrame:Inverse() * modell:FindFirstChild("Glut").CFrame).Position
assert(auge.Z < -0.5, "das Gesicht schaut nach hinten")
print(`Montage ok: {anzahl} Meshes, {zahl.Motor6D} Gelenke, Maße passen zu Choco-Alan`)
