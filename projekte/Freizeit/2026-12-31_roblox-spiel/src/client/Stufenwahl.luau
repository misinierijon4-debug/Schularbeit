-- Drei Knöpfe oben im Bild, nur solange man im Aufzug steht: Leicht, Mittel, Schwer.
-- Gefüllt ist die Stufe, die für die Gruppe gerade gilt, der dicke Rand zeigt die eigene Stimme.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local shared = ReplicatedStorage:WaitForChild("Shared")
local t = require(shared:WaitForChild("Sprache")).t
local stufen = require(shared:WaitForChild("Schwierigkeit"))

local CREME, DUNKEL = Color3.fromRGB(243, 227, 200), Color3.fromRGB(20, 12, 8)
local FARBEN = {
	Leicht = Color3.fromRGB(96, 214, 128),
	Mittel = Color3.fromRGB(255, 176, 74),
	Schwer = Color3.fromRGB(236, 74, 40),
}
local M = { BREITE = 124, HOEHE = 44, LUECKE = 8 }

-- Ergebnis: Funktion, die die Knöpfe auf den neuesten Stand bringt
function M.neu(gui, me)
	local leiste = Instance.new("Frame")
	leiste.Name = "Stufen"
	leiste.AnchorPoint = Vector2.new(0.5, 0)
	leiste.Position = UDim2.new(0.5, 0, 0, 46)
	leiste.Size = UDim2.new(1, -20, 0, M.HOEHE)
	leiste.BackgroundTransparency = 1
	leiste.Visible = false
	leiste.Parent = gui
	local grenze = Instance.new("UISizeConstraint")
	grenze.MaxSize = Vector2.new(3 * M.BREITE + 2 * M.LUECKE, M.HOEHE)
	grenze.Parent = leiste
	local knoepfe = {}
	for i, stufe in stufen.REIHE do
		local k = Instance.new("TextButton")
		k.Name = stufe
		k.Position = UDim2.new((i - 1) / 3, (i - 1) * M.LUECKE / 3, 0, 0)
		k.Size = UDim2.new(1 / 3, -2 * M.LUECKE / 3, 0, M.HOEHE)
		k.BackgroundColor3 = DUNKEL
		k.BackgroundTransparency = 0.15
		k.Font = Enum.Font.GothamBold
		k.TextScaled = true
		k.TextWrapped = true
		k.TextColor3 = CREME
		k.Text = ""
		k.Parent = leiste
		local schrift = Instance.new("UITextSizeConstraint")
		schrift.MinTextSize = 10
		schrift.MaxTextSize = 17
		schrift.Parent = k
		local ecke = Instance.new("UICorner")
		ecke.CornerRadius = UDim.new(0, 14)
		ecke.Parent = k
		local rand = Instance.new("UIStroke")
		rand.Name = "Rand"
		rand.Color = FARBEN[stufe]
		rand.Thickness = 1
		rand.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		rand.Parent = k
		k.Activated:Connect(function()
			local remote = ReplicatedStorage:FindFirstChild("Stufenwahl")
			if remote then
				remote:FireServer(stufe)
			end
		end)
		knoepfe[stufe] = k
	end
	return function()
		local portal = me:GetAttribute("Portal")
		leiste.Visible = portal ~= nil
		if not portal then
			return
		end
		local stimmen = {}
		for _, p in players:GetPlayers() do
			if p:GetAttribute("Portal") == portal then
				table.insert(stimmen, p:GetAttribute("Stufe"))
			end
		end
		local gilt = stufen.mehrheit(stimmen)
		for stufe, k in knoepfe do
			local zahl = 0
			for _, s in stimmen do
				zahl += s == stufe and 1 or 0
			end
			k.Text = t(stufe) .. (zahl > 0 and ` • {zahl}` or "")
			k.BackgroundColor3 = stufe == gilt and FARBEN[stufe] or DUNKEL
			k.TextColor3 = stufe == gilt and DUNKEL or CREME
			k.Rand.Thickness = me:GetAttribute("Stufe") == stufe and 4 or 1
		end
	end
end

return M
