-- Fragt beim ersten Spielen nach der Sprache und übersetzt die Schilder in der Karte.
-- Danach kann man jederzeit über den kleinen Knopf links oben wechseln.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Sprache = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Sprache"))

local BERNSTEIN = Color3.fromRGB(240, 185, 90)
local CREME = Color3.fromRGB(243, 227, 200)
local DUNKEL = Color3.fromRGB(20, 12, 8)

local M = {}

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
	neu("TextLabel", "Titel", bild, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0.5, -58),
		Size = UDim2.new(0.9, 0, 0, 26),
		BackgroundTransparency = 1,
		Text = "Sprache wählen   /   Choisis ta langue",
		Font = Enum.Font.GothamBold,
		TextSize = 20,
		TextColor3 = CREME,
		ZIndex = 21,
	})
	for i, s in { { "de", "Deutsch" }, { "fr", "Français" } } do
		local k = neu("TextButton", s[1], bild, {
			AnchorPoint = Vector2.new(i == 1 and 1 or 0, 0.5),
			Position = UDim2.new(0.5, i == 1 and -9 or 9, 0.5, 6),
			Size = UDim2.fromOffset(190, 74),
			BackgroundColor3 = DUNKEL,
			Text = s[2],
			Font = Enum.Font.GothamBold,
			TextSize = 22,
			TextColor3 = CREME,
			ZIndex = 21,
		})
		neu("UICorner", "Ecke", k, { CornerRadius = UDim.new(0, 18) })
		neu("UIStroke", "Rand", k, {
			Color = BERNSTEIN,
			Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		})
		k.Activated:Once(function()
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
	local knopf = neu("TextButton", "SpracheKnopf", gui, {
		Position = UDim2.fromOffset(14, 64),
		Size = UDim2.fromOffset(46, 34),
		BackgroundColor3 = DUNKEL,
		BackgroundTransparency = 0.5,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextColor3 = CREME,
		TextTransparency = 0.25,
	})
	neu("UICorner", "Rund", knopf, { CornerRadius = UDim.new(1, 0) })
	local function setze(sprache)
		Sprache.aktuell = sprache
		knopf.Text = string.upper(sprache)
		for _, o in map:GetDescendants() do
			schild(o)
		end
	end
	local offen
	local function waehle(sprache)
		offen = nil
		setze(sprache)
		remote:FireServer(sprache)
	end
	knopf.Activated:Connect(function()
		waehle(Sprache.aktuell == "fr" and "de" or "fr")
	end)
	-- Bis zur Wahl gilt die Sprache des Handys
	setze(me:GetAttribute("Sprache") or (string.sub(me.LocaleId, 1, 2) == "fr" and "fr" or "de"))
	map.DescendantAdded:Connect(schild)
	local function pruefe()
		if me:GetAttribute("Sprache") then
			if offen then
				offen:Destroy()
				offen = nil
			end
			if me:GetAttribute("Sprache") ~= Sprache.aktuell then
				setze(me:GetAttribute("Sprache"))
			end
		elseif me:GetAttribute("SpracheOffen") and not offen then
			offen = M.fenster(gui, waehle)
		end
	end
	me:GetAttributeChangedSignal("Sprache"):Connect(pruefe)
	me:GetAttributeChangedSignal("SpracheOffen"):Connect(pruefe)
	pruefe()
end

return M
