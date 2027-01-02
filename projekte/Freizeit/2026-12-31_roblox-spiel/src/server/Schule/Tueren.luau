-- Türen: antippen schließt oder öffnet. Langsam ist leise, im Rennen knallt es.
-- Die Flügel sind nie fest. Wer durch eine geschlossene Tür geht, stößt sie auf. So kann niemand ausgesperrt werden.
local Regeln = require(game:GetService("ReplicatedStorage").Shared.Schule.Regeln)
local Laerm = require(script.Parent.Laerm)
local Z = Regeln.Zahlen
local M = {}
local tueren, umgebung = {}, nil

local function tempo(p)
	local v = p.Character.PrimaryPart.AssemblyLinearVelocity
	return Vector3.new(v.X, 0, v.Z).Magnitude
end
local function setze(t, offen, schnell)
	t.wechsel = workspace:GetServerTimeNow()
	t.ding:SetAttribute("Offen", offen)
	t.ding:SetAttribute("Knall", schnell)
	t.ding:SetAttribute("Seit", t.wechsel)
	t.knopf.ActionText = offen and "Schließen" or "Öffnen"
	Laerm.laerm(t.ding.Position, schnell and Z.Laerm.TuerKnall or Z.Laerm.TuerLeise)
end
function M.start(d, dinge)
	umgebung, tueren = d, {}
	for _, ding in dinge.Tuer or {} do
		local t =
			{ ding = ding, wechsel = -100, achse = ding:GetAttribute("Achse"), breit = ding:GetAttribute("Breit") }
		t.knopf = d.prompt(ding, "Tür", "Schließen", function(p)
			if workspace:GetServerTimeNow() - t.wechsel >= Z.Tuer.Pause then
				setze(t, not ding:GetAttribute("Offen"), tempo(p) > Z.RennenAb)
			end
		end)
		table.insert(tueren, t)
	end
end
-- Öffnet jede geschlossene Tür, in der `ort` steht. Gilt auch für Roan
function M.durch(ort, schnell)
	for _, t in tueren do
		if
			not t.ding:GetAttribute("Offen")
			and workspace:GetServerTimeNow() - t.wechsel >= Z.Tuer.Pause
			and Regeln.inTuer(ort, t.ding.Position, t.achse, t.breit)
		then
			setze(t, true, schnell)
		end
	end
end
function M.schritt(spieler)
	for _, p in spieler do
		if umgebung.bereit(p) then
			M.durch(p.Character.PrimaryPart.Position, tempo(p) > Z.RennenAb)
		end
	end
end
function M.runde()
	for _, t in tueren do
		if not t.ding:GetAttribute("Offen") then
			setze(t, true, false)
		end
	end
end
return M
