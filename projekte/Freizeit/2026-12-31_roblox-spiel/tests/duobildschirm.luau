-- Der echte Bildschirm-Code mit einem Freund: rufen, Pfeil, Kette halten. Am Handy und am PC.
-- Prüft Abstürze, falsche Eigenschaften und was wann zu sehen ist, aber nicht, wie es aussieht.
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local Sprache = require("../src/shared/Sprache")
local finger = { UserInputType = r.Enum.UserInputType.Touch }
local function spiele(touch, sprache)
	local welt = require("./attrappe").neu()
	local neu = welt.neu
	local karte = neu("Model", { Name = "Fabrik" })
	karte.DescendantAdded = { Connect = function() end }
	karte.Parent = welt.workspace
	welt.workspace.Terrain = neu("Terrain")
	local kamera = neu("Camera", { CFrame = r.CFrame.new(0, 4, 0), FieldOfView = 70 })
	kamera.ViewportSize = r.Vector2.new(844, 390)
	welt.workspace.CurrentCamera = kamera
	for name, wert in { Phase = "Strom", Strom = true, Runde = 1, Solo = false } do
		karte:SetAttribute(name, wert)
	end
	local function ding(tag, x, y, z)
		local p = neu("Part", { Name = tag, CFrame = r.CFrame.new(x, y, z), Size = r.Vector3.new(4, 4, 1) }, { tag })
		p.Parent = karte
		neu("ProximityPrompt", { ActionText = "" }).Parent = p
		return p
	end
	local namen = { "Steuerung", "Ereignis", "Duo", "Sprachwahl" }
	for _, name in namen do
		neu("RemoteEvent", { Name = name }).Parent = welt.shared
	end
	neu("Model", { Name = "Erscheinung" }).Parent = welt.shared
	neu("Atmosphere", { Name = "Dunst", Density = 0.4, Haze = 1 }).Parent = welt.dienste.Lighting
	neu("SoundGroup", { Name = "ChocoAlan", Volume = 0.5 }).Parent = welt.dienste.SoundService
	local ich = welt.spieler("A", 0, 0)
	local gui = neu("PlayerGui")
	gui.Parent = ich
	ich.PlayerGui = gui
	ich.LocaleId = sprache
	welt.dienste.Players.LocalPlayer = ich
	local eingabe = welt.dienste.UserInputService
	eingabe.TouchEnabled, eingabe.MouseEnabled = touch, not touch
	welt.ersetze("src/client/Film", {
		neu = function()
			return {
				laeuft = function()
					return false
				end,
			}
		end,
	})
	welt.shared:SetAttribute("Betriebsart", "Spiel")
	ich:SetAttribute("Angekommen", true)
	welt.lade("src/client/init.client")
	local worte = welt.lade("src/shared/Sprache")
	worte.aktuell = string.sub(sprache, 1, 2)
	local function t(text)
		return worte.aktuell == "fr" and (Sprache.franzoesisch(text)) or text
	end
	local function laufe(dauer)
		welt.laufe(dauer, function()
			welt.dienste.RunService.RenderStepped.feuere(0.03)
			return false
		end)
	end
	local schirm, duo = gui.Nachtschicht, welt.shared.Duo.OnClientEvent
	local function letzter(name)
		for i = #welt.befehle, 1, -1 do
			if welt.befehle[i].name == name then
				return welt.befehle[i]
			end
		end
		return nil
	end
	local function drueckeTaste(aktion, taste)
		welt.tasten[aktion](aktion, r.Enum.UserInputState.Begin, { KeyCode = taste })
	end
	local function oeffne()
		if touch then
			schirm.Rufen.InputBegan.feuere(finger)
		else
			drueckeTaste("Rufen", r.Enum.KeyCode.T)
		end
	end
	local auswahl = schirm.Rufauswahl

	-- Allein gibt es nichts zu rufen
	laufe(1)
	oeffne()
	assert(not schirm.Rufen.Visible and not auswahl.Visible, "Allein darf keine Auswahl kommen")
	local freund = welt.spieler("B", 30, -40)
	karte:SetAttribute("Gefunden", 1)
	karte:SetAttribute("Ziel", 4)
	karte:SetAttribute("Aufgabe", "Gelbe Sicherungen suchen")
	karte:SetAttribute("Suchraum", "Umkleide")
	laufe(0.2)
	assert(schirm.Aufgabe.Ziel.Text == t(cfg.Start) and schirm.Aufgabe.Kopf.Text == t("Sicherungen 1/4"))
	ich:SetAttribute("Lampe", true)
	laufe(0.5)
	assert(schirm.Rufen.Visible and schirm.Rufen.Text == "" and schirm.Rufen.BackgroundTransparency == 1)
	assert(schirm.Warnung.Text ~= "", "Der erste Hinweis auf die Rufe fehlt")
	-- Öffnen, von selbst schließen, wieder öffnen und rufen
	oeffne()
	assert(auswahl.Visible and string.find(auswahl.Ruf1.Text, t("Komm her!"), 1, true), "Ruf in der falschen Sprache")
	assert(not auswahl.Bild1.Visible)
	laufe(7)
	assert(not auswahl.Visible, "Die Auswahl bleibt im Bild")
	oeffne()
	if touch then
		auswahl.Ruf3.InputBegan.feuere(finger)
	else
		drueckeTaste("Rufwahl", r.Enum.KeyCode.Three)
	end
	assert(letzter("Ruf").wert == 3 and not auswahl.Visible)
	-- Der Freund ruft: Pfeil in meiner Sprache, danach ist der Bildschirm wieder frei
	local wurzel = freund.Character.PrimaryPart
	for nr = 1, #cfg.Duo.Rufe do
		for _, ort in { r.Vector3.new(30, 3, -40), r.Vector3.new(-30, 17, 60), r.Vector3.new(0, -11, 5) } do
			wurzel.CFrame = r.CFrame.new(ort)
			duo.feuere("Ruf", { nr = nr, von = freund, ort = ort })
			laufe(0.2)
			local pfeil = gui.Bild.Rufpfeil
			assert(pfeil.Visible and pfeil.Position.X.Scale > 0.05 and pfeil.Position.X.Scale < 0.95)
			local ruf = cfg.Duo.Rufe[nr]
			assert(pfeil.Wort.Text == t(ruf.text) and not pfeil.Bild1.Visible)
		end
	end
	laufe(6)
	assert(not gui.Bild.Rufpfeil.Visible, "Der Pfeil bleibt im Bild")

	-- Erst die Lärmregel. Während der Rettung läuft die Zeit für den Raumtipp nicht weiter.
	karte:SetAttribute("ErsterFund", welt.zeit)
	laufe(0.4)
	assert(schirm.Aufgabe.Ziel.Text == t("Lärm lockt Alan an."))
	laufe(4.4)
	karte:SetAttribute("Gefunden", 2)
	laufe(34)
	local ziel = schirm.Aufgabe.Ziel
	assert(ziel.Text == t("Gelbe Sicherungen suchen"))
	freund:SetAttribute("Statue", true)
	laufe(5)
	assert(ziel.Text == t("Gelbe Sicherungen suchen"))
	freund:SetAttribute("Statue", false)
	laufe(2)
	assert(ziel.Text == t("Such in der Umkleide."), ziel.Text)
	laufe(5)
	assert(ziel.Text == t("Gelbe Sicherungen suchen"))
	laufe(35)
	assert(ziel.Text == t("Gelbe Sicherungen suchen"))
	karte:SetAttribute("Kammerfund", true)
	-- Kette am Rolltor: derselbe Knopf hält und lässt los
	local tor = ding("Hebetor", 0, 5, -10)
	tor:SetAttribute("Zustand", "zu")
	local kette, hebel = ding("Kettenzug", 3, 4, -9), ding("Torhebel", 3, 4, -11)
	laufe(0.6)
	assert(ziel.Text == t("Zieh an der Kette."))
	local function knopf(p)
		return p.ProximityPrompt
	end
	assert(knopf(kette).Enabled and knopf(kette).ActionText == "Hochhalten")
	assert(not knopf(hebel).Enabled, "Der Hebel darf von außen nicht zu sehen sein")
	ich:SetAttribute("Haelt", "Tor")
	tor:SetAttribute("Zustand", "gehalten")
	laufe(0.6)
	assert(knopf(kette).Enabled and knopf(kette).ActionText == "Loslassen")
	assert(schirm.Warnung.Text == t("Halt fest! Jetzt muss schnell jemand durch!"))
	ich:SetAttribute("Haelt", nil)
	tor:SetAttribute("Zustand", "zu")
	ich.Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, -14)
	laufe(0.6)
	assert(knopf(hebel).Enabled and not knopf(kette).Enabled)
	assert(ziel.Text == t("Zieh den Hebel."))
	karte:SetAttribute("Kammerfund", false)
	ich:SetAttribute("Statue", true)
	laufe(0.6)
	assert(not knopf(hebel).Enabled)
	ich:SetAttribute("Statue", nil)
	for _, zustand in { "gehalten", "eingerastet", "faellt", "zu", "offen" } do
		tor:SetAttribute("Zustand", zustand)
		laufe(1)
	end
	assert(not knopf(hebel).Enabled and not knopf(kette).Enabled)

	-- Tafel und Tresor
	local tafel, tresor = ding("Zeichentafel", 0, 5, -60), ding("Tresor", 0, 3, -20)
	ich.Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, -50)
	laufe(0.5)
	duo.feuere("Tafel", { 3, 1, 6, 2 })
	karte:SetAttribute("TresorZiel", true)
	karte:SetAttribute("Phase", "Rezept")
	laufe(0.3)
	assert(ziel.Text == t("Ruf die vier Bilder."))
	karte:SetAttribute("Phase", "Strom")
	assert(tafel.Kreide.Bild1 and tafel.Kreide.Bild4 and not tafel.Kreide.Bild5)
	oeffne()
	assert(auswahl.Bild6.Visible and not auswahl.Ruf1.Visible, "Vor der Tafel ruft man Bilder")
	local ZAHL = { "One", "Two", "Three", "Four", "Five", "Six" }
	local function tippe(...)
		for _, nr in { ... } do
			if touch then
				auswahl["Bild" .. nr].InputBegan.feuere(finger)
			else
				drueckeTaste("Rufwahl", (r.Enum.KeyCode :: any)[ZAHL[nr]])
			end
			laufe(0.1)
		end
	end
	local function belegt()
		local n = 0
		for i = 1, 4 do
			assert(auswahl["Platz" .. i].Visible)
			n += auswahl["Platz" .. i].Zeichen.Visible and 1 or 0
		end
		return n
	end
	-- Einmal öffnen, viermal tippen: Die Auswahl bleibt so lange offen, und erst dann geht alles hinaus
	local rufeVorher = letzter("Ruf")
	tippe(3, 3, 1)
	assert(belegt() == 2, "Ein doppeltes Tippen zählt einmal")
	laufe(9)
	assert(auswahl.Visible and belegt() == 2 and not letzter("Reihe"), "Die Auswahl schließt sich beim Tippen")
	assert(not schirm.Aufgabe.Visible)
	auswahl.Platz2.InputBegan.feuere(finger)
	assert(belegt() == 1, "Das letzte Bild lässt sich nicht zurücknehmen")
	tippe(1, 6)
	assert(not letzter("Reihe") and auswahl.Visible)
	tippe(2)
	assert(not auswahl.Visible)
	local reihe = letzter("Reihe").wert
	assert(reihe.runde == 1 and table.concat(reihe.bilder, "") == "3162")
	assert(letzter("Ruf") == rufeVorher, "Die Bilder verbrauchen Hilferufe")
	duo.feuere("ReiheDa", true)
	assert(schirm.Warnung.Text == t("Bilder sind unterwegs!"))
	duo.feuere("ReiheDa", false)
	assert(schirm.Warnung.Text == t("Nicht angekommen. Tipp die Bilder noch einmal."))
	-- Unterbrochen: Es geht nichts hinaus, und danach beginnt die Reihe von vorn
	local gesendet = letzter("Reihe")
	local unhold = welt.neu("Model", { Name = cfg.Monster })
	unhold.PrimaryPart = welt.neu("Part", { CFrame = r.CFrame.new(0, 3, 300) })
	unhold.PrimaryPart.AssemblyLinearVelocity = r.Vector3.zero
	unhold.PrimaryPart.Parent = unhold
	unhold.Parent = welt.workspace
	local function alan(z, art)
		unhold.PrimaryPart.CFrame = r.CFrame.new(0, 3, z)
		unhold:SetAttribute("Zustand", art)
	end
	for name, stoere in
		{
			weggehen = function()
				duo.feuere("Tafel", nil)
				return function()
					duo.feuere("Tafel", { 3, 1, 6, 2 })
				end
			end,
			runde = function()
				karte:SetAttribute("Runde", 2)
				return function()
					karte:SetAttribute("Runde", 1)
				end
			end,
			nah = function()
				alan(-20, "Streife")
				return function()
					alan(300, "Streife")
				end
			end,
			jagd = function()
				alan(0, "Jagd")
				return function()
					alan(300, "Streife")
				end
			end,
			welle = function()
				karte:SetAttribute("Warnung", 5)
				return function()
					karte:SetAttribute("Warnung", nil)
				end
			end,
			statue = function()
				ich:SetAttribute("Statue", true)
				return function()
					ich:SetAttribute("Statue", nil)
				end
			end,
			ereignis = function()
				welt.shared.Ereignis.OnClientEvent.feuere("Gehoert", {})
				return function() end
			end,
		}
	do
		laufe(0.2)
		oeffne()
		assert(auswahl.Visible and belegt() == 0, name .. ": Es liegt noch etwas von vorher da")
		tippe(5, 4)
		local zurueck = stoere()
		laufe(0.2)
		assert(not auswahl.Visible and letzter("Reihe") == gesendet, name .. ": Die Auswahl bleibt offen")
		zurueck()
	end
	-- Bei Gefahr stehen auch vor der Tafel die Worte da
	alan(-20, "Jagd")
	oeffne()
	assert(auswahl.Ruf2.Visible and not auswahl.Bild1.Visible and not auswahl.Platz1.Visible)
	oeffne()
	unhold:Destroy()
	laufe(3)
	duo.feuere("Tafel", nil)
	assert(not tafel:FindFirstChild("Kreide"), "Die Bilder bleiben stehen")
	ich.Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, -16)
	laufe(0.6)
	assert(not knopf(tresor).Enabled, "Ohne Strom geht der Tresor nicht")
	karte:SetAttribute("Phase", "Rezept")
	laufe(0.6)
	assert(knopf(tresor).Enabled and knopf(tresor).ActionText == "Code eingeben")
	assert(ziel.Text == t("Stell die Bilder ein."))
	local feld = schirm.Tresorfeld
	assert(not feld.Visible)
	duo.feuere("Tresor", nil)
	laufe(0.6)
	assert(not schirm.Aufgabe.Visible)
	assert(feld.Visible and feld.Tipp.Text == t("Die Bilder stehen auf der Tafel im Labor."))
	assert(not knopf(tresor).Enabled and feld.Zu.Modal == not touch)
	laufe(12)
	-- Zwei Sender gleichzeitig: Es steht immer eine ganze Reihe da, nie eine Mischung
	local dritter = welt.spieler("C", 10, -40)
	local function zurufe()
		local liste = {}
		for i = 1, 4 do
			local l = feld["Zuruf" .. i].Zeichen
			assert(feld["Zuruf" .. i].Visible)
			liste[i] = l.ImageRectOffset.X / 256 + 3 * l.ImageRectOffset.Y / 256 + 1
		end
		return table.concat(liste, "")
	end
	duo.feuere("Reihe", { bilder = { 4, 5, 6, 1 }, von = dritter, ort = r.Vector3.zero })
	assert(zurufe() == "4561")
	duo.feuere("Reihe", { bilder = { 3, 1, 6, 2 }, von = freund, ort = r.Vector3.zero })
	assert(zurufe() == "3162")
	-- Ein normaler Ruf dazwischen lässt die Bilder stehen
	duo.feuere("Ruf", { nr = 2, von = dritter, ort = r.Vector3.zero })
	assert(zurufe() == "3162")
	laufe(0.2)
	assert(gui.Bild.Rufpfeil.Visible)
	welt.geht(dritter)
	for i, nr in { 3, 1, 6, 2 } do
		for _ = 2, nr do
			feld["Rad" .. i].InputBegan.feuere(finger)
		end
	end
	feld.Hebel.InputBegan.feuere(finger)
	assert(table.concat(letzter("Tresor").wert, "") == "3162", "Falsche Nummern abgeschickt")
	tresor:SetAttribute("GesperrtBis", welt.zeit + 2)
	laufe(0.5)
	assert(feld.Visible and schirm.Warnung.Text == t("Falsch! Das hat Alan gehört!"))
	ich.Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, 0)
	laufe(0.3)
	assert(not feld.Visible, "Wer wegläuft, sieht das Feld nicht mehr")
	ich.Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, -16)
	duo.feuere("Tresor", nil)
	feld.Zu.InputBegan.feuere(finger)
	assert(not feld.Visible)
	duo.feuere("Tresor", nil)
	-- Ein Fang schließt das Rätsel. Derselbe Knopf sendet nur einmal die Fangnummer.
	ich:SetAttribute("FangId", 11)
	ich:SetAttribute("Statue", true)
	laufe(0.5)
	local k = gui.Fangtipps.Benutzen
	assert(not feld.Visible and k.Visible and k.Worte.Tat.Text == t("Klopfen"))
	local vorher = #welt.befehle
	for _ = 1, 2 do
		if touch then
			k.InputBegan.feuere(finger)
		else
			drueckeTaste("Klopfen", r.Enum.KeyCode.E)
		end
	end
	assert(#welt.befehle == vorher + 1 and letzter("Klopfen").wert == 11)
	ich:SetAttribute("Geklopft", true)
	ich:SetAttribute("Rettung", 1)
	laufe(0.4)
	assert(gui.Fangtipps.Riss.Visible and not schirm.Benutzen.Visible)
	ich:SetAttribute("Rettung", 1.5)
	laufe(0.4)
	assert(gui.Fangtipps.Rettung.Text == t("Schon halb frei!"))
	ich:SetAttribute("Geklopft", nil)
	ich:SetAttribute("Rettung", 0)
	ich:SetAttribute("Leben", 1)
	karte:SetAttribute("Solo", true)
	laufe(0.4)
	assert(gui.Fangtipps.Riss.Visible and not schirm.Benutzen.Visible and not gui.Fangtipps.Rettung.Visible)
	ich:SetAttribute("Statue", false)
	ich:SetAttribute("FangId", nil)
	karte:SetAttribute("Solo", false)
	laufe(0.4)
	assert(not gui.Fangtipps.Riss.Visible)
	duo.feuere("Tresor", nil)
	tresor:SetAttribute("Offen", true)
	laufe(0.6)
	assert(not feld.Visible and not knopf(tresor).Enabled)
	laufe(50)
	assert(not feld.Zuruf1.Visible)
	-- Allein steht dort die selbst gesehene Reihe, ab dem Öffnen 45 Sekunden lang
	tresor:SetAttribute("Offen", false)
	duo.feuere("Tafel", { 2, 4, 1, 5 })
	assert(tafel.Kreide.Bild1)
	duo.feuere("Tafel", nil)
	duo.feuere("Tresor", nil)
	laufe(0.3)
	assert(feld.Visible and not feld.Zuruf1.Visible, "Zu zweit muss der Freund die Bilder schicken")
	karte:SetAttribute("Solo", true)
	laufe(cfg.Duo.Reihe.Merken - 1)
	assert(zurufe() == "2415")
	laufe(2)
	assert(feld.Visible and not feld.Zuruf1.Visible, "Die Merkhilfe bleibt für immer")
	duo.feuere("Tafel", { 2, 4, 1, 5 })
	duo.feuere("Tafel", nil)
	karte:SetAttribute("Runde", 2)
	laufe(0.3)
	assert(not feld.Visible)
	duo.feuere("Tresor", nil)
	laufe(0.3)
	assert(feld.Visible and not feld.Zuruf1.Visible, "Die Bilder der alten Runde stehen noch da")
	feld.Zu.InputBegan.feuere(finger)
	karte:SetAttribute("Solo", false)
	-- Der Tresor geht auf: Auch an der Tafel erscheint ein offenes Schloss, und dort gibt es wieder Worte
	duo.feuere("Tafel", { 2, 4, 1, 5 })
	tresor:SetAttribute("Offen", true)
	assert(tafel.Kreide.Schloss and not tafel.Kreide.Bild1)
	oeffne()
	assert(auswahl.Ruf1.Visible and not auswahl.Bild1.Visible)
	oeffne()
	duo.feuere("Tafel", nil)
	-- Die Besonderheit steht am Anfang der Nacht kurz in der Aufgabe, bei Gefahr wartet sie
	karte:SetAttribute("TresorZiel", false)
	karte:SetAttribute("Phase", "Ankommen")
	karte:SetAttribute("Aufgabe", "Gelbe Sicherungen suchen")
	karte:SetAttribute("ErsterFund", nil)
	for i, name in cfg.Besonderheit.Karten do
		local karten = (cfg.Besonderheit.Texte :: any)[name]
		karte:SetAttribute("Runde", 10 + i)
		karte:SetAttribute("Besonderheit", name)
		laufe(0.4)
		assert(ziel.Text == t(karten.ziel) and schirm.Aufgabe.Kopf.Text == t(karten.kopf), ziel.Text)
		karte:SetAttribute("Warnung", 5)
		laufe(20)
		karte:SetAttribute("Warnung", nil)
		laufe(cfg.Besonderheit.Ansage - 1)
		assert(ziel.Text == t(karten.ziel), "Die Ansage ist während der Gefahr abgelaufen")
		laufe(2)
		assert(ziel.Text == t("Gelbe Sicherungen suchen") and schirm.Aufgabe.Kopf.Text ~= t(karten.kopf))
	end
	karte:SetAttribute("Runde", 20)
	karte:SetAttribute("Besonderheit", nil)
	laufe(0.4)
	assert(ziel.Text == t("Gelbe Sicherungen suchen"), "Ohne Besonderheit gibt es keine Ansage")
	-- Lieferschein: kurz über dem Ziel, danach wieder der Fortschritt
	karte:SetAttribute("Phase", "Rezept")
	karte:SetAttribute("Aufgabe", "Zucker (Labor)")
	karte:SetAttribute("Lieferschein", true)
	laufe(0.4)
	assert(schirm.Aufgabe.Kopf.Text == t("Lieferschein") and ziel.Text == t("Zucker (Labor)"))
	laufe(cfg.Besonderheit.Ansage + 1)
	assert(schirm.Aufgabe.Kopf.Text == t("Zutaten 0/3") and ziel.Text == t("Zucker (Labor)"))
	karte:SetAttribute("Lieferschein", nil)
	-- Der zweite Klang der Dose ist zu hören
	local toene = #welt.toene
	welt.shared.Ereignis.OnClientEvent.feuere("Dosenecho", { ort = r.Vector3.new(5, 0, -20) })
	laufe(0.2)
	assert(#welt.toene > toene, "Das Echo ist stumm")

	-- Zettel: lesen, antippen, noch einmal lesen, weglaufen
	local zettelort = require("../src/shared/Zettel")[8].ort
	ding("Zettel", zettelort[1], zettelort[2], zettelort[3])
	ich.Character.PrimaryPart.CFrame = r.CFrame.new(zettelort[1], 3, zettelort[3] + 3)
	karte:SetAttribute("Zettel", 7)
	local blatt = schirm.Zettelblatt
	assert(not blatt.Visible)
	duo.feuere("Zettel", 8)
	laufe(0.3)
	assert(blatt.Visible and blatt.Inhalt.Text == t(require("../src/shared/Zettel")[8].text))
	assert(blatt.Stand.Text == t("Zettel 7/8"))
	blatt.InputBegan.feuere(finger)
	assert(not blatt.Visible, "Antippen legt den Zettel weg")
	duo.feuere("Zettel", 8)
	duo.feuere("Zettel", 8)
	assert(not blatt.Visible, "Noch einmal lesen legt ihn auch weg")
	duo.feuere("Zettel", 8)
	karte:SetAttribute("Zettel", 8)
	laufe(0.3)
	assert(schirm.Warnung.Text == t("Alle Zettel gefunden. Jetzt kennst du die Wahrheit."))
	ich.Character.PrimaryPart.CFrame = r.CFrame.new(zettelort[1] + 30, 3, zettelort[3])
	laufe(0.3)
	assert(not blatt.Visible, "Wer wegläuft, sieht den Zettel nicht mehr")

	-- Kurbeln am Haupttor
	local gate = ding("Ausgang", 0, 5, 30)
	local kurbel, zweite = ding("Kurbel", 8, 4, 28), ding("Kurbel", -8, 4, 28)
	local griff = ding("Kurbelrad", 8, 5, 28)
	griff.Name = "Radkranz"
	griff.Material = r.Enum.Material.Metal
	griff.Color = r.Color3.fromRGB(62, 30, 12)
	karte:SetAttribute("Phase", "Flucht")
	laufe(0.6)
	assert(knopf(gate).Enabled and not knopf(kurbel).Enabled)
	karte:SetAttribute("TorStand", 0)
	laufe(0.6)
	assert(not knopf(gate).Enabled and knopf(kurbel).Enabled and knopf(kurbel).ActionText == "Kurbeln")
	assert(griff.Material == r.Enum.Material.Neon and string.find(ziel.Text, t("Nimm das freie Rad!"), 1, true))
	kurbel:SetAttribute("Halter", ich.Name)
	ich:SetAttribute("Haelt", "Kurbel")
	assert(schirm.Warnung.Text == t("An der zweiten Kurbel ist noch Platz: Zu zweit geht es doppelt so schnell!"))
	karte:SetAttribute("TorStand", 0.4)
	laufe(0.6)
	assert(griff.Material == r.Enum.Material.Metal)
	assert(knopf(kurbel).ActionText == "Loslassen" and knopf(kurbel).Enabled and not knopf(zweite).Enabled)
	assert((griff.Position - r.Vector3.new(8, 5, 28)).Magnitude > 0.1, "Das Rad dreht sich nicht")
	assert(math.abs((griff.Position - kurbel.Position).Magnitude - 1) < 0.01, "Das Rad eiert")
	assert(string.find(schirm.Aufgabe.Ziel.Text, "40%%"), "Der Fortschritt fehlt in der Aufgabe")
	ich:SetAttribute("Haelt", nil)
	kurbel:SetAttribute("Halter", "B")
	laufe(0.6)
	assert(not knopf(kurbel).Enabled and knopf(zweite).Enabled)
	karte:SetAttribute("Phase", "Tor")
	laufe(0.6)
	assert(not knopf(zweite).Enabled and not knopf(gate).Enabled)
	freund.Parent = nil
	laufe(6)
	assert(schirm.Warnung.TextTransparency == 1)
end
spiele(true, "de-de")
spiele(true, "fr-fr")
spiele(false, "de-de")
print("Rufe, Raumtipp, Rolltor, Tresor, Rettung und Kurbeln mit Touch und Tastatur geprüft.")
