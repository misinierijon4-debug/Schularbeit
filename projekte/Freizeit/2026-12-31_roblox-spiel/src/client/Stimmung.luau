local tags = game:GetService("CollectionService")
local lighting = game:GetService("Lighting")
local input = game:GetService("UserInputService")
local logic = require(script.Parent:WaitForChild("Grusel"))
local M = {}
local function climateAt(pos)
	for _, floor in tags:GetTagged("Raum") do
		local delta = pos - floor.Position
		if math.abs(delta.X) <= floor.Size.X * 0.5 and math.abs(delta.Z) <= floor.Size.Z * 0.5 then
			return floor:GetAttribute("Klima")
		end
	end
	return "Normal"
end
local function option(screen)
	local button = Instance.new("TextButton")
	button.Name = "WenigerGrusel"
	button.AnchorPoint = Vector2.new(1, 0)
	button.Position = UDim2.new(1, -10, 0, 44)
	button.Size = UDim2.new(0.19, 0, 0, 43)
	local bounds = Instance.new("UISizeConstraint")
	bounds.MinSize = Vector2.new(80, 43)
	bounds.MaxSize = Vector2.new(162, 43)
	bounds.Parent = button
	button.TextScaled = true
	button.TextWrapped = true
	button.Font = Enum.Font.GothamMedium
	button.TextColor3 = Color3.fromRGB(255, 238, 208)
	button.ZIndex = 10
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = 14
	limit.Parent = button
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = button
	button.Parent = screen
	return button
end
local function chocolate(screen)
	local drops = {}
	for i = 1, 17 do
		local bar = Instance.new("Frame")
		bar.Name = "Schokolade"
		bar.BorderSizePixel = 0
		bar.BackgroundColor3 = Color3.fromRGB(75, 36, 19)
		bar.BackgroundTransparency = 0.14
		bar.Position = UDim2.fromScale((i - 1) / 17 - 0.004, -0.15)
		bar.ZIndex = 5
		bar.Visible = false
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0.5, 0)
		round.Parent = bar
		bar.Parent = screen
		table.insert(drops, bar)
	end
	return function(t)
		for i, bar in drops do
			bar.Visible = t >= 0 and t < 2.1
			if bar.Visible then
				local reach = 0.47 + 0.33 * math.sin(i * 23.4) ^ 2
				bar.Size = UDim2.fromScale(1 / 17 + 0.008, 0.15 + reach * math.min(1, t / 0.85) ^ 2)
				bar.BackgroundTransparency = 0.12 + 0.88 * math.clamp((t - 1.15) / 0.95, 0, 1)
			end
		end
	end
end
function M.neu(screen, map, me, cfg)
	local state = logic.neu(cfg.Abstand)
	local audio = require(script.Parent:WaitForChild("Ton")).neu(map, me)
	local effects = require(script.Parent:WaitForChild("Schreck")).neu(screen, map, me, state, audio)
	local toggle = option(screen)
	local cover = chocolate(screen)
	local atmosphere = lighting:WaitForChild("Dunst")
	local tone = Instance.new("ColorCorrectionEffect")
	tone.Name = "Nachtlicht"
	tone.Parent = lighting
	local glow = Instance.new("BloomEffect")
	glow.Intensity = 0.19
	glow.Size = 17
	glow.Threshold = 1.4
	glow.Parent = lighting
	local base = lighting.Ambient
	local climate = "Normal"
	local nextCheck, drip = 0, nil
	local flicker
	local function blood(obj)
		if obj:IsA("BasePart") then
			obj.LocalTransparencyModifier = state.ruhig and 1 or 0
		end
	end
	tags:GetInstanceAddedSignal("Blut"):Connect(blood)
	local function restoreLight()
		if flicker and flicker.Parent then
			flicker.Brightness = 1.6
		end
		flicker = nil
	end
	local function mode(quiet)
		state.ruhig = quiet
		audio.ruhig(quiet)
		if quiet then
			effects.stop()
			drip = nil
			cover(-1)
			restoreLight()
		end
		toggle.Text = "Weniger Grusel\n" .. (quiet and "AN" or "AUS") .. (input.KeyboardEnabled and "  [G]" or "")
		toggle.BackgroundColor3 = quiet and Color3.fromRGB(26, 88, 69) or Color3.fromRGB(43, 34, 32)
		lighting.Ambient = quiet and Color3.fromRGB(105, 105, 109) or base
		for _, v in tags:GetTagged("Blut") do
			blood(v)
		end
		for _, mist in tags:GetTagged("Kaltluft") do
			mist.Opacity = quiet and 0.05 or 0.32
		end
		for _, l in tags:GetTagged("Alarm") do
			l.Brightness = quiet and 1 or 2.5
		end
	end
	mode(false)
	toggle.Activated:Connect(function()
		mode(not state.ruhig)
	end)
	input.InputBegan:Connect(function(key, handled)
		if not handled and key.KeyCode == Enum.KeyCode.G then
			mode(not state.ruhig)
		end
	end)
	me:GetAttributeChangedSignal("Statue"):Connect(function()
		if me:GetAttribute("Statue") then
			audio.fang()
			if not state.ruhig then
				drip = os.clock()
				effects.fang()
			end
		else
			drip = nil
			cover(-1)
			effects.stop()
		end
	end)
	local api = { klick = audio.klick }
	function api.step(t, dt, cam, char, monster, powered)
		local phase = map:GetAttribute("Phase")
		local playing = phase ~= "Sieg" and phase ~= "Verloren"
		local alarm = phase == "Tor" or phase == "Flucht"
		local pos = char.PrimaryPart.Position
		local root = monster and monster.PrimaryPart
		local near = root and logic.naehe((root.Position - pos).Magnitude) or 0
		if t >= nextCheck then
			climate = climateAt(pos)
			nextCheck = t + 0.14
			if not state.ruhig and alarm then
				for _, l in tags:GetTagged("Alarm") do
					l.Brightness = 2.5 + 1.7 * math.sin(4 * t)
				end
			end
			if powered and playing and not state.ruhig and not alarm and t % 13 < 0.58 then
				if not flicker then
					local dist = 29
					for _, l in tags:GetTagged("Lampe") do
						local d = (l.Parent.Position - pos).Magnitude
						if d < dist then
							flicker = l
							dist = d
						end
					end
				end
			else
				restoreLight()
			end
		end
		if flicker and flicker.Parent then
			flicker.Brightness = 1.6 - 1.4 * math.sin(math.pi * math.min(t % 13 / 0.58, 1)) ^ 2
		end
		local fade = effects.step(t, cam, char, playing, near)
		audio.update(t, climate, monster, near, playing)
		if drip then
			cover(t - drip)
			if t - drip >= 2.1 then
				drip = nil
			end
		end
		local profile = cfg.Licht[climate] or cfg.Licht.Normal
		local blend = 1 - math.exp(-dt * 2.7)
		local density = state.ruhig and 0.19 or profile.Dunst
		atmosphere.Density += (density - atmosphere.Density) * blend
		atmosphere.Haze = state.ruhig and 0.45 or (climate == "Kalt" and 3.5 or 1.6)
		tone.TintColor = tone.TintColor:Lerp(Color3.fromRGB(table.unpack(profile.Farbe)), blend)
		tone.Contrast = state.ruhig and 0.015 or profile.Kontrast
		tone.Brightness = state.ruhig and 0.045 or -0.19 * fade
		if state.ruhig then
			return 4.6
		end
		local dim = near > 0.61 and math.max(0, math.sin(t * 5)) ^ 6 or 0
		return 4 - 2 * dim - 1.65 * fade
	end
	return api
end
return M
