-- Alle sichtbaren Texte der Kirmes-Nacht: links Deutsch, rechts Französisch. Im Code steht immer der deutsche Text,
-- gezeigt wird Texte.sag(text). Zahlen werden durch # ersetzt.
local Sprache = require(script.Parent.Parent.Sprache)
local M = {}

M.FR = {
	["Geht nach rechts in die Budengasse."] = "Allez à droite, dans l’allée des stands.",
	["AKT # VON #"] = "ACTE # SUR #",
	["Folgt dem Licht zur Geisterbahn."] = "Suivez la lumière jusqu’au train fantôme.",
	["Folgt dem Licht zum Spiegelkabinett."] = "Suivez la lumière jusqu’au palais des glaces.",
	["Die Maske fällt! Das gibt einen Fahrchip."] = "Le masque tombe ! Vous gagnez un jeton.",
	["Deine Reihe #. Schau Hasan an!"] = "Rangée #. Regarde Hasan !",
	["Hilf deinem Team."] = "Aide ton équipe.",
	["Ein Spiegel ist verdreht!"] = "Un miroir a pivoté !",
	["Spiegel verdrehen"] = "Tourner le miroir",
	["SPIEGELKABINETT"] = "PALAIS DES GLACES",
	["Schau den schiefen Spiegel aus der Nähe an."] = "Regarde le miroir de travers de près.",
	["Sucht die Spur."] = "Cherchez la trace.",
	["Versucht es noch einmal."] = "Réessayez.",
	["RAUM  #/#"] = "SALLE  #/#",
	["SPIEGEL  #/#"] = "MIROIRS  #/#",
	["Unten siehst du das Original."] = "L’original est en bas.",
	["Vergleicht Nummer und Bild."] = "Comparez les numéros et les images.",
	["Schau Laterne # aus der Nähe an."] = "Regarde la lanterne # de près.",
	["Bleib auf Gold und beschreibe die Bilder."] = "Reste sur l’or et décris les images.",
	["Trefft euch auf Gold."] = "Rejoignez la case dorée.",
	["Geh dicht vor das falsche Bild."] = "Approche-toi de l’image différente.",
	["NACHMACHEN  #/#"] = "IMITATION  #/#",
	["Es sieht dich an."] = "Il te regarde.",
	["Schau in Spiegel 2."] = "Regarde dans le miroir 2.",
	["Merk dir die Schritte."] = "Retiens les pas.",
	["Sag Schritt # an."] = "Annonce le pas #.",
	["Geh auf Pfeil # der Folge."] = "Suis la flèche # de la séquence.",
	["Vorwärts geht zum Spiegel."] = "Avance vers le miroir.",
	["Zurück auf Gold."] = "Retourne sur la case dorée.",
	["GETRENNT  #/#"] = "SÉPARÉS  #/#",
	["Ruf „Scheibe“ für Reihe #!"] = "Dis « vitre » pour la rangée # !",
	["Ruf „Wand“ für Reihe #!"] = "Dis « mur » pour la rangée # !",
	["Folge dem grünen Haken."] = "Suis la coche verte.",
	["Hör auf dein Team."] = "Écoute ton équipe.",
	["Schau Hasan an, um ihn zu stoppen."] = "Regarde Hasan pour l’arrêter.",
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
	["BUDENGASSE"] = "ALLÉE DES STANDS",
	["ZIRKUSZELT"] = "CHAPITEAU",
	["NUR DU SIEHST DAS"] = "TOI SEUL VOIS ÇA",
	-- Aufgaben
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
	["Such Säcke, solange gerührt wird.  #/#"] = "Cherche les sacs tant qu’on remue.  #/#",
	["Jetzt tauscht ihr die Rollen."] = "Vous échangez les rôles.",
	-- Geheimer Bildauftrag
	["Stell dich heimlich allein an das Licht."] = "Va seul, en secret, près de la lumière.",
	["Geheimauftrag geschafft!"] = "Mission secrète réussie !",
	-- Festgehalten
	["HASAN HÄLT DICH FEST"] = "HASAN TE TIENT",
	["Ruf um Hilfe!"] = "Appelle à l’aide !",
	["Hilfe rufen"] = "Appeler",
	["HILFE"] = "À L’AIDE",
	["Hasan hält jemanden fest. Leuchte hin!"] = "Hasan tient quelqu’un. Éclaire-le !",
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
	["Im letzten Akt war das Hasan:"] = "Hasan au dernier acte :",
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
