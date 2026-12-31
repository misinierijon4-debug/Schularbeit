-- Läuft auf dem Server: Punktestand anlegen und Münzen verteilen.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Positionen = require(Shared.Positionen)

local function spielerVorbereiten(spieler: Player)
	if spieler:FindFirstChild("leaderstats") then
		return
	end

	-- Den Ordner "leaderstats" zeigt Roblox automatisch als Rangliste an.
	local rangliste = Instance.new("Folder")
	rangliste.Name = "leaderstats"

	local muenzen = Instance.new("IntValue")
	muenzen.Name = "Münzen"
	muenzen.Parent = rangliste

	rangliste.Parent = spieler
end

local function neuePosition(): CFrame
	local x, z = Positionen.imRing(Config.KleinsterAbstand, Config.GroessterAbstand, math.random)
	return CFrame.new(x, 3, z)
end

local function muenzeErstellen(ordner: Folder)
	local muenze = Instance.new("Part")
	muenze.Name = "Muenze"
	muenze.Shape = Enum.PartType.Cylinder
	muenze.Size = Vector3.new(0.5, 4, 4)
	muenze.Color = Color3.fromRGB(255, 200, 40)
	muenze.Material = Enum.Material.Neon
	muenze.Anchored = true
	muenze.CanCollide = false
	muenze.CFrame = neuePosition()
	muenze.Parent = ordner

	local eingesammelt = false
	muenze.Touched:Connect(function(teil)
		if eingesammelt then
			return
		end

		local figur = teil:FindFirstAncestorOfClass("Model")
		local spieler = figur and Players:GetPlayerFromCharacter(figur)
		local rangliste = spieler and spieler:FindFirstChild("leaderstats")
		local muenzen = rangliste and rangliste:FindFirstChild("Münzen")
		if not muenzen then
			return
		end

		eingesammelt = true
		muenzen.Value += Config.MuenzenWert
		muenze.Transparency = 1

		task.wait(Config.NeuNachSekunden)
		muenze.CFrame = neuePosition()
		muenze.Transparency = 0
		eingesammelt = false
	end)
end

Players.PlayerAdded:Connect(spielerVorbereiten)
for _, spieler in Players:GetPlayers() do
	spielerVorbereiten(spieler)
end

local ordner = Instance.new("Folder")
ordner.Name = "Muenzen"
ordner.Parent = workspace

for _ = 1, Config.MuenzenAnzahl do
	muenzeErstellen(ordner)
end
