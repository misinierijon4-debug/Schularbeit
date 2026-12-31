-- Rufe: nur gültige Nummern, kein Dauerrufen, beide Sprachen, Alan hört nur die lauten.
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local Sprache = require("../src/shared/Sprache")
local welt = require("./attrappe").neu()
local duo, rufe, monster = welt.lade("src/server/Duo"), welt.lade("src/server/Rufe"), welt.lade("src/server/Monster")
local laerm = 0
monster.laerm = function()
	laerm += 1
end
duo.start()
for _, ruf in cfg.Duo.Rufe do
	local _, da = Sprache.franzoesisch(ruf.text)
	assert(da, ruf.text)
end
assert(#cfg.Duo.Rufe == 4 and #cfg.Duo.Zeichen == 6)
local a = welt.spieler("A", 0, 0)
local alan = welt.neu("Model", { Name = "ChocoAlan" })
alan.PrimaryPart = welt.neu("Part", { CFrame = r.CFrame.new(40, 3, 0) })
alan.Parent = welt.workspace
rufe.schritt(0, alan)
local function ruf(p, nr)
	assert(rufe.befehl(p, "Ruf", nr))
end
-- Allein geht nichts hinaus, Alan hört auch nichts
ruf(a, 1)
assert(#welt.gesendet == 0 and laerm == 0)
local b, c = welt.spieler("B", 10, 0), welt.spieler("C", 20, 0)
assert(not rufe.befehl(a, "Raus") and not rufe.befehl(a, "Werfen", 1))
for _, falsch in { 0, 11, 1.5, -1, 0 / 0, math.huge, -math.huge, "1", "Schimpfwort", true, { 1 }, r.Vector3.one } do
	ruf(a, falsch)
end
ruf(a, nil)
assert(#welt.gesendet == 0, "Unsinn kommt durch")
ruf(a, 2)
assert(#welt.gesendet == 2 and laerm == 0, "Der leise Ruf geht an beide Freunde und nicht an Alan")
for _, g in welt.gesendet do
	assert(g.p ~= a and g.daten.nr == 2 and g.daten.von == a)
	for name, wert in g.daten do
		assert(name ~= "text" and type(wert) ~= "string", "Es darf nur die Nummer hinaus")
	end
end
-- Laut: Alan kommt, aber nicht jedes Mal
ruf(a, 1)
assert(laerm == 1)
ruf(a, 3)
assert(laerm == 1)
-- Dauerrufen: nach dem Vorrat nur noch etwa alle RufPause Sekunden
local vorher = #welt.gesendet
welt.laufe(60, function()
	ruf(a, 2)
end)
local durch = (#welt.gesendet - vorher) / 2
assert(durch >= 15 and durch <= 60 / cfg.Duo.RufPause + cfg.Duo.RufVorrat + 1, `{durch} Rufe in einer Minute`)
-- Eine Statue darf um Hilfe rufen, das lockt Alan nicht zu ihr
b:SetAttribute("Statue", true)
laerm = 0
vorher = #welt.gesendet
ruf(b, 3)
assert(#welt.gesendet == vorher + 2 and laerm == 0)
-- Zu weit weg oder gerade nicht da (Welle): kein Lärm
alan.PrimaryPart.CFrame = r.CFrame.new(300, 3, 0)
ruf(c, 1)
rufe.schritt(0, nil)
welt.laufe(20)
ruf(c, 1)
assert(laerm == 0)
rufe.weg(c)
-- Der Pfeil bleibt immer im Bild und zeigt zur richtigen Seite
local stelle = welt.lade("src/client/Rufe").stelle
for x = -60, 60, 7 do
	for y = -30, 30, 6 do
		for tiefe = -60, 60, 7 do
			local sx, sy, rand = stelle(x, y, tiefe, 70, 2)
			assert(sx >= 0.1 and sx <= 0.9 and sy >= 0.1 and sy <= 0.9, `Pfeil außerhalb: {sx}/{sy}`)
			assert(not rand or tiefe > 0 or (sx > 0.5) == (x >= 0))
		end
	end
end
local mx, my, amRand = stelle(0, 0, 20, 70, 2)
assert(mx == 0.5 and my == 0.5 and not amRand)
print(`Rufe: 13 falsche Befehle abgewiesen, höchstens {durch} Rufe je Minute, Alan hört nur die lauten.`)
