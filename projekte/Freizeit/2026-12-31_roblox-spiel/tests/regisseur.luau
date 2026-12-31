-- Der Regisseur: Reihenfolge, Pausen, keine Überschneidung mit der Jagd, Warnung vor jeder Gefahr.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local Regie = require("../src/server/Regisseur")
local Sprache = require("../src/shared/Sprache")
local Grusel = require("../src/client/Grusel")
local cfg = require("../src/shared/Level/Fabrik")

local function zufall(saat)
	local quelle = saat
	return function()
		quelle = (quelle * 16807) % 2147483647
		return quelle / 2147483647
	end
end
local abstaende, anzahl, summe, gesehen = 0, 0, 0, {}
for saat = 1, 60 do
	local z = zufall(saat * 7919)
	local regie = Regie.neu(cfg.Regie, z, 0)
	local laeuft, letztes, letzterStart = nil, nil, 0
	local jagdBis, naechsteJagd = 0, 60 + 200 * z()
	for schritt = 1, 9000 do -- 15 Minuten
		local jetzt = schritt * 0.1
		if jetzt > naechsteJagd then
			jagdBis = jetzt + 15
			naechsteJagd = jetzt + 60 + 200 * z()
		end
		local jagd = jetzt < jagdBis
		local was, name = Regie.schritt(regie, jetzt, {
			jagd = jagd,
			frei = not jagd,
			moeglich = function(ereignis)
				return ereignis ~= "Lampen" or jetzt > 200
			end,
		})
		if was == "Start" then
			assert(not laeuft, "Zwei Ereignisse gleichzeitig")
			assert(name ~= "Rohrruf" or regie.mal.Rohrruf == 1, "Der falsche Ruf kommt zweimal")
			assert(name ~= letztes, "Zweimal hintereinander: " .. name)
			assert(not jagd, "Ereignis mitten in der Jagd")
			assert(name ~= "Lampen" or jetzt > 200)
			if letztes and jetzt - letzterStart < 200 then
				summe += jetzt - letzterStart
				abstaende += 1
			end
			laeuft, letztes, letzterStart = name, name, jetzt
			gesehen[name] = true
			anzahl += 1
			Regie.dauer(regie, jetzt + 6)
		elseif was == "Ende" then
			assert(name == laeuft)
			laeuft = nil
		elseif laeuft then
			assert(not jagd, "Jagd beendet das Ereignis nicht")
		end
	end
end
for _, name in Regie.NAMEN do
	assert(gesehen[name], name .. " kommt nie vor")
end
local mittel = summe / abstaende
assert(mittel > 45 and mittel < 75, `Im Mittel alle {mittel} Sekunden`)
-- Ohne Möglichkeiten passiert nichts, und kleine Schreckmomente verschieben den Beginn
local warten = Regie.neu(cfg.Regie, zufall(5), 0)
Regie.warte(warten, 500)
local lage = {
	frei = true,
	moeglich = function()
		return true
	end,
}
assert(not Regie.schritt(warten, 499, lage) and Regie.schritt(warten, 501, lage) == "Start")
-- Sperre für die kleinen Schreckmomente
local status = Grusel.neu(60)
Grusel.sperren(status, 30)
assert(not Grusel.beginnen(status, 29) and Grusel.beginnen(status, 31))
Grusel.sperren(status, 40)
assert(status.fruehestens == 91, "Sperren darf die Pause nie verkürzen")

-- Die echten Server-Dateien in der nachgebauten Welt
local welt = require("./attrappe").neu()
local karte = welt.neu("Model", { Name = "Fabrik" })
karte.Parent = welt.workspace
local spind = welt.neu("Part", { CFrame = r.CFrame.new(20, 3.9, 0) }, { "Versteck" })
spind.Parent = karte
welt.neu("Part", { CFrame = r.CFrame.new(10, 3, 10) }, { "MonsterWeg" }).Parent = karte
local ereignisse, monster = welt.lade("src/server/Ereignisse"), welt.lade("src/server/Monster")
local laerm = {}
local echt = monster.laerm
monster.laerm = function(ort)
	table.insert(laerm, { welt.zeit, ort })
	echt(ort)
end
local p = welt.spieler("A", 0, 0)
local alan = welt.neu("Model", { Name = "ChocoAlan" })
alan.PrimaryPart = welt.neu("Part", { CFrame = r.CFrame.new(60, 3, 0) })
alan.PrimaryPart.Parent = alan
alan.Parent = welt.workspace
alan:SetAttribute("Zustand", "Streife")
ereignisse.start({ map = karte })
ereignisse.runde()
local wurzel = p.Character.PrimaryPart
local arten, bewegt = {}, false
local geprueft = 0
welt.task.spawn(function()
	while true do
		welt.task.wait(0.15)
		ereignisse.schritt(0.15, alan, "Strom")
	end
end)
welt.laufe(3000, function()
	while geprueft < #welt.gesendet do
		geprueft += 1
		local e = welt.gesendet[geprueft]
		arten[e.name] = (arten[e.name] or 0) + 1
		if e.name == "Stille" then
			-- Jedes zweite Mal rennt der Spieler los, sonst schleicht er oder steht
			bewegt = arten.Stille % 2 == 0
			p:SetAttribute("Tempo", bewegt and "Rennen" or "Schleichen")
			wurzel.AssemblyLinearVelocity = r.Vector3.new(bewegt and 21 or 9, 0, 0)
			table.clear(laerm)
		elseif e.name == "Gehoert" then
			assert(bewegt and #laerm == 1, "Nur wer sich bewegt, wird gehört")
			assert(e.zeit - welt.gesendet[geprueft - 1].zeit >= cfg.Regie.Vorlauf.Stille, "Keine Zeit zum Anhalten")
		elseif e.name == "Kontrolle" or e.name == "Rohrbruch" then
			assert(e.daten.vorlauf >= cfg.Regie.Vorlauf[e.name], "Gefahr ohne Vorwarnung")
			table.clear(laerm)
		elseif e.name == "Ende" then
			if e.daten.name == "Kontrolle" or e.daten.name == "Rohrbruch" then
				assert(#laerm == 1, e.daten.name .. " lockt Alan nicht an")
			elseif e.daten.name == "Stille" then
				assert(#laerm == (bewegt and 1 or 0), "Stille falsch gewertet")
			end
			wurzel.AssemblyLinearVelocity = r.Vector3.zero
		end
	end
	return false
end)
for _, name in Regie.NAMEN do
	assert(name == "Lampen" or name == "Rohrruf" or arten[name], name .. " lief in der Welt nie")
end
assert(not arten.Lampen, "Lampen gehen aus, obwohl kein Strom da ist")
assert(not arten.Rohrruf, "Der falsche Ruf kommt ohne Strom")
local vorher = #welt.gesendet
alan:SetAttribute("Zustand", "Jagd")
welt.laufe(300)
assert(#welt.gesendet <= vorher + 1, "Während der Jagd beginnt nichts Neues")

-- Alle Warnungen auf dem Bildschirm gibt es in beiden Sprachen
local texte = 0
for _, name in fs.readDir("src/client") do
	if string.find(name, "%.luau$") then
		for text in string.gmatch(fs.readFile("src/client/" .. name), 'warne%(%s*"([^"]+)"') do
			local _, da = Sprache.franzoesisch(text)
			assert(da, "Französisch fehlt: " .. text)
			texte += 1
		end
	end
end
assert(texte >= 4)
print(`{anzahl} Ereignisse gespielt, im Mittel alle {math.floor(mittel)} Sekunden, {texte} Warnungen zweisprachig.`)
