-- Hasans Durchsagen über die Lautsprecher, als Untertitel. Er ist höflich, eitel und leider der Direktor.
-- Je Schlüssel mehrere Fassungen. Welche kommt, ergibt sich aus der Rundennummer, damit alle dasselbe lesen.
-- Höchstens rund 65 Zeichen, sonst passt der Satz auf kleinen Handys nicht in zwei Zeilen (Test prüft das).
local M = {}

M.SAETZE = {
	Willkommen = {
		{
			de = "Willkommen! Der Ausgang macht heute leider Pause.",
			fr = "Bienvenue ! La sortie est en congé ce soir, hélas.",
		},
		{
			de = "Guten Abend, liebe Gäste. Bleiben Sie ruhig für immer.",
			fr = "Bonsoir, chers invités. Restez donc pour toujours.",
		},
		{
			de = "Nur hereinspaziert! Hinaus geht hier niemand.",
			fr = "Entrez, entrez ! Sortir, c’est une autre histoire.",
		},
	},
	Ball = {
		{ de = "Oh, Sie räumen auf? Wie freundlich.", fr = "Oh, vous rangez ? Comme c’est aimable." },
		{ de = "Ein Ball im Korb. Ich zähle mit.", fr = "Une balle dans le panier. Moi aussi, je compte." },
		{ de = "Schön gefunden. Und jetzt finde ich Sie.", fr = "Bien trouvé. À mon tour de vous trouver." },
	},
	KarteNeu = {
		{
			de = "Fahrscheinkontrolle! Die schwarze Karte, bitte.",
			fr = "Contrôle des billets ! Le billet noir, s’il vous plaît.",
		},
		{
			de = "Glückwunsch zur schwarzen Karte. Bitte kurz stillstehen.",
			fr = "Félicitations pour le billet noir. Ne bougez plus, merci.",
		},
		{
			de = "Eine schwarze Karte! Ich komme sie persönlich abreißen.",
			fr = "Un billet noir ! Je viens le poinçonner en personne.",
		},
	},
	BudeAuf = {
		{
			de = "Die Wurfbude ist offen. Meine Masken freuen sich schon.",
			fr = "Le chamboule-tout est ouvert. Mes masques vous attendent.",
		},
		{
			de = "Zielen Sie auf die Masken. Eine davon zielt auch.",
			fr = "Visez les masques. L’un d’eux vise aussi.",
		},
		{
			de = "Wurfbude offen! Wer danebenwirft, bleibt länger.",
			fr = "Le stand est ouvert ! Qui rate sa cible reste plus longtemps.",
		},
	},
	Chip = {
		{
			de = "Bravo. Wirklich. Ich klatsche nur sehr selten.",
			fr = "Bravo. Vraiment. J’applaudis très rarement.",
		},
		{ de = "Ein Chip! Den wollte ich eigentlich behalten.", fr = "Un jeton ! Je comptais pourtant le garder." },
		{
			de = "Gewonnen! Das gab es hier seit Jahren nicht.",
			fr = "Gagné ! Ce n’était pas arrivé depuis des années.",
		},
	},
	ChipLetzter = {
		{
			de = "Der letzte Chip. Dann spielen wir jetzt MEIN Spiel.",
			fr = "Le dernier jeton. Alors jouons maintenant à MON jeu.",
		},
		{ de = "Alle drei? So war das nicht geplant.", fr = "Tous les trois ? Ce n’était pas prévu." },
	},
	Finale = {
		{ de = "Darf ich bitten? Wer wackelt, der bleibt.", fr = "Vous dansez ? Qui bouge reste ici." },
		{
			de = "Meine Damen und Herren: der letzte Tanz!",
			fr = "Mesdames et messieurs : la dernière danse !",
		},
	},
	Strom = {
		{ de = "Nanu. Wer hat denn das Licht ausgemacht? Ich.", fr = "Tiens. Qui a éteint la lumière ? Moi." },
		{
			de = "Stromausfall. Bitte bleiben Sie, wo ich Sie finde.",
			fr = "Panne de courant. Restez où je peux vous trouver.",
		},
	},
	Puppen = {
		{ de = "Fünfmal ich. Raten Sie mal, wer atmet.", fr = "Cinq fois moi. Devinez lequel respire." },
		{ de = "Heute gibt es mich im Sonderangebot.", fr = "Ce soir, je suis en promotion." },
	},
	Flucht = {
		{
			de = "Die Vorstellung ist noch nicht vorbei!",
			fr = "Le spectacle n’est pas encore fini !",
		},
		{
			de = "Ohne Applaus lässt man mich nicht stehen!",
			fr = "On ne me quitte pas sans applaudir !",
		},
	},
	Gefangen = {
		{
			de = "Ein neuer Gast auf meiner Bühne. Applaus, bitte!",
			fr = "Un nouvel invité sur ma scène. Applaudissements !",
		},
		{ de = "Pappe steht Ihnen wirklich ausgezeichnet.", fr = "Le carton vous va vraiment à ravir." },
		{
			de = "Ein Platz ist besetzt. Der daneben ist noch frei.",
			fr = "Une place est prise. Celle d’à côté est encore libre.",
		},
	},
	Laufen = {
		{ de = "Nach Ihnen. Heute bin ich großzügig.", fr = "Après vous. Ce soir, je suis généreux." },
		{
			de = "Laufen Sie ruhig. Hier führt jeder Weg zu mir.",
			fr = "Courez donc. Ici, tous les chemins mènent à moi.",
		},
	},
	ScooterHasan = {
		{
			de = "Rutschen Sie mal, meine Puppe. Jetzt fahre ich.",
			fr = "Pousse-toi, ma poupée. C’est moi qui conduis.",
		},
		{
			de = "Rempeln ist erlaubt. Ich habe die Regeln gemacht.",
			fr = "On a le droit de foncer. C’est moi qui fais les règles.",
		},
	},
	ScooterLeer = {
		{
			de = "Wagen drei ist leer. Warum fährt er dann?",
			fr = "La voiture trois est vide. Alors pourquoi roule-t-elle ?",
		},
		{
			de = "Bitte beachten Sie den Wagen ohne Fahrer. Er beachtet Sie.",
			fr = "Attention à la voiture sans pilote. Elle vous a vus.",
		},
	},
	Locken1 = {
		{
			de = "Es gibt noch Zuckerwatte. Kommen Sie ruhig allein.",
			fr = "Il reste de la barbe à papa. Venez donc tout seul.",
		},
		{
			de = "Ein Kuscheltier wartet auf Sie. Abholung nur im Dunkeln.",
			fr = "Une peluche vous attend. À retirer dans le noir, merci.",
		},
	},
	Locken2 = {
		{ de = "Wer hat da gerade geatmet? Ich war es nicht.", fr = "Qui vient de respirer ? Ce n’était pas moi." },
		{
			de = "Es sind mehr Gäste da als vorhin. Zählen Sie mal nach.",
			fr = "Il y a plus d’invités que tout à l’heure. Comptez donc.",
		},
	},
	Locken3 = {
		{
			de = "Die Pappfiguren bitten um Ruhe. Sie möchten zuhören.",
			fr = "Silence, s’il vous plaît. Mes figurines vous écoutent.",
		},
		{
			de = "Eine Pappfigur ist nicht aus Pappe. Viel Spaß beim Suchen!",
			fr = "Une figurine n’est pas en carton. Amusez-vous bien !",
		},
	},
	Locken4 = {
		{
			de = "Bitte nicht umdrehen. Es soll eine Überraschung sein.",
			fr = "Ne vous retournez pas. C’est une surprise.",
		},
		{
			de = "Schöne Taschenlampe. Man sieht Sie von überall.",
			fr = "Jolie lampe de poche. On vous voit de partout.",
		},
	},
	Locken5 = {
		{
			de = "Ich kann Sie sehen. Nur ein Scherz. Vielleicht.",
			fr = "Je vous vois. Mais non, je plaisante. Peut-être.",
		},
		{
			de = "Das Karussell dreht sich von allein. Ich habe nur gelächelt.",
			fr = "Le manège tourne tout seul. Moi, j’ai juste souri.",
		},
	},
}

-- Liefert den Satz oder nil, wenn es den Schlüssel nicht gibt
function M.satz(name, runde, sprache)
	local liste = M.SAETZE[name]
	if not liste then
		return nil
	end
	local wahl = liste[((tonumber(runde) or 1) - 1) % #liste + 1]
	return sprache == "fr" and wahl.fr or wahl.de
end

return M
