-- Regie für die Schreckmomente. Jeder kommt in drei Stufen: Etwas stimmt nicht, es kommt näher, dann der Schreck.
-- Je Runde kommen nur drei von vier, keiner zweimal, und einmal passiert nach dem Aufbau gar nichts.
-- Was man sieht und hört, macht client/Nachsitzen/Schrecken.luau.
local Zahlen = require(game:GetService("ReplicatedStorage").Shared.Nachsitzen.Zahlen)
local S = Zahlen.Schreck
local M = { ARTEN = { "Selbst", "Schueler", "Haende", "Dunkel" } }

-- d: map, zufall(n), spieler() Liste derer, die gerade frei im Flur sind, ruhig(): niemand wird gejagt
function M.neu(d)
	local api = {}
	local liste, wann, bis = {}, math.huge, nil
	local function jetzt()
		return workspace:GetServerTimeNow()
	end
	local function zwischen(v)
		return v[1] + d.zufall(v[2] - v[1] + 1) - 1
	end
	function api.runde()
		local arten = table.clone(M.ARTEN)
		for i = #arten, 2, -1 do
			local j = d.zufall(i)
			arten[i], arten[j] = arten[j], arten[i]
		end
		liste = {}
		for i = 1, S.JeRunde do
			liste[i] = arten[i]
		end
		table.insert(liste, 1 + d.zufall(2), "Nichts")
		wann, bis = jetzt() + zwischen(S.Erster), nil
		d.map:SetAttribute("SchreckArt", nil)
	end
	function api.schritt()
		if bis then
			if jetzt() > bis then
				bis = nil
				d.map:SetAttribute("SchreckArt", nil)
				wann = jetzt() + zwischen(S.Danach)
			end
			return
		end
		if jetzt() < wann or #liste == 0 or not d.ruhig() then
			return
		end
		local da = d.spieler()
		if #da == 0 then
			return
		end
		-- „Selbst“ und „Haende“ sieht nur einer. Der andere muss ihm glauben
		local art = table.remove(liste, 1)
		local einer = (art == "Selbst" or art == "Haende") and da[d.zufall(#da)].Name or nil
		d.map:SetAttribute("SchreckWer", einer)
		d.map:SetAttribute("SchreckSeit", jetzt())
		d.map:SetAttribute("SchreckArt", art)
		bis = jetzt() + S.Dauer
	end
	return api
end
return M
