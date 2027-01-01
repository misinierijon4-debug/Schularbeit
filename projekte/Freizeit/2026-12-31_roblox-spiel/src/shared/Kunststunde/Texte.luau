-- Alle sichtbaren Texte der Kunststunde: links Deutsch, rechts Französisch. Im Code steht immer der deutsche Text,
-- gezeigt wird Texte.sag(text). Sprache.luau vom fertigen Spiel bleibt unberührt, nur die Wahl gilt für beide.
local Sprache = require(script.Parent.Parent.Sprache)
local M = {}

M.FR = {
	-- Was gerade zu tun ist
	["Geh an die Tafel und mal eine Sonne."] = "Va au tableau et dessine un soleil.",
	["Mal eine Tür an die Tafel."] = "Dessine une porte au tableau.",
	["Geh durch die gemalte Tür."] = "Passe par la porte dessinée.",
	["Mal eine Brücke an die Tafel."] = "Dessine un pont au tableau.",
	["Da fehlt eine Brücke. Mal sie draußen an die Tafel."] = "Il manque un pont. Dessine-le dehors, au tableau.",
	["Da fehlt eine Brücke. Dein Freund kann sie malen."] = "Il manque un pont. Ton ami peut le dessiner.",
	["Hol den Türgriff."] = "Va chercher la poignée.",
	["Bring den Türgriff zurück durch die Tafel."] = "Rapporte la poignée à travers le tableau.",
	["Nimm den Türgriff."] = "Prends la poignée.",
	["Roan steht vor der Tür. Mal ein Strichmännchen!"] = "Roan bloque la porte. Dessine un bonhomme !",
	["Schnell, zur hinteren Tür!"] = "Vite, à la porte du fond !",
	["Roan wischt!"] = "Roan efface !",
	-- An der Tafel
	["Tafel"] = "Tableau",
	["Malen"] = "Dessiner",
	["Mal mit dem Finger."] = "Dessine avec le doigt.",
	["Fast! Noch einmal."] = "Presque ! Essaie encore.",
	["Fahr die blasse Linie nach."] = "Suis la ligne pâle.",
	["Dafür reicht deine Kreide nicht."] = "Tu n’as plus assez de craie pour ça.",
	["Das gibt es schon."] = "C’est déjà dessiné.",
	["Kurz warten."] = "Attends un peu.",
	["Warte, bis dein Freund dir ein Bild zeigt."] = "Attends que ton ami te montre un dessin.",
	["Das hilft hier nicht."] = "Ça n’aide pas ici.",
	["Geh näher an die Tafel."] = "Approche-toi du tableau.",
	["Ich male nicht im Unterricht."] = "Je ne dessine pas en classe.",
	["Sonne"] = "Soleil",
	["Tür"] = "Porte",
	["Brücke"] = "Pont",
	["Strichmännchen"] = "Bonhomme",
	-- Türgriff und Ausgang
	["Türgriff"] = "Poignée",
	["Nehmen"] = "Prendre",
	["Ausgang"] = "Sortie",
	["Türgriff einstecken"] = "Mettre la poignée",
	-- Film und Ende
	["Er malt euch."] = "Il vous dessine.",
	["Er malt dich."] = "Il te dessine.",
	["Und dann malt er sich."] = "Et puis il se dessine, lui.",
	["Tippen zum Überspringen"] = "Touche pour passer",
	["Die Kunststunde ist vorbei."] = "Le cours de dessin est fini.",
	["Noch einmal"] = "Encore une fois",
}
M.NAMEN = { Sonne = "Sonne", Tuer = "Tür", Bruecke = "Brücke", Strichmann = "Strichmännchen" }

function M.sag(text)
	if Sprache.aktuell == "fr" then
		return M.FR[text] or text
	end
	return text
end

-- Schilder in der Karte: jede Zeile für sich
function M.schild(text)
	local zeilen = {}
	for zeile in string.gmatch(text .. "\n", "(.-)\n") do
		table.insert(zeilen, M.sag(zeile))
	end
	return table.concat(zeilen, "\n")
end

return M
