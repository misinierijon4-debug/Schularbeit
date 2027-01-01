-- Alle Spieltexte für Nacht 3 „Roans Nachsitzen“ (Deutsch -> Französisch).
local M = {}

M.FR = {
	-- Titel & Stunden
	["ROANS NACHSITZEN"] = "LA RETENUE DE ROAN",
	["KUNST"] = "ARTS PLASTIQUES",
	["MATHE"] = "MATHS",
	["MUSIK"] = "MUSIQUE",
	["SPORT"] = "SPORT",
	["PAUSE"] = "RÉCRÉATION",
	["GESICHT"] = "VISAGE",
	["NOCH EINMAL"] = "REJOUER",
	["Löschen"] = "Effacer",
	["Abgeben"] = "Envoyer",
	["An der Tafel zeichnen"] = "Dessine au tableau",
	["In die Kreidewelt"] = "Dans le monde de craie",
	["Zurück in die Schule"] = "Retour à l'école",
	["Erst Tür malen"] = "Dessine d'abord une porte",
	["Ding hinausschieben"] = "Fais sortir l'objet",
	["Male eine Tür an der Tafel."] = "Dessine une porte au tableau.",
	["Zur Tafel"] = "Au tableau",
	["Bleib an der Tafel!"] = "Reste au tableau !",
	["Freund befreien (3 s)"] = "Libère ton ami (3 s)",
	["Dein Freund kann dich an der Tafel befreien."] = "Ton ami peut te libérer au tableau.",
	["Zur Tafel! Dein Freund steckt fest."] = "Au tableau ! Ton ami est piégé.",
	["Geh näher an die Tafel."] = "Rapproche-toi du tableau.",
	["Du brauchst Kreide."] = "Il te faut de la craie.",
	["Warte kurz und versuche es erneut."] = "Attends un instant et réessaie.",
	["Form nicht erkannt. Versuche es noch einmal."] = "Forme non reconnue. Réessaie.",
	-- Formen
	["Tuer"] = "Porte",
	["Sonne"] = "Soleil",
	["Leiter"] = "Échelle",
	["Bruecke"] = "Pont",
	["Schluessel"] = "Clé",
	["Auge"] = "Œil",
	["Strichmann"] = "Bonhomme",
	-- Aufgaben
	["Male Sonne, Tür und Strichmännchen"] = "Dessine soleil, porte et bonhomme",
	["Finde den Fehler im Flur und male richtig"] = "Trouve l'erreur dans le couloir et corrige-la",
	["Folge den Tönen im Dunkeln"] = "Suis les sons dans le noir",
	["Male Brücken bis zum Notausgang"] = "Dessine des ponts vers la sortie",
	["Pause! Suche Kreide im Flur"] = "Récréation ! Cherche de la craie",
	["Male Roans Gesicht neu"] = "Redessine le visage de Roan",
	-- Durchsagen
	["Nicht rennen!"] = "Ne courez pas !",
	["Licht aus!"] = "Éteignez la lumière !",
	["Alle auf einen Stuhl!"] = "Tous sur une chaise !",
	-- Zwei Welten & Roan
	["Kreidewelt"] = "Monde de craie",
	["Roan wischt gleich weg!"] = "Roan va effacer !",
	["Falsche Tür ohne Griff!"] = "Fausse porte sans poignée !",
	["Roter Strichmann! Nutze den Schwamm!"] = "Bonhomme rouge ! Utilise l'éponge !",
	["Kreide geteilt"] = "Craie partagée",
	["Durch die Tafel geschoben"] = "Passé à travers le tableau",
	["Freund in 3 s freigewischt!"] = "Ami libéré en 3 s !",
	["Roan schaut verwirrt — nochmal!"] = "Roan est perplexe — recommencez !",
	["Geh zum Notausgang."] = "Va vers la sortie de secours.",
	-- Gesichtsende
	["Links"] = "Gauche",
	["Rechts"] = "Droite",
	["Mund nach oben (Lächeln)"] = "Sourire (vers le haut)",
	["Mund nach unten"] = "Triste (vers le bas)",
	["Gutes Ende: Es klingelt, alle laufen in die Sonne."] = "Bonne fin : la cloche sonne, tous courent au soleil.",
	["Schlechtes Ende: Ihr sitzt auf dem Klassenfoto aus Kreide."] = "Mauvaise fin : vous êtes sur la photo de classe en craie.",
}

function M.t(text: string, fr: boolean?): string
	if fr and M.FR[text] then
		return M.FR[text]
	end
	return text
end

return M
