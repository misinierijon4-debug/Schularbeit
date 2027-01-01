-- Geheime Bildaufträge, wenn zwei zusammen spielen: Zweimal je Runde bekommt jeder zur selben Zeit einen eigenen Ort, an dem er
-- sich allein hinstellen soll. Deshalb benimmt sich jeder mal komisch, nicht nur Hasan. Wer es schafft, bringt eine Glücksmünze mit.
local Zahlen = require(game:GetService("ReplicatedStorage").Shared.Kirmes.Zahlen)
local Stationen = require(script.Parent.Stationen)
local A = Zahlen.AUFTRAG
local flach = Vector3.new(1, 0, 1)
local M = {}

-- o: zufall(a, b), sende(name, daten, eigenes), nur(p, name, daten), alle(), geschafft()
function M.neu(o)
	local api = {}
	local uhr, welle = 0, 0
	local laufend = {} -- Spieler -> { ort, zeit, bis }
	function api.schritt(dt, liste)
		uhr += dt
		if A.wann[welle + 1] and uhr >= A.wann[welle + 1] then
			welle += 1
			local orte = Stationen.mische(A.orte, o.zufall)
			laufend = {}
			for i, p in o.alle() do
				local ort = orte[(i - 1) % #orte + 1]
				laufend[p] = { ort = Vector3.new(ort[1], 0, ort[2]), zeit = 0, bis = uhr + A.frist }
			end
			o.sende("Auftrag", nil, function(p)
				return { ort = laufend[p].ort, frist = A.frist }
			end)
		end
		for _, s in liste do
			local a = laufend[s.p]
			if not a or uhr > a.bis then
				continue
			end
			local allein = ((s.ort - a.ort) * flach).Magnitude <= A.nah
			for _, t in liste do
				allein = allein and (t.p == s.p or ((t.ort - s.ort) * flach).Magnitude >= A.abstand)
			end
			a.zeit = allein and a.zeit + dt or 0
			if a.zeit >= A.dauer then
				laufend[s.p] = nil
				o.nur(s.p, "AuftragFertig", {})
				o.geschafft()
			end
		end
	end
	return api
end

return M
