local service = game:GetService("SoundService")
local logic = require(script.Parent:WaitForChild("Grusel"))
local M = {}
-- Aus dem mit Roblox ausgelieferten Paket content-sounds.zip. Keine Online-IDs.
local files = {
	Aufprall = "action_jump_land.mp3",
	Schritt = "action_footsteps_plastic.mp3",
	Luft = "action_falling.ogg",
	Schalter = "action_get_up.mp3",
	Wasser = "impact_water.mp3",
	Hall = "impact_explosion_03.mp3",
}
function M.neu(map, me)
	local group = Instance.new("SoundGroup")
	group.Name = "Nachtschicht"
	group.Parent = service
	local function sound(name, file, volume, speed, loop, parent)
		local s = Instance.new("Sound")
		s.Name = name
		s.SoundId = "rbxasset://sounds/" .. files[file]
		s.SoundGroup = group
		s.Volume = volume
		s.PlaybackSpeed = speed
		s.Looped = loop == true
		s.RollOffMinDistance = 5
		s.RollOffMaxDistance = 46
		s.Parent = parent or service
		return s
	end
	local beat = sound("Puls", "Aufprall", 0, 0.63)
	local echo = sound("Nachschlag", "Aufprall", 0, 0.78)
	local air = sound("Luftzug", "Luft", 0, 0.64, true)
	local motor = sound("Antrieb", "Schritt", 0, 0.43, true)
	local lock = sound("Schloss", "Schalter", 0.58, 1.3)
	local snap = sound("Tür", "Aufprall", 0.91, 0.67)
	local splash = sound("Schokolade", "Wasser", 0.14, 0.69)
	local rumble = sound("Relais", "Hall", 0.065, 0.55)
	local relay = sound("Kontakt", "Aufprall", 0.45, 1.62)
	map:GetAttributeChangedSignal("Warnung"):Connect(function()
		local warn = map:GetAttribute("Warnung")
		if warn == "Wand" then
			rumble:Play()
		elseif warn == "Rohr" then
			splash:Play()
		elseif warn == "Kisten" then
			snap:Play()
		end
	end)
	me:GetAttributeChangedSignal("Schmilzt"):Connect(function()
		if me:GetAttribute("Schmilzt") == 5 then
			splash:Play()
		end
	end)
	local steps
	local nextBeat, secondBeat = 0, math.huge
	local oldPhase = map:GetAttribute("Phase")
	local api = {}
	function api.klick()
		lock:Play()
	end
	function api.knall()
		snap:Play()
	end
	function api.schreck()
		rumble:Play()
	end
	function api.fang()
		splash:Play()
	end
	local function loop(s, volume)
		s.Volume = volume
		if volume > 0.001 then
			if not s.IsPlaying then
				s:Play()
			end
		elseif s.IsPlaying then
			s:Stop()
		end
	end
	function api.update(t, climate, monster, near, playing)
		local phase = map:GetAttribute("Phase")
		if phase ~= oldPhase then
			if phase == "Rezept" or phase == "Tor" then
				rumble:Play()
			elseif phase == "Kuehlen" then
				splash:Play()
			elseif phase == "Flucht" or phase == "Schluessel" then
				lock:Play()
			end
			oldPhase = phase
		end
		local hidden = me:GetAttribute("Versteckt")
		local caught = me:GetAttribute("Statue")
		local power = map:GetAttribute("Strom")
		loop(air, playing and (climate == "Kalt" and 1.1 or 0.36) or 0)
		loop(motor, playing and power and climate == "Band" and 0.14 or 0)
		local root = monster and monster.PrimaryPart
		if root and playing then
			if not steps or steps.Parent ~= root then
				if steps then
					steps:Destroy()
				end
				steps = sound("Schritte", "Schritt", 0, 1, true, root)
			end
			local speed = root.AssemblyLinearVelocity.Magnitude
			steps.PlaybackSpeed = math.clamp(speed / 13, 0.65, 1.35)
			local aufnahme = root:FindFirstChild("AlanSchritt1")
			local ersetzt = aufnahme and aufnahme:IsA("Sound") and aufnahme.IsLoaded
			loop(steps, not ersetzt and speed > 1.5 and (hidden and 0.18 or 0.44) or 0)
		elseif steps then
			steps:Destroy()
			steps = nil
		end
		-- Erst umschalten, wenn der neue Herzschlag auf genau diesem Client geladen ist.
		local herz = service:FindFirstChild("Herzschlag")
		if not playing or caught or near <= 0 or (herz and herz:IsA("Sound") and herz.IsLoaded) then
			secondBeat = math.huge
			return
		end
		if t >= secondBeat then
			echo:Play()
			secondBeat = math.huge
		end
		if t >= nextBeat then
			beat.Volume = near * 0.82
			echo.Volume = near * 0.47
			beat:Play()
			nextBeat = t + logic.puls(near)
			secondBeat = t + 0.16
		end
	end
	me:GetAttributeChangedSignal("Versteckt"):Connect(api.knall)
	me:GetAttributeChangedSignal("Lampe"):Connect(function()
		if me:GetAttribute("Lampe") then
			api.klick()
		end
	end)
	map:GetAttributeChangedSignal("Sicherungen"):Connect(function()
		if (map:GetAttribute("Sicherungen") or 0) > 0 then
			relay:Play()
		end
	end)
	return api
end
return M
