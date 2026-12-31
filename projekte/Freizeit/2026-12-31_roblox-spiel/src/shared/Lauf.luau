-- Rechnung rund ums Rennen: Kraft, Knopf und das Wippen der Kamera.
-- Nur Mathematik, damit es ohne Studio testbar ist. Die Zahlen stehen in Level/Fabrik.luau.
local M = {}
-- Kraft nach dt Sekunden. Auf der Flucht hilft Adrenalin: Sie hält doppelt so lange
function M.kraft(cfg, kraft, dt, rennt, flucht)
	if rennt then
		return math.max(0, kraft - (flucht and dt / 2 or dt))
	end
	return math.min(cfg.Ausdauer, kraft + dt * cfg.Erholung)
end
-- Wer rennen will und außer Atem ist, geht nur kurz und rennt von selbst weiter
function M.tempo(cfg, tempo, wunsch, kraft)
	if tempo == "Rennen" and kraft <= 0 then
		return "Schritt"
	elseif tempo == "Schritt" and wunsch and kraft >= cfg.Ausdauer * cfg.Weiterrennen then
		return "Rennen"
	end
	return tempo
end
-- Was schickt der Knopf? Ausschalten geht erst nach einem Moment. Wer in Panik mehrmals
-- drückt, bleibt so nicht stehen, sondern rennt weiter.
function M.druck(cfg, tempo, seitAn)
	return tempo == "Rennen" and seitAn > cfg.Doppeltipp and "Schritt" or "Rennen"
end
-- Kamera beim Rennen: x zur Seite und y nach oben in Studs, kippen in Grad.
-- Ein Durchlauf der Phase (2 Pi) sind zwei Schritte. Sinus, damit nichts springt.
function M.wippen(w, phase, staerke)
	return w.Seite * math.sin(phase) * staerke,
		-w.Hoch * math.cos(2 * phase) * staerke,
		-w.Kippen * math.sin(phase) * staerke
end
-- Wie weit die Phase weiterläuft, wenn man eine Strecke zurücklegt
function M.phase(w, strecke)
	return math.pi * strecke / w.Schrittlaenge
end
return M
