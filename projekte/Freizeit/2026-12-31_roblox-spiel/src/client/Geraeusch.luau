-- Einzelne Geräusche für Ereignisse und Gegenstände, im Raum oder direkt am Ohr.
-- Neue Geräusche liegen in toene/MusikToene.ogg. Lädt die Datei nicht, dienen vorhandene als Ersatz (M.hat).
local debris = game:GetService("Debris")
local service = game:GetService("SoundService")
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Toene = require(shared:WaitForChild("Toene"))
local Zeiten = require(shared:WaitForChild("ToeneZeiten")) :: { [string]: any }
local Neue = require(shared:WaitForChild("MusikZeiten")) :: { [string]: any }
local M = {}
-- Mitgelieferte Dateien von Roblox, dieselben wie in Ton.luau
local DATEI = {
	Aufprall = "action_jump_land.mp3",
	Luft = "action_falling.ogg",
	Schalter = "action_get_up.mp3",
	Wasser = "impact_water.mp3",
	Hall = "impact_explosion_03.mp3",
}
-- Dieser stumme Ton lädt die neue Datei und verrät, ob sie bei diesem Spieler angekommen ist
local probe = Instance.new("Sound")
probe.Name = "Musikprobe"
probe.Volume = 0
if Toene.Musik ~= 0 then
	probe.SoundId = "rbxassetid://" .. Toene.Musik
end
probe.Parent = service
-- Gibt es das neue Geräusch schon? Dann braucht es keinen Ersatz.
function M.hat(name)
	return Toene.Musik ~= 0 and probe.IsLoaded == true and Neue[name] ~= nil
end
-- Einen Abschnitt aus einer der Tondateien einstellen
function M.abschnitt(s, name)
	local neu = Neue[name]
	local zeit = neu or Zeiten[name]
	s.SoundId = "rbxassetid://" .. (neu and Toene.Musik or Toene.Nummer)
	s.PlaybackRegionsEnabled = true
	s.PlaybackRegion = NumberRange.new(zeit.von, zeit.bis)
	s.LoopRegion = s.PlaybackRegion
	return zeit
end
local function platz(ort)
	if typeof(ort) ~= "Vector3" then
		return ort or service, nil
	end
	local punkt = Instance.new("Attachment")
	punkt.Name = "Geraeusch"
	punkt.Parent = workspace.Terrain
	punkt.WorldPosition = ort
	return punkt, punkt
end
-- Ein Ton, der bleibt und immer wieder gespielt wird. Für alles, was oft hintereinander klingt
function M.fest(name, eltern)
	local s = Instance.new("Sound")
	s.Name = name
	if DATEI[name] then
		s.SoundId = "rbxasset://sounds/" .. DATEI[name]
	else
		M.abschnitt(s, name)
	end
	s.Parent = eltern
	return s
end
-- name: Datei von oben oder Abschnitt aus toene/ChocoAlanToene.ogg. ort: Stelle, Teil oder nil
function M.spiele(name, ort, laut, tempo, weite, dauer)
	local eltern, punkt = platz(ort)
	local s = Instance.new("Sound")
	s.Name = "Zusatz"
	s.Volume = laut or 0.6
	s.PlaybackSpeed = tempo or 1
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = 8
	s.RollOffMaxDistance = weite or 80
	if DATEI[name] then
		s.SoundId = "rbxasset://sounds/" .. DATEI[name]
	elseif M.hat(name) or (Toene.Nummer ~= 0 and Zeiten[name]) then
		local zeit = M.abschnitt(s, name)
		dauer = dauer or (zeit.bis - zeit.von) / s.PlaybackSpeed + 1
	end
	s.Parent = eltern
	s:Play()
	debris:AddItem(punkt or s, dauer or 6)
	return s
end
return M
