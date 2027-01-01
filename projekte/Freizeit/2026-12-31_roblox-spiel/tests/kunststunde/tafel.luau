-- Was der Server von den Handys annimmt, und dass die echte Zeichnung nie weitergegeben wird.
-- Start: lune run tests/kunststunde/tafel
local krakel = require("./krakel")
local welt = require("../attrappe").neu()
local r = require("@lune/roblox")
local Zahlen = welt.lade("src/shared/Kunststunde/Zahlen")
local Stift = welt.lade("src/shared/Kunststunde/Stift")
local Tafel = welt.lade("src/server/Kunststunde/Tafel")

local ort = r.Vector3.new(Zahlen.Tafel.X, Zahlen.Tafel.Y, Zahlen.Tafel.Z)
local gemalt, wunsch, drin, da = {}, "Sonne", true, {}
local tafel = Tafel.neu({
	ort = ort,
	darf = function()
		return drin
	end,
	wunsch = function()
		return wunsch
	end,
	schon = function(art)
		return da[art] == true
	end,
	gemalt = function(...)
		table.insert(gemalt, { ... })
	end,
})
local p = welt.spieler("Eins", -48, 6)
p:SetAttribute("Kreide", 6)
local function paket(art, nr)
	return Stift.packe(krakel.male(art, nr or 3), 800, 400)
end
local function male(was, pause)
	welt.zeit += pause or 1.1
	return tafel.male(p, was)
end

-- Richtig gemalt: kostet Kreide, und weiter geht nur der Name der Form
local e = male(paket("Sonne"))
assert(e.ok and e.art == "Sonne" and p:GetAttribute("Kreide") == 5)
assert(#gemalt == 1 and #gemalt[1] == 2 and gemalt[1][1] == p and gemalt[1][2] == "Sonne")
for k, v in e do
	assert(type(v) ~= "table", `Die Antwort enthält {k}`)
end

-- Tempo: höchstens eine pro Sekunde
assert(male(paket("Sonne"), 0.5).grund == "Tempo" and p:GetAttribute("Kreide") == 5)
assert(male(paket("Sonne"), 0.6).ok)

-- Abstand und Ort
p.Character.PrimaryPart.CFrame = r.CFrame.new(-48, 3, 25)
assert(male(paket("Sonne")).grund == "Fern")
p.Character.PrimaryPart.CFrame = r.CFrame.new(-48, 3, 6)
drin = false
assert(male(paket("Sonne")).grund == "Fern")
drin = true

-- Kaputte oder böse Pakete prallen ab und kosten nichts
local vorher, anzahl = p:GetAttribute("Kreide"), #gemalt
local zuViele, lang, striche = {}, {}, {}
for i = 1, 130 do
	zuViele[i] = i
end
for i = 1, 100000 do
	lang[i] = { 1, 1 }
end
for i = 1, 17 do
	striche[i] = { 0, 0, 900, 900 }
end
for name, boese in
	{
		Nichts = false,
		Text = "Sonne",
		Zahl = 5,
		Leer = {},
		ZuVielePunkte = { zuViele },
		Riesig = lang,
		ZuVieleStriche = striche,
		Ungerade = { { 1, 2, 3 } },
		Woerter = { { "a", "b", "c", "d" } },
		NaN = { { 0 / 0, 0 / 0, 100, 100, 200, 200, 300, 300, 400, 400, 500, 500 } },
		Unendlich = { { math.huge, 0, 100, 100, 200, 200, 300, 300, 400, 400, 500, 500 } },
		Minus = { { -5, 0, 100, 100, 200, 200, 300, 300, 400, 400, 500, 500 } },
		Tiefer = { { { 1 }, { 2 } } },
		Gemischt = { { 1, 2 }, "x" },
	}
do
	local a = male(boese)
	assert(a.grund == "Kaputt", `{name}: {a.grund}`)
end
assert(male({ { 500, 500, 502, 502, 503, 503, 504, 504, 505, 505, 506, 506 } }).grund == "Klein")
assert(p:GetAttribute("Kreide") == vorher and #gemalt == anzahl)

-- Zweimal daneben: Die gerade nötige Form erscheint blass
local unfug = Stift.packe(krakel.unfug(3), 800, 400)
wunsch = "Bruecke"
e = male(unfug)
assert(e.grund == "Unklar" and e.hilfe == nil)
e = male(unfug)
assert(e.grund == "Unklar" and e.hilfe == "Bruecke")
assert(male(paket("Bruecke")).ok)
assert(male(unfug).hilfe == nil, "Nach einem Treffer beginnt das Zählen neu")

-- Kreide: Nötiges geht immer, alles andere nur mit genug Kreide
p:SetAttribute("Kreide", 0)
wunsch = "Tuer"
e = male(paket("Sonne"))
assert(e.grund == "Kreide" and e.art == "Sonne")
assert(male(paket("Tuer")).ok and p:GetAttribute("Kreide") == 0)
-- Was es schon gibt, kostet nichts
p:SetAttribute("Kreide", 6)
da.Tuer = true
assert(male(paket("Tuer")).grund == "Schon" and p:GetAttribute("Kreide") == 6)
-- Antippen in der Leiste
tafel.hilf(p, "Strichmann")
tafel.hilf(p, {})
tafel.hilf(p, "Quatsch")
assert(male(paket("Strichmann")).art == "Strichmann")
print("Tafel geprüft: Tempo, Abstand, Punkte, böse Pakete, Hilfe, Kreide. Nach außen geht nur der Name der Form.")
