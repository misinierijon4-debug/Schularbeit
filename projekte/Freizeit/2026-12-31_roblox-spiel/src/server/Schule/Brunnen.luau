-- Trinkbrunnen: gurgelt ab und zu von selbst. Man kann ihn absichtlich aufdrehen, um Roan anzulocken.
local Regeln = require(game:GetService("ReplicatedStorage").Shared.Schule.Regeln)
local Laerm = require(script.Parent.Laerm)
local Z = Regeln.Zahlen
local M = {}
local brunnen, umgebung = {}, nil

local function laufe(b)
	local jetzt = workspace:GetServerTimeNow()
	if b.naechster and jetzt < b.naechster then
		return false
	end
	b.naechster = jetzt + Z.Brunnen.Pause
	b.selbst = jetzt + Z.Brunnen.SelbstAb + umgebung.zufall(Z.Brunnen.SelbstBis - Z.Brunnen.SelbstAb)
	b.bis, b.takt = jetzt + Z.Brunnen.Dauer, jetzt
	b.ding:SetAttribute("Laeuft", true)
	b.strahl.Transparency = 0.45
	b.knopf.Enabled = false
	return true
end
function M.start(d, dinge)
	umgebung, brunnen = d, {}
	for _, ding in dinge.Brunnen or {} do
		local b = { ding = ding, strahl = ding.Parent:FindFirstChild("Strahl") }
		b.knopf = d.prompt(ding, "Trinkbrunnen", "Aufdrehen", function()
			laufe(b)
		end)
		table.insert(brunnen, b)
	end
end
function M.runde()
	local jetzt = workspace:GetServerTimeNow()
	for _, b in brunnen do
		b.naechster, b.bis = nil, b.bis and jetzt
		b.selbst = jetzt + Z.Brunnen.SelbstAb + umgebung.zufall(Z.Brunnen.SelbstBis - Z.Brunnen.SelbstAb)
	end
end
function M.schritt()
	local jetzt = workspace:GetServerTimeNow()
	for _, b in brunnen do
		if b.bis and jetzt >= b.bis then
			b.bis = nil
			b.ding:SetAttribute("Laeuft", false)
			b.strahl.Transparency = 1
		elseif b.bis and jetzt >= b.takt then
			b.takt = jetzt + Z.Brunnen.Takt
			Laerm.laerm(b.ding.Position, Z.Laerm.Brunnen)
		elseif b.selbst and jetzt >= b.selbst then
			laufe(b)
		end
		-- Der Knopf kommt erst wieder, wenn er auch etwas tut
		b.knopf.Enabled = not b.naechster or jetzt >= b.naechster
	end
end
return M
