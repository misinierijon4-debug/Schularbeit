-- Eine gemeinsame Sperre pro Person, auch bei Rundenwechsel.
local M = {}
function M.neu(abstand)
	return { ruhig = false, fruehestens = -math.huge, abstand = math.max(60, abstand) }
end
function M.beginnen(status, zeit)
	if status.ruhig or zeit < status.fruehestens then
		return false
	end
	status.fruehestens = zeit + status.abstand
	return true
end
function M.naehe(distanz)
	return math.clamp(1 - (distanz - 5) / 36, 0, 1)
end
function M.puls(naehe)
	return 1.03 - 0.57 * naehe
end
function M.staerke(ruhig)
	return ruhig and 0.24 or 1
end
return M
