-- Alle Nächte an einer Stelle. Lobby, Reise, Start, Freischalten und Kartenbau lesen nur von hier.
-- Eine Nacht öffnen oder schließen: „offen“ ändern, danach ./pruefen.sh laufen lassen (es baut das Gitter neu).
-- Die Reihenfolge ist die Nummer des Aufzugs im Hof. Nummer 5 ist die kleine Testtür.
-- karte = Modell in ServerStorage.Karten (die Fabrik liegt von Anfang an in Workspace)
-- start = gleichnamiges Modul in src/server/Nacht und src/client/Nacht
local M = {
	STANDARD = "Fabrik", -- gilt immer, wenn etwas nicht stimmt
	MITNEHMEN = true, -- darf jemand mit freier Nacht seine Freunde als Gäste mitnehmen?
	LISTE = {
		{
			schluessel = "Fabrik",
			name = "DIE FABRIK",
			offen = true,
			karte = "Fabrik",
			start = "Fabrik",
			fundstueck = "Eintrittskarte",
			otto = "Am ersten Stück klebte eine alte Eintrittskarte. Die Kirmes hat noch nicht geschlossen.",
		},
		{
			schluessel = "Kirmes",
			name = "HASANS KIRMES",
			offen = false,
			karte = "Kirmes",
			start = "Kirmes",
			fundstueck = "Strafzettel",
			otto = "Ein Strafzettel von Herr Roan: Klasse 1a muss nachsitzen. Man lacht niemanden aus.",
		},
		{
			schluessel = "Nachsitzen",
			name = "ROANS NACHSITZEN",
			offen = false,
			karte = "Nachsitzen",
			start = "Nachsitzen",
			fundstueck = "Kinderzeichnung",
			otto = "Auf der Rückseite der Kinderzeichnung steht: Meine Rita. Ein Mädchen vergaß dort seine Puppe.",
		},
		{
			schluessel = "Puppenhaus",
			name = "RITAS PUPPENHAUS",
			offen = false,
			karte = "Puppenhaus",
			start = "Puppenhaus",
			fundstueck = "Einladung",
			otto = "Eine Einladung an Klasse 1a zur Eröffnung von Werk 13. Es waren immer dieselben Kinder.",
		},
		{
			schluessel = "Kunststunde",
			name = "TEST: KUNSTSTUNDE",
			offen = true,
			karte = "Kunststunde",
			start = "Kunststunde",
			tuer = true, -- eine Tür im Hof statt eines Aufzugs
		},
	},
}

-- Der Eintrag zu einem Schlüssel oder nil. wert darf alles sein, auch etwas Gefälschtes
function M.finde(wert)
	for nr, nacht in M.LISTE do
		if nacht.schluessel == wert then
			return nacht, nr
		end
	end
	return nil
end

-- Nur bekannte und offene Nächte, sonst die Fabrik
function M.pruefe(wert)
	local nacht = type(wert) == "string" and M.finde(wert) or nil
	return nacht and nacht.offen == true and nacht or assert(M.finde(M.STANDARD))
end

function M.offen(nr)
	local nacht = M.LISTE[nr]
	return nacht ~= nil and nacht.offen == true
end

function M.tuer(nr)
	local nacht = M.LISTE[nr] :: any
	return nacht ~= nil and nacht.tuer == true
end

-- Die vier Hauptnächte (ohne Testtür)
function M.hauptnaechte()
	local liste = {}
	for nr, nacht in M.LISTE do
		if not (nacht :: any).tuer then
			table.insert(liste, { nr = nr, nacht = nacht })
		end
	end
	return liste
end

-- Welche Nacht davor noch fehlt (Nummer) oder nil, wenn diese Nacht für den Spieler frei ist.
-- Nacht 1 und Testtüren sind immer frei.
function M.fehlt(nr, geschafft)
	if nr <= 1 or M.tuer(nr) then
		return nil
	end
	local satz = geschafft or {}
	for k = 1, nr - 1 do
		local n = M.LISTE[k]
		if n and not (n :: any).tuer and not satz[n.schluessel] then
			return k
		end
	end
	return nil
end

function M.frei(nr, geschafft)
	return M.fehlt(nr, geschafft) == nil
end

-- Die nächste Hauptnacht nach einem Sieg (oder nil nach der letzten Hauptnacht / Testtür)
function M.naechste(schluessel)
	local nacht, nr = M.finde(schluessel)
	if not nacht or (nacht :: any).tuer then
		return nil
	end
	local weiter = M.LISTE[(nr :: number) + 1]
	if weiter and not (weiter :: any).tuer then
		return weiter, (nr :: number) + 1
	end
	return nil
end

-- Welche Spieler in Aufzug nr mitfahren dürfen.
-- hatFrei(p) sagt, ob die Nacht für diesen Spieler selbst frei ist.
-- Ergebnis: Liste erlaubter Spieler, ob mindestens einer selbst frei hat (für Gäste-Anzeige), Liste abgewiesener Spieler
function M.erlaubt(nr, anwesende, hatFrei, mitnehmen)
	local mit = if mitnehmen == nil then M.MITNEHMEN else mitnehmen
	if nr <= 1 or M.tuer(nr) then
		return table.clone(anwesende), #anwesende > 0, {}
	end
	local eigene, gaeste = {}, {}
	for _, p in anwesende do
		if hatFrei(p) then
			table.insert(eigene, p)
		else
			table.insert(gaeste, p)
		end
	end
	if #eigene > 0 then
		if mit then
			return table.clone(anwesende), true, {}
		end
		return eigene, true, gaeste
	end
	return {}, false, gaeste
end

-- Welche Spur aus Alans Fußspuren leuchtet: 1 = Start->1, 2 = 1->2, 3 = 2->3, 4 = 3->4, 5 = 4->5. Stelle
function M.spur(geschafft)
	local satz = geschafft or {}
	for k = 1, 4 do
		local n = M.LISTE[k]
		if n and not satz[n.schluessel] then
			return k
		end
	end
	return 5
end

-- Kommagetrennte Liste aus Attribut wieder in eine Tabelle { [schluessel] = true } verwandeln
function M.satz(text)
	local ergebnis = {}
	if type(text) == "string" and text ~= "" then
		for wort in string.gmatch(text, "[^,]+") do
			ergebnis[wort] = true
		end
	end
	return ergebnis
end

return M
