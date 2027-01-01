-- „Zur Lobby“ beim Spieler: übersetzt das Schild im Raum und zeigt am Ende (Phase „Ende“) einen Knopf über „Noch einmal“.
-- Den Wechsel macht der Server (server/Heimweg.luau).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local t = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Sprache")).t
local M = {}

function M.neu(karte)
	local me = Players.LocalPlayer
	local remote = ReplicatedStorage:WaitForChild("Heimweg")
	local schild = workspace:WaitForChild("Heimweg")
	local aufschrift = schild:WaitForChild("Aufschrift"):WaitForChild("Text")
	local griff = schild:WaitForChild("Griff"):WaitForChild("ProximityPrompt")

	local gui = Instance.new("ScreenGui")
	gui.Name = "Heimweg"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	gui.DisplayOrder = 6
	local knopf = Instance.new("TextButton")
	knopf.Name = "Lobby"
	knopf.AnchorPoint = Vector2.new(0.5, 1)
	knopf.Position = UDim2.new(0.5, 0, 1, -96) -- „Noch einmal“ liegt darunter und ist 58 hoch
	knopf.Size = UDim2.fromOffset(230, 52)
	knopf.BackgroundColor3 = Color3.fromRGB(20, 12, 8)
	knopf.BackgroundTransparency = 0.1
	knopf.Font = Enum.Font.GothamBold
	knopf.TextSize = 19
	knopf.TextColor3 = Color3.fromRGB(243, 227, 200)
	knopf.Text = ""
	knopf.Modal = true
	knopf.Visible = false
	knopf.Parent = gui
	local ecke = Instance.new("UICorner")
	ecke.CornerRadius = UDim.new(0, 18)
	ecke.Parent = knopf
	gui.Parent = me:WaitForChild("PlayerGui")
	knopf.Activated:Connect(function()
		remote:FireServer()
	end)

	local endeSeit
	task.spawn(function()
		while gui.Parent do
			aufschrift.Text = t("ZUR LOBBY")
			griff.ActionText = t("Zur Lobby")
			knopf.Text = t("Zur Lobby")
			local ende = karte:GetAttribute("Phase") == "Ende"
			endeSeit = ende and (endeSeit or os.clock()) or nil
			-- Erst kommt das letzte Bild, dann der Knopf. Auf der Reise ist er weg
			knopf.Visible = endeSeit ~= nil
				and os.clock() - endeSeit > 3
				and (me:GetAttribute("Reise") == nil or me:GetAttribute("Reise") == "fehler")
			task.wait(0.25)
		end
	end)
end

return M
