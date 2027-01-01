-- Alle sichtbaren Texte der benutzbaren Dinge: deutsch im Code, französisch hier.
local M = {}
M.fr = {
	["Tür"] = "Porte",
	["Öffnen"] = "Ouvrir",
	["Schließen"] = "Fermer",
	["Lichtschalter"] = "Interrupteur",
	["Licht aus"] = "Éteindre",
	["Licht an"] = "Allumer",
	["Spind"] = "Casier",
	["Kreide"] = "Craie",
	["Nehmen"] = "Prendre",
	["Zettel"] = "Mot",
	["Lesen"] = "Lire",
	["Trinkbrunnen"] = "Fontaine",
	["Aufdrehen"] = "Ouvrir l’eau",
	["Rotes Glas"] = "Verre rouge",
	["Blaues Glas"] = "Verre bleu",
	["Gelbes Glas"] = "Verre jaune",
	["Mischkolben"] = "Ballon de mélange",
	["Eingießen"] = "Verser",
	["Du hast schon genug Kreide."] = "Tu as déjà assez de craie.",
	["Du trägst schon ein Glas."] = "Tu portes déjà un verre.",
	["Hol zuerst ein Glas mit Farbe."] = "Va d’abord chercher un verre coloré.",
	["Der Spind ist leer."] = "Le casier est vide.",
	["Das Glas leuchtet. Nicht lange."] = "Le verre brille. Pas pour longtemps.",
	["Im Nebel sieht er dich schlecht."] = "Dans la brume, il te voit mal.",
	["Das hat er gehört!"] = "Il a entendu !",
	["Alle haben den Hocker gemalt.\nKeiner hat gesehen, wer draufsitzt."] = "Tous ont peint le tabouret.\nPersonne n’a vu qui était assis dessus.",
	["Wenn der Brunnen gurgelt,\ngeht er nachsehen.\nDann lauf."] = "Quand la fontaine gargouille,\nil va voir.\nAlors cours.",
}
M.Zettel = {
	"Alle haben den Hocker gemalt.\nKeiner hat gesehen, wer draufsitzt.",
	"Wenn der Brunnen gurgelt,\ngeht er nachsehen.\nDann lauf.",
}
function M.sag(text, sprache)
	return sprache == "fr" and M.fr[text] or text
end
return M
