-- Die Testtür „Kunststunde“ beim Spieler: gleiches Licht wie in ihrem eigenen Ort (kunststunde.project.json),
-- alles von der Fabrik aus, dann startet die Stunde unverändert.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Client = script.Parent.Parent
local M = {
	LICHT = { Ambient = Color3.new(0.03, 0.03, 0.036), OutdoorAmbient = Color3.new(0.014, 0.016, 0.024) },
	DUNST = {
		Density = 0.3,
		Haze = 1,
		Glare = 0,
		Color = Color3.new(0.03, 0.03, 0.03),
		Decay = Color3.new(0.02, 0.02, 0.02),
	},
	FABRIK = { "Klang", "Musik", "Monster" }, -- diese Skripte gehören nur der Fabrik
}

function M.start()
	for _, name in M.FABRIK do
		Client:WaitForChild(name).Enabled = false
	end
	-- Was sie schon angefangen haben, verstummt
	local function stumm(o)
		if o:IsA("SoundGroup") then
			o.Volume = 0
		end
	end
	for _, o in SoundService:GetChildren() do
		stumm(o)
	end
	for k, v in M.LICHT do
		Lighting[k] = v
	end
	local dunst = Lighting:WaitForChild("Dunst")
	for k, v in M.DUNST do
		dunst[k] = v
	end
	local karte = workspace:WaitForChild("Kunststunde")
	require(script.Parent:WaitForChild("Heimweg")).neu(karte)
	-- Der Server beginnt erst, wenn die Gruppe da ist
	while not ReplicatedStorage:FindFirstChild("Kunststunde") do
		task.wait(0.1)
	end
	require(Client:WaitForChild("Kunststunde"):WaitForChild("Start")).start(karte)
end

return M
