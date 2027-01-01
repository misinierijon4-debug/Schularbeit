-- Nacht 2, Hasans Kirmes, beim Spieler: gleiches Licht wie in ihrem eigenen Ort (kirmes.project.json),
-- alles von der Fabrik aus, dann startet die Runde.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Client = script.Parent.Parent
local M = {
	LICHT = {
		ClockTime = 3.4,
		Brightness = 0.8,
		ColorShift_Top = Color3.new(0.5, 0.68, 1),
		Ambient = Color3.new(0.015, 0.014, 0.018),
		OutdoorAmbient = Color3.new(0.016, 0.021, 0.034),
	},
	DUNST = {
		Density = 0.44,
		Haze = 1.3,
		Glare = 0,
		Color = Color3.new(0.034, 0.044, 0.066),
		Decay = Color3.new(0.02, 0.026, 0.04),
	},
	FABRIK = { "Klang", "Musik", "Monster" }, -- diese Skripte gehören nur der Fabrik
}

function M.start()
	for _, name in M.FABRIK do
		Client:WaitForChild(name).Enabled = false
	end
	-- Was sie schon angefangen haben, verstummt
	for _, o in SoundService:GetChildren() do
		if o:IsA("SoundGroup") then
			o.Volume = 0
		end
	end
	for k, v in M.LICHT do
		Lighting[k] = v
	end
	local dunst = Lighting:WaitForChild("Dunst")
	for k, v in M.DUNST do
		dunst[k] = v
	end
	local karte = workspace:WaitForChild("Kirmes")
	require(script.Parent:WaitForChild("Heimweg")).neu(karte)
	-- Der Server beginnt erst, wenn die Gruppe da ist
	while not ReplicatedStorage:FindFirstChild("Kirmes") do
		task.wait(0.1)
	end
	require(Client:WaitForChild("Kirmes"):WaitForChild("Start")).start(karte)
end

return M
