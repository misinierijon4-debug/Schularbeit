-- Alle sichtbaren Texte der Kirmes-Nacht: links Deutsch, rechts Französisch. Im Code steht immer der deutsche Text,
-- gezeigt wird Texte.sag(text). Zahlen werden durch # ersetzt.
local Sprache = require(script.Parent.Parent.Sprache)
local M = {}

M.FR = {
	["Halte Abstand und warne dein Team."] = "Reste à distance et préviens ton équipe.",
	["Leuchte auf die Laterne."] = "Éclaire la lanterne.",
	["Folge deinem Licht um die Wand."] = "Suis ta lumière autour du mur.",
	["Zeig deinem Team den Rückweg."] = "Montre le chemin du retour.",
	["Halte Hasan im Licht!  #/#"] = "Garde Hasan dans la lumière !  #/#",
	["Schieb weiter, solange Hasan geblendet ist."] = "Pousse pendant que Hasan est ébloui.",
	["Lade die Lampe an der Maske auf."] = "Recharge ta lampe sur le masque.",
	["Geh neben den Wagen und schau zurück."] = "Mets-toi à côté du wagon et regarde derrière.",
	["Zeig auf die Maske für die Lampe."] = "Montre le masque de recharge.",
	["Merk dir die Bilder der Reihe nach."] = "Retiens les images dans l’ordre.",
	["Geh nah an die Maske und leuchte darauf."] = "Approche-toi du masque et éclaire-le.",
	["Stell die Bilder aus dem Kopf ein.  #/#"] = "Retrouve les images de mémoire.  #/#",
	["Zurück zum Griff. Hilf beim Erinnern."] = "Reviens au wagon et rappelle les images.",
	["GEISTERBAHN  #/#"] = "TRAIN FANTÔME  #/#",
	["Lichtsignal! Prüft die Weiche."] = "Signal lumineux ! Vérifiez l’aiguillage.",
	["Die Weiche ist verstellt!"] = "L’aiguillage a bougé !",
	["Weiche verstellen"] = "Dévier le wagon",
	["Wem schauen sie nach?"] = "Qui suivent-elles du regard ?",
	["Geh zum Wagen."] = "Va au wagon.",
	["Leuchte auf die markierte Maske."] = "Éclaire le masque indiqué.",
	["Behalte den Hebel im Blick."] = "Surveille le levier.",
	["Weiche steht. Achte auf Hasan."] = "Voie libre. Attention à Hasan.",
	["Geh zum Weichenhebel."] = "Va au levier d’aiguillage.",
	["Warte auf das Bild vom Wagen."] = "Attends l’image du wagon.",
	["Bleib auf dem passenden Bild stehen."] = "Reste sur la bonne image.",
	["Bleib am Griff und sende das Bild."] = "Reste à la poignée pour envoyer l’image.",
	["Zeig deinem Team das Bild."] = "Montre l’image à ton équipe.",
	["Noch fehlt Licht an der Wand."] = "Il faut éclairer le mur.",
	["Falsches Bild! Schieb noch mal an."] = "Mauvaise image ! Pousse à nouveau.",
	["Lauf vom Punkt aus gegen den Wagen."] = "Depuis le point, pousse le wagon.",
	-- Überschriften über dem Satz
	["AUFGABE"] = "MISSION",
	["BUDENGASSE"] = "ALLÉE DES STANDS",
	["ZIRKUSZELT"] = "CHAPITEAU",
	["NUR DU SIEHST DAS"] = "TOI SEUL VOIS ÇA",
	-- Aufgaben
	["Links zur Geisterbahn, rechts zu den Buden."] = "Train fantôme à gauche, stands à droite.",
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
	["Hasan hat Masken wieder aufgestellt."] = "Hasan a relevé des masques.",
	["Falsche Maske! Eine steht wieder auf."] = "Mauvais masque ! Un autre se relève.",
	["Die Pappfiguren klatschen. Sucht die Spur!"] = "Les figurines applaudissent. Cherchez la trace !",
	["Schau dir die Spur genau an."] = "Regarde bien la trace.",
	["Diese waren bei der Spur:"] = "Ils étaient près de la trace :",
	["Die Spur ist verweht."] = "La trace s’est effacée.",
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
