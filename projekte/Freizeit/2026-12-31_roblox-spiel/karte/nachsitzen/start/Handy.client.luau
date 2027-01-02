-- Handy-Teil für den eigenen Übungsort: startet Türen und Bilder und zeigt kurze Sätze in der Sprache des Spielers.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Texte = require(ReplicatedStorage:WaitForChild("Shared").Schule.Texte)
local Start = require(script.Parent:WaitForChild("Schule").Start)
local ich = Players.LocalPlayer
local sprache = string.sub(ich.LocaleId, 1, 2) == "fr" and "fr" or "de"

local gui = Instance.new("ScreenGui")
gui.Name = "SchuleSatz"
gui.ResetOnSpawn = false
local satz = Instance.new("TextLabel")
satz.AnchorPoint = Vector2.new(0.5, 1)
satz.Position = UDim2.fromScale(0.5, 0.78)
satz.Size = UDim2.fromScale(0.6, 0.12)
satz.BackgroundTransparency = 1
satz.TextColor3 = Color3.fromRGB(226, 220, 200)
satz.TextStrokeTransparency = 0.4
satz.TextSize = 22
satz.TextWrapped = true
satz.Text = ""
satz.Parent = gui
gui.Parent = ich:WaitForChild("PlayerGui")
local nr = 0
ReplicatedStorage:WaitForChild("SchuleMeldung").OnClientEvent:Connect(function(text, dauer)
	nr += 1
	local meine = nr
	satz.Text = Texte.sag(text, sprache)
	task.wait(dauer)
	if nr == meine then
		satz.Text = ""
	end
end)
local function uebersetze(k)
	if k:IsA("ProximityPrompt") then
		k.ObjectText = Texte.sag(k.ObjectText, sprache)
		k.ActionText = Texte.sag(k.ActionText, sprache)
		k:GetPropertyChangedSignal("ActionText"):Connect(function()
			k.ActionText = Texte.sag(k.ActionText, sprache)
		end)
	end
end
local map = workspace:WaitForChild("Nachsitzen")
map.DescendantAdded:Connect(uebersetze)
for _, k in map:GetDescendants() do
	uebersetze(k)
end
Start.start(map)
