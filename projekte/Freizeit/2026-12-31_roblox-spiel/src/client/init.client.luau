-- Läuft bei jedem Spieler: große Münzanzeige oben im Bild.
local Players = game:GetService("Players")

local spieler = Players.LocalPlayer
local muenzen = spieler:WaitForChild("leaderstats"):WaitForChild("Münzen")

local gui = Instance.new("ScreenGui")
gui.Name = "Anzeige"
gui.ResetOnSpawn = false

local text = Instance.new("TextLabel")
text.AnchorPoint = Vector2.new(0.5, 0)
text.Position = UDim2.new(0.5, 0, 0, 12)
text.Size = UDim2.fromOffset(240, 48)
text.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
text.BackgroundTransparency = 0.25
text.TextColor3 = Color3.fromRGB(255, 215, 80)
text.Font = Enum.Font.GothamBold
text.TextSize = 26
text.Parent = gui

local function aktualisieren()
	text.Text = `Münzen: {muenzen.Value}`
end

muenzen.Changed:Connect(aktualisieren)
aktualisieren()
gui.Parent = spieler:WaitForChild("PlayerGui")
