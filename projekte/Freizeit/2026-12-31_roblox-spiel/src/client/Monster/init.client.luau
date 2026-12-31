-- Bewegt jedes Monster passend zu seinem Attribut "Zustand" und zeigt den Jumpscare,
-- sobald der Server den Spieler zur Statue macht (Attribut "Statue").
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Posen = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("MonsterPosen"))
local Figur = require(script.Figur)
local Jumpscare = require(script.Jumpscare)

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
		Jumpscare.zeigen(next(figuren), spieler:GetAttribute("WenigerGrusel") == true)
	end
end
spieler:GetAttributeChangedSignal("Statue"):Connect(gefangen)
