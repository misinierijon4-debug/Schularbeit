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
assert(s.a("Phase") == "Mathe" and s.welt.zeit - seit <= 41, "Nachzügler halten nicht länger als die Pause auf")
assert(s.ort(d).Y > 20, "Der Nachzügler steht oben")

------------------------------------------------------------------ Flur: Der Server glaubt nichts
local schritt = mathe.roan.schritt
mathe.roan.schritt = function() end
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
s.druecke(s.tafel(nr).ProximityPrompt, q)
s.laufe(1.5)
assert(s.sende(q, art).ok)
local vorher = s.a("Richtig")
if not s.a("Gong") then -- zu dritt sind zwei Bilder falsch
	local k, form = finde(true)
	davor(q, k)
	s.laufe(0.3)
	s.druecke(s.tafel(k).ProximityPrompt, q)
	s.laufe(1.5)
	assert(s.sende(q, form).ok)
end
assert(s.a("Gong") and s.a("Richtig") == 1, `Zwei Bilder gerichtet, {vorher} -> {s.a("Richtig")}`)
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
