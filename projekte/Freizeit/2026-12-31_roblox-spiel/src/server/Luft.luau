-- Luft anhalten: Steht Alan vor dem Spind und lauscht, muss man den Knopf gedrückt halten, bis er weitergeht.
-- Alan (Monster.luau) beginnt und fragt ab, der Knopf kommt aus client/Luft.luau.
-- Wer gleich drückt und hält, schafft es immer: Reaktion + Lauschen ist kürzer als der Vorrat.
local cfg = require(game:GetService("ReplicatedStorage").Shared.Config).Luft
local M = {}
local laeuft = {}
function M.beginnen(p, jetzt)
	local dauer = cfg.Lauschen[1] + (cfg.Lauschen[2] - cfg.Lauschen[1]) * math.random()
	laeuft[p] = { hoertAb = jetzt + cfg.Reaktion, bis = jetzt + dauer, luft = cfg.Vorrat, zuletzt = jetzt }
	p:SetAttribute("Lauscht", true)
end
function M.ende(p)
	if laeuft[p] then
		laeuft[p] = nil
		p:SetAttribute("Lauscht", false)
	end
end
local function verbrauche(l, jetzt)
	if l.haelt then
		l.luft -= jetzt - l.zuletzt
		if l.luft <= 0 then
			l.haelt = false
		end
	end
	l.zuletzt = jetzt
end
-- Ergebnis: "lauscht", "gehoert" oder "sicher"
function M.schritt(p, jetzt)
	local l = laeuft[p]
	if not l then
		return "sicher"
	end
	verbrauche(l, jetzt)
	if l.verraten or (jetzt >= l.hoertAb and not l.haelt) then
		M.ende(p)
		return "gehoert"
	elseif jetzt >= l.bis then
		M.ende(p)
		return "sicher"
	end
	return "lauscht"
end
function M.befehl(p, name, wert)
	if name ~= "Luft" then
		return false
	end
	local l = laeuft[p]
	if l then
		local jetzt = os.clock()
		verbrauche(l, jetzt)
		l.haelt = wert == true and l.luft > 0
		-- Auch ein ganz kurzes Loslassen zählt, sobald er lauscht
		l.verraten = l.verraten or (jetzt >= l.hoertAb and not l.haelt)
	end
	return true
end
M.weg = M.ende
return M
