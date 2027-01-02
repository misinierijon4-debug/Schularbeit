-- Zeigt die Batterie nur, wenn sie wichtig ist, und lässt die Taschenlampe schwächer werden.
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))
local Akku = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Akku"))
local M = {}
function M.neu(k)
	local api = {}
	local me, anzeige, cfg = k.me, k.anzeige, k.cfg.Batterie
	local reichweite = k.strahl.Range
	local letzter = me:GetAttribute("Batterie") or 100
	local gemeldet, sichtbarBis, staerke = nil, 0, 1
	local function wechsel()
		local stand = me:GetAttribute("Batterie") or 100
		if me:GetAttribute("Lampe") and not me:GetAttribute("Statue") then
			if stand > letzter then
				if Geraeusch.hat("Batterie") then
					Geraeusch.spiele("Batterie", nil, 0.8)
				else
					Geraeusch.spiele("Schalter", nil, 0.7, 1.5)
				end
				sichtbarBis = os.clock() + 3
			elseif stand == 0 and letzter > 0 then
				Geraeusch.spiele("Schalter", nil, 0.6, 0.7)
				anzeige.warne(k.t("Batterie leer. Such eine neue!"), 4, true)
			elseif stand <= cfg.Schwach and letzter > cfg.Schwach then
				anzeige.warne(k.t("Die Batterie wird schwach."), 3)
			end
		end
		letzter = stand
	end
	me:GetAttributeChangedSignal("Batterie"):Connect(wechsel)

	function api.schritt(_, _, an)
		local jetzt = os.clock()
		local hat = me:GetAttribute("Lampe") == true
		local leuchtet = an and hat
		if leuchtet ~= gemeldet then
			-- Beim Umschalten kurz zeigen, wie viel noch da ist
			if gemeldet ~= nil and hat then
				sichtbarBis = jetzt + 2
			end
			gemeldet = leuchtet
			k.remote:FireServer("LampeAn", leuchtet)
		end
		staerke = Akku.staerke(letzter, cfg)
		k.strahl.Range = reichweite * (0.55 + 0.45 * staerke)
		if letzter < cfg.Schwach / 2 and math.noise(jetzt * 9, 3) > 0.32 then
			staerke *= 0.45 -- kurz vor Schluss flackert sie
		end
		local frei = hat and not me:GetAttribute("Versteckt") and not me:GetAttribute("Statue")
		anzeige.batterie(frei and (letzter <= cfg.Schwach or jetzt < sichtbarBis), letzter, letzter <= cfg.Schwach)
	end
	function api.licht()
		return staerke
	end
	function api.erlaubt(tag)
		return tag ~= "Batterie" or me:GetAttribute("Lampe") == true and letzter < cfg.Voll
	end
	return api
end
return M
