local tags = game:GetService("CollectionService")
local lighting = game:GetService("Lighting")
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
function M.neu(map, me, cfg)
	local state = logic.lokal(cfg.Abstand)
	local audio = require(script.Parent:WaitForChild("Ton")).neu(map, me)
	local effects = require(script.Parent:WaitForChild("Schreck")).neu(map, me, state, audio)
	local atmosphere = lighting:WaitForChild("Dunst")
	local tone = Instance.new("ColorCorrectionEffect")
	tone.Name = "Nachtlicht"
	tone.Parent = lighting
	local glow = Instance.new("BloomEffect")
	glow.Intensity = 0.19
	glow.Size = 17
	glow.Threshold = 1.4
	glow.Parent = lighting
	local climate = "Normal"
	local nextCheck = 0
	local flicker
	local function restoreLight()
		if flicker and flicker.Parent then
			flicker.Brightness = cfg.Lampe
		end
		flicker = nil
	end
	for _, mist in tags:GetTagged("Kaltluft") do
		mist.Opacity = 0.2
	end
	me:GetAttributeChangedSignal("Statue"):Connect(function()
		effects.stop()
		if me:GetAttribute("Statue") then
			audio.fang()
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
			if alarm then
				for _, l in tags:GetTagged("Alarm") do
					l.Brightness = 2.5 + 1.7 * math.sin(4 * t)
				end
			end
			-- Wo Alan ist, sterben die Lampen
			for _, l in tags:GetTagged("Lampe") do
				if map:GetAttribute("Welle") then
					l.Brightness = cfg.Lampe * (0.6 + 0.4 * math.cos(t * 9))
				elseif l ~= flicker then
					local dunkel = root and (l.Parent.Position - root.Position).Magnitude < 34
					l.Brightness = dunkel and (math.random() < 0.15 and 0.4 or 0) or cfg.Lampe
				end
			end
			if not map:GetAttribute("Welle") and powered and playing and not alarm and t % 7 < 0.58 then
				if not flicker then
					local dist = 29
					for _, l in tags:GetTagged("Lampe") do
						local d = (l.Parent.Position - pos).Magnitude
						if l.Enabled and d < dist then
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
			flicker.Brightness = cfg.Lampe - 0.6 * math.sin(math.pi * math.min(t % 7 / 0.58, 1)) ^ 2
		end
		local fade = effects.step(t, cam, char, playing, near)
		audio.update(t, climate, monster, near, playing)
		local profile = cfg.Licht[climate] or cfg.Licht.Normal
		local blend = 1 - math.exp(-dt * 2.7)
		local density = profile.Dunst
		atmosphere.Density += (density - atmosphere.Density) * blend
		atmosphere.Haze = climate == "Kalt" and 2.4 or 1.2
		tone.TintColor = tone.TintColor:Lerp(Color3.fromRGB(table.unpack(profile.Farbe)), blend)
		tone.Contrast = profile.Kontrast
		tone.Brightness = -0.19 * fade
		-- Je näher er ist, desto stärker flackert die Taschenlampe. Liefert einen Faktor, 1 = volles Licht
		local dim = near > 0.4 and math.max(0, math.sin(t * 5) + 0.6 * math.sin(t * 17)) ^ 3 or 0
		return math.max(0.06, 1 - 0.65 * math.min(1, dim * near) - 0.5 * fade)
	end
	return api
end
return M
