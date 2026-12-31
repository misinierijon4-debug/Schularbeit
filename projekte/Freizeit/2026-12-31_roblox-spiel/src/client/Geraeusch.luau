-- Einzelne Geräusche für Ereignisse und Gegenstände, im Raum oder direkt am Ohr.
-- Vorläufig: Bis die Geräusche aus wunschliste-teile.md aufgenommen sind, dienen vorhandene als Ersatz.
local debris = game:GetService("Debris")
local service = game:GetService("SoundService")
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Toene = require(shared:WaitForChild("Toene"))
local Zeiten = require(shared:WaitForChild("ToeneZeiten"))
local M = {}
-- Mitgelieferte Dateien von Roblox, dieselben wie in Ton.luau
local DATEI = {
	Aufprall = "action_jump_land.mp3",
	Luft = "action_falling.ogg",
	Schalter = "action_get_up.mp3",
	Wasser = "impact_water.mp3",
	Hall = "impact_explosion_03.mp3",
}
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
	elseif Toene.Nummer ~= 0 and Zeiten[name] then
		local zeit = Zeiten[name]
		s.SoundId = "rbxassetid://" .. Toene.Nummer
		s.PlaybackRegionsEnabled = true
		s.PlaybackRegion = NumberRange.new(zeit.von, zeit.bis)
		s.LoopRegion = s.PlaybackRegion
		dauer = dauer or (zeit.bis - zeit.von) / s.PlaybackSpeed + 1
	end
	s.Parent = eltern
	s:Play()
	debris:AddItem(punkt or s, dauer or 6)
	return s
end
return M
