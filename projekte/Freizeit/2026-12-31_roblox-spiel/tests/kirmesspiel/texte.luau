-- Jeder Text der Kirmes-Nacht steht auf Französisch in der Liste, und kein Text in der Liste ist übrig.
local fs = require("@lune/fs")
local quelle, geprueft = "", 0
for _, name in fs.readDir("src/client/Kirmes") do
	quelle ..= fs.readFile("src/client/Kirmes/" .. name)
end
local attrappe = require("../attrappe").neu()
local Texte = attrappe.lade("src/shared/Kirmes/Texte")
local Sprache = attrappe.lade("src/shared/Sprache")
local function flach(s)
	return (string.gsub(string.gsub(s, "{.-}", "#"), "#%.?#", "#"))
end
local glatt = {}
for _, muster in { '"([^"`\n]+)"', "`([^`\n]+)`" } do
	for stueck in string.gmatch(quelle, muster) do
		glatt[flach(stueck)] = true
	end
end
for de, fr in Texte.FR do
	geprueft += 1
	assert(fr ~= "" and select(2, string.gsub(de, "#", "")) == select(2, string.gsub(fr, "#", "")), de)
	local da = glatt[de] or string.find(quelle, string.split(de, "  #")[1], 1, true)
	assert(da, "Übrig in Texte.luau: " .. de)
end
-- Alles, was wie ein Satz aussieht, muss in der Liste stehen
for satz in glatt do
	if string.find(satz, "^[%uÄÖÜ][^/]* .+[%.!%?:]$") and not string.find(satz, "fehlt") then
		assert(not Texte.fehlt(satz) or select(2, Sprache.franzoesisch(satz)), "Ohne Französisch: " .. satz)
	end
end
print(`{geprueft} Texte der Kirmes auf Deutsch und Französisch, keiner übrig`)

for _, wort in { "Glocke", "Strahler", "Halten · Kurbeln", "Halten · Retten", "Noch einmal", "Zur Lobby" } do
	local fr, ok = Sprache.franzoesisch(wort)
	assert(ok and fr ~= wort, wort)
end
