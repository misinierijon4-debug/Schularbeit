-- Nimmt Zeichnungen an. Alles, was vom Handy kommt, wird hier geprüft: Tempo, Abstand, Zahl der Punkte, Kreide.
-- Wichtig: Was jemand wirklich gemalt hat, verlässt diese Datei nie. Weiter geht nur der Name der erkannten Form.
local Shared = game:GetService("ReplicatedStorage").Shared.Kunststunde
local Zahlen = require(Shared.Zahlen)
local Stift = require(Shared.Stift)
local Erkennen = require(Shared.Erkennen)
local M = {}

-- d.ort: Mitte der Tafel oder Funktion(p), d.darf(p): steht im Zimmer und kann malen, d.wunsch(p): Form, die gerade
-- gebraucht wird, d.schon(art, p): gibt es gerade (oder ein anderer Grund als Wort), d.gemalt(p, art): wird echt
function M.neu(d)
	local api = {}
	local zuletzt, daneben, hilfe = {}, {}, {}

	local function pruefe(p, paket)
		local jetzt = os.clock()
		if jetzt - (zuletzt[p] or -math.huge) < Zahlen.Malen.Pause then
			return { grund = "Tempo" }
		end
		zuletzt[p] = jetzt
		local wurzel = p.Character and p.Character.PrimaryPart
		local ort = type(d.ort) == "function" and d.ort(p) or d.ort
		if
			not wurzel
			or not d.darf(p)
			or typeof(ort) ~= "Vector3"
			or (wurzel.Position - ort).Magnitude > Zahlen.Malen.Abstand
		then
			return { grund = "Fern" }
		end
		local striche, warum = Stift.pruefe(paket)
		if not striche then
			-- Nur ein Tupfer ist kein Fehlversuch, alles andere kommt nicht von unserem Spiel
			return { grund = warum == "Klein" and "Klein" or "Kaputt" }
		end
		local wunsch = d.wunsch(p)
		local art = Erkennen.erkenne(striche, hilfe[p])
		if not art then
			daneben[p] = (daneben[p] or 0) + 1
			if daneben[p] >= Zahlen.Malen.HilfeNach then
				hilfe[p] = wunsch or hilfe[p] or "Sonne"
			end
			return { grund = "Unklar", hilfe = hilfe[p] }
		end
		local schon = d.schon(art, p)
		if schon then
			return { grund = type(schon) == "string" and schon or "Schon", art = art }
		end
		local kreide, kosten = p:GetAttribute("Kreide") or 0, Zahlen.Kosten[art]
		if art == wunsch then
			kreide = math.max(kreide, kosten) -- An der Tafel liegt immer ein Rest für das, was gerade nötig ist
		end
		if kreide < kosten then
			return { grund = "Kreide", art = art }
		end
		p:SetAttribute("Kreide", kreide - kosten)
		daneben[p], hilfe[p] = nil, nil
		d.gemalt(p, art)
		return { ok = true, art = art }
	end
	api.male = pruefe

	-- Auf ein Bild in der Leiste getippt: Diese Form erscheint blass, und der Server weiß davon
	function api.hilf(p, art)
		if type(art) == "string" and Zahlen.Kosten[art] then
			hilfe[p] = art
		end
	end
	function api.weg(p)
		zuletzt[p], daneben[p], hilfe[p] = nil, nil, nil
	end
	return api
end

return M
