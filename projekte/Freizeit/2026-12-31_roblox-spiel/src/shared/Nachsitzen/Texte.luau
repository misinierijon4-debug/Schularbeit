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
	-- Gesichtsende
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
