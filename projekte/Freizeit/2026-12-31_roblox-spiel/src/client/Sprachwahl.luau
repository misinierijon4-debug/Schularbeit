-- Fragt beim Betreten der Lobby nach der Sprache (im Spiel nur, wenn keine mitgebracht wurde) und übersetzt die Schilder in der Karte.
-- Während des Spiels gibt es dafür bewusst keinen Knopf, der Bildschirm soll frei bleiben.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Sprache = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Sprache"))

local BERNSTEIN = Color3.fromRGB(240, 185, 90)
local CREME = Color3.fromRGB(243, 227, 200)
local DUNKEL = Color3.fromRGB(20, 12, 8)

local M = {}
-- Sichtbar nur im Sprachfenster: Ein Handy-Screenshot zeigt, ob wirklich der
-- neue Build und welche Roblox-Ortsversion geladen sind, ohne Daueranzeige.
local BUILD = "D03"

local function neu(klasse, name, eltern, werte)
	local o = Instance.new(klasse)
	o.Name = name
	for k, v in werte do
		o[k] = v
	end
	o.Parent = eltern
	return o
end

-- Fenster mit zwei großen Knöpfen
function M.fenster(gui, gewaehlt)
	local bild = neu("Frame", "SpracheFenster", gui, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(8, 5, 3),
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		Active = true,
		ZIndex = 20,
	})
	local titel = neu("TextLabel", "Titel", bild, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0.5, -58),
		Size = UDim2.new(0.9, 0, 0, 26),
		BackgroundTransparency = 1,
		Text = "Sprache wählen   /   Choisis ta langue",
		Font = Enum.Font.GothamBold,
		TextScaled = true,
		TextWrapped = true,
		TextColor3 = CREME,
		ZIndex = 21,
	})
	neu("UITextSizeConstraint", "Schrift", titel, { MinTextSize = 10, MaxTextSize = 20 })
	neu("TextLabel", "Build", bild, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -8),
		Size = UDim2.new(0.8, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = BUILD .. " · v" .. tostring(game.PlaceVersion or 0),
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = CREME,
		TextTransparency = 0.35,
		ZIndex = 21,
	})
	local entschieden = false
	for i, s in { { "de", "Deutsch" }, { "fr", "Français" } } do
		local k = neu("TextButton", s[1], bild, {
			AnchorPoint = Vector2.new(i == 1 and 1 or 0, 0.5),
			Position = UDim2.new(0.5, i == 1 and -9 or 9, 0.5, 6),
			Size = UDim2.new(0.43, 0, 0, 74),
			BackgroundColor3 = DUNKEL,
			Text = s[2],
			Font = Enum.Font.GothamBold,
			TextScaled = true,
			TextWrapped = true,
			TextColor3 = CREME,
			Modal = true, -- gibt am PC die Maus frei
			ZIndex = 21,
		})
		neu("UISizeConstraint", "Groesse", k, { MaxSize = Vector2.new(190, 74) })
		neu("UITextSizeConstraint", "Schrift", k, { MinTextSize = 12, MaxTextSize = 22 })
		neu("UICorner", "Ecke", k, { CornerRadius = UDim.new(0, 18) })
		neu("UIStroke", "Rand", k, {
			Color = BERNSTEIN,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		})
		k.Activated:Once(function()
			if entschieden or not bild.Parent then
				return
			end
			entschieden = true
			bild:Destroy()
			gewaehlt(s[1])
		end)
	end
	return bild
end

function M.neu(gui, me, map)
	local remote = ReplicatedStorage:WaitForChild("Sprachwahl")
	local texte = setmetatable({}, { __mode = "k" }) -- Schild -> deutscher Text
	local function schild(o)
		if o:IsA("TextLabel") then
			texte[o] = texte[o] or o.Text
			o.Text = Sprache.t(texte[o])
		end
	end
	local function setze(sprache)
		Sprache.aktuell = sprache
		for _, o in map:GetDescendants() do
			schild(o)
		end
	end
	map.DescendantAdded:Connect(schild)
	-- Bereits mitgebrachte Sprache kann nach Angekommen separat replizieren.
	-- Wahl übernehmen und das alte Fenster schließen, sofern niemand bewusst
	-- eine andere Wahl getroffen hat. Alte Ereignisse dürfen nicht erneut senden.
	local fenster, eigeneWahl
	local function uebernehmen()
		local mitgebracht = me:GetAttribute("Sprache")
		if mitgebracht ~= "de" and mitgebracht ~= "fr" then
			return
		end
		if eigeneWahl and eigeneWahl ~= mitgebracht then
			return
		end
		eigeneWahl = nil
		setze(mitgebracht)
		if fenster and fenster.Parent then
			fenster:Destroy()
		end
		fenster = nil
	end
	me:GetAttributeChangedSignal("Sprache"):Connect(uebernehmen)
	local mitgebracht = me:GetAttribute("Sprache")
	if mitgebracht == "de" or mitgebracht == "fr" then
		uebernehmen()
		return
	end
	-- Bis zur Wahl gilt die Sprache des Handys
	setze(string.sub(me.LocaleId, 1, 2) == "fr" and "fr" or "de")
	fenster = M.fenster(gui, function(sprache)
		eigeneWahl = sprache
		fenster = nil
		setze(sprache)
		remote:FireServer(sprache)
	end)
	uebernehmen()
end

return M
