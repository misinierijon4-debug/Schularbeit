-- Alan antwortet falsch: Ein Satz, den man schon kennt, kommt aus einem Rohr zurück und bricht mittendrin ab.
-- Auch ohne Ton zu erkennen: Ein echter Ruf hat immer einen Namen und einen Pfeil (client/Rufe.luau),
-- der falsche nie. Bei ihm hängt da nur ein tropfendes Rohr.
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))
local BLASS = Color3.fromRGB(168, 176, 164)
local ROST = Color3.fromRGB(150, 92, 62)
local M = {}
-- Der Anfang des Satzes, dann reißt er ab. Zählt Buchstaben, nicht Bytes, wegen der Akzente
function M.abgebrochen(satz, anteil)
	local n = math.max(1, math.floor(utf8.len(satz) * anteil))
	local anfang = string.sub(satz, 1, utf8.offset(satz, n + 1) - 1)
	return (string.gsub(anfang, "[%s%p]+$", "")) .. "…"
end
function M.neu(k)
	local api = {}
	local neu = k.bau.neu
	local regel = k.cfg.Regie.Rohrruf
	local lauf, gekichert = 0, false

	local rahmen = neu("Frame", "Rohrruf", k.gui, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.6),
		Size = UDim2.fromOffset(280, 58),
		BackgroundTransparency = 1,
		Visible = false,
	})
	-- Das Rohr: waagerecht, zwei Flansche, in der Mitte ein offener Stutzen, aus dem es tropft
	local function stueck(name, x, y, breit, hoch)
		local f = neu("Frame", name, rahmen, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, x, 0, y),
			Size = UDim2.fromOffset(breit, hoch),
			BackgroundColor3 = ROST,
			BorderSizePixel = 0,
		})
		neu("UICorner", "Rund", f, { CornerRadius = UDim.new(0, 2) })
	end
	stueck("Rohr", 0, 3, 52, 8)
	stueck("Flansch", -16, 0, 5, 14)
	stueck("Flansch", 16, 0, 5, 14)
	stueck("Stutzen", 0, 9, 10, 7)
	local tropfen = neu("Frame", "Tropfen", rahmen, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 16),
		Size = UDim2.fromOffset(6, 8),
		BackgroundColor3 = BLASS,
		BorderSizePixel = 0,
	})
	k.bau.rund(tropfen)
	local wort = k.bau.text(rahmen, "Wort", 18, Enum.Font.GothamMedium, BLASS)
	wort.Position = UDim2.fromOffset(0, 34)
	wort.Size = UDim2.new(1, 0, 0, 22)
	wort.TextStrokeTransparency = 0.4

	local function weg()
		lauf += 1
		rahmen.Visible = false
	end
	k.ereignis.OnClientEvent:Connect(function(name, d)
		if name == "Ende" then
			weg()
			return
		elseif name ~= "Rohrruf" or not table.find(d.wer, k.me) or k.me:GetAttribute("Statue") then
			return
		end
		lauf += 1
		local nummer = lauf
		local satz = k.t(d.nr and k.cfg.Duo.Rufe[d.nr].text or regel.Solo)
		local rohr = d.ort + Vector3.new(0, 8, 0)
		Geraeusch.spiele("Schalter", rohr, 0.7, 0.8, 90)
		task.wait(0.35)
		if nummer ~= lauf then
			return
		end
		Geraeusch.spiele("Schalter", rohr, 0.7, 0.62, 90)
		wort.Text = M.abgebrochen(satz, regel.Anteil)
		rahmen.Visible = true
		task.wait(regel.Sichtbar / 2)
		if nummer ~= lauf then
			return
		end
		-- Beim ersten Mal verrät er sich, auch für alle, die ohne Ton spielen
		if not gekichert then
			gekichert = true
			wort.Text = k.t("Hihihi …")
			Geraeusch.spiele("Kichern2", rohr, 0.8, 1, 90)
		end
		task.wait(regel.Sichtbar / 2)
		if nummer == lauf then
			rahmen.Visible = false
		end
	end)
	k.me:GetAttributeChangedSignal("Statue"):Connect(function()
		if k.me:GetAttribute("Statue") then
			weg()
		end
	end)
	function api.schritt()
		if rahmen.Visible then
			local fall = os.clock() % 0.9 / 0.9
			tropfen.Position = UDim2.new(0.5, 0, 0, 15 + 16 * fall * fall)
			tropfen.BackgroundTransparency = fall * 0.8
		end
	end
	return api
end
return M
