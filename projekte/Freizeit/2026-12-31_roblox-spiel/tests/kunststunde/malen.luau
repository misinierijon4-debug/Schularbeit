-- Spielt das Malen auf einem nachgebauten Handy durch: Finger aufsetzen, ziehen, loslassen, warten, Antwort.
-- Start: lune run tests/kunststunde/malen [Bild.json]
local krakel = require("./krakel")
local handy = require("./handy")
local Stift = require("./laden").lade("Stift")
local r = require("@lune/roblox")

for _, sprache in { "de", "fr" } do
	local h = handy.neu(sprache)
	local welt = h.welt
	local gesendet, steuerung, zurueck, wunsch = {}, true, 0, "Sonne"
	local malen = welt.lade("src/client/Kunststunde/Malen").neu({
		gui = h.gui,
		sende = function(name, wert)
			table.insert(gesendet, { name = name, wert = wert })
		end,
		steuerung = function(an)
			steuerung = an
		end,
		zurueck = function()
			zurueck += 1
		end,
		wunsch = function()
			return wunsch
		end,
	})
	h.groesse(844, 390)
	local flaeche = h.gui.Leinwand.Flaeche
	local function laufe(dauer)
		welt.laufe(dauer, function()
			malen.schritt()
		end)
	end
	local function male(striche)
		for _, s in striche do
			h.finger(flaeche, s)
			laufe(0.2)
		end
	end

	malen.auf()
	laufe(0.6)
	assert(malen.offen() and not steuerung and h.gui.Leinwand.Enabled)
	local knoepfe = welt.dienste.ProximityPromptService
	assert(knoepfe.Enabled == false, "Der Knopf „Tafel · Malen“ klebt auf dem Bild")
	assert((welt.workspace.CurrentCamera.CFrame.Position - r.Vector3.new(-48, 6.2, 6.6)).Magnitude < 0.01)
	-- Während man malt, geht nichts weg. Erst nach der Wartezeit, und nur einmal
	local striche = krakel.male("Sonne", 5)
	male(striche)
	assert(#gesendet == 0 and #flaeche.Kreide:GetChildren() > 20, "Der eigene Strich ist sichtbar")
	laufe(1)
	assert(#gesendet == 1 and gesendet[1].name == "Malen")
	assert(Stift.pruefe(gesendet[1].wert), "Der Server nimmt es an")
	laufe(1)
	assert(#gesendet == 1, "Nicht doppelt senden")
	h.finger(flaeche, striche[1])
	laufe(1.5)
	assert(#gesendet == 1, "Beim Warten auf die Antwort malt man nicht weiter")
	-- Nicht erkannt, dann mit Hilfe
	malen.ergebnis({ grund = "Unklar" })
	assert(#flaeche.Kreide:GetChildren() == 0 and #flaeche.Hilfe:GetChildren() == 0)
	local worte = h.gui.Malknoepfe.Worte
	assert(worte.Text == (sprache == "fr" and "Presque ! Essaie encore." or "Fast! Noch einmal."))
	malen.ergebnis({ grund = "Unklar", hilfe = "Sonne" })
	assert(#flaeche.Hilfe:GetChildren() > 20, "Die blasse Form ist da")
	-- Wischen verwirft
	h.finger(flaeche, striche[1])
	assert(h.gui.Malknoepfe.Wischen.Visible)
	h.gui.Malknoepfe.Wischen.Activated.feuere()
	laufe(2)
	assert(#gesendet == 1 and not h.gui.Malknoepfe.Wischen.Visible)
	-- Der Server schweigt: nach 4 Sekunden geht es weiter
	male(striche)
	laufe(1)
	assert(#gesendet == 2)
	laufe(4.5)
	male(striche)
	laufe(1)
	assert(#gesendet == 3)
	-- Richtig: kurz zusehen, dann zurück ins Spiel
	malen.ergebnis({ ok = true, art = "Sonne" })
	laufe(0.5)
	assert(malen.offen())
	laufe(0.6)
	assert(not malen.offen() and steuerung and zurueck == 1 and not h.gui.Leinwand.Enabled)
	assert(knoepfe.Enabled == true, "Nach dem Malen müssen die Knöpfe der Karte wieder da sein")
	-- Abbrechen geht immer
	malen.auf()
	laufe(0.1)
	h.gui.Malknoepfe.Zurueck.Activated.feuere()
	assert(not malen.offen() and steuerung and zurueck == 2)
	-- Sehr langes Gekritzel bleibt klein
	malen.auf()
	local lang = {}
	for i = 1, 3000 do
		lang[i] = { 100 + i * 37 % 600, 20 + i * 53 % 340 }
	end
	h.finger(flaeche, lang)
	laufe(1.2)
	assert(Stift.pruefe(gesendet[#gesendet].wert) and #flaeche.Kreide:GetChildren() <= 600)
	h.pruefeKnoepfe(h.gui.Malknoepfe)

	-- Bilder zur Kontrolle
	local ziel = require("@lune/process").args[1]
	if ziel and sprache == "de" then
		malen.zu()
		malen.auf()
		laufe(0.6)
		male(krakel.male("Sonne", 7))
		h.speichere(ziel .. "-malen.json")
		malen.zu()
		wunsch = "Bruecke"
		malen.auf()
		laufe(0.6)
		malen.ergebnis({ grund = "Unklar", hilfe = "Bruecke" })
		h.speichere(ziel .. "-hilfe.json")
	end
end
print("Malen geprüft: Deutsch und Französisch, Finger, Warten, Hilfe, Wischen, Abbrechen, Server schweigt.")
