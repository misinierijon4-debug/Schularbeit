-- Startet den echten Bildschirm-Code (init.client.luau mit allem, was dazugehört) in der nachgebauten Welt
-- und spielt jedes Ereignis, das Luftanhalten, die Dose und die Batterie durch.
-- Prüft Abstürze, falsche Eigenschaften und was wann zu sehen ist, aber nicht, wie es aussieht.
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local function spiele(touch, sprache, maus)
	local welt = require("./attrappe").neu()
	local neu = welt.neu
	local function teil(name, x, y, z, tags, eltern)
		local p = neu("Part", { Name = name, CFrame = r.CFrame.new(x, y, z), Size = r.Vector3.new(4, 8, 4) }, tags)
		p.Parent = eltern
		return p
	end
	local karte = neu("Model", { Name = "Fabrik" })
	karte.DescendantAdded = { Connect = function() end }
	karte.Parent = welt.workspace
	welt.workspace.Terrain = neu("Terrain")
	local kamera = neu("Camera", { CFrame = r.CFrame.new(0, 4, 0), FieldOfView = 70 })
	welt.workspace.CurrentCamera = kamera
	for name, wert in { Phase = "Strom", Strom = true, Runde = 1, Solo = true } do
		karte:SetAttribute(name, wert)
	end
	local lampen = {}
	for i = 1, 3 do
		local halter = teil("Halter", i * 10, 11, 0, {}, karte)
		lampen[i] = neu("PointLight", { Enabled = true, Brightness = 1 }, { "Lampe" })
		lampen[i].Parent = halter
	end
	local spinde = {}
	for i = 1, 2 do
		spinde[i] = teil("Spind", i * 5, 4, -8, { "Versteck" }, karte)
		local tuer = neu("Model", { Name = "Tuerblatt" }, { "Spindtuer" })
		tuer.Parent = spinde[i]
		tuer.PrimaryPart = teil("Tuer", i * 5, 4, -6, {}, tuer)
	end
	local steuerung = neu("RemoteEvent", { Name = "Steuerung" })
	local ereignis = neu("RemoteEvent", { Name = "Ereignis" })
	local duo = neu("RemoteEvent", { Name = "Duo" })
	for _, o in
		{
			steuerung,
			ereignis,
			duo,
			neu("RemoteEvent", { Name = "Sprachwahl" }),
			neu("Model", { Name = "Erscheinung" }),
		}
	do
		o.Parent = welt.shared
	end
	neu("Atmosphere", { Name = "Dunst", Density = 0.4, Haze = 1 }).Parent = welt.dienste.Lighting
	local gruppe = neu("SoundGroup", { Name = "ChocoAlan", Volume = 0.5 })
	gruppe.Parent = welt.dienste.SoundService
	local ich = welt.spieler("A", 0, 0)
	local freund = neu("Player", { Name = "Freund" })
	local gui = neu("PlayerGui")
	gui.Parent = ich
	ich.PlayerGui = gui
	ich.LocaleId = sprache
	welt.dienste.Players.LocalPlayer = ich
	local eingabe = welt.dienste.UserInputService
	eingabe.TouchEnabled, eingabe.MouseEnabled = touch, maus or not touch
	-- Den Vorspann prüfen film.luau und filmkamera.luau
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

	local function laufe(dauer, jeder)
		return welt.laufe(dauer, function()
			welt.dienste.RunService.RenderStepped.feuere(0.03)
			return jeder and jeder()
		end)
	end
	local schirm = gui.Nachtschicht
	local warnung = schirm.Warnung
	local function befehle(name)
		local liste = {}
		for _, b in welt.befehle do
			if b.name == name then
				table.insert(liste, b)
			end
		end
		return liste
	end
	local function nichtsImBild()
		for _, name in { "Luft", "Werfen" } do
			assert(not schirm[name].Visible, name .. " bleibt im Bild")
		end
		assert(warnung.TextTransparency == 1 and schirm.Batterie.GroupTransparency == 1, "Anzeige bleibt stehen")
	end
	laufe(1)
	nichtsImBild()
	assert(schirm.Rennen.Visible == touch, "Touch-Rennen verschwindet, wenn eine Maus angeschlossen ist")

	-- Ein alter Antipp-Timer darf die neue Aktion nicht vorzeitig loslassen.
	local promptDienst = welt.dienste.ProximityPromptService
	local function pruefPrompt(dauer)
		local p = neu("ProximityPrompt", {
			Style = r.Enum.ProximityPromptStyle.Custom,
			ActionText = "Öffnen",
			ObjectText = "Spind",
			HoldDuration = dauer,
		})
		local zustand = { angefangen = 0, beendet = 0 }
		p.InputHoldBegin = function()
			zustand.angefangen += 1
		end
		p.InputHoldEnd = function()
			zustand.beendet += 1
		end
		return p, zustand
	end
	local function tippe(p)
		promptDienst.PromptShown.feuere(p)
		schirm.Benutzen.InputBegan.feuere({ UserInputType = r.Enum.UserInputType.Touch })
	end
	local a, za = pruefPrompt(0.3)
	local b, zb = pruefPrompt(1)
	tippe(a)
	laufe(0.12)
	promptDienst.PromptHidden.feuere(a)
	tippe(b)
	laufe(0.45)
	assert(za.beendet == 1 and zb.angefangen == 1 and zb.beendet == 0, "Der erste Timer hat die zweite Aktion beendet")
	laufe(0.75)
	assert(zb.beendet == 1, "Die zweite Aktion wurde nicht genau einmal losgelassen")
	promptDienst.PromptHidden.feuere(b)
	-- Ein sofort ausgelöster Prompt kann direkt beim Antippen verschwinden.
	local sofort, zs = pruefPrompt(0)
	sofort.InputHoldBegin = function()
		promptDienst.PromptHidden.feuere(sofort)
	end
	tippe(sofort)
	laufe(0.12)
	assert(zs.beendet == 1 and not schirm.Benutzen.Visible, "Sofortaktionen bleiben hängen")

	-- Jedes Ereignis einmal ganz und einmal abgebrochen
	local ort = r.Vector3.new(0, 3, 0)
	local daten = {
		Klopfen = { ort = ort, von = r.Vector3.new(42, 3, 0), gesamt = 6 },
		Schritte = { ort = ort, von = r.Vector3.new(0, 3, 42), gesamt = 5 },
		Spinde = { ort = ort, gesamt = 5 },
		Rohrruf = { ort = ort, gesamt = 6, wer = { ich } },
		Lampen = { ort = ort, gesamt = 9 },
		Stille = { vorlauf = 2.5, dauer = 5, gesamt = 7.5 },
		Kontrolle = { ort = ort, vorlauf = 5, gesamt = 17 },
		Rohrbruch = { ort = r.Vector3.new(8, 11, 0), vorlauf = 4, gesamt = 9 },
	}
	for name, d in daten do
		for _, dauer in { 0.4, 1.7, d.gesamt } do
			local vorher = #welt.toene
			local lampenAus = false
			ereignis.OnClientEvent.feuere(name, d)
			laufe(dauer, function()
				lampenAus = lampenAus or not lampen[1].Enabled
				return false
			end)
			assert(#welt.toene > vorher or dauer < 1 or name == "Stille", name .. " ist stumm")
			if name == "Stille" or name == "Kontrolle" or name == "Rohrbruch" then
				assert(warnung.Text ~= "" and #welt.toene >= vorher)
			end
			assert(name ~= "Lampen" or dauer < 5 or lampenAus)
			assert(name ~= "Stille" or gruppe.Volume < 0.5, "In der Stille wird es leise")
			ereignis.OnClientEvent.feuere("Ende", { name = name })
			laufe(6)
			nichtsImBild()
			assert(gruppe.Volume == 0.5, "Ton kommt nach der Stille nicht zurück")
			for i, spind in spinde do
				local wo = spind.Tuerblatt:GetPivot().Position
				assert((wo - r.Vector3.new(i * 5, 4, -6)).Magnitude < 0.01, "Spindtür bleibt schief")
			end
			for _, l in lampen do
				assert(l.Enabled, "Lampe bleibt aus")
			end
		end
	end
	assert(#befehle("Schreck") == 0, "Ereignisse melden sich fälschlich als kleiner Schreck")
	ereignis.OnClientEvent.feuere("Gehoert")
	laufe(4)

	-- Alan entdeckt dich mitten in einem Ereignis: Die Warnung kommt sofort und bleibt
	ereignis.OnClientEvent.feuere("Stille", daten.Stille)
	laufe(1)
	ich:SetAttribute("Entdeckt", welt.zeit)
	laufe(0.1)
	local rufe = { ["de-de"] = "Alan hat dich gesehen! Lauf!", ["fr-fr"] = "Alan t'a vu ! Cours !" }
	assert(warnung.Text == rufe[sprache] and warnung.TextTransparency == 0, warnung.Text)
	ereignis.OnClientEvent.feuere("Ende", { name = "Stille" })
	laufe(1)
	assert(warnung.Text == rufe[sprache] and warnung.TextTransparency == 0, "Warnung zu früh weg")
	laufe(5)
	nichtsImBild()

	-- Luft anhalten
	ich:SetAttribute("Versteckt", true)
	laufe(0.3)
	ich:SetAttribute("Lauscht", true)
	laufe(0.3)
	assert(schirm.Luft.Visible and not schirm.Raus.Visible and warnung.TextTransparency == 0)
	local finger = { UserInputType = r.Enum.UserInputType.Touch }
	local function druecke(an)
		if touch and an then
			schirm.Luft.InputBegan.feuere(finger)
		elseif touch then
			eingabe.InputEnded.feuere(finger)
		else
			welt.tasten.Luft("Luft", an and r.Enum.UserInputState.Begin or r.Enum.UserInputState.End)
		end
	end
	druecke(true)
	laufe(2)
	assert(#befehle("Luft") == 1 and befehle("Luft")[1].wert == true)
	assert(kamera.FieldOfView < 65 and schirm.Luft.Fuellung.Size.X.Scale < 0.6)
	if touch then
		eingabe.InputEnded.feuere({}) -- der andere Daumen
		assert(#befehle("Luft") == 1, "Der andere Daumen darf nicht loslassen")
	end
	druecke(false)
	assert(#befehle("Luft") == 2 and befehle("Luft")[2].wert == false)
	druecke(true)
	laufe(3)
	assert(#befehle("Luft") == 4 and befehle("Luft")[4].wert == false, "Leere Luft lässt von selbst los")
	ich:SetAttribute("Lauscht", false)
	ich:SetAttribute("Versteckt", false)
	laufe(4)
	assert(kamera.FieldOfView == 70 and not welt.tasten.Luft)
	nichtsImBild()

	-- Batterie und Dose
	ich:SetAttribute("Batterie", 100)
	ich:SetAttribute("Lampe", true)
	laufe(1)
	local strahl, streu = welt.workspace.Lichtkegel.SpotLight, welt.workspace.Lichtkegel.Streulicht
	-- Breit, weit und hell, mit nur einem Schatten. Früher: 46 Grad, 44 Studs, Helligkeit 2,6
	assert(strahl.Angle >= 70 and strahl.Range >= 58 and strahl.Range <= 60 and strahl.Brightness >= 4)
	assert(streu.Angle >= strahl.Angle + 40 and streu.Range < strahl.Range and strahl.Shadows and not streu.Shadows)
	assert(streu.Brightness < strahl.Brightness / 3 and streu.Enabled)
	-- Den Schokogeist trifft nur, wer ihn wirklich im Licht hat
	assert(cfg.Gefahren.Kegel < strahl.Angle / 2 and cfg.Gefahren.Kegel > strahl.Angle / 3)
	assert(cfg.Gefahren.Lichtweite < strahl.Range)
	local gleich = function()
		local a = strahl.Brightness / cfg.Taschenlampe.Kegel.Hell
		local b = streu.Brightness / cfg.Taschenlampe.Streulicht.Hell
		return math.abs(a - b) < 0.01 and streu.Enabled == strahl.Enabled
	end
	local licht = befehle("LampeAn")
	assert(licht[#licht].wert == true and strahl.Enabled)
	local voll = strahl.Range
	laufe(3)
	nichtsImBild()
	for stand = 99, 0, -1 do
		ich:SetAttribute("Batterie", stand)
		laufe(0.1)
		assert(strahl.Brightness >= 0.15 and gleich(), "Streulicht macht nicht mit")
	end
	assert(schirm.Batterie.GroupTransparency == 0 and strahl.Range < voll and strahl.Range > voll / 2)
	ich:SetAttribute("Batterie", 100)
	laufe(5)
	assert(strahl.Range == voll)
	ich:SetAttribute("Versteckt", true)
	laufe(0.2)
	assert(not strahl.Enabled and not streu.Enabled)
	ich:SetAttribute("Versteckt", false)
	laufe(4)
	nichtsImBild()
	ich:SetAttribute("Dose", true)
	laufe(0.3)
	assert(schirm.Werfen.Visible == touch)
	if touch then
		schirm.Werfen.InputBegan.feuere(finger)
	else
		welt.tasten.Werfen("Werfen", r.Enum.UserInputState.Begin)
	end
	assert(#befehle("Werfen") == 1 and typeof(befehle("Werfen")[1].wert) == "Vector3")
	ich:SetAttribute("Dose", false)
	ereignis.OnClientEvent.feuere("Dosenwurf", { ort = ort, zeit = 0.5 })
	laufe(6)
	nichtsImBild()

	-- Kessel: erst einfüllen, dann ist der Griff weg, dann die Spieluhr. Danach und auf der Flucht nichts mehr
	local kessel = teil("Kessel", 3, 3, 0, { "Kessel" }, karte)
	local griff = neu("ProximityPrompt", { Enabled = false })
	griff.Parent = kessel
	for _, fall in
		{
			{ "Rezept", false, false, false },
			{ "Rezept", true, false, true },
			{ "Kuehlen", true, false, false },
			{ "Kuehlen", true, true, true },
			{ "Schluessel", true, true, true },
			{ "Schluessel", true, false, false },
			{ "Flucht", true, true, false },
		}
	do
		karte:SetAttribute("Phase", fall[1])
		kessel:SetAttribute("Bereit", fall[2])
		kessel:SetAttribute("Spieluhr", fall[3])
		laufe(1)
		assert(griff.Enabled == fall[4], `Der Griff am Kessel stimmt in {fall[1]} nicht`)
	end
	karte:SetAttribute("Phase", "Strom")
	laufe(8)
	local ansage = sprache == "fr-fr" and "Ça va claquer ici dans 5 secondes. File en douce !"
		or "In 5 Sekunden klappert es hier. Schleich weg!"
	for _, wer in { freund, ich } do
		local vorher = #welt.toene
		ereignis.OnClientEvent.feuere("Spieluhr", { ort = ort, zeit = cfg.Spieluhr.Zeit, wer = wer })
		laufe(1)
		-- Nur wer sie aufzieht, bekommt die Ansage. Hören können es alle
		assert((warnung.Text == ansage and warnung.TextTransparency == 0) == (wer == ich))
		laufe(4)
		assert(#welt.toene - vorher >= 9, "Die Spieluhr tickt nicht")
		vorher = #welt.toene
		ereignis.OnClientEvent.feuere("Spieluhrwerk", { ort = ort })
		laufe(4)
		assert(#welt.toene - vorher >= 28, "Die Spieluhr klappert nicht")
	end
	laufe(4)
	nichtsImBild()
	return #welt.toene
end
require("./handynacht")()
local toene = spiele(true, "de-de") + spiele(false, "fr-fr") + spiele(true, "fr-fr", true)
assert(cfg.Luft.Vorrat == 4)
print(`Bildschirm am Handy und am PC durchgespielt, {toene} Töne gestartet, danach ist er wieder frei.`)
