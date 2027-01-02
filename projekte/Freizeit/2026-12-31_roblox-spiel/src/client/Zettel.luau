-- Zeigt einen gefundenen Zettel als Papier. Das Spiel läuft dabei weiter, deshalb geht er schnell wieder weg:
-- antippen, noch einmal „Lesen“, weglaufen oder gefangen werden.
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Zettel = require(shared:WaitForChild("Zettel"))
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))
local TINTE = Color3.fromRGB(44, 30, 22)
local WEITE = 11 -- Studs, dann legt man ihn weg
local M = {}
function M.neu(k)
	local api = {}
	local neu, text = k.bau.neu, k.bau.text
	local offen, gefeiert

	local blatt = neu("TextButton", "Zettelblatt", k.gui, {
		AnchorPoint = Vector2.one / 2,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(330, 208),
		BackgroundColor3 = Color3.fromRGB(222, 208, 172),
		BackgroundTransparency = 0.04,
		AutoButtonColor = false,
		Text = "",
		Rotation = -1.5,
		Visible = false,
		ZIndex = 3,
	})
	neu("UICorner", "Rund", blatt, { CornerRadius = UDim.new(0, 4) })
	local function zeile(name, groesse, schrift, y, hoch)
		local l = text(blatt, name, groesse, schrift, TINTE)
		l.Position = UDim2.fromOffset(20, y)
		l.Size = UDim2.new(1, -40, 0, hoch)
		l.TextWrapped = true
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextYAlignment = Enum.TextYAlignment.Top
		l.TextStrokeTransparency = 1
		l.ZIndex = 4
		return l
	end
	local von = zeile("Von", 13, Enum.Font.GothamBold, 14, 18)
	local inhalt = zeile("Inhalt", 18, Enum.Font.SpecialElite, 40, 132)
	local stand = zeile("Stand", 12, Enum.Font.GothamMedium, 182, 16)

	local function schliesse()
		offen, blatt.Visible = nil, false
	end
	blatt.InputBegan:Connect(function(eingabe)
		if
			eingabe.UserInputType == Enum.UserInputType.Touch
			or eingabe.UserInputType == Enum.UserInputType.MouseButton1
		then
			schliesse()
		end
	end)
	k.duo.OnClientEvent:Connect(function(name, nr)
		if name ~= "Zettel" then
			return
		end
		if offen == nr then
			schliesse()
			return
		end
		local z = Zettel[nr]
		offen = nr
		von.Text = k.t(z.von)
		inhalt.Text = k.t(z.text)
		blatt.Visible = true
		Geraeusch.spiele("Schalter", nil, 0.25, 2.6)
	end)
	k.benutzen.Zettel = function()
		return true, "Lesen"
	end
	function api.schritt()
		if not offen then
			return
		end
		local anzahl = k.map:GetAttribute("Zettel") or 0
		stand.Text = k.t(`Zettel {anzahl}/{#Zettel}`)
		if anzahl == #Zettel and not gefeiert then
			gefeiert = true
			k.anzeige.warne(k.t("Alle Zettel gefunden. Jetzt kennst du die Wahrheit."), 5)
		end
		local wurzel = k.me.Character and k.me.Character.PrimaryPart
		local o = Zettel[offen].ort
		if
			not wurzel
			or k.me:GetAttribute("Statue")
			or k.me:GetAttribute("Versteckt")
			or (wurzel.Position - Vector3.new(o[1], o[2], o[3])).Magnitude > WEITE
		then
			schliesse()
		end
	end
	return api
end
return M
