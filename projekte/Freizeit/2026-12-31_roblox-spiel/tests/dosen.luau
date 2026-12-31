-- Dosen: Fundorte in der Karte, Aufheben, Flugweite, Lärm für Alan und Schutz vor falschen Befehlen.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local Sprache = require("../src/shared/Sprache")
-- Es dürfen später mehr Marken werden, aber nie zu wenige
local marken = { DosenPlatz = 0, BatteriePlatz = 0 }
for _, p in r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik:GetDescendants() do
	for tag in marken do
		if p:HasTag(tag) then
			marken[tag] += 1
			assert(p.Transparency == 1 and not p.CanCollide and p.Anchored, tag)
		end
	end
end
assert(marken.DosenPlatz >= cfg.Dosen.Anzahl + 3, "Zu wenige Plätze für Dosen")

local welt = require("./attrappe").neu()
local karte = welt.neu("Model", { Name = "Fabrik" })
karte.Parent = welt.workspace
for i = 1, cfg.Dosen.Anzahl + 3 do
	welt.neu("Part", { CFrame = r.CFrame.new(i * 20, 0.5, 30) }, { "DosenPlatz" }).Parent = karte
end
-- Eine Halle: Boden bei 0, Decke bei 12, Wand bei x = 100
welt.blockiert = function(von, weg)
	local bester
	local function ebene(achse, wert)
		local d = weg[achse]
		local t = d ~= 0 and (wert - von[achse]) / d or -1
		if t >= 0 and t <= 1 and (not bester or t < bester) then
			bester = t
		end
	end
	ebene("Y", 0)
	ebene("Y", 12)
	ebene("X", 100)
	return bester and { Position = von + weg * bester, Instance = karte } or nil
end
local dosen, ereignisse, monster =
	welt.lade("src/server/Dosen"), welt.lade("src/server/Ereignisse"), welt.lade("src/server/Monster")
local laerm = {}
monster.laerm = function(ort)
	table.insert(laerm, ort)
end
local knoepfe = {}
local bereit = true
local umgebung = {
	map = karte,
	bereit = function()
		return bereit
	end,
	prompt = function(teil, name, tat, fn)
		local knopf = welt.neu("ProximityPrompt")
		knopf.Parent = teil
		knoepfe[teil] = function(p)
			fn(p, knopf)
		end
		for _, text in { name, tat } do
			local _, da = Sprache.franzoesisch(text)
			assert(da, text)
		end
	end,
}
ereignisse.start(umgebung)
dosen.start(umgebung)
dosen.runde()
local function liegen()
	local liste = {}
	for _, o in karte:GetChildren() do
		if o.tags.Dose then
			table.insert(liste, o)
		end
	end
	return liste
end
assert(#liegen() == cfg.Dosen.Anzahl)
local orte = {}
for _, dose in liegen() do
	local x = `{math.round(dose.Position.X)}/{math.round(dose.Position.Y)}/{math.round(dose.Position.Z)}`
	assert(not orte[x], "Zwei Dosen auf derselben Marke")
	orte[x] = true
end
local p = welt.spieler("A", 0, 0)
welt.neu("Part", { Name = "LeftHand", CFrame = r.CFrame.new(1, 3, 0) }).Parent = p.Character
local alan = welt.neu("Model", { Name = "ChocoAlan" })
alan.PrimaryPart = welt.neu("Part", { CFrame = r.CFrame.new(60, 3, 20) })
alan.PrimaryPart.Parent = alan
alan.Parent = welt.workspace
dosen.schritt(0, alan, "Strom")

local vorn = r.Vector3.new(1, 0, 0)
dosen.befehl(p, "Werfen", vorn)
assert(#welt.gesendet == 0, "Ohne Dose geht kein Wurf")
local erste, zweite = liegen()[1], liegen()[2]
knoepfe[erste](p)
assert(p:GetAttribute("Dose") and #liegen() == cfg.Dosen.Anzahl - 1)
assert(p.Character.LeftHand:FindFirstChild("Blechdose"), "Die anderen sehen die Dose in der Hand")
knoepfe[zweite](p)
assert(#liegen() == cfg.Dosen.Anzahl - 1, "Man trägt nur eine")
-- Unsinn vom Bildschirm prallt ab
for _, falsch in { 5, "weg", r.Vector3.zero, vorn * 1000, r.Vector3.new(0 / 0, 0, 0), r.Vector3.new(math.huge, 0, 0) } do
	dosen.befehl(p, "Werfen", falsch)
end
dosen.befehl(p, "Werfen", nil)
bereit = false
dosen.befehl(p, "Werfen", vorn)
bereit = true
assert(p:GetAttribute("Dose") and #welt.gesendet == 0)
-- Ein gerader Wurf
dosen.befehl(p, "Werfen", vorn)
assert(not p:GetAttribute("Dose") and not p.Character.LeftHand:FindFirstChild("Blechdose"))
local wurf = welt.gesendet[1].daten
assert(#laerm == 0, "Lärm erst beim Aufprall")
welt.laufe(wurf.zeit + 0.1)
assert(#laerm == 1 and laerm[1].X > 35 and laerm[1].X < 70, "Weite: " .. laerm[1].X)
assert(math.abs(laerm[1].Y) < 0.1)
local weite = laerm[1].X
-- Nachschub, aber nie mehr als erlaubt
welt.laufe(cfg.Dosen.Nachschub + 1)
assert(#liegen() == cfg.Dosen.Anzahl)
-- Zu weit weg hört er nichts, gefangen verliert man die Dose
alan.PrimaryPart.CFrame = r.CFrame.new(400, 3, 0)
knoepfe[liegen()[1]](p)
dosen.befehl(p, "Werfen", vorn)
welt.laufe(3)
assert(#laerm == 1)
knoepfe[liegen()[1]](p)
dosen.gefangen(p)
assert(not p:GetAttribute("Dose"))
dosen.runde()
assert(#liegen() == cfg.Dosen.Anzahl)
welt.laufe(cfg.Dosen.Nachschub + 1)
assert(#liegen() == cfg.Dosen.Anzahl, "Nachschub der alten Runde kommt in die neue")
for _, text in { "Werfen", "Wirf sie weg, dann geht er dorthin.", "G: werfen. Er geht dorthin." } do
	local _, da = Sprache.franzoesisch(text)
	assert(da, text)
end
print(`{marken.DosenPlatz} Plätze für Dosen, gerader Wurf {math.floor(weite)} Studs, Alan hört den Aufprall.`)
