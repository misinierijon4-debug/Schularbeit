-- Handyanzeige, Töne und Licht der Kirmes-Nacht in der nachgebauten Welt. Die Attribute setzt der Test selbst.
-- Aufruf: lune run tests/kirmesspiel/nachtschirm <de|fr> [Ordner für Bilder]
-- Prüft keine echte Physik, kein echtes Licht und keinen Klang.
local fs = require("@lune/fs")
local process = require("@lune/process")
local r = require("@lune/roblox")
local sprache, ordner = process.args[1] or "de", process.args[2]
local V = r.Vector3.new
local h = require("../kunststunde/handy").neu(sprache)
local welt = h.welt
local dienste, Spieler = welt.dienste, welt.dienste.Players
local Eingabe = dienste.UserInputService

------------------------------------------------------------------ Welt
dienste.InsertService = welt.neu("InsertService")
for _, name in { "InputBegan", "InputChanged", "InputEnded", "WindowFocusReleased" } do
	Eingabe[name] = welt.signal()
end
Spieler.FindFirstChild = function(_, name)
	for _, p in Spieler.GetPlayers() do
		if p.Name == name then
			return p
		end
	end
	return nil
end
welt.neu("Terrain", { Name = "Terrain" }).Parent = welt.workspace
local TEIL = { "CFrame", "Size", "Color", "Material", "Transparency", "Shape" }
local function baue(echt, eltern)
	local werte, klasse = { Name = echt.Name }, echt.ClassName
	if echt:IsA("BasePart") then
		for _, n in TEIL do
			pcall(function()
				werte[n] = echt[n]
			end)
		end
		klasse = "Part"
	elseif echt:IsA("Light") then
		werte.Brightness, werte.Range, werte.Color, werte.Enabled = echt.Brightness, echt.Range, echt.Color, true
	end
	local x = welt.neu(klasse, werte, echt:GetTags())
	for name, wert in echt:GetAttributes() do
		x:SetAttribute(name, wert)
	end
	for _, kind in echt:GetChildren() do
		local kopie = baue(kind, x)
		if echt:IsA("Model") and echt.PrimaryPart == kind then
			x.PrimaryPart = kopie
		end
	end
	x.Parent = eltern
	return x
end
local karte = baue(r.deserializeModel(fs.readFile("karte/Kirmes.rbxm"))[1], welt.workspace)
karte.DescendantAdded = welt.signal()
local hasan = welt.neu("Model", { Name = "Hasan" })
local hw = welt.neu("Part", { Name = "HumanoidRootPart", CFrame = r.CFrame.new(-70, 4, -60), Size = V(2, 2, 1) })
hw.Parent = hasan
hasan.PrimaryPart = hw
hasan.Parent = welt.workspace
local ich, freund = welt.spieler("A", 0, 45), welt.spieler("B", 9, 30)
Spieler.LocalPlayer = ich
h.gui.Parent = ich
local film = "src/client/FilmKirmes"
for _, name in { "Buehne", "Runde" } do
	welt.ersetze(`{film}/init/{name}`, welt.lade(`{film}/{name}`))
end
welt.ersetze(film, welt.lade(film .. "/init"))

-- Jeder gezeigte Text muss auf Französisch da sein
local Nachttexte = welt.lade("src/shared/Kirmes/Nachttexte")
local Ansagen = welt.lade("src/shared/Kirmes/Ansagen")
local altSag, gezeigt = Nachttexte.sag, {}
Nachttexte.sag = function(text)
	assert(not Nachttexte.fehlt(text), "Ohne Französisch: " .. text)
	gezeigt[string.gsub(text, "%d+", "#")] = true
	return altSag(text)
end
local remote = welt.neu("RemoteEvent", { Name = "Kirmes" })
local k = { karte = karte, figur = hasan, me = ich, gui = h.gui, remote = remote }
local module = {}
for _, name in { "Nachtschirm", "Nachtklang", "Nachtlicht" } do
	table.insert(module, welt.lade("src/client/Kirmes/" .. name).neu(k))
end
local gui, blick = h.gui.Nacht, h.gui.Nachtblick
assert(module[1].vorn == gui)

local function laufe(dauer, jeder)
	return welt.laufe(dauer, function()
		for _, m in module do
			m.bild(0.03, karte:GetAttribute("Phase"), welt.zeit - (karte:GetAttribute("Beginn") or welt.zeit))
		end
		return jeder and jeder()
	end)
end
local function post(name, daten)
	for _, m in module do
		m.post(name, daten)
	end
end
local function setze(o, werte)
	for name, wert in werte do
		o:SetAttribute(name, if wert == "nichts" then nil else wert)
	end
end
local kamera = welt.workspace.CurrentCamera
local function schau(ort, hin)
	ich.Character.PrimaryPart.CFrame = r.CFrame.lookAt(ort, ort + hin)
	kamera.CFrame = ich.Character.PrimaryPart.CFrame * r.CFrame.new(0, 1.5, 0)
end
local function bild(name)
	h.pruefeKnoepfe(gui)
	if ordner then
		require("./bild").speichere({ welt = welt, h = h }, `{ordner}/{sprache}{name}.json`)
	end
end
local function satz(name)
	return altSag(Nachttexte.SATZ[name])
end
local gelesen = 0
-- Was seit dem letzten Aufruf an den Server ging: „Name=Wert“
local function befehle()
	local liste = {}
	while gelesen < #welt.befehle do
		gelesen += 1
		local b = welt.befehle[gelesen]
		table.insert(liste, `{b.name}={b.wert}`)
	end
	return table.concat(liste, " ")
end
local function erwarte(soll)
	local ist = befehle()
	assert(ist == soll, `Erwartet „{soll}“, kam „{ist}“`)
end
local touch = { UserInputType = r.Enum.UserInputType.Touch }
local function sichtbareKnoepfe()
	local n = 0
	for _, o in gui:GetChildren() do
		n += o.ClassName == "TextButton" and o.Visible and 1 or 0
	end
	return n
end

------------------------------------------------------------------ Ohne Attribute und im Film bleibt alles leer
laufe(0.3)
karte:SetAttribute("Phase", "Ankunft")
laufe(0.3)
assert(sichtbareKnoepfe() == 0 and not gui.Satz.Visible and not gui.Ziel.Visible, "Im Film liegt etwas im Bild")

------------------------------------------------------------------ Nacht
setze(karte, {
	Phase = "Nacht",
	Beginn = welt.zeit,
	Runde = 1,
	Korb = 2,
	KorbZiel = 5,
	Bude = "Zu",
	Chip = "",
	KarteBei = "",
	Allein = false,
})
setze(ich, { Kraft = 1, Baelle = 0, Aktion = "", Karte = false, Leben = 3 })
hasan:SetAttribute("Zustand", "Streife")
hasan:SetAttribute("Da", true)
schau(V(0, 3, 52), V(0.25, 0, -1))
laufe(1)
assert(gui.Rennen.Visible and sichtbareKnoepfe() == 1, "Am Anfang gibt es nur Rennen")
assert(gui.Satz.Visible and gui.Satz.Text == satz("Sammeln"))
assert(gui.Chips.Visible and not gui.Ziel.Visible and not gui.Leben.Visible)
setze(ich, { Baelle = 1 })
laufe(0.1)
assert(gui.Ziel.Visible and gui.Ziel.Zahl.Text == "2/5", "Mit Ball in der Hand sieht man den Korb")
setze(ich, { Baelle = 0 })
laufe(0.1)
bild("Nacht")
laufe(4)
assert(not gui.Satz.Visible, "Der Satz bleibt stehen")
post("Ansage", { satz = "Willkommen" })
laufe(0.5)
assert(not gui.Ansage.Visible, "Erst der Gong, dann der Satz")
laufe(1)
assert(gui.Ansage.Visible and gui.Ansage.Worte.Text == Ansagen.satz("Willkommen", 1, sprache))
bild("Ansage")
laufe(4)
assert(not gui.Ansage.Visible)

------------------------------------------------------------------ Aktion, Werfen und Rennen zugleich
schau(V(50, 3, 40), V(0.7, 0, -1))
setze(ich, { Aktion = "Ball", Baelle = 2, Kraft = 0.55, Tempo = "Rennen", Rennwunsch = true })
laufe(0.5)
assert(sichtbareKnoepfe() == 3 and blick.Zielpunkt.Visible)
bild("Knoepfe")
befehle()
gui.Aktion.InputBegan.feuere(touch)
Eingabe.InputEnded.feuere(touch)
erwarte("Druck=Ball")
gui.Rennen.InputBegan.feuere(touch)
erwarte("Rennen=false")
gui.Werfen.InputBegan.feuere(touch)
gui.Werfen.InputBegan.feuere(touch)
erwarte(`Werfen={kamera.CFrame.LookVector}`)
Eingabe.InputBegan.feuere({ KeyCode = r.Enum.KeyCode.E })
Eingabe.InputBegan.feuere({ KeyCode = r.Enum.KeyCode.E }, true)
erwarte("Druck=Ball")
Eingabe.InputBegan.feuere({ KeyCode = r.Enum.KeyCode.LeftShift })
Eingabe.InputEnded.feuere({ KeyCode = r.Enum.KeyCode.LeftShift })
erwarte("Rennen=true Rennen=false")
-- Alle Aktionen haben Wort und Knopf
for name in Nachttexte.WORT do
	setze(ich, { Aktion = name })
	laufe(0.1)
	local form = name == "Korb" and "Ball" or name == "Tor" and "Chip" or name
	assert(gui.Aktion.Visible and gui.Aktion.Kreis[form].Visible, name)
	bild("Aktion" .. name)
end
setze(ich, { Aktion = "Unbekannt", Baelle = 0, AmStand = true })
laufe(0.1)
assert(not gui.Aktion.Visible and gui.Werfen.Visible, "Am Stand hat man immer Bälle")
setze(ich, { Aktion = "", AmStand = false, Tempo = "Schritt", Kraft = 0.2 })
laufe(0.1)
assert(not gui.Werfen.Visible and not blick.Zielpunkt.Visible)
befehle()

------------------------------------------------------------------ Die schwarze Karte
schau(V(0, 3, 45), V(0, 0, -1))
setze(karte, { KarteBei = "A", KarteSeit = welt.zeit })
setze(ich, { Karte = true, KarteSperre = welt.zeit + 6 })
post("Karte", { art = "neu", wer = "A" })
post("Ansage", { satz = "KarteNeu" })
laufe(0.9)
assert(gui.Karte.Visible and gui.Karte.Schloss.Visible and gui.Satz.Text == satz("Karte"))
assert(blick.Kaelte1.Visible, "Kein kalter Hauch")
laufe(0.5)
bild("KarteFrisch")
local ganz = gui.Karte.Rest.Size.Y.Offset
laufe(6)
assert(not gui.Karte.Schloss.Visible)
setze(ich, { Aktion = "Karte" })
laufe(26)
assert(gui.Karte.Rest.Size.Y.Offset < ganz * 0.35, "Die Karte brennt nicht ab")
bild("KarteFastVerbrannt")
-- Beim Freund: Zeichen über ihm, in der eigenen Hand nichts
setze(karte, { KarteBei = "B", KarteSeit = welt.zeit - 10 })
setze(ich, { Karte = false, Aktion = "" })
laufe(0.6)
assert(not gui.Karte.Visible and welt.workspace.Kartenzeichen.Karte.Enabled)
assert((welt.workspace.Kartenzeichen.Position - freund.Character.PrimaryPart.Position).Magnitude < 5)
setze(karte, { KarteBei = "Pappfigur" })
laufe(0.2)
assert(not welt.workspace.Kartenzeichen.Karte.Enabled)

------------------------------------------------------------------ Hasan kommt: Herz, dunkler Rand, Schritte, Schreck
hw.CFrame = r.CFrame.new(0, 4, -45)
laufe(0.5)
assert(not blick.Dunkel1.Visible)
local toene = #welt.toene
hasan:SetAttribute("Zustand", "Jagd")
setze(ich, { Entdeckt = welt.zeit })
laufe(4, function()
	hw.CFrame = r.CFrame.new(0, 4, math.min(35, hw.Position.Z + 0.5))
end)
assert(blick.Dunkel1.Visible and #welt.toene - toene > 12, "Hasan kommt lautlos")
bild("Nah")
post("Vorhang", { ort = V(0, 3, 35) })
hasan:SetAttribute("Da", false)
laufe(0.8)
local laut = 0
for _, o in dienste.SoundService:GetChildren() do
	if string.find(o.Name, "^Kirmes") then
		laut += o.Volume or 0
	end
end
assert(laut < 0.02, "Nach dem Vorhang ist es nicht still")
assert(welt.workspace.Hasanklang.Lobby.Volume < 0.02)
hasan:SetAttribute("Zustand", "Streife")
hw.CFrame = r.CFrame.new(-70, 4, -60)
laufe(0.5)

------------------------------------------------------------------ Versteckt und Luft anhalten
setze(ich, { Versteckt = true, VersteckEnde = welt.zeit + 20, Aktion = "Raus" })
laufe(0.5)
assert(blick.Spalt0.Visible and not gui.Uhr.Visible and not gui.Rennen.Visible)
assert(not welt.workspace.Handlicht.SpotLight.Enabled, "Die Lampe brennt im Versteck")
hasan:SetAttribute("Da", true)
hw.CFrame = r.CFrame.new(0, 4, 34)
setze(ich, { Lauscht = true, Aktion = "Luft" })
befehle()
laufe(0.3)
gui.Aktion.InputBegan.feuere(touch)
erwarte("Halten=true")
laufe(0.5)
bild("Luft")
Eingabe.InputEnded.feuere({ UserInputType = r.Enum.UserInputType.Touch })
erwarte("") -- ein anderer Finger
Eingabe.InputEnded.feuere(touch)
erwarte("Halten=false")
gui.Aktion.InputBegan.feuere(touch)
Eingabe.WindowFocusReleased.feuere()
erwarte("Halten=true Halten=false")
gui.Aktion.InputBegan.feuere(touch)
setze(ich, { Lauscht = false, Aktion = "Raus" })
laufe(0.1)
erwarte("Halten=true Halten=false")
setze(ich, { VersteckEnde = welt.zeit + 4 })
laufe(0.2)
assert(gui.Uhr.Visible and gui.Uhr.Text == "4")
bild("VersteckEnde")
setze(ich, { Versteckt = false, Aktion = "" })
hw.CFrame = r.CFrame.new(-70, 4, -60)

------------------------------------------------------------------ Freund gefangen, dann man selbst
setze(freund, { Gefangen = true })
schau(V(0, 3, 45), V(0, 0, 1))
laufe(1.2)
assert(
	gui.Satz.Text == satz("Freund") and gui.Pfeil.Visible and gui.Pfeil.Text == "‹",
	"Der Pfeil zeigt nicht zum Zelt"
)
bild("FreundGefangen")
setze(ich, { Aktion = "Retten", Hilfe = 0.6 })
befehle()
laufe(0.2)
gui.Aktion.InputBegan.feuere(touch)
laufe(0.2)
erwarte("Halten=true")
bild("Retten")
Eingabe.InputEnded.feuere(touch)
setze(ich, { Aktion = "", Hilfe = 0, Gefangen = true, FreiAb = welt.zeit + 20 })
post("Fang", { wer = "A" })
laufe(0.5)
assert(blick.Schreck1.Visible and not gui.Figur.Visible)
bild("Fang")
laufe(0.8)
assert(blick.Schwarz.Visible and blick.Schwarz.BackgroundTransparency < 0.05)
setze(ich, { Aktion = "Klappern", Leben = 2 })
schau(V(-24, 3, 14), V(1, 0, 0.6))
laufe(1.6)
assert(not blick.Schwarz.Visible and gui.Figur.Visible and gui.Frei.Visible and gui.Leben.Visible)
bild("Gefangen")
befehle()
gui.Figur.Activated.feuere()
erwarte("Figur=1")
post("Klappern", { figur = 5, ort = V(-24, 0, 14) })
laufe(0.9)
assert(welt.workspace.Klapperschein.Umriss.Enabled)
laufe(2)
assert(not welt.workspace.Klapperschein.Umriss.Enabled)
setze(ich, { Gefangen = false, Aktion = "" })
setze(freund, { Gefangen = false })
laufe(0.2)
assert(not gui.Leben.Visible)
setze(ich, { Leben = 1 })
laufe(1)
assert(gui.Leben.Visible, "Ein verlorenes Leben sieht man kurz")
laufe(3)
assert(not gui.Leben.Visible)

------------------------------------------------------------------ Fahrgeschäfte, Chip, Finale, Tor
karte:SetAttribute("Bude", "Offen")
laufe(1)
assert(gui.Satz.Text == satz("Chips") and not gui.Ziel.Visible and gui.Chips.Visible)
for name in { Aufprall = 1, Kichern = 1, TorAuf = 1, Starren = 1, Stimme = 1, Unbekannt = 1 } do
	post("Ton", { name = name, ort = V(0, 3, 0) })
end
post("Ton", { name = "Umfallen" })
post("Flug", { von = V(50, 5, 40), tempo = V(0, 9, -62), schwere = 60, dauer = 1, wer = "A" })
laufe(0.3)
assert(welt.workspace.Flugball.Position.Z < 30)
post("Getroffen", { ort = V(50, 3, 20), wer = "A" })
laufe(1)
assert(welt.workspace.Flugball.Position.Y < -50)
setze(karte, { Bude = "Fertig", Chip = "Liegt", ChipOrt = V(58, 4, 31) })
laufe(1)
assert(gui.Satz.Text == satz("Chip") and (welt.workspace.Goldchip.Position - V(58, 5, 31)).Magnitude < 1)
setze(karte, { Chip = "", Chips = 2, ZuBis = 0 })
laufe(0.5)
local voll = 0
for _, x in gui.Chips:GetChildren() do
	voll += x.Name == "Platz" and x.Muenze.Visible and 1 or 0
end
assert(voll == 2, "Chipreihe zeigt nicht zwei")
bild("ChipsZwei")
-- Während der Fahrt ist der Bildschirm frei für das Fahrgeschäft
setze(ich, { Fahrt = "Scooter" })
laufe(0.3)
assert(not gui.Chips.Visible and sichtbareKnoepfe() == 0)
setze(ich, { Fahrt = "" })
setze(karte, { Phase = "Finale", Chips = 3 })
schau(V(20, 3, 20), V(1, 0, 0))
laufe(1.5)
assert(gui.Satz.Text == satz("Finale") and gui.Pfeil.Visible)
local pfeil = dienste.CollectionService:GetTagged("Fluchtpfeil")[1]
setze(karte, { Phase = "Flucht", FluchtSeit = welt.zeit, TorSeit = welt.zeit })
schau(V(0, 3, 30), V(0, 0, 1))
laufe(3)
assert(gui.Satz.Text == satz("Tor") and not gui.Chips.Visible and gui.Torbalken.Visible)
assert(pfeil.Transparency < 0.8, "Der Weg zum Tor leuchtet nicht")
setze(ich, { Tempo = "Rennen", Kraft = 0.4 })
laufe(0.1)
bild("Flucht")
setze(ich, { Draussen = true })
laufe(1)
assert(gui.Satz.Visible and gui.Satz.Text == satz("Draussen") and sichtbareKnoepfe() == 0)
bild("Draussen")

------------------------------------------------------------------ Ende
local function ende(name, gut, einer, zweiter)
	setze(karte, { Phase = "Ende", Gut = gut, Schluss = welt.zeit })
	setze(ich, { Draussen = einer })
	setze(freund, { Draussen = zweiter })
	laufe(2)
	assert(gui.Schluss.Text == satz(name) and not gui.Nochmal.Visible and sichtbareKnoepfe() == 0)
	laufe(1.5)
	assert(gui.Nochmal.Visible)
end
ende("Gewonnen", true, true, true)
bild("EndeGut")
ende("Einer", true, true, false)
ende("Verloren", false, false, false)
bild("EndeSchlecht")
befehle()
gui.Nochmal.Activated.feuere()
erwarte("Nochmal=nil")
setze(ich, { Reise = "los" })
laufe(0.1)
assert(not gui.Nochmal.Visible, "Auf der Reise gibt es kein „Noch einmal“")

-- Neue Runde: Die Sätze kommen wieder
setze(karte, { Phase = "Nacht", Runde = 2, Bude = "Zu", Chip = "", Korb = 0, Beginn = welt.zeit, TorSeit = "nichts" })
setze(ich, { Draussen = false })
laufe(1)
assert(gui.Satz.Visible and gui.Satz.Text == satz("Sammeln"))

------------------------------------------------------------------ Wurzel, Figur und Teile dürfen fehlen
hasan.PrimaryPart = nil
hw.Parent = nil
freund.Character = nil
ich.Character = nil
karte.Karussell:Destroy()
laufe(1.5)

------------------------------------------------------------------ Lage: nichts anderes liegt auf einem Knopf
ich.Character = welt.neu("Model")
setze(karte, { KarteBei = "A", KarteSeit = welt.zeit })
setze(ich, { Aktion = "Luft", Baelle = 2, Karte = true, KarteSperre = welt.zeit + 6, Reise = "nichts" })
post("Ansage", { satz = "KarteNeu" })
laufe(1.6)
for _, masz in { { 844, 390 }, { 667, 375 }, { 1180, 820 } } do
	h.groesse(masz[1], masz[2])
	local function frei(name)
		local a = gui[name]
		assert(a.Visible, name)
		local breite = name == "Ansage" and math.min(460, a.AbsoluteSize.X) or a.AbsoluteSize.X
		local links = a.AbsolutePosition.X + (a.AbsoluteSize.X - breite) / 2
		for _, b in gui:GetChildren() do
			if b.ClassName == "TextButton" and b.Visible or (name == "Ansage" and b.Name == "Karte") then
				local p, g = b.AbsolutePosition, b.AbsoluteSize
				assert(
					links + breite <= p.X
						or p.X + g.X <= links
						or a.AbsolutePosition.Y + a.AbsoluteSize.Y <= p.Y
						or p.Y + g.Y <= a.AbsolutePosition.Y,
					`{name} liegt auf {b.Name} bei {masz[1]}`
				)
			end
		end
	end
	frei("Ansage")
	frei("Karte")
	frei("Ziel")
end

------------------------------------------------------------------ Texte
local zahl = 0
for de, fr in Nachttexte.FR do
	zahl += 1
	assert(fr ~= "" and fr ~= de and select(2, string.gsub(de, "#", "")) == select(2, string.gsub(fr, "#", "")), de)
end
for _, liste in { Nachttexte.SATZ, Nachttexte.WORT } do
	for name, de in liste do
		assert(Nachttexte.FR[de], "Ohne Französisch: " .. name)
		gezeigt[de] = true
	end
end
gezeigt.Shift = true -- nur am Rechner
for de in Nachttexte.FR do
	assert(gezeigt[de], "Übrig in Nachttexte.luau: " .. de)
end
local SCHLUESSEL = {
	"Willkommen",
	"Ball",
	"KarteNeu",
	"BudeAuf",
	"Chip",
	"ChipLetzter",
	"Strom",
	"Puppen",
	"Finale",
	"Flucht",
	"Gefangen",
	"Laufen",
}
for i = 1, 5 do
	table.insert(SCHLUESSEL, "Locken" .. i)
end
for _, name in SCHLUESSEL do
	local liste = assert(Ansagen.SAETZE[name], name)
	assert(#liste >= 2)
	for _, s in liste do
		assert(s.de ~= s.fr and utf8.len(s.de) <= 65 and utf8.len(s.fr) <= 65, s.de)
	end
	assert(Ansagen.satz(name, 1, "de") ~= Ansagen.satz(name, 2, "de") and Ansagen.satz(name, nil, "fr"))
end
assert(Ansagen.satz("Gibtsnicht", 1, "de") == nil)

------------------------------------------------------------------ Töne: alle aus der Schnittstelle, und jede Aufnahme gibt es
local Klang = welt.lade("src/client/Kirmes/Nachtklang")
local Zeiten, Neue = welt.lade("src/shared/ToeneZeiten"), welt.lade("src/shared/MusikZeiten")
local datei = { Aufprall = true, Luft = true, Schalter = true, Wasser = true, Hall = true }
local VERLANGT =
	"Ballnahme Ballkorb Aufprall Spindtuer Klatschen Kichern Starren Stimme TuerAuf TorAuf ChipNimm ChipRein Umfallen"
for _, name in string.split(VERLANGT, " ") do
	assert(Klang.TOENE[name], "Ohne Ton: " .. name)
end
local function gebaut()
	local n = 0
	for _, o in welt.workspace.Terrain:GetChildren() do
		n += o.Name == "Nachtton" and 1 or 0
	end
	return n
end
for name, schichten in Klang.TOENE do
	for _, s in schichten do
		assert(datei[s[1]] or Zeiten[s[1]] or Neue[s[1]], `{name}: {s[1]} gibt es nicht`)
	end
	post("Ton", { name = name, ort = V(0, 3, 0) })
end
laufe(13)
local vorher = gebaut()
for _ = 1, 20 do
	post("Ton", { name = "Aufprall", ort = V(0, 3, 0) })
end
laufe(0.5)
assert(gebaut() - vorher <= 4, "Töne werden immer wieder neu gebaut")
print(`Nachtschirm, Nachtklang und Nachtlicht: alle Zustände in Ordnung, {zahl} Texte ({sprache})`)
