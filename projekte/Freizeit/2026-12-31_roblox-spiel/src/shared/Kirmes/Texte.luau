-- Alle Spieltexte für Nacht 2 „Hasans Kirmes“ (Deutsch -> Französisch).
-- Kurze, bildhafte Wörter; auch ohne Lesen über Symbole verständlich.
local M = {}

M.FR = {
	-- Phasen und Titel
	["HASANS KIRMES"] = "LA FÊTE FORAINE DE HASAN",
	["EINLASS"] = "ENTRÉE",
	["AKT 1"] = "ACTE 1",
	["AKT 2"] = "ACTE 2",
	["AKT 3"] = "ACTE 3",
	["ANKLAGE"] = "ACCUSATION",
	["FINALE"] = "FINALE",
	["HAUPTTOR"] = "ENTRÉE PRINCIPALE",
	["Auf Mitspieler warten"] = "En attente des autres joueurs",
	["NOCH EINMAL"] = "REJOUER",
	-- Fahrten
	["Budengasse"] = "Allée des stands",
	["Geisterbahn"] = "Train fantôme",
	["Riesenrad"] = "Grande roue",
	["Spiegelkabinett"] = "Palais des glaces",
	["Autoscooter"] = "Auto-tamponneuses",
	-- Aufgaben kurz
	["Blinzelnde Masken treffen"] = "Toucher les masques qui clignent",
	["Wagen schieben & Weichen stellen"] = "Pousser le wagon et aiguiller",
	["Weg von oben zeigen"] = "Montrer le chemin d'en haut",
	["Anderen Spiegel finden"] = "Trouver le miroir différent",
	["Lampen der Reihe nach anfahren"] = "Toucher les lampes dans l'ordre",
	-- Tausch (nur beim Getauschten)
	["Maske annehmen?"] = "Prendre le masque ?",
	["ANNEHMEN"] = "ACCEPTER",
	["ABLEHNEN"] = "REFUSER",
	["Du bist jetzt Hasan"] = "Tu es Hasan maintenant",
	["Störe heimlich die Fahrt"] = "Perturbe le manège sans te faire voir",
	-- Tricks
	["Licht aus"] = "Lumière coupée",
	["Pappfigur"] = "Silhouette",
	["Falscher Ruf"] = "Faux appel",
	["Abkürzung"] = "Raccourci",
	-- Spuren
	["Konfetti am Boden"] = "Confettis au sol",
	["Schleifspur"] = "Trace de glissement",
	["Flackernder Name"] = "Nom qui clignote",
	["Schwingender Vorhang"] = "Rideau qui bouge",
	["Die Pappfiguren klatschen!"] = "Les silhouettes applaudissent !",
	-- Anklage
	["Wer war Hasan?"] = "Qui était Hasan ?",
	["Niemand"] = "Personne",
	["Richtig! Die Maske fällt."] = "Bravo ! Le masque tombe.",
	["Daneben! Ein Chip fehlt."] = "Raté ! Un jeton en moins.",
	["Niemand war getauscht."] = "Personne n'avait été échangé.",
	-- Wahrsagerin & Hinweise
	["Wahrsagerin"] = "Voyante",
	["Hinweis"] = "Indice",
	["Achte auf die blinzelnden Augen."] = "Regarde les yeux qui clignent.",
	["Im Dunkeln verliert jemand Konfetti."] = "Dans le noir, quelqu'un sème des confettis.",
	["Die Ränge klatschen nicht ohne Grund."] = "Les gradins n'applaudissent pas sans raison.",
	["Ein Vorhang schwingt noch nach."] = "Un rideau bouge encore.",
	["Manchmal ist wirklich niemand Hasan."] = "Parfois, personne n'est vraiment Hasan.",
	-- Geheime Bildaufträge (zu zweit)
	["Stell dich kurz ans Karussell"] = "Va un instant près du carrousel",
	["Schau kurz in einen Spiegel"] = "Regarde un instant dans un miroir",
	["Klopf ans Kassenhaus"] = "Frappe au guichet",
	["Wink einer Pappfigur"] = "Fais signe à une silhouette",
	["Steh kurz vor dem Zelt"] = "Reste un instant devant le chapiteau",
	-- Besucher im Einzelspiel
	["Besucher 1"] = "Visiteur 1",
	["Besucher 2"] = "Visiteur 2",
	["Besucher 3"] = "Visiteur 3",
	["Besucher 4"] = "Visiteur 4",
	["Besucher 5"] = "Visiteur 5",
	["Besucher 6"] = "Visiteur 6",
	-- Finale & Karussell
	["Alle zusammen! Zum Riesenrad!"] = "Tous ensemble ! Vers la grande roue !",
	["Über den Zaun und zum Haupttor!"] = "Par-dessus la clôture, vers l'entrée !",
	["Karussell-Licht drehen"] = "Tourner la lumière du carrousel",
	["Links"] = "Gauche",
	["Rechts"] = "Droite",
	["Maske abnehmen (3 s)"] = "Retirer le masque (3 s)",
	["Freund befreit!"] = "Ami libéré !",
	-- Enden
	["Gutes Ende: Hasan gibt das Schokoladenstück."] = "Bonne fin : Hasan offre le morceau de chocolat.",
	["Schlechtes Ende: In der Scheibe tragt ihr Masken."] = "Mauvaise fin : dans la vitre, vous portez des masques.",
}

function M.t(text: string, fr: boolean?): string
	if fr and M.FR[text] then
		return M.FR[text]
	end
	return text
end

return M
