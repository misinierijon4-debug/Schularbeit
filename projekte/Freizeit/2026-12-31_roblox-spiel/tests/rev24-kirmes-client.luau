-- Bedienbare Wege testen: echte HUD-Module, keine erfundenen Direktaufrufe am Spielserver.
local r = require("@lune/roblox")
local Attrappe = require("./attrappe")

local function vorbereiten(nacht)
	local w = Attrappe.neu()
	w.objekte["src/client/FindFirstChild"] = function()
		return nil -- kein optionales Film-/Kulissenmodell nötig
	end
	w.dienste.UserInputService.InputChanged = w.signal()
	w.dienste.UserInputService.KeyboardEnabled = true
	w.dienste.UserInputService.GetFocusedTextBox = function()
		return nil
	end
	local ich = w.spieler("Eins", 0, 0)
	ich.UserId = 12
	ich:SetAttribute("Sprache", "fr")
	w.dienste.Players.LocalPlayer = ich
	local gui = w.neu("PlayerGui", { Name = "PlayerGui" })
	gui.Parent = ich
	local remote = w.neu("RemoteEvent", { Name = nacht })
	remote.Parent = w.shared
	local karte = w.neu("Model", { Name = nacht })
	return w, ich, karte, remote
end

local function pruefe()
	local w, ich, karte, remote = vorbereiten("Kirmes")
	karte.Parent = w.workspace
	local nah, fern = w.spieler("Nah", 4, 0), w.spieler("Fern", 18, 0)
	nah.UserId, fern.UserId = 14, 22
	nah:SetAttribute("Gefangen", true)
	fern:SetAttribute("Gefangen", true)
	karte:SetAttribute("Phase", "Finale")
	local hud = w.lade("src/client/Kirmes/Start").start(karte)
	local taste = hud.Aktion
	assert(taste.Visible and taste.Text == "Retirer le masque (3 s)")
	taste.Activated.feuere()
	taste.Activated.feuere()
	assert(
		#w.befehle == 1 and w.befehle[1].name.art == "Befreien" and w.befehle[1].name.zielId == 14,
		"Retter erreicht seinen Partner nicht"
	)
	nah:SetAttribute("Gefangen", false)
	karte:SetAttribute("TorOffen", true)
	taste.Activated.feuere()
	assert(#w.befehle == 1, "Veraltete Rettungsanzeige schickt Haupttor")
	w.laufe(0.3)
	assert(taste.Text == "ENTRÉE PRINCIPALE")
	w.tasten.KirmesAktion("KirmesAktion", r.Enum.UserInputState.Begin)
	assert(w.befehle[2].name.art == "Haupttor")
	ich:SetAttribute("Gefangen", true)
	w.laufe(0.3)
	assert(not taste.Visible and hud.KarussellLicht.Visible)
	karte:SetAttribute("Phase", "Ende")
	w.laufe(0.3)
	assert(not hud.KarussellLicht.Visible and taste.Text == "REJOUER")
	taste.Activated.feuere()
	ich:SetAttribute("NochmalBereit", true)
	w.laufe(0.3)
	taste.Activated.feuere()
	assert(#w.befehle == 3 and w.befehle[3].name.art == "Nochmal" and taste.Text == "En attente des autres joueurs")

	-- Ein Touchkontakt hält Rennen, Loslassen außerhalb des Knopfes löst es.
	local finger = { UserInputType = r.Enum.UserInputType.Touch }
	hud.Rennen.InputBegan.feuere(finger)
	assert(ich:GetAttribute("KirmesRennt") == true)
	w.dienste.UserInputService.InputEnded.feuere(finger)
	assert(ich:GetAttribute("KirmesRennt") == false)
	hud.Lampe.Activated.feuere()
	assert(ich:GetAttribute("KirmesLampeAn") == false)
	hud.Lampe.Activated.feuere()
	assert(ich:GetAttribute("KirmesLampeAn") == true)

	-- Szenenattribute kommen schon vor der Verbindung, im Spiel später zusätzlich ein Event.
	local start = w.zeit - 6
	local kam = w.neu("Camera", { CameraType = r.Enum.CameraType.Custom, CFrame = r.CFrame.new() })
	w.workspace.CurrentCamera = kam
	karte:SetAttribute("FilmRunde", 5)
	karte:SetAttribute("FilmDauer", 8)
	karte:SetAttribute("FilmStart", start)
	w.laufe(0.1)
	assert(ich:GetAttribute("FilmLaeuft") == true and not hud.Enabled)
	assert(kam.CameraType == r.Enum.CameraType.Scriptable)
	remote.OnClientEvent.feuere({ art = "Film", runde = 5, start = start, dauer = 8 })
	hud.Aktion.Activated.feuere()
	w.tasten.KirmesAktion("KirmesAktion", r.Enum.UserInputState.Begin)
	assert(#w.befehle == 3, "Verdeckter Aktionsknopf sendet während Film")
	w.laufe(2.1, function()
		w.dienste.RunService.RenderStepped.feuere()
	end)
	assert(not ich:GetAttribute("FilmLaeuft") and hud.Enabled)
	assert(kam.CameraType == r.Enum.CameraType.Custom)
	remote.OnClientEvent.feuere({ art = "Film", runde = 5, start = start, dauer = 8 })
	assert(not ich:GetAttribute("FilmLaeuft"))
	remote.OnClientEvent.feuere({ art = "Film", runde = 4, start = w.zeit, dauer = 7 })
	assert(ich:GetAttribute("FilmLaeuft"))
	ich.PlayerGui.KirmesKino.Ueberspringen.Activated.feuere()
	assert(not ich:GetAttribute("FilmLaeuft") and hud.Enabled)
	assert(kam.CameraType == r.Enum.CameraType.Custom)
	print("Kirmes-Touch, Distanz, Rettung, Neustart, Q, Lampe, laufender Film, Eventduplikat und Abbruch geprüft.")
end

pruefe()
