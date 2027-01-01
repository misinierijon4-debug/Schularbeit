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

return function()
	local w, ich, karte = vorbereiten("Kirmes")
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

	local n, p, schule, remote = vorbereiten("Nachsitzen")
	local zweiter = n.spieler("AuchGerade", 0, 0)
	zweiter.UserId = 14
	schule:SetAttribute("Phase", "Kunst")
	local schirm = n.lade("src/client/Nachsitzen/Start").start(schule)
	n.tasten.NachsitzenAktion("NachsitzenAktion", r.Enum.UserInputState.Begin)
	assert(schirm.MalAuswahl.Visible and schirm.MalAuswahl.Tuer.Visible)
	schirm.MalAuswahl.Zeichnen.Activated.feuere()
	local tafel = schirm.MalTafel
	local feld = tafel.Zeichenfeld
	assert(tafel.Visible and tafel.Abgeben.Text == "Envoyer", "Zeichentafel bleibt leer")
	-- Eine echte Tür-Vorlage mit Fingerbewegungen zeichnen; genau das resultierende Paket erkennen lassen.
	local formen = n.lade("src/shared/Kunststunde/Formen")
	local erkennen = n.lade("src/shared/Nachsitzen/Erkennen")
	feld.werte.AbsoluteSize = r.Vector2.new(300, 200)
	feld.werte.AbsolutePosition = r.Vector2.new(13, 29)
	local input = n.dienste.UserInputService
	for _, strich in formen.vorlagen.Tuer[1] do
		local finger = { UserInputType = r.Enum.UserInputType.Touch }
		for i, punkt in strich do
			finger.Position = r.Vector3.new(13 + 200 * punkt[1], 29 + 200 * punkt[2], 0)
			if i == 1 then
				feld.InputBegan.feuere(finger)
			else
				input.InputChanged.feuere(finger)
			end
		end
		input.InputEnded.feuere(finger)
	end
	tafel.Abgeben.Activated.feuere()
	assert(not tafel.Visible and #n.befehle == 1 and n.befehle[1].name.art == "Malen")
	local paket = n.befehle[1].name.striche
	local gueltig, anzahl = erkennen.pruefeStriche(paket)
	assert(
		gueltig and anzahl <= 64 and erkennen.erkenne(paket) == "Tuer",
		"Vom Finger bis zur Erkennung geht die Tür verloren"
	)
	remote.OnClientEvent.feuere({ art = "MalenErgebnis", erkannt = false, grund = "zu_weit" })
	assert(schirm.Meldung.Text == "Rapproche-toi du tableau.")
	schirm.Aktion.Activated.feuere()
	schirm.MalAuswahl.Zeichnen.Activated.feuere()
	tafel.Abgeben.Activated.feuere()
	assert(tafel.Visible and #n.befehle == 1, "Alte Zeichnung in der neuen Eingabe")
	schule:SetAttribute("Phase", "Gesicht")
	remote.OnClientEvent.feuere({ art = "GesichtStart" })
	assert(not tafel.Visible and not schirm.GesichtEnde.Visible, "Ohne zugewiesene Seite für andere gezeichnet")
	p:SetAttribute("GesichtSeite", "Links")
	assert(schirm.GesichtEnde.Visible, "Spät zugewiesene Seite fehlt")
	schirm.GesichtEnde.Hoch.Activated.feuere()
	assert(n.befehle[2].name.seite == "Links" and n.befehle[2].name.richtung == "Hoch")
	p:SetAttribute("GesichtSeite", nil)
	assert(not schirm.GesichtEnde.Visible)
	n.geht(zweiter)
	p:SetAttribute("GesichtSeite", "Rechts")
	remote.OnClientEvent.feuere({ art = "GesichtStand", ergebnis = "Verwirrt" })
	schirm.GesichtEnde.Runter.Activated.feuere()
	assert(n.befehle[3].name.seite == "Rechts" and n.befehle[3].name.richtung == "Runter")
	schule:SetAttribute("Phase", "Ende")
	assert(not schirm.GesichtEnde.Visible)

	-- Optionaler Film belegt die Kamera, auch wenn der Spieler noch in der Kreidewelt ist.
	local kam = n.neu("Camera", { CameraType = r.Enum.CameraType.Custom, CFrame = r.CFrame.new() })
	n.workspace.CurrentCamera = kam
	p:SetAttribute("Welt", "Kreide")
	n.dienste.RunService.RenderStepped.feuere()
	assert(kam.CameraType == r.Enum.CameraType.Scriptable)
	local fertig, filmOrt = nil, r.CFrame.new(0, 50, 0)
	n.objekte["src/client/FindFirstChild"] = function(_, kind)
		return kind == "FilmNachsitzen" and function()
			return "src/client/FilmNachsitzen"
		end or nil
	end
	n.neu("Model", { Name = "Roan" }).Parent = n.shared
	n.ersetze("src/client/FilmNachsitzen", {
		runde = function(o)
			fertig = o.fertig
			kam.CameraType, kam.CFrame = r.Enum.CameraType.Scriptable, filmOrt
			return function() end
		end,
	})
	remote.OnClientEvent.feuere({ art = "Film", film = "Kreidewelt" })
	n.dienste.RunService.RenderStepped.feuere()
	assert(fertig and kam.CFrame == filmOrt, "Kreidekamera überschreibt Filmaufnahme")
	local endeAlt = fertig
	remote.OnClientEvent.feuere({ art = "Film", film = "Kreidewelt", start = n.zeit + 1 })
	endeAlt()
	n.dienste.RunService.RenderStepped.feuere()
	assert(kam.CFrame == filmOrt, "Alter Film gibt die neue Kamera frei")
	kam.CameraType = r.Enum.CameraType.Custom -- vorgegebenes Ende des Film-Moduls
	fertig()
	n.dienste.RunService.RenderStepped.feuere()
	assert(kam.CFrame ~= filmOrt, "Nach dem Film fehlt die Kreidekamera")
	p:SetAttribute("Welt", "Schule")
	n.dienste.RunService.RenderStepped.feuere()
	assert(kam.CameraType == r.Enum.CameraType.Custom, "Kamera bleibt auf Scriptable hängen")
	kam.CameraType = r.Enum.CameraType.Scriptable
	n.dienste.RunService.RenderStepped.feuere()
	assert(kam.CameraType == r.Enum.CameraType.Scriptable, "Andere Kamera ohne Besitz zurückgesetzt")
end
