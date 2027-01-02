-- Die Abstimmung im Zelt. Jeder wählt heimlich ein Bild. Wer Hasan ist, darf mitwählen, damit es niemand merkt,
-- seine Stimme zählt aber nicht.
local M = {}

-- verdaechtige: Liste { id, name }, geheim: id des Getauschten oder "niemand"
function M.neu(verdaechtige, geheim)
	local api = { erlaubt = {}, stimmen = {} }
	for _, v in verdaechtige do
		api.erlaubt[v.id] = true
	end
	-- Ergebnis: ob die Stimme gilt
	function api.waehle(id, wahl)
		if type(wahl) ~= "string" or not api.erlaubt[wahl] or wahl == id then
			return false
		end
		api.stimmen[id] = wahl
		return true
	end
	-- Ergebnis: Sieger-id oder nil, dazu die Liste bei Gleichstand
	function api.zaehle()
		local zahl, meiste = {}, 0
		for id, wahl in api.stimmen do
			if id ~= geheim then
				zahl[wahl] = (zahl[wahl] or 0) + 1
				meiste = math.max(meiste, zahl[wahl])
			end
		end
		local vorn = {}
		for wahl, n in zahl do
			if n == meiste then
				table.insert(vorn, wahl)
			end
		end
		table.sort(vorn)
		if #vorn == 1 then
			return vorn[1], vorn
		end
		return nil, vorn
	end
	return api
end

return M
