-- Was oben auf dem Bildschirm steht. Immer nur ein Satz. Reine Rechnung aus dem Stand der Karte.
local M = {}

-- z: Phase, Rest, Richtig, Soll, Falsch, Gong, Verdorben, Gefangen (Zahl). Jetzt: Serverzeit
-- ich: Straft (steht in der Kreidewelt), Bruecke (gibt es dort eine), Gejagt, Fehler (gerade falsch gemalt), Oben
-- Liefert Kopfzeile, Satz, Alarm. Kunst macht Kunststunde/Ablauf.luau selbst
function M.satz(z, ich)
	if z.Phase == "Ankunft" then
		return "", "Roan kommt gleich.", false
	elseif z.Phase == "Pause" then
		return "PAUSE",
			ich.Oben and "Warte oben. Gleich beginnt Mathe." or "Sammle Kreide. Dann die Treppe hoch.",
			false
	elseif z.Phase == "Mathe" then
		if ich.Straft then
			return "ERWISCHT",
				ich.Bruecke and "Lauf über die Brücke nach draußen!" or "Du bist in der Tafel. Mal dir eine Brücke.",
				true
		elseif ich.Fehler then
			return "MATHE", "Das Bild war richtig. Er hat es gesehen!", true
		elseif ich.Gejagt then
			return "ER JAGT DICH", "Lauf weg! Ein Strichmännchen lenkt ihn ab.", true
		elseif z.Gong then
			return "MATHE", "Richtig! Der Flur beginnt von vorn.", false
		elseif z.Verdorben then
			return "MATHE", "Roan hat ein Bild verdorben.", true
		elseif z.Gefangen > 0 then
			return "MATHE", "Ein Freund steckt in der Tafel. Wisch ihn frei.", false
		end
		return "MATHE",
			z.Falsch > 1 and "Auf zwei Bildern fehlt etwas. Malt sie richtig darüber."
				or "Auf einem Bild fehlt etwas. Mal es richtig darüber.",
			false
	elseif z.Phase == "Ende" then
		return "MUSIK UND SPORT KOMMEN NOCH", "Die Glocke! Ihr dürft gehen.", false
	end
	return "", "", false
end
return M
