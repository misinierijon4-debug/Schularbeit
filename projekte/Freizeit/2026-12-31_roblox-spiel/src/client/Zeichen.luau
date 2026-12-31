-- Die sechs Bilder für den Tresor. Sie kommen ohne Worte aus, damit Deutsch und Französisch zusammen klappen.
local tags = game:GetService("CollectionService")
local BILDER = "rbxassetid://89544460104468" -- symbole/symbole3.png, 3 x 2 Felder mit je 256 Pixeln. Leer: Stattdessen erscheinen Emojis
local ERSATZ = { "🐰", "🥚", "🌙", "🔑", "👁", "❤" }
local M = {}
-- Setzt Bild Nummer nr mitten in ein Feld. anteil: wie groß im Feld
function M.bild(bau, eltern, nr, anteil)
	if BILDER == "" then
		local l = bau.text(eltern, "Zeichen", 20, Enum.Font.GothamBold, Color3.fromRGB(243, 227, 200))
		l.AnchorPoint = Vector2.one / 2
		l.Position = UDim2.fromScale(0.5, 0.5)
		l.Size = UDim2.fromScale(anteil, anteil)
		l.TextScaled = true
		l.Text = ERSATZ[nr]
		return l
	end
	return bau.neu("ImageLabel", "Zeichen", eltern, {
		AnchorPoint = Vector2.one / 2,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(anteil, anteil),
		BackgroundTransparency = 1,
		Image = BILDER,
		ImageRectOffset = Vector2.new((nr - 1) % 3 * 256, math.floor((nr - 1) / 3) * 256),
		ImageRectSize = Vector2.one * 256,
		ImageColor3 = Color3.fromRGB(243, 227, 200),
	})
end
-- Ein anderes Bild in ein vorhandenes Feld setzen
function M.wechsle(l, nr)
	if BILDER == "" then
		l.Text = ERSATZ[nr]
	else
		l.ImageRectOffset = Vector2.new((nr - 1) % 3 * 256, math.floor((nr - 1) / 3) * 256)
	end
end
-- Steht der Spieler vor der Tafel oder am Tresor?
function M.nah(me, zahlen)
	local wurzel = me.Character and me.Character.PrimaryPart
	for _, tag in { "Zeichentafel", "Tresor" } do
		for _, v in tags:GetTagged(tag) do
			if wurzel and (v.Position - wurzel.Position).Magnitude < zahlen.TafelWeite then
				return true
			end
		end
	end
	return false
end
return M
