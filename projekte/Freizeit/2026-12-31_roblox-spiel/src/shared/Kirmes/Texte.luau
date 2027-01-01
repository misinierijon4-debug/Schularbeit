-- Alle sichtbaren Texte der Kirmes-Nacht: links Deutsch, rechts Französisch. Im Code steht immer der deutsche Text,
-- gezeigt wird Texte.sag(text). Zahlen werden durch # ersetzt.
local Sprache = require(script.Parent.Parent.Sprache)
local M = {}

M.FR = {
	-- Überschriften über dem Satz
	["AUFGABE"] = "MISSION",
	["HASAN"] = "HASAN",
	["BUDENGASSE"] = "ALLÉE DES STANDS",
	["ZIRKUSZELT"] = "CHAPITEAU",
	["NUR DU SIEHST DAS"] = "TOI SEUL VOIS ÇA",
	-- Aufgaben
	["Geht nach rechts in die Budengasse."] = "Allez à droite, dans l’allée des stands.",
	["Hol dir Bälle aus dem Korb."] = "Prends des balles dans le panier.",
	["Triff Masken, die blinzeln.  #/#"] = "Touche les masques qui clignent.  #/#",
	["Geschafft! Sucht noch Spuren."] = "Réussi ! Cherchez encore des traces.",
	["Alles gefunden. Gleich geht es ins Zelt."] = "Tout est trouvé. On va bientôt au chapiteau.",
	["Geht ins Zirkuszelt."] = "Allez au chapiteau.",
	["Wer war bei jeder Spur?"] = "Qui était près de chaque trace ?",
	["Gleichstand! Wählt noch einmal."] = "Égalité ! Votez encore.",
	["Stör die anderen. Lass dich nicht erwischen."] = "Gêne les autres. Ne te fais pas prendre.",
	-- Hinweise
	["Hasan ist hinter dir. Schau ihn an!"] = "Hasan est derrière toi. Regarde-le !",
	["Schau ihn weiter an!"] = "Continue de le regarder !",
	["Hasan hat eine Maske wieder aufgestellt."] = "Hasan a relevé un masque.",
	["Falsche Maske! Eine steht wieder auf."] = "Mauvais masque ! Un autre se relève.",
	["Die Pappfiguren klatschen. Sucht die Spur!"] = "Les figurines applaudissent. Cherchez la trace !",
	["Schau dir die Spur genau an."] = "Regarde bien la trace.",
	["Diese waren bei der Spur:"] = "Ils étaient près de la trace :",
	["Die Spur ist verweht."] = "La trace s’est effacée.",
	["Ein Freund sucht schon. Warte kurz."] = "Un ami arrive. Attends un peu.",
	-- Knöpfe
	["Werfen"] = "Lancer",
	["Maske annehmen"] = "Prendre le masque",
	["Festhalten"] = "S’accrocher",
	["Licht aus"] = "Éteindre",
	["Pappfigur versetzen"] = "Déplacer la figurine",
	["Noch einmal"] = "Encore une fois",
	-- Anklage
	["Niemand"] = "Personne",
	["# von # haben gewählt"] = "# sur # ont voté",
	["Die Maske fällt! Ihr habt ihn."] = "Le masque tombe ! Vous l’avez trouvé.",
	["Richtig, es war niemand von euch!"] = "Exact, ce n’était personne d’entre vous !",
	["Nur geraten. Ohne Spuren glaubt euch keiner."] = "Un coup de chance. Sans traces, pas de preuve.",
	["Falsch. Ein Fahrchip ist weg."] = "Faux. Un jeton de perdu.",
	["Falsch. Hasan lacht."] = "Faux. Hasan rigole.",
	-- Ende
	["Fahrchips: # von #"] = "Jetons : # sur #",
	["Hasan war diesmal niemand von euch."] = "Cette fois, Hasan n’était personne d’entre vous.",
	["Das war Hasan:"] = "C’était Hasan :",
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
