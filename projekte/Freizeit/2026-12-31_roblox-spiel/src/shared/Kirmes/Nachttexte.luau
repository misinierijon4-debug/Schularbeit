-- Alle sichtbaren Texte der Nacht auf Hasans Kirmes: links Deutsch, rechts Französisch.
-- Gezeigt wird Nachttexte.sag(text). Zahlen werden durch # ersetzt. Die Durchsagen stehen in Ansagen.luau.
local Sprache = require(script.Parent.Parent.Sprache)
local M = {}

-- Ziele: ein kurzer Satz, sobald sich das Ziel ändert
M.SATZ = {
	Sammeln = "Sammelt Bälle für die Wurfbude.",
	SammelnAllein = "Sammle Bälle für die Wurfbude.",
	Voll = "Ab damit zur Wurfbude!",
	Masken = "Triff die Masken!",
	Chip = "Hol den Chip!",
	Automat = "Chip ins Riesenrad!",
	Tor = "Raus hier!",
	Karte = "Gib die Karte weiter!",
	KarteAllein = "Steck die Karte einer Pappfigur zu!",
	Freund = "Freund gefangen: am Zirkuszelt!",
	Gefangen = "Klappern lockt Hasan weg!",
	Draussen = "Geschafft! Warte auf deinen Freund.",
	Gewonnen = "Ihr seid entkommen!",
	GewonnenAllein = "Du bist entkommen!",
	Einer = "Nicht alle sind entkommen.",
	Verloren = "Hasan hat ein neues Publikum.",
}
-- Der eine Aktionsknopf
M.WORT = {
	Ball = "Nehmen",
	Korb = "In den Korb",
	Verstecken = "Verstecken",
	Raus = "Raus",
	Luft = "Luft anhalten",
	Retten = "Befreien",
	Karte = "Weitergeben",
	Chip = "Nehmen",
	Tor = "Chip einwerfen",
	Klappern = "Klappern",
}

M.FR = {
	["Sammelt Bälle für die Wurfbude."] = "Trouvez des balles pour le stand.",
	["Sammle Bälle für die Wurfbude."] = "Trouve des balles pour le stand.",
	["Ab damit zur Wurfbude!"] = "Vite, au stand !",
	["Triff die Masken!"] = "Vise les masques !",
	["Hol den Chip!"] = "Prends le jeton !",
	["Chip ins Riesenrad!"] = "Le jeton, à la grande roue !",
	["Raus hier!"] = "Sortez d’ici !",
	["Gib die Karte weiter!"] = "Donne le billet à un ami !",
	["Steck die Karte einer Pappfigur zu!"] = "Donne le billet à une figurine !",
	["Freund gefangen: am Zirkuszelt!"] = "Ami capturé : au chapiteau !",
	["Klappern lockt Hasan weg!"] = "Fais du bruit pour attirer Hasan !",
	["Geschafft! Warte auf deinen Freund."] = "Bravo ! Attends ton ami.",
	["Ihr seid entkommen!"] = "Vous avez réussi à fuir !",
	["Du bist entkommen!"] = "Tu as réussi à fuir !",
	["Nicht alle sind entkommen."] = "Tout le monde n’a pas pu fuir.",
	["Hasan hat ein neues Publikum."] = "Hasan a un nouveau public.",

	["Nehmen"] = "Prendre",
	["In den Korb"] = "Au panier",
	["Verstecken"] = "Se cacher",
	["Raus"] = "Sortir",
	["Luft anhalten"] = "Retenir son souffle",
	["Befreien"] = "Libérer",
	["Weitergeben"] = "Donner",
	["Chip einwerfen"] = "Insérer le jeton",
	["Klappern"] = "Faire du bruit",
	["gedrückt halten"] = "maintenir appuyé",
	["Frei in # s"] = "Libre dans # s",
	["Noch einmal"] = "Encore une fois",
	["Shift"] = "Maj",
}

local function stueck(text)
	local zahlen = {}
	local schluessel = string.gsub(text, "%d+", function(z)
		table.insert(zahlen, z)
		return "#"
	end)
	local fr = M.FR[text] or M.FR[schluessel]
	if not fr then
		return nil
	end
	local i = 0
	return (string.gsub(fr, "#", function()
		i += 1
		return zahlen[i]
	end))
end

function M.fehlt(text)
	return stueck(text) == nil
end

function M.sag(text)
	if text == "" or Sprache.aktuell ~= "fr" then
		return text
	end
	return stueck(text) or text
end

return M
