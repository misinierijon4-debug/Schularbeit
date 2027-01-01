-- Echte Sprach- und Schwierigkeitsmenüs: auf kleinen sicheren Bildschirmflächen
-- muss jeder Knopf vollständig erreichbar bleiben. Kein Roblox-Client im Test.
local welt = require("./attrappe").neu()
local me = welt.spieler("A", 0, 0)
local gui = welt.neu("ScreenGui")
local auswahl = {}
local bild = welt.lade("src/client/Sprachwahl").fenster(gui, function(sprache)
	table.insert(auswahl, sprache)
end)
welt.lade("src/client/Stufenwahl").neu(gui, me)
local stufen = gui.Stufen
local function breite(o, eltern)
	local b = o.Size.X.Scale * eltern + o.Size.X.Offset
	local grenze = o:FindFirstChildOfClass("UISizeConstraint")
	if grenze then
		b = math.clamp(b, grenze.MinSize.X, grenze.MaxSize.X)
	end
	return b
end
local function rand(o, eltern)
	local b = breite(o, eltern)
	local links = o.Position.X.Scale * eltern + o.Position.X.Offset - o.AnchorPoint.X * b
	return links, links + b
end
for _, w in { 280, 320, 390, 640, 1280 } do
	local l, r = rand(bild.de, w)
	local l2, r2 = rand(bild.fr, w)
	assert(l >= 0 and r2 <= w and r < l2, "Sprachwahl abgeschnitten bei " .. w)
	assert(bild.de.Size.Y.Offset >= 44 and bild.fr.Size.Y.Offset >= 44)
	local a, b = rand(stufen, w)
	assert(a >= 0 and b <= w, "Stufenwahl abgeschnitten bei " .. w)
	local sb = breite(stufen, w)
	local ende = 0
	for _, name in { "Leicht", "Mittel", "Schwer" } do
		local start, stop = rand(stufen[name], sb)
		assert(start >= ende - 0.01 and stop <= sb + 0.01 and stop - start >= 60, "Stufenknopf überlappt: " .. name)
		ende = stop
	end
end
assert(bild.Build.Text:find("D03", 1, true), "Build zur eindeutigen Abnahme fehlt")
-- Wenn der erste Tipp die Ansicht zerstört, darf ein zweites bereits eingereihtes
-- Activated-Ereignis nicht nachträglich die andere Sprache an den Server schicken.
local de, fr = bild.de, bild.fr
de.Activated.feuere()
fr.Activated.feuere()
assert(#auswahl == 1 and auswahl[1] == "de", "Zwei Sprachwahlen für ein Fenster")
assert(not bild.Parent)
print("Handymenüs: 280–1280 px vollständig erreichbar, Build-Marker und einmalige Sprachwahl.")

-- Eine langsam replizierte mitgebrachte Sprache darf das Fenster weder auf
-- Deutsch festhalten noch eine zweite Auswahl auslösen.
local remote = welt.neu("RemoteEvent", { Name = "Sprachwahl" })
remote.Parent = welt.shared
local map = welt.neu("Model")
map.DescendantAdded = welt.signal()
local schild = welt.neu("TextLabel", { Text = "Sicherungen 1/2" })
schild.Parent = map
me.LocaleId = "de-de"
local sprache = welt.lade("src/client/Sprachwahl")
sprache.neu(gui, me, map)
local vorher = assert(gui.SpracheFenster)
local alterKnopf = vorher.de
me:SetAttribute("Sprache", "fr")
assert(not gui.SpracheFenster, "Verspätet mitgebrachte Sprache lässt das Menü offen")
assert(schild.Text == "Fusibles 1/2")
local befehle = #welt.befehle
alterKnopf.Activated.feuere()
assert(#welt.befehle == befehle, "Abgebautes Fenster meldete noch eine Auswahl")

-- Der ausdrücklich angetippte Wunsch hat Vorrang vor einer kurz darauf
-- replizierten alten Sprache aus dem Teleport.
local me2 = welt.spieler("B", 0, 0)
me2.LocaleId = "de-de"
local map2 = welt.neu("Model")
map2.DescendantAdded = welt.signal()
local schild2 = welt.neu("TextLabel", { Text = "Sicherungen 1/2" })
schild2.Parent = map2
sprache.neu(gui, me2, map2)
gui.SpracheFenster.fr.Activated.feuere()
me2:SetAttribute("Sprache", "de")
assert(welt.befehle[#welt.befehle].name == "fr" and schild2.Text == "Fusibles 1/2")
me2:SetAttribute("Sprache", "fr")
assert(schild2.Text == "Fusibles 1/2")
print("Sprachwahl bleibt auch bei verzögertem Teleport-Attribut eindeutig.")
