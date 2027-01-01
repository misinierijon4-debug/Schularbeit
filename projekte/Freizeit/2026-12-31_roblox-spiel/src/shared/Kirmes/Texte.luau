-- Alle sichtbaren Texte der Kirmes-Nacht: links Deutsch, rechts Französisch. Im Code steht immer der deutsche Text,
-- gezeigt wird Texte.sag(text). Zahlen werden durch # ersetzt.
local Sprache = require(script.Parent.Parent.Sprache)
local M = {}

M.FR = {
	-- Überschriften über dem Satz
	["AUFGABE"] = "MISSION",
	["BUDENGASSE"] = "ALLÉE DES STANDS",
	["ZIRKUSZELT"] = "CHAPITEAU",
	["NUR DU SIEHST DAS"] = "TOI SEUL VOIS ÇA",
	-- Aufgaben
	["Geht nach rechts in die Budengasse."] = "Allez à droite, dans l’allée des stands.",
	["Hol dir Bälle aus dem Korb."] = "Prends des balles dans le panier.",
	["Triff Masken, die blinzeln.  #/#"] = "Touche les masques qui clignent.  #/#",
	["GLÜCKSRAD"] = "ROUE DE LA CHANCE",
	["Lest die Bildtafeln, dann dreht das Rad."] = "Lisez les panneaux, puis tournez la roue.",
	["Merk dir die Bilder und ihre Nummern."] = "Retiens les images et leurs numéros.",
	["Halte Bild # von # oben an."] = "Arrête l’image # sur # en haut.",
	["ZUCKERMASCHINE"] = "BARBE À PAPA",
	["Sucht Zuckersäcke.  #/#"] = "Cherchez les sacs de sucre.  #/#",
	["Bring den Sack zur Zuckermaschine."] = "Apporte le sac à la machine à sucre.",
	["Folge dem Licht mit dem Daumen.  # %"] = "Suis la lumière avec le pouce.  # %",
	["Rührt den Zucker in der Maschine."] = "Remuez le sucre dans la machine.",
	["Einer rührt. Passt auf Hasan auf!"] = "Quelqu’un remue. Surveillez Hasan !",
	-- Zu mehreren: Jede Aufgabe hat zwei Rollen
	["Einer ruft das Bild, einer dreht."] = "L’un crie l’image, l’autre tourne.",
	["Such die Bildtafel und ruf das Bild."] = "Trouve le panneau et crie l’image.",
	["Ruf dem anderen dieses Bild zu!"] = "Crie cette image à l’autre !",
	["Warte, bis dir jemand ein Bild zuruft."] = "Attends qu’on te crie une image.",
	["Halte dieses Bild oben an."] = "Arrête cette image en haut.",
	["Leuchte über die Masken. Eine blinzelt."] = "Éclaire les masques. L’un cligne.",
	["Wirf auf die Maske, die blinzelt.  #/#"] = "Vise le masque qui cligne.  #/#",
	["Such Säcke. Du siehst sie nur beim Rühren.  #/#"] = "Cherche les sacs, visibles si l’autre remue.  #/#",
	["Jetzt tauscht ihr die Rollen."] = "Vous échangez les rôles.",
	-- Geheimer Bildauftrag
	["Stell dich heimlich allein an das Licht."] = "Va seul, en secret, près de la lumière.",
	["Geheimauftrag geschafft!"] = "Mission secrète réussie !",
	-- Festgehalten
	["HASAN HÄLT DICH FEST"] = "HASAN TE TIENT",
	["Ruf um Hilfe!"] = "Appelle à l’aide !",
	["Hilfe rufen"] = "Appeler",
	["HILFE"] = "À L’AIDE",
	["Hasan hält jemanden fest. Lauf hin und leuchte!"] = "Hasan tient quelqu’un. Cours l’éclairer !",
	["Befreit!"] = "Libéré !",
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
	["Hasan hat das Rad verstellt."] = "Hasan a déréglé la roue.",
	["Hasan hat den Zucker verdorben."] = "Hasan a gâché le sucre.",
	["Die Glücksmünze hat euch beschützt!"] = "La pièce porte-bonheur vous a protégés !",
	["Geschafft! Weiter zur nächsten Bude."] = "Réussi ! Au stand suivant.",
	["Richtiges Bild!"] = "Bonne image !",
	["Falsches Bild. Dreh noch einmal."] = "Mauvaise image. Tourne encore.",
	-- Entdeckungen
	["Der Automat schenkt euch eine Glücksmünze!"] = "L’automate vous offre une pièce porte-bonheur !",
	["Goldene Ente! Das zählt doppelt."] = "Canard doré ! Ça compte double.",
	["„Heute hat keiner gelacht. Morgen ziehe ich eine andere Maske an.“"] = "« Personne n’a ri aujourd’hui. Demain, je mettrai un autre masque. »",
	["„Wer mich anschaut, vor dem muss ich mich verbeugen. So ist die Regel.“"] = "« Si on me regarde, je dois m’incliner. C’est la règle. »",
	["„Die Pappfiguren klatschen immer. Echte Gäste wären mir lieber.“"] = "« Les figurines applaudissent toujours. Je préférerais de vrais invités. »",
	["Falsche Maske! Eine steht wieder auf."] = "Mauvais masque ! Un autre se relève.",
	["Die Pappfiguren klatschen. Sucht die Spur!"] = "Les figurines applaudissent. Cherchez la trace !",
	["Schau dir die Spur genau an."] = "Regarde bien la trace.",
	["Diese waren bei der Spur:"] = "Ils étaient près de la trace :",
	["Die Spur ist verweht."] = "La trace s’est effacée.",
	-- Knöpfe
	["Drehen"] = "Tourner",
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
