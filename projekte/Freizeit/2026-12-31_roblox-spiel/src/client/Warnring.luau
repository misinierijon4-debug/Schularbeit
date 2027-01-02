-- Ist Alan ganz nah, zeigt ein dünner Ring um die Bildmitte mit einem roten Pfeil, woher er kommt.
-- Oben = vor dir, unten = hinter dir. Sonst ist nichts im Bild.
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Naehe = require(shared:WaitForChild("Naehe"))
local ROT = Color3.fromRGB(236, 44, 30)
local M = {}
function M.neu(k)
	local me, cfg, neu = k.me, k.cfg.Warnung, k.bau.neu
	-- Liegt hinter allen Knöpfen und Fenstern (flaeche), die Größe richtet sich nach der Bildhöhe
	local ring = neu("Frame", "Warnring", k.flaeche, {
		AnchorPoint = Vector2.one / 2,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.29, 0.29),
		SizeConstraint = Enum.SizeConstraint.RelativeYY,
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 2,
	})
	neu("UISizeConstraint", "Grenze", ring, { MinSize = Vector2.new(96, 96), MaxSize = Vector2.new(190, 190) })
	k.bau.rund(ring)
	local linie = neu("UIStroke", "Linie", ring, { Color = ROT, Thickness = 1.5, Transparency = 1 })
	-- Dreht sich um die Mitte, der Pfeil sitzt oben auf dem Ring
	local zeiger = neu("Frame", "Zeiger", ring, {
		AnchorPoint = Vector2.one / 2,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 2,
	})
	local pfeil = neu("TextLabel", "Pfeil", zeiger, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.06),
		Size = UDim2.fromOffset(30, 26),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = "▲",
		TextSize = 24,
		TextColor3 = ROT,
		TextStrokeColor3 = Color3.new(0, 0, 0),
		TextTransparency = 1,
		TextStrokeTransparency = 1,
		ZIndex = 3,
	})
	local groesse = neu("UIScale", "Groesse", pfeil, {})
	local staerke = 0
	-- Tresor und Zettel liegen in der Bildmitte
	local function fensterOffen()
		for _, name in { "Tresorfeld", "Zettelblatt", "Rufauswahl" } do
			local f = k.gui:FindFirstChild(name)
			if f and f.Visible then
				return true
			end
		end
		return false
	end
	local function erlaubt()
		local phase = k.map:GetAttribute("Phase")
		return phase ~= "Sieg"
			and phase ~= "Verloren"
			and not me:GetAttribute("Statue")
			and not me:GetAttribute("Versteckt")
			and not me:GetAttribute("Griff")
			and not fensterOffen()
	end
	local api = {}
	function api.schritt(dt, kamera)
		local alan = workspace:FindFirstChild(k.cfg.Monster)
		local wurzel, ich = alan and alan.PrimaryPart, me.Character and me.Character.PrimaryPart
		local frei = erlaubt()
		local ziel = 0
		if wurzel and ich and frei then
			ziel = Naehe.ring(cfg, ich.Position, wurzel.Position)
			if ziel > 0 then
				zeiger.Rotation = Naehe.winkel(kamera.CFrame.RightVector, ich.Position, wurzel.Position)
			end
		end
		staerke += (ziel - staerke) * (1 - math.exp(-9 * dt))
		if not frei or ziel == 0 and staerke < 0.02 then
			staerke = 0 -- im Spind, als Statue oder vor einem Fenster sofort weg
		end
		ring.Visible = staerke > 0
		if staerke == 0 then
			return
		end
		-- Schon am Rand der Reichweite deutlich, ganz nah kräftig
		local sicht = math.min(1, staerke * 6) * (0.45 + 0.55 * staerke)
		linie.Transparency = 1 - 0.75 * sicht
		linie.Thickness = 1.5 + 1.5 * staerke
		pfeil.TextTransparency = 1 - sicht
		pfeil.TextStrokeTransparency = 1 - 0.6 * sicht
		groesse.Scale = 0.9 + 0.7 * staerke
	end
	return api
end
return M
