-- Alle sichtbaren Texte von Nacht 3, die es noch nicht gibt: links Deutsch, rechts Französisch.
-- Fehlt ein Text hier, sucht sag() ihn in der Kunststunde, bei den Dingen der Schule und im fertigen Spiel.
local Sprache = require(script.Parent.Parent.Sprache)
local Kunst = require(script.Parent.Parent.Kunststunde.Texte)
local Schule = require(script.Parent.Parent.Schule.Texte)
local M = {}

M.FR = {
	-- Kopfzeile
	["KUNST"] = "DESSIN",
	["PAUSE"] = "RÉCRÉ",
	["MATHE"] = "MATHS",
	["ER JAGT DICH"] = "IL TE POURSUIT",
	["ERWISCHT"] = "ATTRAPÉ",
	-- Aufgaben
	["Roan kommt gleich."] = "Roan arrive.",
	["Sammle Kreide. Oder holt euch die Kiste vom Spind."] = "Ramasse des craies. Ou prenez la caisse sur le casier.",
	["Jetzt die Treppe hoch!"] = "Monte l’escalier, maintenant !",
	["Warte oben. Gleich beginnt Mathe."] = "Attends en haut. Les maths vont commencer.",
	["Auf einem Bild fehlt etwas. Mal es neu."] = "Un dessin est incomplet. Refais-le.",
	["Auf zwei Bildern fehlt etwas. Malt sie neu."] = "Deux dessins sont incomplets. Refaites-les.",
	["Geschafft! Der Flur beginnt von vorn."] = "Réussi ! Le couloir recommence.",
	["Lauf weg! Ein Strichmännchen lenkt ab."] = "Fuis ! Un bonhomme peut le distraire.",
	["Das Bild war richtig. Er hat es gesehen!"] = "Ce dessin était juste. Il l’a vu !",
	["Das hat eine Aufgabe gekostet."] = "Cela vous a coûté un exercice.",
	["Du bist in der Tafel. Mal dir eine Brücke."] = "Tu es dans le tableau. Dessine-toi un pont.",
	["Lauf über die Brücke nach draußen!"] = "Traverse le pont et sors !",
	["Ein Freund steckt in der Tafel. Wisch ihn frei."] = "Un ami est dans le tableau. Efface la craie.",
	["Die Glocke! Ihr dürft gehen."] = "La cloche ! Vous pouvez partir.",
	["MUSIK UND SPORT KOMMEN NOCH"] = "MUSIQUE ET SPORT : BIENTÔT",
	-- Zu zweit
	["Nur du siehst die Bilder. Zeig deinem Freund das falsche."] = "Toi seul vois les dessins. Montre le mauvais à ton ami.",
	["Dein Freund malt es neu. Pass auf ihn auf."] = "Ton ami le refait. Surveille autour de lui.",
	["Nur dein Freund sieht die Bilder. Bleib bei ihm."] = "Seul ton ami voit les dessins. Reste avec lui.",
	["Mal das Bild neu, das leuchtet."] = "Refais le dessin qui brille.",
	["Nur du siehst die roten Fallen. Wisch sie vor dem Wagen weg."] = "Toi seul vois les pièges rouges. Efface-les devant le chariot.",
	["Schieb den Wagen von Haken zu Haken ans Ziel."] = "Pousse le chariot de coche en coche jusqu’au but.",
	["Wisch die roten Fallen weg. Dann schieb den Wagen ans Ziel."] = "Efface les pièges rouges. Puis pousse le chariot au but.",
	["Mal eine Tür auf eine Tafel."] = "Dessine une porte sur un tableau.",
	["Dein Freund malt dir eine Tür. Bleib bei ihm."] = "Ton ami te dessine une porte. Reste avec lui.",
	["Dein Freund geht in die Tafel. Pass auf dich auf."] = "Ton ami entre dans le tableau. Fais attention à toi.",
	["Klopf an die Wand. Dein Freund hört es draußen."] = "Frappe au mur. Ton ami l’entend dehors.",
	["Hör hin: Wo klopft es? Mal dort eine Brücke."] = "Écoute : où frappe-t-on ? Dessine là un pont.",
	["Mal dir eine Brücke."] = "Dessine-toi un pont.",
	["Dein Freund kommt gleich heraus."] = "Ton ami va bientôt sortir.",
	["Stell dich vor ein Auge und sieh es an. Dann geht es auf."] = "Mets-toi devant un œil et fixe-le. Il s’ouvrira.",
	["Tipp auf ein offenes Auge und wirf den Schwamm."] = "Touche un œil ouvert pour lancer l’éponge.",
	["Warte, bis ein Auge aufgeht. Tipp darauf und wirf."] = "Attends qu’un œil s’ouvre. Touche-le pour lancer.",
	["Hier klopft niemand. Hör genau hin."] = "Personne ne frappe ici. Écoute bien.",
	["Es ist zu. Jemand muss es ansehen."] = "Il est fermé. Quelqu’un doit le fixer.",
	["Dein Schwamm hat dich gerettet!"] = "Ton éponge t’a sauvé !",
	["Ein Schwamm! Er rettet dich einmal vor Roan."] = "Une éponge ! Elle te sauve une fois de Roan.",
	["Bleib stehen. Dein Freund kann jetzt hochsteigen."] = "Ne bouge pas. Ton ami peut grimper maintenant.",
	["Bleib stehen und rüttle am Spind."] = "Reste là et secoue le casier.",
	-- Knöpfe
	["Zeigen"] = "Montrer",
	["Hineingehen"] = "Entrer",
	["Rote Kreide"] = "Craie rouge",
	["Wegwischen"] = "Effacer",
	["Wand"] = "Mur",
	["Klopfen"] = "Frapper",
	["Kiste auf dem Spind"] = "Caisse sur le casier",
	["Räuberleiter"] = "Courte échelle",
	["Hochsteigen"] = "Grimper",
	["Rolltafel"] = "Tableau",
	["Malen"] = "Dessiner",
	["Kreidefigur"] = "Silhouette de craie",
	["Freiwischen"] = "Effacer",
	["Noch einmal"] = "Encore une fois",
}

-- Gibt den Text in der gewählten Sprache. Zweiter Wert: gab es ihn?
function M.sag(text)
	if Sprache.aktuell ~= "fr" then
		return text, true
	end
	local fr = M.FR[text] or Kunst.FR[text] or Schule.fr[text]
	if fr then
		return fr, true
	end
	return Sprache.franzoesisch(text)
end
return M
