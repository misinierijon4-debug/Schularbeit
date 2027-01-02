-- Einzige Stelle, an der Dinge in der Schule Lärm melden. Roans Steuerung trägt sich später mit `hoere` ein.
-- Bis dahin hört nur der Platzhalter zu, der sich den letzten Lärm merkt.
local M = { letzter = nil }
local hoerer = nil
-- ort: Vector3, staerke: 0 bis 1 (siehe Regeln.Zahlen.Laerm)
function M.laerm(ort, staerke)
	M.letzter = { ort = ort, staerke = staerke, zeit = workspace:GetServerTimeNow() }
	if hoerer then
		hoerer(ort, staerke)
	end
end
function M.hoere(f)
	hoerer = f
end
return M
