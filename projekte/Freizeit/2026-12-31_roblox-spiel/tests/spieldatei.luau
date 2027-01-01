-- Prüft die gebaute Datei. Start: lune run tests/spieldatei
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local spiel = roblox.deserializePlace(fs.readFile("spiel.rbxlx"))

local function erwarte(klasse: string, ...: string)
	local objekt: any = spiel
	for _, name in { ... } do
		objekt = objekt:FindFirstChild(name)
		assert(objekt, `{name} fehlt in der Spieldatei`)
	end
	assert(objekt.ClassName == klasse, `{objekt.Name} ist {objekt.ClassName} statt {klasse}`)
end

erwarte("Model", "Workspace", "Fabrik")
erwarte("Script", "ServerScriptService", "Server")
-- Jede offene Nacht hat ihre Karte und ihr Startmodul. Außer der Fabrik liegt keine Karte in Workspace
for _, nacht in require("../src/shared/Naechte").LISTE do
	if nacht.offen then
		erwarte("ModuleScript", "ServerScriptService", "Server", "Nacht", nacht.start)
		if nacht.schluessel ~= "Fabrik" then
			erwarte("Model", "ServerStorage", "Karten", nacht.karte)
			erwarte("ModuleScript", "StarterPlayer", "StarterPlayerScripts", "Client", "Nacht", nacht.start)
			assert(not spiel.Workspace:FindFirstChild(nacht.karte))
		end
	end
end
erwarte("LocalScript", "StarterPlayer", "StarterPlayerScripts", "Client")
erwarte("ModuleScript", "ReplicatedStorage", "Shared", "Level", "Fabrik")
erwarte("Atmosphere", "Lighting", "Dunst")
for _, name in { "Monster", "Runde", "Versteck", "Ablauf" } do
	erwarte("ModuleScript", "ServerScriptService", "Server", name)
end
local rig = spiel.ServerStorage.Monster.ChocoAlan
assert(rig.PrimaryPart == rig.HumanoidRootPart and rig.Humanoid:IsA("Humanoid"))
assert(rig:FindFirstChildWhichIsA("Motor6D", true))
for _, obj in spiel:GetDescendants() do
	if obj:IsA("LuaSourceContainer") then
		assert(loadstring(obj.Source, obj.Name))
	elseif (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.TextScaled then
		assert(obj.TextWrapped, `Schild ohne TextWrapped=true (bricht TextScaled in .rbxl): {obj:GetFullName()}`)
	end
end
local startpunkte = 0
for _, obj in spiel.Workspace.Fabrik:GetDescendants() do
	if obj:IsA("SpawnLocation") then
		startpunkte += 1
		assert(obj.Neutral and obj.Enabled and obj.Anchored)
		local ort = obj.CFrame.Position
		assert(math.abs(ort.X) < 28 and ort.Z > -18 and ort.Z < 28, "Startpunkt außerhalb")
	end
end
assert(startpunkte == 4, "Roblox braucht echte Startpunkte im Eingang")
print("Spiel, Rig und Startpunkte geprüft.")
