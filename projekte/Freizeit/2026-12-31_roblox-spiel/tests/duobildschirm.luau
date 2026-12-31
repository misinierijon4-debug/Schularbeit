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
	for nr = 1, #cfg.Duo.Rufe + #cfg.Duo.Zeichen do
		for _, ort in { r.Vector3.new(30, 3, -40), r.Vector3.new(-30, 17, 60), r.Vector3.new(0, -11, 5) } do
			wurzel.CFrame = r.CFrame.new(ort)
			duo.feuere("Ruf", { nr = nr, von = freund, ort = ort })
			laufe(0.2)
			local pfeil = gui.Bild.Rufpfeil
			assert(pfeil.Visible and pfeil.Position.X.Scale > 0.05 and pfeil.Position.X.Scale < 0.95)
			local ruf = cfg.Duo.Rufe[nr]
			assert(pfeil.Wort.Text == (ruf and t(ruf.text) or ""))
		end
	end
	laufe(6)
	assert(not gui.Bild.Rufpfeil.Visible, "Der Pfeil bleibt im Bild")

	-- Kette am Rolltor: derselbe Knopf hält und lässt los
	local tor = ding("Hebetor", 0, 5, -10)
	tor:SetAttribute("Zustand", "zu")
	local kette, hebel = ding("Kettenzug", 3, 4, -9), ding("Torhebel", 3, 4, -11)
	laufe(0.6)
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
	ich:SetAttribute("Statue", true)
	laufe(0.6)
	assert(not knopf(hebel).Enabled)
	ich:SetAttribute("Statue", nil)
	for _, zustand in { "gehalten", "eingerastet", "faellt", "zu", "offen" } do
		tor:SetAttribute("Zustand", zustand)
		laufe(1)
	end
	assert(not knopf(hebel).Enabled and not knopf(kette).Enabled)
	freund.Parent = nil
	laufe(6)
	assert(schirm.Warnung.TextTransparency == 1)
end
spiele(true, "fr-fr")
spiele(false, "de-de")
print("Rufe, Pfeil und Rolltor am Handy (Französisch) und am PC (Deutsch) durchgespielt.")
