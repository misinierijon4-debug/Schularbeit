-- Prüft die gebaute Datei. Start: lune run tests/spieldatei
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local datei = require("@lune/process").args[1] or "spiel.rbxlx"
local spiel = roblox.deserializePlace(fs.readFile(datei))
-- Die Welt ist nach Nacht-Auswahl klein genug, aber Client-Logik erwartet alle Marken.
-- Nicht auf Roblox-Defaults oder eine Studio-Vorlage verlassen.
assert(spiel.Workspace.StreamingEnabled == false, "Streaming muss nach level-regeln.md aus bleiben")
local serde = require("@lune/serde")
for _, projekt in { "default", "kirmes", "nachsitzen", "kunststunde" } do
	local daten = serde.decode("json", fs.readFile(projekt .. ".project.json"))
	assert(
		daten.tree.Workspace["$properties"].StreamingEnabled == false,
		projekt .. ": Streaming nicht ausdrücklich aus"
	)
end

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
local schilder = 0
for _, obj in spiel:GetDescendants() do
	if obj:IsA("LuaSourceContainer") then
		assert(loadstring(obj.Source, obj.Name))
	elseif (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.TextScaled then
		assert(obj.TextWrapped, `Schild ohne TextWrapped=true (bricht TextScaled in .rbxl): {obj:GetFullName()}`)
		local eltern = obj.Parent
		while eltern and not eltern:IsA("SurfaceGui") do
			eltern = eltern.Parent
		end
		if eltern then
			assert(
				eltern.SizingMode == roblox.Enum.SurfaceGuiSizingMode.FixedSize,
				obj:GetFullName() .. " braucht feste Schildgröße"
			)
			schilder += 1
		end
	end
end
-- Ein fehlerfrei kompiliertes, aber altes Place darf nicht als neuer Build durchgehen.
-- Rojo ordnet init.* der Instanz des Ordners zu. Prüft alle drei Quellbäume in beide Richtungen.
assert(schilder > 0, "Keine beschrifteten SurfaceGui-Schilder im Export")
local anzahl = 0
local function pruefeBaum(ordner, instanz)
	local erwartet = {}
	local function besuche(pfad, knoten)
		for _, datei in fs.readDir(pfad) do
			local name = pfad .. "/" .. datei
			if fs.isDir(name) then
				besuche(name, assert(knoten:FindFirstChild(datei), name .. " fehlt im Export"))
			else
				local basis = datei:match("^(.+)%.luau$") or datei:match("^(.+)%.lua$")
				if basis then
					local kurz = basis:gsub("%.client$", ""):gsub("%.server$", "")
					local o = if kurz == "init" then knoten else knoten:FindFirstChild(kurz)
					assert(o and o:IsA("LuaSourceContainer"), name .. " fehlt im Export")
					assert(
						o.Source:gsub("\r\n", "\n") == fs.readFile(name):gsub("\r\n", "\n"),
						name .. " im Export veraltet"
					)
					erwartet[o:GetFullName()] = true
					anzahl += 1
				end
			end
		end
	end
	besuche(ordner, instanz)
	for _, o in instanz:GetDescendants() do
		if o:IsA("LuaSourceContainer") then
			assert(erwartet[o:GetFullName()], o:GetFullName() .. " ist im Export überzählig")
		end
	end
end
pruefeBaum("src/shared", spiel.ReplicatedStorage.Shared)
pruefeBaum("src/server", spiel.ServerScriptService.Server)
pruefeBaum("src/client", spiel.StarterPlayer.StarterPlayerScripts.Client)
-- Nicht nur Quellskripte: Auch die Geometrie in beiden Place-Exporten muss
-- dieselbe sein wie die gerade gebauten Karten und die Filmkulisse.
local paritaet = require("./kartenparitaet")
local teile = 0
for _, eintrag in
	{
		{ "karte/Fabrik.rbxm", spiel.Workspace.Fabrik },
		{ "karte/Lobby.rbxm", spiel.Workspace.Lobby },
		{ "karte/Kirmes.rbxm", spiel.ServerStorage.Karten.Kirmes },
		{ "karte/Nachsitzen.rbxm", spiel.ServerStorage.Karten.Nachsitzen },
		{ "karte/kunststunde/Kunststunde.rbxm", spiel.ServerStorage.Karten.Kunststunde },
		{ "karte/Intro.rbxm", spiel.ReplicatedStorage.Kulisse },
		{ "karte/Platzhalter.rbxm", spiel.ServerStorage.Monster.ChocoAlan },
	}
do
	teile += paritaet.pruefe(eintrag[1], eintrag[2])
end
print(
	`{datei}: Geometrie/Marken/Kollision in 7 Modellen, insgesamt {teile} Instanzen, stimmen mit den Quellen überein.`
)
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
print(
	`{datei}: Spiel, Rig, Startpunkte {schilder} beschriftete Schilder und {anzahl} aktuelle Skripte im Export geprüft.`
)
