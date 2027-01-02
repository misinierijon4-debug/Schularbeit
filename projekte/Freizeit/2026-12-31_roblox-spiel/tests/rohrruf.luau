-- Alan gibt eine falsche Antwort: nur nach einem echten Ruf, nur mit Strom, höchstens einmal pro Runde, ohne Folgen.
-- Danach der echte Bildschirm-Code: Man muss echt und falsch auch ohne Ton auseinanderhalten können, in beiden Sprachen.
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local Sprache = require("../src/shared/Sprache")
local Drehbuch = require("../src/shared/Drehbuch")
local V = r.Vector3.new
local regel = cfg.Regie.Rohrruf

-- Nie Hilfe, Codes oder Warnungen
assert(cfg.Duo.Rufe[regel.Ruf].text == "Komm her!")
assert(Sprache.franzoesisch(regel.Solo) == "Une nuit. Bien payé.")

------------------------------------------------------------------ Server
local function server(anzahl, strom)
	local welt = require("./attrappe").neu()
	local karte = welt.neu("Model", { Name = "Fabrik" })
	karte.Parent = welt.workspace
	karte:SetAttribute("Strom", strom)
	karte:SetAttribute("Solo", anzahl == 1)
	local duo, rufe = welt.lade("src/server/Duo"), welt.lade("src/server/Rufe")
	local ereignisse, monster = welt.lade("src/server/Ereignisse"), welt.lade("src/server/Monster")
	local s = { welt = welt, karte = karte, rufe = rufe, ereignisse = ereignisse, leute = {}, folgen = 0 }
	-- Alles, womit der falsche Ruf Alan stören könnte
	for _, name in { "laerm", "echo", "geh", "halte", "betaeube", "benommen" } do
		monster[name] = function()
			if s.falsch then
				s.folgen += 1
			end
		end
	end
	for i = 1, anzahl do
		s.leute[i] = welt.spieler("Spieler" .. i, i * 6, 0)
	end
	local alan = welt.neu("Model", { Name = "ChocoAlan" })
	alan.PrimaryPart = welt.neu("Part", { CFrame = r.CFrame.new(300, 3, 0) })
	alan.PrimaryPart.Parent = alan
	alan.Parent = welt.workspace
	alan:SetAttribute("Zustand", "Streife")
	s.alan = alan
	duo.start()
	ereignisse.start({ map = karte })
	function s.runde()
		rufe.runde()
		ereignisse.runde()
	end
	s.runde()
	welt.task.spawn(function()
		while true do
			welt.task.wait(0.15)
			ereignisse.schritt(0.15, alan, "Rezept")
			s.falsch = nil
			local letztes = welt.gesendet[#welt.gesendet]
			s.falsch = letztes and letztes.name == "Rohrruf"
		end
	end)
	function s.falsche()
		local liste = {}
		for _, g in welt.gesendet do
			if g.name == "Rohrruf" then
				table.insert(liste, g)
			end
		end
		return liste
	end
	return s
end
local LANG = 1500 -- Sekunden, viel länger als eine Runde

-- Ohne echten Ruf nichts, auch nicht nach anderen Rufen und dem Klopfen einer Statue
do
	local s = server(2, true)
	for nr = 2, #cfg.Duo.Rufe do
		s.rufe.befehl(s.leute[1], "Ruf", nr)
	end
	s.rufe.hilfe(s.leute[2])
	s.welt.laufe(LANG)
	assert(#s.falsche() == 0, "Ein falscher Ruf ohne echten")
	-- Jetzt der echte. Der falsche kommt frühestens nach der Pause und dann nie wieder in dieser Runde
	s.rufe.befehl(s.leute[1], "Ruf", 1)
	local seit = s.welt.zeit
	s.welt.laufe(LANG, function()
		if math.random() < 0.0002 then
			s.rufe.befehl(s.leute[2], "Ruf", 1)
		end
		return false
	end)
	local f = s.falsche()
	assert(#f == 1, `{#f} falsche Rufe in einer Runde`)
	assert(f[1].zeit - seit >= regel.Pause and f[1].daten.nr == regel.Ruf and #f[1].daten.wer == 2)
	assert(s.folgen == 0, "Der falsche Ruf hat Folgen für Alan")
	for name, wert in f[1].daten do
		assert(name ~= "von" and type(wert) ~= "string", "Der falsche Ruf hat einen Absender")
	end
	-- Neue Runde: Der alte Ruf zählt nicht mehr, ein neuer schon
	s.runde()
	s.welt.laufe(LANG)
	assert(#s.falsche() == 1, "Ein Ruf aus der alten Runde wirkt nach")
	s.rufe.befehl(s.leute[2], "Ruf", 1)
	s.welt.laufe(LANG)
	assert(#s.falsche() == 2)
end
-- Er nimmt den Platz eines Vorboten ein: genau dort, wo sonst einer käme, und danach geht es normal weiter
do
	local s = server(2, true)
	s.rufe.befehl(s.leute[1], "Ruf", 1)
	s.welt.laufe(cfg.Regie.Ruhe[2] + 5)
	assert(s.falsche()[1] == s.welt.gesendet[2], "Er kommt nicht als erster Vorbote")
	assert(s.falsche()[1].zeit >= cfg.Regie.Ruhe[1])
	assert(s.karte:GetAttribute("EreignisBis") > s.welt.zeit, "Welle und Geist wissen nichts davon")
end
-- Nicht ohne Strom, nicht während Alan jagt, nicht bei Welle oder Geist
for _, was in { "Strom", "Jagd", "Welle", "Geist" } do
	local s = server(2, was ~= "Strom")
	if was == "Jagd" then
		s.alan:SetAttribute("Zustand", "Jagd")
	elseif was == "Welle" then
		s.karte:SetAttribute("Welle", 1)
	elseif was == "Geist" then
		s.leute[2]:SetAttribute("GeistOrt", V(0, 0, 0))
	end
	s.rufe.befehl(s.leute[1], "Ruf", 1)
	s.welt.laufe(600)
	assert(#s.falsche() == 0, "Falscher Ruf trotz " .. was)
end
-- Wer erst nach dem echten Ruf kommt, sieht auch den falschen nicht. Wer geht, stört nicht
do
	local s = server(3, true)
	s.rufe.befehl(s.leute[1], "Ruf", 1)
	local spaet = s.welt.spieler("Spaet", 0, 20)
	s.rufe.weg(s.leute[2])
	s.welt.geht(s.leute[2])
	s.welt.laufe(100)
	local wer = s.falsche()[1].daten.wer
	assert(#wer == 2 and not table.find(wer, spaet) and table.find(wer, s.leute[1]) and table.find(wer, s.leute[3]))
end
-- Allein: nur wer die Anzeige gelesen hat, und auch dann nur einmal
do
	local s = server(1, true)
	s.welt.laufe(LANG)
	assert(#s.falsche() == 0, "Der Satz war noch nie zu lesen")
	s.leute[1]:SetAttribute("AnzeigeGelesen", true)
	s.welt.laufe(LANG)
	assert(#s.falsche() == 1 and s.falsche()[1].daten.nr == nil and s.folgen == 0)
end
-- Gelesen hat sie, wer den langen Film bis dahin gesehen hat
do
	local vorspann = require("./attrappe").neu().lade("src/server/Vorspann")
	local ende
	for _, e in Drehbuch.Filme.lang.einstellungen do
		ende = e.name == "Anzeige" and e.bis or ende
	end
	local a, b = {}, {}
	local stand = vorspann.neu(Drehbuch.GRENZE, Drehbuch.NACHZUEGLER, 60)
	vorspann.beginne(stand, 100, { a })
	assert(vorspann.dazu(stand, 110, b) == "lang")
	assert(not vorspann.gelesen(stand, a, 103, ende), "Übersprungen ist nicht gelesen")
	assert(vorspann.gelesen(stand, a, 100 + ende, ende) and not vorspann.gelesen(stand, b, 100 + ende, ende))
	vorspann.beginne(stand, 500, { a })
	assert(stand.art == "kurz" and not vorspann.gelesen(stand, a, 500 + ende, ende))
end

------------------------------------------------------------------ Bildschirm
local function bildschirm(sprache)
	local welt = require("./attrappe").neu()
	local neu = welt.neu
	local karte = neu("Model", { Name = "Fabrik" })
	karte.Parent = welt.workspace
	karte:SetAttribute("Runde", 1)
	welt.workspace.Terrain = neu("Terrain")
	local kamera = neu("Camera", { CFrame = r.CFrame.new(0, 4, 0), FieldOfView = 70 })
	kamera.ViewportSize = r.Vector2.new(844, 390)
	local ich, freund = welt.spieler("Ich", 0, 0), welt.spieler("Mitspieler", 30, -40)
	local gui, flaeche = neu("ScreenGui"), neu("ScreenGui")
	local worte = welt.lade("src/shared/Sprache")
	worte.aktuell = sprache
	local k = {
		map = karte,
		me = ich,
		cfg = cfg,
		t = worte.t,
		remote = neu("RemoteEvent"),
		touch = true,
		gui = gui,
		flaeche = flaeche,
		bau = welt.lade("src/client/Anzeige").bau,
		ereignis = neu("RemoteEvent"),
		duo = neu("RemoteEvent"),
		anzeige = { warne = function() end },
	}
	local rohr, rufe = welt.lade("src/client/Rohrruf").neu(k), welt.lade("src/client/Rufe").neu(k)
	local function laufe(dauer)
		welt.laufe(dauer, function()
			rohr.schritt()
			rufe.schritt(0.03, kamera)
			return false
		end)
	end
	-- Alles, was gerade zu lesen ist
	local function lesbar(wurzel)
		local liste = {}
		for _, o in wurzel:GetDescendants() do
			if o.ClassName == "TextLabel" and o.Text ~= "" then
				table.insert(liste, o.Text)
			end
		end
		return table.concat(liste, "|")
	end
	local echt = worte.t("Komm her!")
	local anfang = sprache == "fr" and "Viens i…" or "Komm h…"
	-- Der echte Ruf: Name, ganzer Satz, Pfeil mit Entfernung. Kein Rohr
	k.duo.OnClientEvent.feuere("Ruf", { nr = 1, von = freund, ort = V(30, 3, -40) })
	laufe(0.3)
	local pfeil = flaeche.Rufpfeil
	assert(pfeil.Visible and string.find(lesbar(pfeil), freund.Name, 1, true))
	assert(string.find(lesbar(pfeil), echt, 1, true) and string.find(pfeil.Spitze.Text, "%d m"))
	assert(not gui.Rohrruf.Visible)
	laufe(6)
	assert(not pfeil.Visible)
	-- Der falsche: Rohr mit Tropfen, abgebrochener Satz. Kein Name, kein Pfeil, zwei Schalterklicks
	local toene = #welt.toene
	k.ereignis.OnClientEvent.feuere("Rohrruf", { ort = V(9, 3, 9), nr = 1, wer = { ich, freund }, gesamt = 6 })
	laufe(0.5)
	local f = gui.Rohrruf
	assert(#welt.toene == toene + 2, "Es sind nicht genau zwei Klicks")
	assert(f.Visible and f.Rohr and f.Tropfen and not pfeil.Visible)
	assert(f.Wort.Text == anfang, f.Wort.Text)
	assert(f.Wort.TextColor3 ~= pfeil.Wort.TextColor3)
	for _, verboten in { freund.Name, ich.Name, "▼", "▲", "◀", "▶", " m", echt } do
		assert(not string.find(lesbar(f), verboten, 1, true), "Der falsche Ruf sieht echt aus: " .. verboten)
	end
	-- Beim ersten Mal kichert er, man kann es auch lesen
	laufe(regel.Sichtbar / 2)
	assert(#welt.toene == toene + 3 and f.Wort.Text == worte.t("Hihihi …"))
	laufe(regel.Sichtbar)
	assert(not f.Visible, "Das Rohr bleibt im Bild")
	-- Beim zweiten Mal muss man es selbst merken
	toene = #welt.toene
	k.ereignis.OnClientEvent.feuere("Rohrruf", { ort = V(9, 3, 9), nr = 1, wer = { ich }, gesamt = 6 })
	laufe(regel.Sichtbar)
	assert(#welt.toene == toene + 2 and f.Wort.Text == anfang)
	k.ereignis.OnClientEvent.feuere("Ende", { name = "Rohrruf" })
	assert(not f.Visible)
	-- Allein ist es der Satz aus der Anzeige
	k.ereignis.OnClientEvent.feuere("Rohrruf", { ort = V(9, 3, 9), wer = { ich }, gesamt = 6 })
	laufe(0.5)
	assert(f.Visible and f.Wort.Text == (sprache == "fr" and "Une nuit. Bien…" or "Eine Nacht. Gute…"), f.Wort.Text)
	-- Wer gefangen wird, sieht ihn nicht mehr. Wer den echten nicht kennt, sieht ihn nie
	ich:SetAttribute("Statue", true)
	assert(not f.Visible)
	k.ereignis.OnClientEvent.feuere("Rohrruf", { ort = V(9, 3, 9), nr = 1, wer = { ich }, gesamt = 6 })
	laufe(1)
	assert(not f.Visible)
	ich:SetAttribute("Statue", nil)
	k.ereignis.OnClientEvent.feuere("Rohrruf", { ort = V(9, 3, 9), nr = 1, wer = { freund }, gesamt = 6 })
	laufe(1)
	assert(not f.Visible)
end
bildschirm("de")
bildschirm("fr")
print("Falscher Ruf: nur nach einem echten, höchstens einmal, ohne Folgen und auch stumm zu erkennen.")
