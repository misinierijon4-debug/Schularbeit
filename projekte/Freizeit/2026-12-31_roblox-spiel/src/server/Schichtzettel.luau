-- Zählt mit, was das Team in dieser Runde geschafft hat, und schreibt am Ende eine einzige wahre Zeile.
-- Nur Werte des ganzen Teams, nie Namen. Gezeigt wird sie im Fenster nach der Runde (client/Nachrunde.luau).
local cfg = require(game:GetService("ReplicatedStorage").Shared.Config)
local M = {}
local offen = false
local zahl = { Wuerfe = 0, Rettungen = 0 }

function M.runde()
	offen = true
	zahl.Wuerfe, zahl.Rettungen = 0, 0
end
function M.zaehle(was)
	if offen then
		zahl[was] += 1
	end
end
-- Der weiteste erreichte Abschnitt. stand: Zustand aus Ablauf.luau, bevor die Runde endet
local function abschnitt(stand, gewonnen)
	local p = stand.phase
	if gewonnen then
		return "Feierabend! Alan putzt heute allein."
	elseif p == "Tor" then
		return "Das Tor stand schon offen. Alan mag keinen Durchzug."
	elseif p == "Flucht" then
		return "Den Schlüssel hattet ihr schon. Fast Feierabend!"
	elseif p == "Schluessel" then
		return "Der Schlüssel lag schon bereit. So nah!"
	elseif p == "Kuehlen" then
		return "Kessel 13 ist voll. Genascht hat natürlich niemand."
	elseif p == "Rezept" then
		local da = 0
		for _, name in cfg.Zutaten do
			da += stand.vorrat[name] and 1 or 0
		end
		return da > 0 and `Zutaten: {da}/{#cfg.Zutaten}. Das wird noch ein Kuchen.`
			or "Der Strom läuft. Die Stromrechnung auch."
	elseif stand.anzahl > 0 then
		return `Sicherungen: {stand.anzahl}/{stand.config.Ziel}. Es knistert schon.`
	end
	return "Kurze Schicht. Der Kaffee ist noch warm."
end
function M.schluss(stand, gewonnen)
	offen = false
	if zahl.Rettungen == 1 then
		return "Gemeinsam eine Statue befreit!"
	elseif zahl.Rettungen > 1 then
		return `{zahl.Rettungen} Statuen befreit. Wer wischt die Schokolade weg?`
	elseif zahl.Wuerfe >= cfg.Schichtzettel.Dosen then
		return `{zahl.Wuerfe} Dosen. Wer räumt das auf?`
	end
	return abschnitt(stand, gewonnen)
end
return M
