-- Prüft die Musikwahl, die Abschnitte der Tondatei und dass kein Stück flackert.
local Wahl = require("../src/shared/Musikwahl")
local Zeiten = require("../src/shared/MusikZeiten") :: { [string]: any }
local Toene = require("../src/shared/Toene")
local Drehbuch = require("../src/shared/Drehbuch")
local fs = require("@lune/fs")

local function z(werte)
	local alles = {
		art = "Spiel",
		aktiv = true,
		phase = "Strom",
		abstand = math.huge,
		jagd = math.huge,
		jagdBis = 0,
		jetzt = 100,
	}
	for k, v in werte do
		(alles :: any)[k] = v
	end
	return alles
end
local function lautestes(werte)
	local laut = Wahl.wahl(z(werte))
	local name, wert = "still", 0
	for n, v in laut do
		assert(v >= 0 and v <= 1, n)
		if v > wert then
			name, wert = n, v
		end
	end
	return name
end
assert(lautestes({ art = "Lobby", aktiv = false }) == "Lobby")
assert(lautestes({}) == "Suche")
assert(lautestes({ art = "Nacht", jagd = 4 }) == "still", "Andere Nächte haben eigene Geräusche")
assert(lautestes({ art = "", jagd = 4 }) == "still", "Vor der Zuteilung ist die Fabrik still")
assert(lautestes({ abstand = 15 }) == "Spannung")
assert(lautestes({ abstand = 20, jagd = 20 }) == "Jagd")
assert(lautestes({ jagd = 200, abstand = 200 }) == "Suche", "Eine Jagd weit weg ist nicht zu hören")
assert(lautestes({ phase = "Flucht" }) == "Flucht" and lautestes({ phase = "Tor", jagd = 10 }) == "Flucht")
assert(lautestes({ gefangen = true, jagd = 5, abstand = 5 }) == "Suche")
for _, art in { "Spiel", "Lobby" } do
	assert(lautestes({ art = art, still = true, jagd = 5 }) == "still", "Im Film und auf der Reise ist sie still")
end
assert(lautestes({ aktiv = false, phase = "Sieg" }) == "still")
-- Verliert Alan einen kurz, läuft die Jagdmusik weiter
local _, bis = Wahl.wahl(z({ jagd = 20 }))
assert(lautestes({ jagdBis = bis, jetzt = 100 + Wahl.NACHLAUF - 0.1 }) == "Jagd")
assert(lautestes({ jagdBis = bis, jetzt = 100 + Wahl.NACHLAUF + 0.1 }) == "Suche")

-- Jeder Abschnitt, den der Code nennt, existiert, liegt richtig und überschneidet keinen anderen
local liste = {}
for name, a in Zeiten do
	assert(a.bis > a.von and a.von >= 0, name)
	table.insert(liste, a)
end
table.sort(liste, function(a, b)
	return a.von < b.von
end)
for i = 2, #liste do
	assert(liste[i].von > liste[i - 1].bis)
end
assert(liste[#liste].bis < 420, "Roblox erlaubt höchstens 7 Minuten")
for _, name in Wahl.STUECKE do
	assert(Zeiten[name].schleife and (Toene.Musiklaut :: any)[name], name)
end
assert(Zeiten.Welle.schleife and Zeiten.Sieg and Zeiten.Verloren)
for art, name in { lang = "Filmlang", kurz = "Filmkurz", schluss = "Filmschluss" } do
	local a = Zeiten[name]
	assert(a.bis - a.von >= (Drehbuch.Filme :: any)[art].dauer - 0.7, name .. " ist zu kurz")
end
local genannt = 0
for _, datei in fs.readDir("src/client") do
	if string.find(datei, "%.luau$") then
		local text = fs.readFile("src/client/" .. datei)
		for _, muster in { 'Geraeusch%.hat%("(%a+)"%)', 'zeichen%("(%a+)"' } do
			for name in string.gmatch(text, muster) do
				assert(Zeiten[name], `{datei} nennt {name}, das gibt es nicht`)
				genannt += 1
			end
		end
	end
end
assert(genannt >= 15)
print(`Musik geprüft: {#liste} Abschnitte, {genannt} Stellen im Code, Lobby, Suche, Spannung, Jagd und Flucht.`)
