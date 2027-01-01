-- Der Weg zurück in die Lobby für alle Nächte außer der Fabrik (die hat ihr eigenes Fenster, Nachrunde.luau).
-- Mittendrin: ein kleines Leuchtschild mit Knopf zum Halten. Am Ende: ein Knopf auf dem Bildschirm
-- (client/Nacht/Heimweg.luau). Jeder geht für sich, die anderen spielen weiter.
local Reise = require(script.Parent.Reise)
local Speicher = require(script.Parent.Speicher)
local players = game:GetService("Players")
local M = {}

-- lage: Mitte des Schilds, seine Vorderseite (Z) zeigt in den Raum
function M.start(lage)
	local speichert = {}
	local function heim(p)
		if not p or p.Parent ~= players or speichert[p] or Reise.unterwegs(p) then
			return
		end
		-- Wie nach der Fabrik: Der Zielserver soll den jüngsten Fortschritt sehen.
		-- Ein langsamer oder ausgefallener Speicher hält niemand in der Nacht fest.
		speichert[p] = true
		local ok, gespeichert = pcall(Speicher.sichere, p, 3)
		speichert[p] = nil
		if not ok or gespeichert ~= true then
			warn("Heimweg: Letzter Speicherstand noch nicht bestätigt")
		end
		if p.Parent == players and not Reise.unterwegs(p) then
			Reise.schicke({ p }, "Lobby")
		end
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Heimweg"
	remote.Parent = game:GetService("ReplicatedStorage")
	remote.OnServerEvent:Connect(heim)

	-- Liegt neben der Karte, nicht darin: So fasst die Karte ihre Texte nicht an
	local schild = Instance.new("Part")
	schild.Name = "Heimweg"
	schild.Size = Vector3.new(4.2, 1, 0.2)
	schild.CFrame = lage
	schild.Color = Color3.fromRGB(18, 34, 26)
	schild.Anchored, schild.CastShadow = true, false
	schild.CanCollide, schild.CanTouch, schild.CanQuery = false, false, false
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Aufschrift"
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(600, 143)
	gui.LightInfluence = 0
	gui.Parent = schild
	local text = Instance.new("TextLabel")
	text.Name = "Text"
	text.Size = UDim2.fromScale(0.92, 0.8)
	text.Position = UDim2.fromScale(0.04, 0.1)
	text.BackgroundTransparency = 1
	text.TextScaled = true
	text.TextWrapped = true
	text.Font = Enum.Font.Oswald
	text.TextColor3 = Color3.fromRGB(120, 214, 150)
	text.Text = "ZUR LOBBY"
	text.Parent = gui

	local platz = Instance.new("Part")
	platz.Name = "Griff"
	platz.Size = Vector3.one
	platz.CFrame = lage * CFrame.new(0, 4.6 - lage.Position.Y, 1)
	platz.Transparency, platz.Anchored = 1, true
	platz.CanCollide, platz.CanTouch, platz.CanQuery = false, false, false
	platz.Parent = schild
	local griff = Instance.new("ProximityPrompt")
	griff.ActionText = "Zur Lobby"
	griff.HoldDuration = 1 -- niemand geht aus Versehen
	griff.MaxActivationDistance = 8
	griff.RequiresLineOfSight = false
	griff.Parent = platz
	griff.Triggered:Connect(heim)
	schild.Parent = workspace
end

return M
