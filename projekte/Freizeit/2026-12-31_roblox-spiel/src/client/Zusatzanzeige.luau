-- Anzeigen und Knöpfe, die nur in besonderen Momenten erscheinen. Gleiches Aussehen wie Anzeige.luau.
local M = {}
local CREME = Color3.fromRGB(243, 227, 200)
local ROT = Color3.fromRGB(232, 84, 56)
-- bau: Werkzeuge aus Anzeige.luau. gui: über dem Bild, flaeche: bildfüllend dahinter
function M.neu(bau, gui, flaeche)
	local api = {}
	local neu, text, sanft = bau.neu, bau.text, bau.sanft

	-- Kurze Warnung in der oberen Bildmitte, groß genug fürs Handy
	local warnung = text(gui, "Warnung", 24, Enum.Font.GothamBold, CREME)
	warnung.AnchorPoint = Vector2.new(0.5, 0.5)
	warnung.Position = UDim2.fromScale(0.5, 0.28)
	warnung.Size = UDim2.new(0.8, 0, 0, 34)
	warnung.TextScaled = true
	warnung.TextTransparency = 1
	warnung.TextStrokeTransparency = 1
	neu("UITextSizeConstraint", "Schrift", warnung, { MaxTextSize = 24, MinTextSize = 13 })
	local bis
	-- worte: schon übersetzt. dauer in Sekunden
	function api.warne(worte, dauer, gefahr)
		warnung.Text = worte
		warnung.TextColor3 = gefahr and ROT or CREME
		sanft(warnung, 0.2, { TextTransparency = 0, TextStrokeTransparency = 0.5 })
		bis = os.clock() + dauer
	end
	function api.still()
		if bis then
			bis = nil
			sanft(warnung, 0.4, { TextTransparency = 1, TextStrokeTransparency = 1 })
		end
	end

	-- Dunkler Rand: zieht sich zu, wenn es ernst wird
	local rand = neu("Frame", "Rand", flaeche, {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 1,
	})
	local seiten = {}
	for i, drehung in { 0, 90 } do
		local f = neu("Frame", "Seite", rand, {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		})
		neu("UIGradient", "Verlauf", f, {
			Rotation = drehung,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.3, 1),
				NumberSequenceKeypoint.new(0.7, 1),
				NumberSequenceKeypoint.new(1, 0),
			}),
		})
		seiten[i] = f
	end
	local wuensche, dunkel = {}, 0
	-- Jede Regel darf sich einen Rand wünschen (0 bis 1), der stärkste gewinnt
	function api.rand(wer, staerke)
		wuensche[wer] = staerke
	end
	function api.schritt(dt)
		if bis and os.clock() > bis then
			api.still()
		end
		local ziel = 0
		for _, w in wuensche do
			ziel = math.max(ziel, w)
		end
		dunkel += (ziel - dunkel) * (1 - math.exp(-4 * dt))
		for _, f in seiten do
			f.BackgroundTransparency = 1 - dunkel
			f.Visible = dunkel > 0.01
		end
	end
	return api
end
return M
