-- Startet die benutzbaren Dinge nur in „nachsitzen.rbxlx“, also im eigenen Übungsort. Im fertigen Spiel liegt diese Datei nicht.
-- Später ruft Runde.luau stattdessen Schule.Start.start(umgebung) mit seinen eigenen Funktionen auf.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Start = require(script.Parent.Schule.Start)
local Regeln = require(ReplicatedStorage.Shared.Schule.Regeln)

local meldung = Instance.new("RemoteEvent")
meldung.Name = "SchuleMeldung"
meldung.Parent = ReplicatedStorage
local wuerfel = Random.new()
local zuletzt = {}

local function bereit(p)
	local figur = p.Character
	local mensch = figur and figur:FindFirstChildOfClass("Humanoid")
	return mensch ~= nil and mensch.Health > 0 and figur.PrimaryPart ~= nil
end
local umgebung = { map = workspace:WaitForChild("Nachsitzen"), bereit = bereit }
function umgebung.spieler()
	return Players:GetPlayers()
end
function umgebung.zufall(n)
	return wuerfel:NextInteger(1, n)
end
function umgebung.sage(p, text, dauer)
	meldung:FireClient(p, text, dauer or 3)
end
function umgebung.prompt(teil, name, tat, fn)
	local k = Instance.new("ProximityPrompt")
	k.ObjectText = name
	k.ActionText = tat
	k.MaxActivationDistance = 8
	k.HoldDuration = 0
	k.RequiresLineOfSight = false
	k.Parent = teil
	k.Triggered:Connect(function(p)
		-- Das Handy kann alles behaupten: Abstand und Tempo prüft der Server selbst
		local jetzt = os.clock()
		if not bereit(p) or jetzt - (zuletzt[p] or 0) < 0.2 then
			return
		end
		if (p.Character.PrimaryPart.Position - teil.Position).Magnitude <= Regeln.Zahlen.Griff then
			zuletzt[p] = jetzt
			fn(p)
		end
	end)
	return k
end
Players.PlayerRemoving:Connect(function(p)
	zuletzt[p] = nil
	Start.weg(p)
end)
Start.start(umgebung)
