-- Regel: Jeder sichtbare Text gibt es auf Deutsch und Französisch. Start: lune run tests/sprache
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local Sprache = require("../src/shared/Sprache")
local cfg = require("../src/shared/Level/Fabrik")

local fehlt, anzahl = {}, 0
local function pruefe(text, woher)
	anzahl += 1
	local _, vollstaendig = Sprache.franzoesisch(text)
	if not vollstaendig then
		table.insert(fehlt, `"{text}" ({woher})`)
	end
end

-- Schilder in der Karte
-- Die Kunststunde bringt ihre eigene Übersetzung mit, dort zählt jede Zeile für sich
local Kunsttexte = require("./attrappe").neu().lade("src/shared/Kunststunde/Texte").FR
-- An jedem Kirmes-Schild steht der Name zweimal, einmal je Sprache
local Kirmestexte, kirmes = require("../src/shared/Level/KirmesTexte"), {}
for _, o in r.deserializePlace(fs.readFile("spiel.rbxlx")):GetDescendants() do
	if o:IsA("TextLabel") and o:FindFirstAncestor("Kirmes") then
		kirmes[o.Text] = true
	elseif o:IsA("TextLabel") and o:FindFirstAncestor("Karten") then
		assert(o:FindFirstAncestor("Kunststunde"), "Neue Karte ohne Prüfung der Texte")
		for zeile in string.gmatch(o.Text, "[^\n]+") do
			anzahl += 1
			assert(Kunsttexte[zeile], "Französisch fehlt in der Kunststunde: " .. zeile)
		end
	elseif o:IsA("TextLabel") or o:IsA("TextButton") then
		pruefe(o.Text, "Karte")
	end
end
local paare = 0
for deutsch, fr in Kirmestexte do
	if kirmes[deutsch] then
		assert(kirmes[fr], "Kirmes-Schild ohne Französisch: " .. deutsch)
		kirmes[deutsch], kirmes[fr] = nil, nil
		paare += 1
		anzahl += 1
	end
end
assert(paare >= 10 and next(kirmes) == nil, `Kirmes-Schild ohne Übersetzung: {next(kirmes)}`)
-- Texte aus dem Level
for _, name in { "Start", "Ende", "Verloren", "Kammer", "Kurbeltext" } do
	pruefe((cfg :: any)[name], "Level")
end
for _, text in cfg.Ziele do
	pruefe(text, "Level")
end
pruefe(cfg.Suche .. "  1/3 • Eingesetzt 0", "Level")
pruefe(cfg.Auftrag .. " • Eingesetzt 2", "Level")
for _, name in cfg.Zutaten do
	pruefe(name, "Zutat")
	pruefe(string.upper(name), "Zutat")
	pruefe(`{name} ({(cfg.Orte :: any)[name]})`, "Zutat")
	pruefe(`{name} ({cfg.Tresorort})`, "Zutat")
end
local welt = require("./attrappe").neu()
for _, text in welt.lade("src/client/Aufgaben").raeume do
	pruefe(text, "Raumtipp")
end
for _, text in
	{
		"Gelbe Sicherung am Empfang",
		"Gelbe Sicherungen suchen",
		"Zum Kasten im Stromraum",
		"Bilder im Labor → Tresor im Büro",
		"Oben in Kessel 13 füllen",
		"Sicherungen 1/4",
		"Eingesetzt 3/6",
		"Zutaten 1/3",
	}
do
	pruefe(text, "Kurzaufgabe")
end
-- Texte im Code: prompt(..., "Ding", "Tat"), Sprache.t("...") und feste Aufgaben
local runde = fs.readFile("src/server/Runde.luau")
for ding, tat in string.gmatch(runde, 'prompt%([^,\n]+, "([^"]+)", "([^"]+)"') do
	pruefe(ding, "Runde")
	pruefe(tat, "Runde")
end
pruefe("Einpacken", "Runde")
for text in string.gmatch(runde, '"Aufgabe", "([^"]+)"') do
	pruefe(text, "Runde")
end
pruefe("Zum Kessel 13 • Treppe hoch und Zutaten einfüllen", "Runde")
for _, text in
	{
		"wird befreit 40%",
		"Ein Freund kann dich retten. Sonst kostet es in 12 s ein Leben.",
		"Stell dich 3 Sekunden neben die Statue",
		"Sucht 3 Sicherungen • Bleibt zusammen",
	}
do
	pruefe(text, "Anzeige")
end
-- Vorspann, Schlussbild und Sätze zur Geschichte
local Drehbuch = require("../src/shared/Drehbuch")
for _, film in Drehbuch.Filme do
	for _, s in film.texte do
		pruefe(s.text, "Film")
		if (s :: any).wahrheit then
			pruefe((s :: any).wahrheit, "Film")
		end
		if s.unter then
			pruefe(s.unter, "Film")
		end
	end
end
for _, z in require("../src/shared/Zettel") do
	pruefe(z.von, "Zettel")
	pruefe(z.text, "Zettel")
end
for _, s in Drehbuch.Saetze do
	pruefe(s, "Geschichte")
end
local function ordner(pfad)
	for _, name in fs.readDir(pfad) do
		local ort = pfad .. "/" .. name
		if fs.isDir(ort) then
			ordner(ort)
		elseif string.find(name, "%.luau$") then
			for text in string.gmatch(fs.readFile(ort), '[%.%s%(]t%("([^"]+)"%)') do
				pruefe(text, name)
			end
		end
	end
end
ordner("src/client")

assert(#fehlt == 0, "Französisch fehlt in src/shared/Sprache.luau:\n" .. table.concat(fehlt, "\n"))
Sprache.aktuell = "fr"
assert(Sprache.t("Sicherungen finden  2/3 • Eingesetzt 1") == "Trouver les fusibles 2/3 • Installés : 1")
assert(Sprache.t("01  /  PRODUKTION") == "01  /  PRODUCTION")
Sprache.aktuell = "de"
assert(Sprache.t("Spind") == "Spind")
print(anzahl, "Texte auf Deutsch und Französisch geprüft.")
