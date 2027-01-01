-- Musik von Hasans Kirmes: dieselben Stücke wie in der Fabrik, tiefer und langsamer. Im Film läuft die Filmmusik,
-- in der Gasse die Suche, kommt Hasan, mischt sich die Spannung dazu, ganz nah die Jagd.
local SoundService = game:GetService("SoundService")
local Geraeusch = require(script.Parent.Parent:WaitForChild("Geraeusch"))
local M = {}
local STUECKE = { Lobby = 0.72, Suche = 0.84, Spannung = 0.9, Jagd = 0.95, Filmlang = 1 } -- Name = Tempo

function M.neu()
	local api, stuecke = {}, {}
	for name, tempo in STUECKE do
		local s = Instance.new("Sound")
		s.Name = "Kirmes" .. name
		Geraeusch.abschnitt(s, name)
		s.Looped = name ~= "Filmlang"
		s.PlaybackSpeed = tempo
		s.Volume = 0
		s.Parent = SoundService
		stuecke[name] = s
	end
	local letzter
	-- film: Nummer oder nil, weit: Abstand zu Hasan oder nil, solange er nicht da ist
	function api.schritt(dt, film, phase, weit, still)
		local laut = {}
		if still then
			-- Die Orgel und die Begleitung setzen gemeinsam aus.
			laut.Suche = 0
		elseif film == 0 then
			laut.Filmlang = 0.85
		elseif film or phase == "Zelt" or phase == "Anklage" or phase == "Urteil" then
			laut.Spannung = 0.6
		elseif weit then
			laut.Spannung = weit >= 14 and 0.65 or 0.25
			laut.Jagd = weit < 14 and 0.55 or 0
		elseif phase == "Ende" then
			laut.Lobby = 0.45
		else
			laut.Suche = 0.6
		end
		for name, s in stuecke do
			local ziel = laut[name] or 0
			if name == "Filmlang" and film == 0 and letzter ~= 0 then
				s.TimePosition = 0
				s:Play()
			elseif name ~= "Filmlang" and ziel > 0 and not s.IsPlaying then
				s:Play()
			end
			if still then
				s.Volume = 0
			end
			s.Volume += (ziel - s.Volume) * (1 - math.exp(-2.5 * dt))
			if ziel == 0 and s.Volume < 0.005 and s.IsPlaying then
				s:Stop()
			end
		end
		letzter = film
	end
	return api
end

return M
