-- PLATZHALTER für den Ton: Geräusche, die Roblox selbst mitbringt. Nichts davon ist hochgeladen.
-- Das Spiel ist auch ganz ohne Ton zu verstehen.
local SoundService = game:GetService("SoundService")
local M = {}
local DATEI = {
	Wischen = { "rbxasset://sounds/swoosh.wav", 0.8, 0.5 },
	Kreide = { "rbxasset://sounds/clickfast.wav", 0.35, 0.7 },
	Echt = { "rbxasset://sounds/electronicpingshort.wav", 0.35, 0.8 },
	Schritt = { "rbxasset://sounds/action_footsteps_plastic.mp3", 0.5, 0.45 },
}
function M.neu()
	local toene = {}
	for name, v in DATEI do
		local s = Instance.new("Sound")
		s.Name, s.SoundId, s.Volume, s.PlaybackSpeed = "Kunststunde" .. name, v[1], v[2], v[3]
		s.Parent = SoundService
		toene[name] = s
	end
	-- laut: 0 bis 1, für Geräusche weiter weg
	return function(name, tempo, laut)
		local s = toene[name]
		s.PlaybackSpeed = tempo or DATEI[name][3]
		s.Volume = DATEI[name][2] * (laut or 1)
		s.TimePosition = 0
		s:Play()
	end
end
return M
