-- Die Regeln der Nacht einzeln: Bälle, Korb, schwarze Karte, Türen, Verstecke, Gefangene, Flucht und Unsinn vom Handy.
local r = require("@lune/roblox")
local Welt = require("./welt")
local V = r.Vector3.new
local flach = V(1, 0, 1)

local function neu(namen)
	math.randomseed(5)
	local s = Welt.neu(namen, { ersatz = true, fehlt = "Rad" })
	s.start()
	s.r = s.runde.runde()
	function s.weg() -- Hasan bleibt weg und hat auch keine Ideen
		s.r.hasan.ruhe(9999)
		s.r.hasan.zuletzt = 1e12
	end
	function s.stell(p, x, z, blick)
		s.setze(p, V(x, 3, z), blick or V(0, 0, 1))
	end
	function s.druck(p, was)
		s.laufe(0.3)
		assert(p:GetAttribute("Aktion") == was, `{was} erwartet, Knopf zeigt „{p:GetAttribute("Aktion")}“`)
		s.sage(p, "Druck", was)
		s.laufe(0.1)
	end
	function s.ball(p)
		for _, ort in s.r.baelle.orte() do
			s.stell(p, ort.X, ort.Z)
			s.druck(p, "Ball")
			return
		end
	end
	function s.kam(name, art)
		for _, g in s.post do
			if g.name == name and (not art or g.daten.art == art or g.daten.name == art) then
				return true
			end
		end
		return false
	end
	s.weg()
	s.laufe(0.2)
	return s
end

-------------------------------------------------- Bälle und Korb
local s = neu({ "A", "B" })
local a, b = s.leute[1], s.leute[2]
s.stell(b, -30, 62)
s.ball(a)
s.ball(a)
assert(a:GetAttribute("Baelle") == 2)
local ort = s.r.baelle.orte()[1]
s.stell(a, ort.X, ort.Z)
s.laufe(0.3)
assert(a:GetAttribute("Aktion") ~= "Ball", "Mehr als zwei Bälle")
s.stell(a, 58, 34)
s.druck(a, "Korb")
assert(s.a("Korb") == 2 and a:GetAttribute("Baelle") == 0)
-- Unsinn vom Handy
for _, x in { 1, "x", V(0, 0, 0), V(0 / 0, 0, 0), V(0, 0, -500), {} } do
	for _, n in { "Werfen", "Druck", "Halten", "Figur", "Rennen", "Bereit", "Quatsch", "Karte" } do
		s.sage(a, n, x)
	end
end
s.sage(a, "Rennen", false)
s.sage(a, "Druck", "Chip")
s.sage(a, "Druck", "Tor")
s.laufe(0.5)
assert(s.a("Phase") == "Nacht" and s.a("Chip") == "")

-------------------------------------------------- Schwarze Karte zu zweit
assert(
	s.laufe(60, function()
		return s.a("KarteBei") ~= ""
	end),
	"Keine Karte"
)
s.weg()
local wer, anderer = a, b
if b:GetAttribute("Karte") then
	wer, anderer = b, a
end
s.stell(wer, 0, 30)
s.stell(anderer, 30, 30)
s.laufe(3)
assert(wer:GetAttribute("Aktion") ~= "Karte", "Zu weit weg")
s.stell(anderer, 5, 30)
s.druck(wer, "Karte")
assert(anderer:GetAttribute("Karte") and not wer:GetAttribute("Karte") and s.a("KarteBei") == anderer.Name)
s.laufe(1)
assert(anderer:GetAttribute("Aktion") ~= "Karte", "Karte sofort zurück")
s.laufe(5.5)
s.druck(anderer, "Karte")
assert(wer:GetAttribute("Karte"))
-- Mit der Karte kann man sich nicht verstecken, aber die Türen gehen auf
s.stell(wer, -35, 64, V(0, 0, -1))
s.laufe(0.3)
assert(wer:GetAttribute("Aktion") ~= "Verstecken")
local tuer = s.karte.Geisterbahn.Geheimtuer1
s.stell(anderer, -79, 20)
s.laufe(0.5)
assert(tuer.Tuer.CanCollide and not tuer:GetAttribute("Offen"))
s.stell(anderer, 20, 20)
s.stell(wer, -79, 20)
s.laufe(0.3)
assert(not tuer.Tuer.CanCollide and tuer:GetAttribute("Offen") and s.kam("Tuer"), "Tür bleibt zu")
s.stell(wer, -20, 20)
s.laufe(3)
assert(tuer.Tuer.CanCollide, "Tür bleibt offen")
-- Wer sie behält, bekommt einen Ball
local hatte = wer:GetAttribute("Baelle")
assert(s.laufe(40, function()
	return s.a("KarteBei") == ""
end))
assert(s.kam("Karte", "verbrannt") and wer:GetAttribute("Baelle") == hatte + 1)

-------------------------------------------------- Gefangen und gerettet
local function fange(x, p)
	x.r.hasan.zeig(r.CFrame.new(p.Character.PrimaryPart.Position * flach), "Winken", 0.01)
	local st
	for _, q in x.leute do
		st = q == p and q or st
	end
	x.r.fange(st)
	x.laufe(0.2)
	x.weg()
end
s.stell(a, 0, 30)
s.stell(b, 20, 30)
fange(s, a)
assert(a:GetAttribute("Gefangen") and a:GetAttribute("Figur") > 0 and a.Character.PrimaryPart.Anchored)
assert((s.ort(a) - V(58, 3, -62)).Magnitude < 12, "Sitzt nicht im Zelt")
local nr = a:GetAttribute("Figur")
s.sage(a, "Figur", 1)
s.laufe(0.1)
assert(a:GetAttribute("Figur") ~= nr)
s.druck(a, "Klappern")
assert(s.kam("Klappern"))
s.stell(b, 56, -56, V(0, 0, -1))
s.laufe(0.3)
assert(b:GetAttribute("Aktion") == "Retten")
s.sage(b, "Halten", true)
s.laufe(1.5)
assert(a:GetAttribute("Gefangen") and b:GetAttribute("Hilfe") > 0.3)
s.sage(b, "Halten", false)
s.laufe(0.3)
assert(b:GetAttribute("Hilfe") == 0)
s.sage(b, "Halten", true)
s.laufe(3.3)
assert(not a:GetAttribute("Gefangen") and not a.Character.PrimaryPart.Anchored and a:GetAttribute("Leben") == 3)
-- Von allein nach 20 Sekunden
fange(s, a)
s.stell(b, 0, 60)
s.laufe(18)
assert(a:GetAttribute("Gefangen"))
s.laufe(3)
assert(not a:GetAttribute("Gefangen"))
-- Alle zugleich gefangen kostet ein Leben, beim dritten Mal ist Schluss
for leben = 2, 0, -1 do
	s.r.karte.verliere()
	s.weg()
	fange(s, a)
	fange(s, b)
	s.laufe(0.2)
	assert(b:GetAttribute("Leben") == leben, "Leben")
	if leben > 0 then
		s.laufe(4.3)
		assert(not a:GetAttribute("Gefangen") and not b:GetAttribute("Gefangen"))
	end
end
assert(s.a("Phase") == "Ende" and not s.a("Gut") and s.geschafft[1] == false)
assert(not a.Character.PrimaryPart.Anchored, "Nach der Runde noch fest")
s.laufe(3.2)
s.sage(a, "Nochmal")
s.laufe(0.5)
assert(s.a("Phase") == "Ankunft" and s.a("Runde") == 2 and s.a("Korb") == 0 and a:GetAttribute("Leben") == 3)

-------------------------------------------------- Allein: Pappfigur, Versteck, Flucht
s = neu({ "A" })
a = s.leute[1]
assert(s.laufe(60, function()
	return a:GetAttribute("Karte") == true
end))
s.weg()
s.laufe(2.6)
local figur = s.runde.figuren[5]
s.stell(a, figur.ort.X + 3, figur.ort.Z)
s.druck(a, "Karte")
assert(s.kam("Karte", "figur") and s.a("KarteBei") == "")
s.laufe(0.5)
assert(s.kam("Ton", "Umfallen"), "Figur fällt nicht")
s.weg()
-- Versteck: Hasan steht davor. Wer die Luft anhält, bleibt unentdeckt
local spind = s.runde.spinde[1]
for _, x in s.runde.spinde do
	spind = ((x.ort - x.vorn) * flach).Magnitude < 5 and x or spind -- zwei stehen schräg hinter Kisten
end
local function hinein()
	s.r.karte.verliere()
	s.r.karte.stelle(1e9)
	s.weg()
	s.stell(a, spind.vorn.X, spind.vorn.Z)
	s.druck(a, "Verstecken")
	assert(a:GetAttribute("Versteckt"))
end
for _, haelt in { true, false } do
	spind.sperre = 0
	hinein()
	local h = s.r.hasan
	h.probe(spind.vorn)
	assert(
		s.laufe(12, function()
			return a:GetAttribute("Lauscht") == true
		end),
		"Hasan lauscht nicht"
	)
	assert(a:GetAttribute("Aktion") == "Luft" or s.laufe(0.2) or a:GetAttribute("Aktion") == "Luft")
	s.sage(a, "Halten", haelt)
	s.laufe(4.2)
	assert(
		(a:GetAttribute("Gefangen") == true) == not haelt,
		haelt and "Trotz Luft anhalten entdeckt" or "Nicht entdeckt"
	)
	s.weg()
	if haelt then
		s.druck(a, "Raus")
		assert(not a:GetAttribute("Versteckt"))
	end
end
s.laufe(5)
assert(not a:GetAttribute("Gefangen") and a:GetAttribute("Leben") == 2)
-- Zu lange im Versteck geht nicht
spind.sperre = 0
hinein()
s.laufe(21)
assert(not a:GetAttribute("Versteckt"), "Ewig im Versteck")
-- Der Rest der Nacht
s.weg()
while s.a("Korb") < s.a("KorbZiel") do
	if a:GetAttribute("Karte") then
		s.r.karte.verliere()
		s.weg()
	end
	s.ball(a)
	s.stell(a, 58, 34)
	s.druck(a, "Korb")
end
assert(s.a("Bude") == "Offen")
while s.a("Bude") == "Offen" do
	s.stell(a, 58, 34)
	s.sage(a, "Werfen", V(0, 0.2, -1).Unit)
	s.laufe(0.1)
end
s.stell(a, 20, 0)
s.laufe(0.3)
s.stell(a, 58, 34)
s.druck(a, "Chip")
assert(s.a("Phase") == "Nacht" and s.a("Chip") == "" and s.a("Chips") == 1)
-- Kurz bleiben alle Fahrgeschäfte zu, dann steigt man ein
s.stell(a, -38, 46)
s.laufe(0.3)
assert(s.a("Scooter") == "Offen" and a:GetAttribute("Aktion") == "", "Fahrgeschäft sofort nach dem Chip offen")
for i, fahrt in { "Scooter", "Geist" } do
	s.r.zuBis = 0
	s.r.karte.verliere()
	s.r.karte.stelle(1e9)
	s.weg()
	local ort = s.welt.lade("src/shared/Kirmes/Jagd").FAHRTEN[fahrt].ort
	s.stell(a, ort[1], ort[2])
	s.druck(a, fahrt .. "Rein")
	s.r.karte.stelle(s.welt.zeit - 99)
	assert(a:GetAttribute("Fahrt") == fahrt and a:GetAttribute("Aktion") == "")
	s.laufe(30)
	assert(a:GetAttribute("Karte") == false, "Karte während der Fahrt")
	s.laufe(21)
	assert(a:GetAttribute("Fahrt") == "" and s.a(fahrt) == "Fertig" and s.a("Chip") == "Liegt")
	s.druck(a, "Chip")
	assert(s.a("Chips") == i + 1)
end
assert(s.a("Rad") == "Aus")
s.stell(a, 0, 76)
s.laufe(3.5)
assert(s.a("Phase") == "Finale" and not a:GetAttribute("Draussen"), "Ohne Schlüssel hinaus")
s.stell(a, 0, 14)
s.laufe(11)
assert(s.a("Phase") == "Flucht" and s.a("TorSeit"))
s.weg()
local sperre = s.welt.workspace.KirmesSpiel.Torsperre
s.stell(a, 0, 76)
s.laufe(5)
assert(sperre.CanCollide and not a:GetAttribute("Draussen"), "Tor zu früh offen")
s.laufe(8.5)
assert(not sperre.CanCollide and a:GetAttribute("Draussen") and s.a("Phase") == "Ende" and s.a("Gut"))
assert(s.geschafft[1] == true)

-------------------------------------------------- Mitten in der Runde gehen
s = neu({ "A", "B", "C" })
a, b = s.leute[1], s.leute[2]
fange(s, a)
s.geht(a)
s.ball(b)
s.geht(b)
s.laufe(2)
assert(s.a("Phase") == "Nacht")
fange(s, s.leute[1])
s.laufe(5)
assert(not s.leute[1]:GetAttribute("Gefangen"))
s.geht(s.leute[1])
s.laufe(2)
s.kommt("D")
s.laufe(1)
assert(s.a("Phase") == "Ankunft", "Neue Gruppe bekommt keine Runde")
-------------------------------------------------- Ereignisse: Stromausfall, leere Kirmes, falsche Hasans
s = neu({ "A", "B" })
a = s.leute[1]
s.stell(a, 0, 40)
s.stell(s.leute[2], 6, 40)
local function kommt(art)
	s.r.karte.verliere()
	s.weg()
	s.r.ereignis.erzwinge(art)
	s.laufe(0.2)
	assert(s.r.ereignis.art() == art, art .. " kommt nicht")
end
kommt("Strom")
assert(s.a("Strom") > s.welt.zeit)
s.r.ereignis.abbruch()
assert(s.a("Strom") == 0)
kommt("Leer")
assert(s.runde.figuren[3].teil.Position.Y < -30)
s.r.karte.verliere()
s.laufe(9.2)
local nah = 0
for _, f in s.runde.figuren do
	nah += f.teil.Position.Y > 0 and (f.teil.Position * flach - V(0, 0, 40)).Magnitude < 30 and 1 or 0
end
assert(nah >= 8, "Die Pappfiguren kommen nicht wieder")
s.r.ereignis.abbruch()
for _, f in s.runde.figuren do
	assert((f.teil.Parent:GetPivot().Position - f.ruhe.Position).Magnitude < 0.01, "Figur steht falsch")
end
kommt("Puppen")
local da = {}
for _, m in s.welt.workspace.KirmesSpiel:GetChildren() do
	if m.Name == "Hasanpuppe" and m:GetAttribute("Da") then
		table.insert(da, m:GetAttribute("Lage").Position)
	end
end
assert(#da >= 3 and s.r.hasan.modus() == "Buehne", "Zu wenige Puppen")
assert(s.r.ereignis.treffer(da[1]), "Ball trifft die Puppe nicht")
assert(
	s.r.ereignis.treffer(s.r.hasan.ort + V(0, 3, 0)) and s.r.hasan.modus() == "Benommen",
	"Der echte bleibt verborgen"
)
s.laufe(0.2)
assert(s.r.ereignis.art() == nil)
print(
	"Regeln: Bälle, Karte, Türen, Verstecke, Gefangene, drei Fahrten, Finale, Flucht, Ereignisse, Weggehen und Unsinn vom Handy in Ordnung"
)
