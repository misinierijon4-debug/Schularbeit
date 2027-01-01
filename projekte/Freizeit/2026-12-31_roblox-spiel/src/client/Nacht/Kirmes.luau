-- Einstieg beim Spieler für Nacht 2 „Hasans Kirmes“.
-- Schaltet Fabrik-Skripte stumm, setzt Nachthimmel mit Nebel und startet das Kirmes-HUD.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Client = script.Parent.Parent

local M = {
	LICHT = {
		ClockTime = 0.5,
		Ambient = Color3.fromRGB(24, 18, 30),
		OutdoorAmbient = Color3.fromRGB(16, 14, 24),
	},
	DUNST = {
		Density = 0.32,
		Haze = 1.4,
		Glare = 0,
		Color = Color3.fromRGB(20, 14, 26),
		Decay = Color3.fromRGB(10, 8, 16),
	},
	FABRIK = { "Klang", "Musik", "Monster" },
}

function M.start()
	for _, name in M.FABRIK do
		local skript = Client:FindFirstChild(name)
		if skript then
			skript.Enabled = false
		end
	end
	for _, o in SoundService:GetChildren() do
		if o:IsA("SoundGroup") then
			o.Volume = 0
		end
	end
	for k, v in M.LICHT do
		Lighting[k] = v
	end
	local dunst = Lighting:FindFirstChild("Dunst")
	if dunst then
		for k, v in M.DUNST do
			dunst[k] = v
		end
	end
	local karte = workspace:WaitForChild("Kirmes")
	require(script.Parent:WaitForChild("Heimweg")).neu(karte)
	while not ReplicatedStorage:FindFirstChild("Kirmes") do
		task.wait(0.1)
	end
	require(Client:WaitForChild("Kirmes"):WaitForChild("Start")).start(karte)
end

return M
