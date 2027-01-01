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
	["Sammle Kreide. Dann die Treppe hoch."] = "Ramasse des craies. Puis monte l’escalier.",
	["Warte oben. Gleich beginnt Mathe."] = "Attends en haut. Les maths vont commencer.",
	["Auf einem Bild fehlt etwas. Mal es richtig darüber."] = "Il manque quelque chose à un dessin. Refais-le en entier.",
	["Auf zwei Bildern fehlt etwas. Malt sie richtig darüber."] = "Il manque quelque chose à deux dessins. Refaites-les en entier.",
	["Richtig! Der Flur beginnt von vorn."] = "Juste ! Le couloir recommence.",
	["Lauf weg! Ein Strichmännchen lenkt ihn ab."] = "Fuis ! Un bonhomme peut le distraire.",
	["Das Bild war richtig. Er hat es gesehen!"] = "Ce dessin était juste. Il l’a vu !",
	["Roan hat ein Bild verdorben."] = "Roan a gâché un dessin.",
	["Du bist in der Tafel. Mal dir eine Brücke."] = "Tu es dans le tableau. Dessine-toi un pont.",
	["Lauf über die Brücke nach draußen!"] = "Traverse le pont et sors !",
	["Ein Freund steckt in der Tafel. Wisch ihn frei."] = "Un ami est dans le tableau. Efface la craie.",
	["Die Glocke! Ihr dürft gehen."] = "La cloche ! Vous pouvez partir.",
	["MUSIK UND SPORT KOMMEN NOCH"] = "MUSIQUE ET SPORT : BIENTÔT",
	-- Knöpfe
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
