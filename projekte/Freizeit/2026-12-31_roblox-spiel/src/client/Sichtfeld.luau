-- Nur diese Datei ändert im Spiel das Sichtfeld. Jeder darf sich ein paar Grad mehr oder weniger wünschen,
-- alle Wünsche zählen zusammen. Ohne Wunsch kommt genau der alte Wert zurück.
local M = {}
function M.neu()
	local api = {}
	local wuensche, basis = {}, nil
	function api.wunsch(wer, grad)
		wuensche[wer] = grad ~= 0 and grad or nil
	end
	function api.schritt(dt, kamera)
		if not basis and not next(wuensche) then
			return
		end
		basis = basis or kamera.FieldOfView
		local ziel = basis
		for _, grad in wuensche do
			ziel += grad
		end
		kamera.FieldOfView += (ziel - kamera.FieldOfView) * (1 - math.exp(-6 * dt))
		if not next(wuensche) and math.abs(kamera.FieldOfView - basis) < 0.1 then
			kamera.FieldOfView = basis
			basis = nil
		end
	end
	return api
end
return M
