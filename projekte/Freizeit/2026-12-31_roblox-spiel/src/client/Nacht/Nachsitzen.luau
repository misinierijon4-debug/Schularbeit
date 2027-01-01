-- Nacht 3 beim Spieler: Licht wie in der Testtür „Kunststunde“, alles von der Fabrik aus, dann startet client/Nachsitzen.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Client = script.Parent.Parent
local Vorbild = require(script.Parent:WaitForChild("Kunststunde"))
local M = {}

function M.start()
	for _, name in Vorbild.FABRIK do
		Client:WaitForChild(name).Enabled = false
	end
	for _, o in SoundService:GetChildren() do
		if o:IsA("SoundGroup") then
			o.Volume = 0
		end
	end
	for k, v in Vorbild.LICHT do
		Lighting[k] = v
	end
	local dunst = Lighting:WaitForChild("Dunst")
	for k, v in Vorbild.DUNST do
		dunst[k] = v
	end
	local karte = workspace:WaitForChild("Nachsitzen")
	require(script.Parent:WaitForChild("Heimweg")).neu(karte)
	-- Der Server beginnt erst, wenn die Gruppe da ist
	while not ReplicatedStorage:FindFirstChild("Nachsitzen") do
		task.wait(0.1)
	end
	require(Client:WaitForChild("Nachsitzen"):WaitForChild("Spiel")).start(karte)
end

return M
