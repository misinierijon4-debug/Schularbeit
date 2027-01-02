-- Bewegt jedes Monster passend zu seinem Attribut "Zustand" und zeigt den Jumpscare,
-- sobald der Server den Spieler zur Statue macht (Attribut "Statue").
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

require(script.Parent:WaitForChild("Betriebsart")).bisSpiel() -- in der Lobby gibt es kein Monster
local Posen = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("MonsterPosen"))
local Grusel = require(script.Parent:WaitForChild("Grusel"))
local config = require(ReplicatedStorage.Shared:WaitForChild("Config"))
local status = Grusel.lokal(config.Stimmung.Abstand)
local ersatz = ReplicatedStorage:WaitForChild("Erscheinung")
local Figur = require(script:WaitForChild("Figur"))
local Jumpscare = require(script:WaitForChild("Jumpscare"))

local spieler = Players.LocalPlayer
local figuren = {}

-- Der Server gibt jedem Monster im Workspace das Attribut "Zustand".
task.spawn(function()
	while true do
		for _, modell in workspace:GetChildren() do
			if not figuren[modell] and modell:IsA("Model") and modell:GetAttribute("Zustand") then
				figuren[modell] = Figur.neu(modell)
			end
		end
		task.wait(0.25)
	end
end)

RunService.PreSimulation:Connect(function(dt)
	for modell, figur in figuren do
		if not modell.Parent then
			figuren[modell] = nil
			continue
		end
		local wurzel = modell:FindFirstChild("HumanoidRootPart")
		if wurzel then
			local v = wurzel.AssemblyLinearVelocity
			local zustand = modell:GetAttribute("Zustand")
			if not table.find(Posen.ZUSTAENDE, zustand) then
				zustand = "Streife"
			end
			figur:schritt(dt, zustand, Vector3.new(v.X, 0, v.Z).Magnitude)
		end
	end
end)

local function gefangen()
	if spieler:GetAttribute("Statue") then
		local vorlage = workspace:FindFirstChild(config.Monster) or ersatz
		Grusel.beginnen(status, os.clock()) -- danach erst einmal Ruhe vor den kleinen Schreckmomenten
		Jumpscare.zeigen(vorlage)
	end
end
spieler:GetAttributeChangedSignal("Statue"):Connect(gefangen)
