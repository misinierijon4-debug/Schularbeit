-- Schwarze Balken, Untertitel und Überspringen für alle Schulfilme.
local function neu(klasse, eltern, werte)
	local o = Instance.new(klasse)
	for k, v in pairs(werte) do
		o[k] = v
	end
	o.Parent = eltern
	return o
end

return function(gui, stimme, tr)
	local schwarz = Color3.new(0, 0, 0)
	local decke = neu(
		"Frame",
		gui,
		{ Size = UDim2.fromScale(1, 1), BackgroundColor3 = schwarz, BorderSizePixel = 0, BackgroundTransparency = 1 }
	)
	local oben = neu("Frame", gui, { BackgroundColor3 = schwarz, BorderSizePixel = 0 })
	local unten = neu("Frame", gui, { BackgroundColor3 = schwarz, BorderSizePixel = 0 })
	local text = neu("TextLabel", gui, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		TextColor3 = Color3.fromRGB(242, 237, 220),
		TextScaled = true,
		Text = "",
	})
	local skip = neu("TextButton", gui, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(0.93, 0.04),
		Size = UDim2.fromScale(0.19, 0.085),
		BackgroundTransparency = 0.38,
		BackgroundColor3 = schwarz,
		Font = Enum.Font.Gotham,
		Text = tr("Überspringen"),
		TextScaled = true,
		TextColor3 = Color3.new(1, 1, 1),
	})
	neu("UITextSizeConstraint", skip, { MaxTextSize = 18 })
	skip.Activated:Connect(function()
		if skip.Active then
			skip.Active = false
			skip.Text = tr("Stimme abgegeben")
			stimme()
		end
	end)
	return function(z, ratio)
		local h = math.min(1, ratio * 9 / 16)
		local top = 0.5 - 0.455 * h
		local bottom = 0.5 + 0.37 * h
		oben.Size = UDim2.fromScale(1, top)
		unten.Position = UDim2.fromScale(0, bottom)
		unten.Size = UDim2.fromScale(1, 1 - bottom)
		text.Position = UDim2.fromScale(0.5, 0.5 + 0.434 * h)
		text.Size = UDim2.fromScale(0.91, 0.055 * h)
		text.Text = z.text and tr(z.text) or ""
		decke.BackgroundTransparency = z.sicht
	end
end
