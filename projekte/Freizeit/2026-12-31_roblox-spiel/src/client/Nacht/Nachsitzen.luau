-- Einstieg beim Spieler für Nacht 3 „Roans Nachsitzen“.
-- Schaltet Fabrik-Skripte stumm, setzt Schul-Beleuchtung und startet Schule + Nachsitzen-HUD.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Client = script.Parent.Parent

local M = {
	LICHT = {
		ClockTime = 21.5,
		Ambient = Color3.fromRGB(26, 28, 30),
		OutdoorAmbient = Color3.fromRGB(16, 18, 22),
	},
	DUNST = {
		Density = 0.28,
		Haze = 1.1,
		Glare = 0,
		Color = Color3.fromRGB(18, 20, 22),
		Decay = Color3.fromRGB(10, 12, 14),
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
	local karte = workspace:WaitForChild("Nachsitzen")
	require(script.Parent:WaitForChild("Heimweg")).neu(karte)
	while not ReplicatedStorage:FindFirstChild("Nachsitzen") do
		task.wait(0.1)
	end
	require(Client:WaitForChild("Nachsitzen"):WaitForChild("Start")).start(karte)
end

return M
