-- Tresor und Tafel: Der Code ist jede Runde neu, steht nirgends in der Karte und geht nur an den, der davorsteht.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local g = require("./gelaende")
local alles = require("../src/shared/Level/Fabrik")
local cfg = alles.Duo
local V = r.Vector3.new
local map = r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik
local stelle, waende = {}, {}
for _, p in map:GetDescendants() do
	for _, tag in p:GetTags() do
		stelle[tag] = stelle[tag] or p
	end
end
local start = stelle.SpielerStart.CFrame.Position
local offen = g.teile(map, { Verriegelt = true, Riegel = true })
local wege = g.laufen(g.spalten(offen, 1.49), V(start.X, 0, start.Z), 5.5)
local tresor, tafel, tuer = stelle.Tresor, stelle.Zeichentafel, stelle.Tresortuer
local tp, bp = tresor.CFrame.Position, tafel.CFrame.Position
assert(wege.bei(tp.X, tp.Z - 3, 12), "Vor dem Tresor kann niemand stehen")
assert(wege.bei(bp.X, bp.Z - 5, 0), "Vor der Tafel kann niemand stehen")
assert(tresor.Parent.Name == "Büro" and tafel.Parent.Name == "Labor")
assert(#tafel:GetChildren() == 0, "In der Karte darf auf der Tafel nichts stehen")
assert(math.abs(tuer.PrimaryPart.Size.X - cfg.Tresor.Breite) < 0.01)
-- Die Zutat passt ins Fach, ohne irgendwo durchzuragen
local fach = tp + V(0, 0, cfg.Tresor.Fach)
for _, p in tresor.Parent:GetChildren() do
	if p.Name == "Tresorwand" or p.Name == "Tresorfach" or p.Name == "Akte" then
		local d, s = p.CFrame.Position - fach, p.Size / 2 + V(1, 1.2, 0.8)
		assert(
			math.abs(d.X) >= s.X - 0.01 or math.abs(d.Y) >= s.Y - 0.01 or math.abs(d.Z) >= s.Z - 0.01,
			p.Name .. " steckt in der Zutat"
		)
		table.insert(waende, p)
	end
end
assert(#waende == 9)

local welt = require("./attrappe").neu()
local karte = welt.neu("Model", { Name = "Fabrik" })
karte.Parent = welt.workspace
for _, tag in { "Tresor", "Zeichentafel" } do
	welt.neu("Part", { Name = tag, CFrame = stelle[tag].CFrame, Size = stelle[tag].Size }, { tag }).Parent = karte
end
local blatt = welt.neu("Model", { Name = "Tresortuer" }, { "Tresortuer" })
blatt.PrimaryPart = welt.neu("Part", { CFrame = tuer.PrimaryPart.CFrame, CanCollide = true })
blatt.Parent = karte
local duo, server, monster =
	welt.lade("src/server/Duo"), welt.lade("src/server/Tresor"), welt.lade("src/server/Monster")
local laerm = 0
monster.laerm = function()
	laerm += 1
end
duo.start()
local bereit, knopf = {}, nil
server.start({
	map = karte,
	bereit = function(p)
		return bereit[p] ~= false
	end,
	nah = function(a, b, weite)
		return (a.Position - b.Position).Magnitude < weite
	end,
	prompt = function(_, _, _, fn)
		knopf = fn
	end,
})
local a, b = welt.spieler("A", 0, 0), welt.spieler("B", 0, 0)
local alan = welt.neu("Model", { Name = "ChocoAlan" })
alan.PrimaryPart = welt.neu("Part", { CFrame = r.CFrame.new(-100, 3, -60) })
alan.Parent = welt.workspace
local function vor(p, ort)
	p.Character.PrimaryPart.CFrame = r.CFrame.new(ort)
end
local function schritt(phase)
	server.schritt(0.15, alan, phase)
end
local function post(name, p)
	local liste = {}
	for _, v in welt.gesendet do
		if v.name == name and v.p == p then
			table.insert(liste, v.daten or false)
		end
	end
	return liste
end
-- Wer nicht vor der Tafel steht, bekommt nichts
server.runde()
schritt("Strom")
assert(#welt.gesendet == 0, "Der Code geht an jemanden, der ihn nicht sehen kann")
vor(a, bp + V(0, -2.6, -8))
schritt("Strom")
schritt("Strom")
local code = post("Tafel", a)[1]
assert(#post("Tafel", a) == 1 and #code == 4 and #post("Tafel", b) == 0)
for _, o in karte:GetDescendants() do
	for name, wert in o.attribute do
		assert(type(wert) ~= "table" and name ~= "Code", "Der Code steht in der Karte")
	end
end
vor(a, V(0, 3, 0))
schritt("Strom")
assert(post("Tafel", a)[2] == false, "Wer weggeht, sieht nichts mehr")
-- Vor dem Strom und aus der Ferne geht nichts
local function gib(p, wert)
	assert(server.befehl(p, "Tresor", wert))
end
local gelegt = {}
local function legen(name, lage)
	table.insert(gelegt, { name, lage })
end
vor(b, tp + V(0, -0.4, -4))
gib(b, code)
knopf(b)
assert(not karte.Tresor:GetAttribute("Offen") and #post("Tresor", b) == 0)
local zutat = server.fuelle(alles.Zutaten, legen)
assert(table.find(alles.Zutaten, zutat))
schritt("Rezept")
gib(a, code)
assert(not karte.Tresor:GetAttribute("Offen"), "Aus der Ferne öffnet niemand den Tresor")
knopf(b)
assert(#post("Tresor", b) == 1)
bereit[b] = false
gib(b, code)
bereit[b] = nil
for _, falsch in { 5, "1234", {}, { 1, 2, 3 }, { "1", "2", "3", "4" }, { 0 / 0, true, 1, 1 } } do
	gib(b, falsch)
end
assert(not karte.Tresor:GetAttribute("Offen") and laerm == 0)
-- Falsch: Alan kommt, kurze Sperre, dann richtig
gib(b, { code[2], code[1], code[3], code[4] })
assert(laerm == 1 and not karte.Tresor:GetAttribute("Offen"))
gib(b, code)
assert(not karte.Tresor:GetAttribute("Offen"), "Die Sperre fehlt")
welt.laufe(cfg.Tresor.Sperre + 0.1)
gib(b, code)
welt.laufe(1)
assert(karte.Tresor:GetAttribute("Offen") and #gelegt == 1 and gelegt[1][1] == zutat)
assert((gelegt[1][2].Position - fach).Magnitude < 0.01)
-- Die Tür schwingt in den Raum und nicht in die Wand
assert(blatt.PrimaryPart.CFrame.Position.Z < tp.Z - 1.5 and not blatt.PrimaryPart.CanCollide)
gib(b, code)
assert(#gelegt == 1)
-- Neue Runde: zu, leer, neuer Code. Keine Zutat, solange kein Strom da ist
server.runde()
assert(not karte.Tresor:GetAttribute("Offen") and blatt.PrimaryPart.CanCollide)
assert((blatt.PrimaryPart.CFrame.Position - tuer.PrimaryPart.CFrame.Position).Magnitude < 0.01)
local verschieden, anzahl = {}, 0
vor(a, bp + V(0, -2.6, -8))
for _ = 1, 200 do
	server.runde()
	schritt("Strom")
	local liste = post("Tafel", a)
	local c, da = liste[#liste], {}
	for _, nr in c do
		assert(nr >= 1 and nr <= #cfg.Zeichen and not da[nr], "Jedes Bild kommt nur einmal vor")
		da[nr] = true
	end
	local text = table.concat(c, "-")
	anzahl += verschieden[text] and 0 or 1
	verschieden[text] = true
end
assert(anzahl > 100)
a.Parent = nil
server.weg(a)
print(`Tresor: 200 Runden mit {anzahl} verschiedenen Codes, geheim gehalten, falscher Code lockt Alan an.`)
