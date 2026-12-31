-- Batterie: hält etwa drei Minuten, nie ganz dunkel, verbraucht nur beim Leuchten, neue liegen bereit.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local Akku = require("../src/shared/Akku")
local Sprache = require("../src/shared/Sprache")
local zahlen = cfg.Batterie
assert(Akku.staerke(100, zahlen) == 1 and Akku.staerke(zahlen.Schwach, zahlen) == 1)
assert(Akku.staerke(0, zahlen) == zahlen.Rest and zahlen.Rest >= 0.2, "Leer darf nie blind heißen")
for s = 1, 100 do
	assert(Akku.staerke(s, zahlen) >= Akku.staerke(s - 1, zahlen))
end
local plaetze = 0
for _, p in r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik:GetDescendants() do
	plaetze += p:HasTag("BatteriePlatz") and 1 or 0
end
assert(plaetze >= zahlen.Anzahl + 2, "Zu wenige Plätze für Batterien")

local welt = require("./attrappe").neu()
local karte = welt.neu("Model", { Name = "Fabrik" })
karte.Parent = welt.workspace
for i = 1, 8 do
	welt.neu("Part", { CFrame = r.CFrame.new(i * 20, 0.5, 30) }, { "BatteriePlatz" }).Parent = karte
end
local batterie = welt.lade("src/server/Batterie")
local nehmen = {}
batterie.start({
	map = karte,
	prompt = function(teil, name, tat, fn)
		nehmen[teil] = function(p)
			fn(p, {})
		end
		for _, text in { name, tat } do
			local _, da = Sprache.franzoesisch(text)
			assert(da, text)
		end
	end,
})
batterie.runde()
local function eine()
	for _, o in karte:GetChildren() do
		if o.tags.Batterie then
			return o
		end
	end
	error("Keine Batterie da")
end
local p = welt.spieler("A", 0, 0)
batterie.zurueck(p)
local function warte(sekunden)
	for _ = 1, math.round(sekunden / 0.15) do
		batterie.schritt(0.15)
	end
end
batterie.befehl(p, "LampeAn", true)
warte(50)
assert(p:GetAttribute("Batterie") == 100, "Ohne Lampe kein Verbrauch")
p:SetAttribute("Lampe", true)
nehmen[eine()](p)
assert(eine().Parent, "Volle Lampen nehmen keine Batterie")
warte(zahlen.Haltbar / 2)
assert(math.abs(p:GetAttribute("Batterie") - 50) <= 1)
batterie.befehl(p, "LampeAn", false)
warte(60)
batterie.befehl(p, "LampeAn", true)
p:SetAttribute("Versteckt", true)
warte(60)
p:SetAttribute("Versteckt", false)
assert(math.abs(p:GetAttribute("Batterie") - 50) <= 1, "Aus oder im Spind spart Strom")
p:SetAttribute("DunkelBis", welt.zeit + 8)
warte(8)
assert(math.abs(p:GetAttribute("Batterie") - 50) <= 1, "Hat der Geist die Lampe ausgemacht, spart sie Strom")
p:SetAttribute("DunkelBis", nil)
warte(zahlen.Haltbar)
assert(p:GetAttribute("Batterie") == 0)
local gefunden = eine()
nehmen[gefunden](p)
assert(p:GetAttribute("Batterie") == 100 and not gefunden.Parent)
batterie.weg(p)
batterie.schritt(0.15)
for _, text in { "Batterie leer. Such eine neue!", "Die Batterie wird schwach." } do
	local _, da = Sprache.franzoesisch(text)
	assert(da, text)
end
print(`Batterie hält {zahlen.Haltbar} Sekunden, {plaetze} Fundorte, Restlicht {zahlen.Rest * 100} %.`)
