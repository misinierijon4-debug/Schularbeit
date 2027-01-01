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

-- Auf dem Handy kommt die Karte Stück für Stück an. Erst wenn eine halbe Sekunde nichts Neues kam, ist sie vollständig
function M.geladen(karte)
	local seit = os.clock()
	for _, name in { "Budengasse", "Karussell", "Geisterbahn", "Spiegelkabinett", "Zirkuszelt" } do
		karte:WaitForChild(name, 20)
	end
	local zahl, ruhig = -1, os.clock()
	while os.clock() - ruhig < 0.5 and os.clock() - seit < 30 do
		local jetzt = #karte:GetDescendants()
		if jetzt ~= zahl then
			zahl, ruhig = jetzt, os.clock()
		end
		task.wait(0.1)
	end
end
function M.melde(text)
	local remote = ReplicatedStorage:FindFirstChild("Fehlerbericht")
	if remote then
		remote:FireServer(text)
	end
end

function M.start()
	-- Auch Fehler, die erst mitten im Spiel passieren
	local zuletzt
	pcall(function()
		game:GetService("LogService").MessageOut:Connect(function(text, art)
			if art == Enum.MessageType.MessageError and text ~= zuletzt then
				zuletzt = text
				M.melde(text)
			end
		end)
	end)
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
	M.geladen(karte)
	local ok, fehler = xpcall(function()
		require(Client:WaitForChild("Kirmes"):WaitForChild("Start")).start(karte)
	end, debug.traceback)
	if not ok then
		warn(fehler)
		M.melde(fehler)
	end
end

return M
