-- Was oben auf dem Bildschirm steht. Immer nur ein Satz. Reine Rechnung aus dem Stand der Karte.
local M = {}

-- z: Phase, Rest, Richtig, Soll, Falsch, Gong, Verdorben, Gefangen (Zahl). Jetzt: Serverzeit
-- ich: Straft (steht in der Kreidewelt), Bruecke (gibt es dort eine), Gejagt, Fehler (gerade falsch gemalt), Oben
-- In Mathe dazu z: Aufgabe, Markiert, Tuer (gemalt), Drin (jemand ist in der Tafel) und ich: Rolle, Innen
-- Liefert Kopfzeile, Satz, Alarm. Kunst macht Kunststunde/Ablauf.luau selbst
local AUFGABE = {}
function AUFGABE.Bild(z, ich)
	if ich.Rolle == "Auge" then
		return z.Markiert and "Dein Freund malt es neu. Pass auf ihn auf."
			or "Nur du siehst die Bilder. Zeig deinem Freund das falsche."
	elseif ich.Rolle == "Hand" then
		return z.Markiert and "Mal das Bild neu, das leuchtet." or "Nur dein Freund sieht die Bilder. Bleib bei ihm."
	end
	return z.Falsch > 1 and "Auf zwei Bildern fehlt etwas. Malt sie neu." or "Auf einem Bild fehlt etwas. Mal es neu."
end
function AUFGABE.Wagen(_, ich)
	return ich.Rolle == "Auge" and "Nur du siehst die roten Fallen. Wisch sie vor dem Wagen weg."
		or ich.Rolle == "Hand" and "Schieb den Wagen von Haken zu Haken ans Ziel."
		or "Wisch die roten Fallen weg. Dann schieb den Wagen ans Ziel."
end
function AUFGABE.Gang(z, ich)
	if ich.Innen then
		return z.Bruecke and "Lauf über die Brücke nach draußen!"
			or ich.Rolle == "Beide" and "Mal dir eine Brücke."
			or "Klopf an die Wand. Dein Freund hört es draußen."
	elseif z.Drin then
		return z.Bruecke and "Dein Freund kommt gleich heraus." or "Hör hin: Wo klopft es? Mal dort eine Brücke."
	elseif z.Tuer then
		return ich.Rolle == "Hand" and "Dein Freund geht in die Tafel. Pass auf dich auf."
			or "Geh durch die gemalte Tür."
	end
	return ich.Rolle == "Auge" and "Dein Freund malt dir eine Tür. Bleib bei ihm." or "Mal eine Tür auf eine Tafel."
end
function AUFGABE.Augen(_, ich)
	return ich.Rolle == "Auge" and "Stell dich vor ein Auge und sieh es an. Dann geht es auf."
		or ich.Rolle == "Hand" and "Tipp auf ein offenes Auge und wirf den Schwamm."
		or "Warte, bis ein Auge aufgeht. Tipp darauf und wirf."
end
-- Was auf dem Knopf einer Rolltafel steht. nil: Hier kann man gerade nichts tun
function M.knopf(z, ich)
	if z.Aufgabe == "Bild" and ich.Rolle == "Auge" and not ich.Gejagt then
		return "Zeigen"
	elseif z.Aufgabe == "Gang" and z.Tuer == ich.Nr and ich.Rolle ~= "Hand" then
		return "Hineingehen"
	end
	return "Malen"
end
-- Darf man an dieser Tafel malen? Sonst geht die Kamera gar nicht erst heran
function M.malt(z, ich)
	return M.knopf(z, ich) == "Malen"
		and (ich.Gejagt or not (z.Aufgabe == "Gang" and ich.Rolle == "Auge" and not z.Drin))
end

function M.satz(z, ich)
	if z.Phase == "Ankunft" then
		return "", "Roan kommt gleich.", false
	elseif z.Phase == "Pause" then
		return "PAUSE",
			ich.Oben and "Warte oben. Gleich beginnt Mathe."
				or (z.Rest or 60) < 22 and "Jetzt die Treppe hoch!"
				or "Sammle Kreide. Oder holt euch die Kiste vom Spind.",
			false
	elseif z.Phase == "Mathe" then
		if ich.Straft then
			return "ERWISCHT",
				ich.Bruecke and "Lauf über die Brücke nach draußen!" or "Du bist in der Tafel. Mal dir eine Brücke.",
				true
		elseif ich.Fehler then
			return "MATHE", "Das Bild war richtig. Er hat es gesehen!", true
		elseif ich.Gejagt then
			return "ER JAGT DICH", "Lauf weg! Ein Strichmännchen lenkt ab.", true
		elseif z.Gong then
			return "MATHE", "Geschafft! Der Flur beginnt von vorn.", false
		elseif z.Verdorben then
			return "MATHE", "Das hat eine Aufgabe gekostet.", true
		elseif z.Gefangen > 0 then
			return "MATHE", "Ein Freund steckt in der Tafel. Wisch ihn frei.", false
		end
		local satz = AUFGABE[z.Aufgabe or "Bild"]
		return "MATHE", satz(z, ich), false
	elseif z.Phase == "Ende" then
		return "MUSIK UND SPORT KOMMEN NOCH", "Die Glocke! Ihr dürft gehen.", false
	end
	return "", "", false
end
return M
