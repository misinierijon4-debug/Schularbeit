-- Startet den echten Lobby-Code des Clients in der nachgebauten Welt: Anzeigen, Schwarzbild, Fenster nach der Runde.
-- Prüft nicht, wie es aussieht. Start: lune run tests/lobbybild
local r = require("@lune/roblox")
local fs = require("@lune/fs")
local welt = require("./attrappe").neu()
local neu = welt.neu
local echt = r.deserializeModel(fs.readFile("karte/Lobby.rbxm"))[1]
local lobby = neu("Model", { Name = "Lobby" })
lobby.DescendantAdded = { Connect = function() end }
lobby.Parent = welt.workspace
local teil = {}
for _, o in echt:GetDescendants() do
	local rolle = o:GetAttribute("Rolle")
	if rolle then
		local nr = o:GetAttribute("Nr")
		local p = neu("Part", { Name = o.Name })
		if o:IsA("BasePart") then
			p.Color, p.CFrame = o.Color, o.CFrame
		elseif o.PrimaryPart then
			p.CFrame = o.PrimaryPart.CFrame
		end
		p:SetAttribute("Rolle", rolle)
		p:SetAttribute("Nr", nr)
		if o:FindFirstChild("Hoflicht") then
			neu("PointLight", { Name = "Hoflicht", Brightness = 1 }).Parent = p
		end
		if o:FindFirstChild("Aufschrift") then
			local g = neu("SurfaceGui", { Name = "Aufschrift" })
			g.Parent = p
			neu("TextLabel", { Name = "Text", Text = "FREI" }).Parent = g
		end
		p.Parent = lobby
		teil[rolle .. (nr or "")] = p
	end
end
local licht = welt.dienste.Lighting
licht.Ambient, licht.OutdoorAmbient = r.Color3.fromRGB(1, 1, 1), r.Color3.fromRGB(2, 2, 2)
neu("Atmosphere", { Name = "Dunst", Density = 0.46, Color = r.Color3.new(), Decay = r.Color3.new() }).Parent = licht
neu("RemoteEvent", { Name = "Sprachwahl" }).Parent = welt.shared
neu("RemoteEvent", { Name = "Rundenwahl" }).Parent = welt.shared
local heft = neu("RemoteEvent", { Name = "Heft" })
heft.Parent = welt.shared
local aushang = neu("Part", { Name = "Zettel", CFrame = r.CFrame.new(0, 5, -4) })
aushang.Parent = lobby
local griff = neu("ProximityPrompt", { Name = "Heftgriff", ObjectText = "Ottos Heft", ActionText = "Lesen" })
griff.Parent = aushang
local ich = welt.spieler("A", 0, 0)
local gui = neu("PlayerGui")
gui.Parent = ich
ich.PlayerGui = gui
ich.LocaleId = "fr-fr"
ich.CameraMode = r.Enum.CameraMode.LockFirstPerson
welt.dienste.Players.LocalPlayer = ich
-- Aufzug 2 dient hier als Beispiel für einen offenen, 3 und 4 bleiben geschlossen
local Naechte = welt.lade("src/shared/Naechte")
Naechte.LISTE[2].offen = true
local B = welt.lade("src/client/Betriebsart")
-- Vorab laden: Das Lesen der Dateien würde sonst die künstliche Uhr anhalten
for _, m in { "Reisebild", "Lobby", "Sprachwahl", "Nachrunde", "Heft", "Stufenwahl" } do
	welt.lade("src/client/" .. m)
end
local fertig = false
welt.task.spawn(function()
	B.start()
	fertig = true
end)
local function laufe(s)
	welt.laufe(s, function()
		welt.dienste.RunService.Heartbeat.feuere(0.03)
	end)
end
laufe(1)
assert(not gui.Lobby, "erst Betriebsart")
welt.shared:SetAttribute("Betriebsart", "Lobby")
ich:SetAttribute("Angekommen", true)
laufe(2)
assert(gui.Lobby and ich.CameraMode == r.Enum.CameraMode.Classic and licht.Ambient.R > 0.2)
assert(gui.Lobby:FindFirstChild("SpracheFenster") ~= nil)
-- Sprache wählen
local k
for _, o in gui.Lobby:GetDescendants() do
	if o.ClassName == "TextButton" and string.find(o.Text, "Fran") then
		k = o
	end
end
k.Activated.feuere()
assert(welt.befehle[#welt.befehle].name == "fr")
ich:SetAttribute("Sprache", "fr")
laufe(1)
local h = gui.Lobby.Hinweis
assert(not gui.Lobby:FindFirstChild("SpracheFenster"))
assert(h.Text == "Entrez ensemble dans un ascenseur")
laufe(11)
assert(h.Text == "", "Bildschirm wieder frei")
assert(teil.Anzeige2.Aufschrift.Text.Text == "Terminez d'abord la nuit 1", teil.Anzeige2.Aufschrift.Text.Text)
-- Ladefehler: „Fortschritt wird geladen“ statt „verriegelt“
ich:SetAttribute("SpeicherKlemmt", true)
laufe(0.3)
assert(teil.Anzeige2.Aufschrift.Text.Text == "Chargement de la progression", teil.Anzeige2.Aufschrift.Text.Text)
ich:SetAttribute("SpeicherKlemmt", false)
-- Nacht 1 geschafft: Aufzug 2 wird frei, das Schokoladenschloss schmilzt weg
ich:SetAttribute("Geschafft", "Fabrik")
ich:SetAttribute("Stuecke", "Fabrik")
laufe(4)
assert(teil.Anzeige2.Aufschrift.Text.Text == "LIBRE", teil.Anzeige2.Aufschrift.Text.Text)
lobby:SetAttribute("Zahl2", 2)
lobby:SetAttribute("Ende2", welt.zeit + 10)
ich:SetAttribute("Portal", 2)
laufe(0.5)
assert(string.find(h.Text, "Vous êtes 2") and string.find(teil.Anzeige2.Aufschrift.Text.Text, "2/4 · ", 1, true) == 1)
assert(teil.Platz22.Color == teil.Rand2.Color and teil.Platz32.Color ~= teil.Rand2.Color)
-- Schwierigkeit: nur im Aufzug zu sehen, groß genug für den Daumen, passt auf ein kleines Handy
do
	local s = gui.Lobby.Stufen
	assert(s.Visible and s.Size.X.Offset <= 420 and s.Size.Y.Offset >= 44)
	assert(s.Position.Y.Offset >= h.Position.Y.Offset + h.Size.Y.Offset, "Die Knöpfe verdecken die Zeile")
	assert(s.Leicht.Text == "Facile" and s.Mittel.Text == "Moyen" and s.Schwer.Text == "Difficile")
	local leer = s.Schwer.BackgroundColor3
	assert(s.Leicht.BackgroundColor3 ~= leer, "Ohne Wahl gilt Leicht")
	neu("RemoteEvent", { Name = "Stufenwahl" }).Parent = welt.shared
	s.Schwer.Activated.feuere()
	assert(welt.befehle[#welt.befehle].name == "Schwer")
	ich:SetAttribute("Stufe", "Schwer")
	laufe(0.3)
	assert(s.Schwer.Text == "Difficile • 1" and s.Schwer.BackgroundColor3 ~= leer and s.Schwer.Rand.Thickness == 4)
	assert(s.Leicht.BackgroundColor3 == leer)
end
ich:SetAttribute("Portal", nil)
ich:SetAttribute("PortalVoll", 2)
laufe(0.3)
assert(string.find(h.Text, "plein") and not gui.Lobby.Stufen.Visible)
ich:SetAttribute("PortalVoll", nil)
-- Abgefahren: Die Anzeige zählt bis zur Rückkehr, die Kabine ist dunkel
do
	local licht = teil.Kabine2:FindFirstChild("Hoflicht")
	local hell = licht.Brightness
	lobby:SetAttribute("Zahl2", 0)
	lobby:SetAttribute("Ende2", nil)
	lobby:SetAttribute("Zurueck2", welt.zeit + 4)
	ich:SetAttribute("PortalVoll", 2)
	laufe(0.5)
	assert(teil.Anzeige2.Aufschrift.Text.Text == "RETOUR DANS 4 s", teil.Anzeige2.Aufschrift.Text.Text)
	assert(string.find(h.Text, "revient dans 4 s", 1, true) and licht.Brightness < hell / 2)
	ich:SetAttribute("PortalVoll", nil)
	laufe(4)
	assert(teil.Anzeige2.Aufschrift.Text.Text == "LIBRE" and licht.Brightness == hell)
	-- Geschlossene Aufzüge: Der Client fasst die Anzeige nicht an, auch wenn jemand Werte fälscht
	local vorher = teil.Anzeige3.Aufschrift.Text.Text
	lobby:SetAttribute("Zahl3", 2)
	lobby:SetAttribute("Ende3", welt.zeit + 9)
	laufe(0.3)
	assert(teil.Anzeige3.Aufschrift.Text.Text == vorher)
	lobby:SetAttribute("Zahl3", nil)
	lobby:SetAttribute("Ende3", nil)
	-- Hasans Hut steht still und dreht sich, sobald jemand näher kommt
	local hut = teil.Hut
	local ort, lage = ich.Character.PrimaryPart.CFrame, hut.CFrame
	laufe(1)
	assert(hut.CFrame == lage, "Der Hut dreht sich nur, wenn jemand da ist")
	ich.Character.PrimaryPart.CFrame = lage * r.CFrame.new(0, 0, 6)
	laufe(1)
	assert(hut.CFrame ~= lage and (hut.CFrame.Position - lage.Position).Magnitude < 0.01)
	ich.Character.PrimaryPart.CFrame = ort
	laufe(4)
end
lobby:SetAttribute("Zahl2", 0)
lobby:SetAttribute("Ende2", nil)
laufe(0.3)
assert(h.Text == "")
-- Ottos Heft: Umschlag, Seite „Die Spur“, dann nur die eigenen Zettel, Stempel nach dem Sieg, bei allen acht eine Zeile mehr
do
	local Zettel = welt.lade("src/shared/Zettel")
	local t = welt.lade("src/shared/Sprache").t
	local seiten = welt.lade("src/client/Heft").seiten
	assert(griff.ObjectText == "Le carnet d’Otto" and griff.ActionText == "Lire", "Der Griff ist nicht übersetzt")
	local h = gui.Lobby.Heft
	assert(not h.Visible, "Das Heft ist erst nach dem Antippen zu sehen")
	local function oeffne(zettel, sieg, klemmt, ungesichert)
		heft.OnClientEvent.feuere(
			"Heft",
			{ zettel = zettel, sieg = sieg, klemmt = klemmt == true, ungesichert = ungesichert }
		)
		laufe(0.3)
		assert(h.Visible)
	end
	oeffne({ 2, 5 }, true, true, true)
	assert(string.find(h.Blatt.Inhalt.Text, "pas encore sauvegardées", 1, true), "Hinweis trotz Sieg auf Französisch")
	h.Zu.Activated.feuere()
	oeffne({ 2, 5 }, false)
	assert(h.Blatt.Von.Text == "Le carnet d’Otto" and h.Blatt.Inhalt.Text == "Notes 2/8", h.Blatt.Inhalt.Text)
	assert(not h.Blatt.Stempel.Visible and not h.Zurueck.Visible and h.Weiter.Visible)
	local gelesen = {}
	for _ = 1, 6 do
		h.Weiter.Activated.feuere()
		gelesen[h.Blatt.Inhalt.Text] = true
	end
	assert(not h.Weiter.Visible and h.Zurueck.Visible and h.Blatt.Seite.Text == "4/4", h.Blatt.Seite.Text)
	for nr, z in Zettel do
		assert(
			(gelesen[t(z.text)] == true) == (nr == 2 or nr == 5),
			`Zettel {nr}: Das Heft verrät zu viel oder zu wenig`
		)
	end
	h.Zurueck.Activated.feuere()
	assert(h.Blatt.Inhalt.Text == t(Zettel[2].text))
	h.Zu.Activated.feuere()
	assert(not h.Visible)
	-- Weglaufen schließt es auch, und der Bildschirm ist wieder frei
	oeffne({}, true)
	assert(h.Blatt.Stempel.Visible and h.Blatt.Stempel.Text == "NUIT SURMONTÉE" and h.Weiter.Visible)
	assert(string.find(h.Blatt.Inhalt.Text, "Encore vide", 1, true))
	-- Seite 2 ist „Die Spur“ mit Stück 1 und Eintrittskarte, ohne spätere Nächte zu verraten
	h.Weiter.Activated.feuere()
	assert(h.Blatt.Von.Text == "La piste" and string.find(h.Blatt.Inhalt.Text, "Tablette 1/4", 1, true))
	assert(
		string.find(h.Blatt.Inhalt.Text, "Billet d'entrée", 1, true)
			and not string.find(h.Blatt.Inhalt.Text, "Roan", 1, true)
	)
	ich.Character.PrimaryPart.CFrame = r.CFrame.new(40, 3, 0)
	laufe(0.3)
	assert(not h.Visible)
	ich.Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, 0)
	oeffne({}, false, true)
	assert(string.find(h.Blatt.Inhalt.Text, "coincé", 1, true), "Ein Ladefehler sieht aus wie ein leeres Heft")
	h.Zu.Activated.feuere()
	-- Seiten zählen: Umschlag, Die Spur, Ottos Spur-Notizen, eigene Zettel, Ottos Zusatz nur bei allen acht
	assert(#seiten({ zettel = { 1, 2, 3, 4, 5, 6, 7 }, sieg = true }) == 10)
	assert(#seiten({ zettel = { 1, 2, 3, 4, 5, 6, 7, 8, 99 }, sieg = true }) == 12)
	assert(#seiten({ zettel = {}, sieg = true }) == 3)
	-- Passt auf ein kleines Handy (568 mal 320), Knöpfe groß genug für den Daumen
	assert(h.Size.X.Offset <= 480 and h.Size.Y.Offset <= 240)
	for _, name in { "Zurueck", "Weiter", "Zu" } do
		assert(h[name].Size.X.Offset >= 44 and h[name].Size.Y.Offset >= 44)
	end
end
-- Reise
-- Echtes Ankunfts-Ladebild: gültiger Reisezustand kann vor Sprache und Angekommen replizieren.
do
	local w = require("./attrappe").neu()
	local me = w.spieler("Ankunft", 0, 0)
	local g = w.neu("PlayerGui")
	g.Parent = me
	me.PlayerGui = g
	local alt = w.neu("ScreenGui", { Name = "Reisebild", Enabled = true, DisplayOrder = 90 })
	w.dienste.TeleportService.GetArrivingTeleportGui = function()
		return alt
	end
	w.lade("src/client/Reisebild").start(me)
	assert(alt.Parent == g and g.Reisebild ~= alt, "Mitgebrachte und aktuelle GUI dürfen nicht denselben Namen haben")
	me:SetAttribute("Reise", "wartet")
	w.laufe(0.3)
	assert(
		alt.Parent == nil and g.Reisebild.Enabled and g.Reisebild.Schwarz.Active,
		"Aktuelles Wartebild übernimmt sofort, auch wenn Angekommen noch fehlt"
	)
	me:SetAttribute("Sprache", "fr")
	w.shared:SetAttribute("GruppeSoll", 2)
	w.shared:SetAttribute("GruppeDa", 1)
	w.laufe(0.3)
	assert(
		g.Reisebild.Schwarz.Titel.Text == "Ça commence bientôt …",
		"Spät replizierte Sprachwahl fehlt beim Wartebild"
	)
	assert(string.find(g.Reisebild.Schwarz.Unter.Text, "amis", 1, true))
	w.laufe(41)
	assert(not g.Reisebild.Enabled and not g.Reisebild.Schwarz.Active, "Zeitlimit entfernt die GUI vollständig")
	me:SetAttribute("Reise", "unerwartet")
	w.laufe(1)
	assert(not g.Reisebild.Enabled, "Unbekannter Reise-Zustand darf keine GUI zurücklassen")
	me:SetAttribute("Reise", "los")
	w.laufe(1)
	assert(g.Reisebild.Enabled and g.Reisebild.Schwarz.Active, "Neue gültige Abfahrt bleibt möglich")
end
-- Roblox-GUI-API ist optional; absichtlich scheiternde Engine-Adapter dürfen die Steuerung nicht sperren.
do
	local w = require("./attrappe").neu()
	local me = w.spieler("Ohne Teleportbild", 0, 0)
	local g = w.neu("PlayerGui")
	g.Parent = me
	me.PlayerGui = g
	w.dienste.TeleportService.GetArrivingTeleportGui = function()
		error("Kein mitgebrachtes Bild")
	end
	w.dienste.TeleportService.SetTeleportGui = function()
		error("Benutzerdefiniertes Teleportbild nicht verfügbar")
	end
	w.lade("src/client/Reisebild").start(me)
	me:SetAttribute("Reise", "los")
	w.laufe(1)
	assert(g.Reisebild.Enabled and g.Reisebild.Schwarz.Active, "Lokales Bild auch ohne Roblox-API")
	me:SetAttribute("Reise", "wartet")
	w.shared:SetAttribute("GruppeDa", "unbekannt")
	w.shared:SetAttribute("GruppeSoll", -1)
	assert(g.Reisebild.Schwarz.Unter.Text == "", "Vorläufige falsche Gruppenzahl macht keinen unsinnigen Text")
	w.shared:SetAttribute("GruppeSoll", 2)
	w.shared:SetAttribute("GruppeDa", 1)
	assert(g.Reisebild.Schwarz.Unter.Text ~= "")
	me:SetAttribute("Reise", "fehler")
	w.laufe(1)
	assert(g.Reisebild.Meldung.Visible and not g.Reisebild.Schwarz.Active)
	me:SetAttribute("Reise", nil)
	w.laufe(1)
	assert(not g.Reisebild.Enabled)
end
local s = gui.Reisebild.Schwarz
local function bild(z)
	ich:SetAttribute("Reise", z)
	laufe(1)
end
bild("los")
assert(s.Active and s.BackgroundTransparency == 0 and welt.reisebild)
bild("nochmal")
bild("fehler")
assert(not s.Active and s.BackgroundTransparency == 1 and gui.Reisebild.Meldung.Visible)
bild(nil)
assert(not gui.Reisebild.Enabled)
bild("los")
laufe(60)
assert(not s.Active and s.BackgroundTransparency == 1, "gibt von selbst frei")
bild(nil)
-- Studio: die Runde beginnt hier
welt.shared:SetAttribute("GruppeSoll", 2)
welt.shared:SetAttribute("GruppeDa", 1)
bild("wartet")
assert(s.Active)
welt.shared:SetAttribute("GruppeDa", 2)
assert(s.Unter.Text == "")
welt.shared:SetAttribute("Betriebsart", "Spiel")
laufe(1)
assert(fertig and not gui.Lobby and ich.CameraMode == r.Enum.CameraMode.LockFirstPerson and licht.Ambient.R < 0.01)
bild(nil)
-- Nach der Runde
local map = neu("Model", { Name = "Fabrik" })
map.Parent = welt.workspace
local filmt = true
welt.lade("src/client/Nachrunde").neu(map, ich, {
	laeuft = function()
		return filmt
	end,
})
map:SetAttribute("Phase", "Sieg")
laufe(5)
assert(not gui.Nachrunde, "erst das Schlussbild")
filmt = false
laufe(1)
assert(gui.Nachrunde)
gui.Nachrunde.Flaeche.Lobby.Activated.feuere()
assert(not gui.Nachrunde and welt.befehle[#welt.befehle].name == "Lobby")
map:SetAttribute("Phase", "Strom")
laufe(1)
-- Der Schichtzettel steht als einzige Zeile dabei, in der gewählten Sprache und ohne zusätzliche Wartezeit
assert(not gui.Nachrunde)
map:SetAttribute("Schichtzettel", "3 Dosen. Wer räumt das auf?")
map:SetAttribute("Phase", "Verloren")
laufe(3.7)
assert(gui.Nachrunde and gui.Nachrunde.Flaeche.Schicht.Text == "3 boîtes. Qui va ranger tout ça ?")
do
	local f = gui.Nachrunde.Flaeche
	-- Titel, Zeile und Knöpfe überlappen nicht und passen auch auf ein flaches Handy (320 Punkte hoch)
	local function kante(l, seite)
		return l.Position.Y.Offset + seite * l.Size.Y.Offset / 2
	end
	assert(kante(f.Titel, -1) > -160 and kante(f.Titel, 1) <= kante(f.Schicht, -1))
	assert(kante(f.Schicht, 1) <= kante(f.Nochmal, -1))
	-- Die Herausforderung ist erst zu sehen, wenn alle schon einmal gewonnen haben
	local h = f.Herausforderung
	assert(not h.Visible and f.Unter.Position.Y.Offset == 72)
	welt.shared:SetAttribute("Herausforderung", true)
	assert(h.Visible and h.Wort.Text == "Défi" and h.Regel.Text == "Sans indices de salle.")
	assert(kante(h, -1) >= kante(f.Nochmal, 1) and kante(h, 1) <= kante(f.Unter, -1) and kante(f.Unter, 1) < 160)
	assert(h.Size.Y.Offset >= 44)
	welt.spieler("B", 5, 0)
	welt.shared:SetAttribute("Stimmen", 1)
	assert(h.Wort.Text == "Défi • 1/2" and string.find(h.Regel.Text, "Si tous sont d’accord", 1, true))
	h.Activated.feuere()
	assert(not gui.Nachrunde and welt.befehle[#welt.befehle].name == "Herausforderung")
	welt.shared:SetAttribute("Stimmen", 2) -- danach darf nichts mehr am geschlossenen Fenster hängen
end
map:SetAttribute("Phase", "Strom")
laufe(1)
assert(not gui.Nachrunde, "schließt mit der neuen Runde")
print("Lobby am Bildschirm: Sprachwahl, Anzeigen, Schwarzbild, Kamera und Fenster nach der Runde geprüft.")
