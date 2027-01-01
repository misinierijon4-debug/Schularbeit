-- Was schiefgehen kann: gefälschte Nachrichten, Abstürze, Aussteiger, Nachzügler, neue Figuren. Nichts davon darf die Runde aufhalten.
-- Start: lune run tests/nachsitzen/stoerung
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local Welt = require("./welt")
local V = r.Vector3.new

local s = Welt.neu({ "Eins", "Zwei", "Drei" })
local p, q, d = s.leute[1], s.leute[2], s.leute[3]
local remote, map, mathe = s.remote, s.map, s.spiel.mathe
local function post(wer, ...)
	remote.OnServerEvent.feuere(wer, ...)
end

------------------------------------------------------------------ Film: Abstimmung, und ein stummes Handy hält niemanden auf
s.laufe(3)
assert(s.a("Phase") == "Ankunft" and s.fest(p))
post(p, "Weiter")
post(p, "Weiter")
post(q, "Weiter")
s.laufe(1)
assert(s.a("Phase") == "Ankunft", "Erst wenn alle wollen, endet der Film früher")
post(p, "Malen", "Unsinn")
post(p, "Nochmal")
post(p, "Hilfe", {})
s.laufe(50)
assert(s.a("Phase") == "Stunde" and not s.fest(p), "Der Film endet auch ohne das dritte Handy")

------------------------------------------------------------------ Eingeschlossen: Die Türen von 1a sind in der Kunststunde zu
for _, o in map["Klassenzimmer 1a"]:GetDescendants() do
	if o:GetAttribute("Art") == "Tuer" then
		assert(o:GetAttribute("Offen") == false, "Eine Tür von 1a steht offen")
		assert(not o.ProximityPrompt.Enabled)
	end
end
local fertig = false
for _, wert in { 0 / 0, math.huge, -1, "x" } do
	post(p, "Malen", wert)
	post(p, "Hilfe", wert)
	post(p, wert, wert)
end
local Spieler = require("./spieler")
local leute = { Spieler.neu(s, p, "gut"), Spieler.neu(s, q, "gut") }
-- Der Dritte steht nur herum, auch in der Pause
s.laufe(300, function()
	for _, b in leute do
		b.schritt()
	end
	fertig = fertig or s.a("Phase") == "Film"
	return s.a("Phase") == "Pause"
end)
assert(fertig and s.a("Phase") == "Pause")
local seit = s.welt.zeit
s.laufe(60, function()
	for _, b in leute do
		b.schritt()
	end
	return s.a("Phase") == "Mathe"
end)
assert(
	s.a("Phase") == "Mathe" and s.welt.zeit - seit <= s.Zahlen.Pause.Dauer + 1,
	"Nachzügler halten nicht länger als die Pause auf"
)
assert(s.ort(d).Y > 20, "Der Nachzügler steht oben")

------------------------------------------------------------------ Flur: Der Server glaubt nichts
local schritt = mathe.roan.schritt
mathe.roan.schritt = function() end
-- Eine bestimmte Aufgabe, und eine bestimmte Rolle für p
local function stelle(art, rolle)
	mathe.wunschart = art
	for _ = 1, 2 do
		mathe.neueRunde()
		if p:GetAttribute("Rolle") == rolle then
			return
		end
	end
	error("Rolle " .. tostring(p:GetAttribute("Rolle")))
end
local function halte(wer, knopf, dauer)
	knopf.PromptButtonHoldBegan.feuere(wer)
	s.laufe(dauer)
	knopf.Triggered.feuere(wer)
	s.laufe(0.3)
end
-- Wagen: Nur das Auge wischt, nur die Hand schiebt
stelle("Wagen", "Hand")
s.setze(d, V(0, 21.2, 27), V(0, 0, 1))
local function punkt(weit)
	local ort, richtung = s.Weg.ring(s.a("WagenAb") + s.a("WagenDreh") * weit)
	return ort, richtung * s.a("WagenDreh")
end
local ort, richtung = punkt(0)
local hinten = ort - richtung * s.Zahlen.Wagen.Hinten + V(0, 3.2, 0)
s.setze(q, hinten, richtung)
s.laufe(1)
assert(s.a("WagenS") == 0, "Das Auge kann nicht schieben")
s.setze(q, V(0, 21.2, -27), V(0, 0, 1))
s.setze(p, hinten, -richtung)
s.laufe(1)
assert(s.a("WagenS") == 0, "Rückwärts schiebt niemand")
s.setze(p, hinten, richtung)
s.laufe(1)
assert(s.a("WagenS") > 3, "Die Hand schiebt")
local falle
for _, o in map.Mathebilder:GetChildren() do
	falle = falle or o.Name == "Falle" and o or nil
end
s.setze(p, falle.Position + V(0, 1.5, 0), V(0, 0, 1))
halte(p, falle.ProximityPrompt, 2.1)
assert(falle.Parent, "Die Hand darf nicht wischen")
s.setze(q, falle.Position + V(0, 1.5, 0), V(0, 0, 1))
halte(q, falle.ProximityPrompt, 1)
assert(falle.Parent, "Eine Sekunde reicht nicht")
halte(q, falle.ProximityPrompt, 2.1)
assert(not falle.Parent, "Das Auge wischt")
-- Augen: falsche Richtungen, zu schnelle Würfe, geschlossene Augen
stelle("Augen", "Hand")
local nr1
for k = 1, 4 do
	nr1 = nr1 or s.a("Auge" .. k) and k or nil
end
local cf = s.Weg.AUGEN[nr1]
local function vor(wer, seit)
	local o = s.Weg.boden((cf * r.CFrame.new(seit, 0, 8)).Position) + V(0, 3.2, 0)
	s.setze(wer, o, ((cf.Position - o) * V(1, 0, 1)).Unit)
end
vor(p, 4)
for _, wert in { 1, "x", V(0, 0, 0), V(0 / 0, 0, 0), V(math.huge, 0, 0), {} } do
	post(p, "Wurf", wert)
end
local function wirf(wer)
	post(wer, "Wurf", (cf.Position - s.ort(wer) - V(0, 1.6, 0)).Unit)
end
wirf(p)
assert(s.a("Auge" .. nr1) == "zu", "Ein geschlossenes Auge trifft man nicht")
vor(q, -2)
s.laufe(1.5)
assert(s.a("Auge" .. nr1) == "auf", "Der Blick des Freundes öffnet es")
wirf(q)
assert(s.a("Auge" .. nr1) == "auf", "Das Auge kann nicht werfen")
wirf(p)
assert(s.a("Auge" .. nr1) == "aus" and s.a("AugenRest") == 2, "Getroffen")
-- Gang: Die Hand malt die Tür, geht aber nicht selbst hindurch. Drinnen öffnet nur die Brücke an der richtigen Tafel den Weg
stelle("Gang", "Hand")
local function male(wer, k, form)
	s.setze(wer, s.Weg.davor(k) + V(0, 3.2, 0), V(0, 0, 1))
	s.druecke(s.tafel(k).ProximityPrompt, wer)
	s.laufe(1.5)
	return s.sende(wer, form)
end
assert(not (male(q, 2, "Tuer") or {}).ok, "Das Auge kann die Tür nicht malen")
assert(male(p, 2, "Tuer").ok and s.a("MaltuerNr") == 2)
s.druecke(s.tafel(2).ProximityPrompt, p)
s.laufe(0.3)
assert(not p:GetAttribute("Innen"), "Die Hand bleibt draußen")
s.setze(q, s.Weg.davor(2) + V(0, 3.2, 0), V(0, 0, 1))
s.druecke(s.tafel(2).ProximityPrompt, q)
s.laufe(0.3)
assert(q:GetAttribute("Innen") and s.ort(q).Y < -50 and not s.a("MaltuerNr"))
s.setze(q, V(27, s.ort(q).Y, 0), V(1, 0, 0))
s.laufe(0.3)
assert(s.ort(q).X < 6, "Ohne Brücke kommt auch hier niemand hinüber")
s.setze(q, V(18, s.ort(q).Y, 0), V(1, 0, 0))
s.druecke(map.Kreidewelt.Klopfstelle.ProximityPrompt, q)
local laut = s.a("KlopfNr")
assert(laut, "Draußen klopft es")
assert(male(p, laut % 8 + 1, "Bruecke").ok and not s.a("Strafbruecke"), "An der falschen Tafel hilft die Brücke nicht")
s.laufe(1)
local stand = s.a("Richtig")
assert(male(p, laut, "Bruecke").ok and s.a("Strafbruecke"))
s.setze(q, V(s.Zahlen.Strafe.Fenster + 1, s.ort(q).Y, 0), V(1, 0, 0))
s.laufe(0.3)
assert(not q:GetAttribute("Innen") and s.ort(q).Y > 18 and s.a("Richtig") == stand + 1, "Gemeinsam geschafft")
s.laufe(3)
-- Das falsche Bild: q sieht und zeigt, p und d malen
stelle("Bild", "Hand")
local function finde(ja, nicht)
	for nr = 1, 8 do
		local f, art = s.bildfalsch(nr)
		if f == ja and art ~= nicht then
			return nr, art
		end
	end
	error("Kein Bild")
end
local nr, art = finde(true)
local function davor(wer, k)
	s.setze(wer, s.Weg.davor(k) + V(0, 3.2, 0), V(0, 0, 1))
end
-- ohne geöffnete Tafel, zu schnell, aus der Ferne, an der falschen Tafel geöffnet
davor(p, nr)
assert(s.sende(p, art).grund == "Fern", "Ohne Tafel geht nichts")
s.laufe(1)
s.druecke(s.tafel(nr).ProximityPrompt, p)
s.laufe(0.5)
assert(not s.sende(p, art).ok, "Schneller als ein Mensch malen kann")
s.laufe(2)
davor(p, (nr + 3) % 8 + 1)
assert(s.sende(p, art).grund == "Fern", "Weggelaufen")
s.druecke(s.tafel(nr).ProximityPrompt, p) -- steht gar nicht dort
davor(q, nr)
s.laufe(1)
-- Nach dem Gong gilt die alte Zeichnung nicht mehr
s.druecke(s.tafel(nr).ProximityPrompt, p)
davor(p, nr)
s.laufe(0.3)
s.druecke(s.tafel(nr).ProximityPrompt, p)
davor(d, nr)
s.druecke(s.tafel(nr).ProximityPrompt, d)
s.laufe(1.5)
assert(s.sende(d, art).grund == "Zeigen", "Ohne Zeigen malt niemand")
s.druecke(s.tafel(nr).ProximityPrompt, q)
assert(s.a("Markiert") == nr and not s.sende(q, art).ok, "Das Auge zeigt, malt aber nicht")
s.laufe(1.5)
assert(s.sende(d, art).ok)
local vorher = s.a("Richtig")
if not s.a("Gong") then -- zu dritt sind zwei Bilder falsch
	local k, form = finde(true)
	davor(q, k)
	davor(d, k)
	s.laufe(0.3)
	s.druecke(s.tafel(k).ProximityPrompt, q)
	s.druecke(s.tafel(k).ProximityPrompt, d)
	s.laufe(1.5)
	assert(s.sende(d, form).ok)
end
assert(s.a("Gong") and s.a("Richtig") == stand + 2, `Zwei Bilder gerichtet, {vorher} -> {s.a("Richtig")}`)
assert(s.sende(p, art).grund == "Schon", "Zu spät gemalt schadet nicht")
s.laufe(3)
assert(not s.a("Gong"))

------------------------------------------------------------------ Erwischt: befreien nur mit drei echten Sekunden
mathe.roan.schritt = schritt
local function erwische(wer)
	-- Roan steht neben ihm, die anderen sind weit weg
	s.laufe(60, function()
		for _, x in s.leute do
			if x ~= wer and x.Parent and x:GetAttribute("Straft") ~= true and not s.fest(x) then
				s.setze(x, V(0, 21.2, 27), V(0, 0, 1))
			end
		end
		if not s.fest(wer) and not wer:GetAttribute("Straft") then
			local wo = mathe.roan.ort()
			if (wo - V(0, 18, 27)).Magnitude > 30 then
				s.setze(wer, wo + V(0, 3.2, 0) + (V(0, 0, 0) - wo * V(1, 0, 1)).Unit * -1, V(0, 0, 1))
			end
		end
		return wer:GetAttribute("Straft") == true
	end)
	assert(wer:GetAttribute("Straft"), wer.Name .. " wurde nicht erwischt")
end
erwische(d)
assert(s.ort(d).Y < -50 and s.a("Gefangen") == 1)
mathe.roan.schritt = function() end
local figur = map.Mathebilder.Kreidefigur
local knopf = figur.Griff.ProximityPrompt
s.setze(q, figur.Griff.Position + V(1, 0, 1), V(0, 0, 1))
s.laufe(0.3)
knopf.Triggered.feuere(q)
assert(d:GetAttribute("Straft"), "Ohne Halten geht es nicht")
s.laufe(0.5)
knopf.PromptButtonHoldBegan.feuere(q)
s.laufe(1)
knopf.Triggered.feuere(q)
assert(d:GetAttribute("Straft"), "Eine Sekunde reicht nicht")
s.laufe(0.5)
knopf.PromptButtonHoldBegan.feuere(q)
s.laufe(3.1)
knopf.Triggered.feuere(q)
assert(not d:GetAttribute("Straft") and s.ort(d).Y > 18 and s.a("Gefangen") == 0, "Befreit")
-- Ohne Brücke kommt niemand hinüber, auch nicht mit Gewalt
mathe.roan.schritt = schritt
erwische(d)
mathe.roan.schritt = function() end
s.setze(d, V(27, s.ort(d).Y, 0), V(1, 0, 0))
s.laufe(0.3)
assert(s.ort(d).X < 6 and d:GetAttribute("Straft"), "Durch das Loch geschummelt")
assert(not s.sende(d, "Bruecke").ok)

------------------------------------------------------------------ Aussteigen mitten in der Strafe und mitten im Griff
s.welt.geht(d)
table.remove(s.leute, 3)
s.laufe(0.3)
assert(s.a("Gefangen") == 0 and not map.Mathebilder:FindFirstChild("Kreidefigur"), "Die Figur bleibt zurück")
mathe.roan.schritt = schritt
s.laufe(60, function()
	if not s.fest(p) then
		s.setze(p, mathe.roan.ort() + V(0, 3.2, 1), V(0, 0, 1))
	end
	s.setze(q, V(0, 21.2, -27), V(0, 0, 1))
	return p:GetAttribute("Gegriffen") == true
end)
assert(p:GetAttribute("Gegriffen"))
s.welt.geht(p)
table.remove(s.leute, 1)
s.laufe(3)
assert(s.a("Phase") == "Mathe" and s.a("Gefangen") == 0)

------------------------------------------------------------------ Neue Figur, Sturz, neuer Mitspieler
mathe.roan.schritt = function() end
local function neueFigur(wer)
	local alt = wer.Character
	local neu = alt:Clone()
	neu.PrimaryPart.Anchored = false
	neu.PrimaryPart.CFrame = r.CFrame.new(0, 3, 0)
	neu.Parent = s.welt.workspace
	alt:Destroy()
	wer.Character = neu
end
neueFigur(q)
s.laufe(0.3)
assert(s.ort(q).Y > 18, "Wer neu erscheint, steht wieder im Flur")
assert(q.Character:FindFirstChildOfClass("Humanoid").WalkSpeed == 13)
s.setze(q, V(0, -40, 0), V(0, 0, 1))
s.laufe(0.3)
assert(s.ort(q).Y > 18, "Niemand fällt aus der Welt")
local neuer = s.welt.spieler("Neu", -50, 20)
table.insert(s.leute, neuer)
s.laufe(0.3)
assert(s.ort(neuer).Y > 18 and neuer:GetAttribute("Kreide") == 6, "Wer später kommt, macht mit")

------------------------------------------------------------------ Lärm lockt ihn, Strichmännchen auch
local ecke = mathe.roan.ort()
mathe.roan.schritt = schritt
for _, x in s.leute do
	s.setze(x, V(0, 3.2, 40), V(0, 0, 1))
end
s.laufe(1)
ecke = mathe.roan.ort()
local laerm = ecke + (V(0, 18, 0) - ecke) * V(0.6, 0, 0)
mathe.roan.laerm(laerm, 1)
s.laufe(0.5)
assert(s.a("RZustand") == "Suche" or s.a("RZustand") == "Streife", s.a("RZustand"))

------------------------------------------------------------------ Alle weg: Der Server läuft ohne Fehler weiter
for _, x in table.clone(s.leute) do
	s.welt.geht(x)
end
s.laufe(5)

------------------------------------------------------------------ Die beiden Startdateien finden alles, was sie brauchen
do
	local w = Welt.neu({ "Eins" })
	local welt, gestartet = w.welt, {}
	welt.ersetze("src/server/Ankunft", { warte = function() end })
	for _, seite in { "server", "client" } do
		welt.ersetze(`src/{seite}/Nachsitzen/Spiel`, {
			start = function(karte)
				assert(karte == w.map)
				table.insert(gestartet, seite)
			end,
		})
	end
	welt.lade("src/server/Nacht/Nachsitzen").start(w.map)
	assert(welt.workspace.Heimweg.Griff.ProximityPrompt.Style == r.Enum.ProximityPromptStyle.Custom)
	welt.ersetze("src/client/Nacht/Heimweg", {
		neu = function(karte)
			assert(karte == w.map)
		end,
	})
	welt.neu("Atmosphere", { Name = "Dunst" }).Parent = welt.dienste.Lighting
	welt.lade("src/client/Nacht/Nachsitzen").start()
	assert(gestartet[1] == "server" and gestartet[2] == "client")
	assert(welt.dienste.Lighting.Dunst.Density == 0.3)
end

------------------------------------------------------------------ Texte: alles gibt es auf Deutsch und Französisch
local Texte = s.welt.lade("src/shared/Nachsitzen/Texte")
local Ablauf = s.welt.lade("src/shared/Nachsitzen/Ablauf")
s.welt.lade("src/shared/Sprache").aktuell = "fr"
local zahl = 0
local function gibt(text)
	if text ~= "" then
		local fr, da = Texte.sag(text)
		assert(da and fr ~= "" and fr ~= text, "Französisch fehlt: " .. text)
		zahl += 1
	end
end
for _, phase in { "Ankunft", "Pause", "Mathe", "Ende" } do
	for bits = 0, 511 do
		local function b(n)
			return bit32.btest(bits, 2 ^ n)
		end
		local kopf, satz = Ablauf.satz(
			{ Phase = phase, Falsch = b(0) and 2 or 1, Gong = b(1), Verdorben = b(2), Gefangen = b(3) and 1 or 0 },
			{ Straft = b(4), Bruecke = b(5), Gejagt = b(6), Fehler = b(7), Oben = b(8) }
		)
		gibt(kopf)
		gibt(satz)
	end
end
gibt("KUNST")
for _, was in { "Bild", "Wagen", "Gang", "Augen" } do
	for _, rolle in { "Auge", "Hand", "Beide" } do
		for bits = 0, 31 do
			local function b(n)
				return bit32.btest(bits, 2 ^ n)
			end
			local z = {
				Phase = "Mathe",
				Gefangen = 0,
				Aufgabe = was,
				Falsch = b(0) and 2 or 1,
				Markiert = b(1) and 1 or nil,
				Tuer = b(1) and 1 or nil,
				Drin = b(2),
				Bruecke = b(3),
			}
			local ich = { Rolle = rolle, Innen = b(4), Nr = 1 }
			local _, satz = Ablauf.satz(z, ich)
			gibt(satz)
			gibt(Ablauf.knopf(z, ich))
		end
	end
end
-- Kurze Sätze, die der Server nur einem Spieler schickt
for _, datei in { "Mathe", "Pause", "Uebungen" } do
	local text = fs.readFile(`src/server/Nachsitzen/{datei}.luau`)
	for satz in string.gmatch(text, 'sage%(%w+, "([^"]+)"') do
		gibt(satz)
	end
	for ding, tat in string.gmatch(text, 'prompt%([^\n"]*"([^"]+)", "([^"]+)"') do
		gibt(ding)
		gibt(tat)
	end
	for ding, tat in string.gmatch(text, 'halteknopf%([^\n"]*"([^"]+)", "([^"]+)"') do
		gibt(ding)
		gibt(tat)
	end
end
gibt("Bleib stehen und rüttle am Spind.")
gibt("Hochsteigen")
for datei in { Mathe = 1, Spiel = 1, Requisiten = 1 } do
	for ding, tat in
		string.gmatch(fs.readFile(`src/server/Nachsitzen/{datei}.luau`), 'prompt%([^\n"]*"([^"]+)", "([^"]+)"')
	do
		gibt(ding)
		gibt(tat)
	end
end
assert(
	string.find(fs.readFile("src/shared/Naechte.luau"), 'name = "ROANS NACHSITZEN",%s+offen = false'),
	"Der Prototyp bleibt in der Lobby zu"
)
print(
	`Störungen geprüft: falsche Nachrichten, Aussteiger, Nachzügler, neue Figuren, Befreien, {zahl} Texte in zwei Sprachen.`
)
