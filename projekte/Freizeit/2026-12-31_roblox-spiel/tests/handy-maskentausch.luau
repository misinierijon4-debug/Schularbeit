-- Schnellster erlaubter Touch-Durchlauf: echte Buttons und Serverereignisse.
-- Beweist, dass auch die kurze Fahrt beide Spiellogik-Stufen darstellt.
local Attrappe = require("./attrappe")
local r = require("@lune/roblox")
for _, n in { 1, 2 } do
	local w = Attrappe.neu()
	w.objekte["src/client/FindFirstChild"] = function()
		return nil
	end
	local input = w.dienste.UserInputService
	input.TouchEnabled, input.MouseEnabled, input.KeyboardEnabled = true, false, false
	input.InputChanged = w.signal()
	input.WindowFocusReleased = w.signal()
	local p = w.spieler("Ich", 0, 0)
	p.UserId = 11
	p:SetAttribute("Sprache", "fr")
	local leute = { p }
	if n == 2 then
		local q = w.spieler("Cousin", 0, 0)
		q.UserId = 22
		table.insert(leute, q)
	end
	w.dienste.Players.LocalPlayer = p
	w.neu("PlayerGui", { Name = "PlayerGui" }).Parent = p
	local rx = w.neu("RemoteEvent", { Name = "Kirmes" })
	rx.Parent = w.shared
	local karte = w.neu("Model", { Name = "Kirmes" })
	karte.Parent = w.workspace
	local Regeln = w.lade("src/shared/Kirmes/Regeln")
	-- Deterministischer Testfall mit dem örtlichen Spieler als Maskenkandidat.
	local saat = 1
	if n == 2 then
		for k = 1, 100 do
			local rules = Regeln.neu({ saat = k, erstFahrt = "Budengasse" })
			for _, a in leute do
				rules.spielerDazu(a.UserId)
			end
			rules.starteAkt(1)
			rules.starteTausch(0)
			if rules.zustand().tauschAngeboten == p.UserId then
				saat = k
				break
			end
		end
	end
	local srv = w.lade("src/server/Kirmes/Start").neu({
		karte = karte,
		remote = {
			FireClient = function(_, wer, d)
				if wer == p then
					rx.OnClientEvent.feuere(d)
				end
			end,
		},
		spielerListe = function()
			return leute
		end,
		uhr = function()
			return w.zeit
		end,
		geschafft = function() end,
		sammler = function()
			return {}
		end,
		saat = saat,
		erstFahrt = "Budengasse",
	})
	local hud = w.lade("src/client/Kirmes/Start").start(karte)
	srv.starteAkt(1)
	local ort = Regeln.FAHRT_NACH_ID.Budengasse.ort
	p.Character.PrimaryPart.CFrame = r.CFrame.new(ort[1], ort[2], ort[3])
	local gesendet = 0
	local function tippe(knopf, art)
		knopf.Activated.feuere()
		gesendet += 1
		assert(gesendet == #w.befehle, "Genau eine Nachricht")
		local daten = w.befehle[gesendet].name
		assert(daten.art == art and srv.empfange(p, daten), "Server nimmt echten Touch-Befehl an: " .. art)
	end
	for _ = 1, Regeln.FAHRT_NACH_ID.Budengasse.ziel do
		w.laufe(0.4)
		srv.schritt(0.2)
		assert(hud.Aktion.Visible, "Schnelle Fahrt am HUD verfügbar")
		tippe(hud.Aktion, "FahrtAktion")
	end
	assert(
		karte:GetAttribute("Phase") == "Tausch" and hud.Dunkelheit.Visible and not hud.Anklage.Visible,
		"Maskentausch vor Anklage wirklich sichtbar"
	)
	if n == 2 then
		assert(hud.Dunkelheit.TauschWahl.Visible, "Nur der ausgewählte Testspieler bekommt die Wahl")
		tippe(hud.Dunkelheit.TauschWahl.Annehmen, "TauschWahl")
	else
		assert(not hud.Dunkelheit.TauschWahl.Visible, "Solo ohne unnötige menschliche Rollenwahl")
	end
	local dauer = if n == 1 then Regeln.DAUER.TauschDunkel else Regeln.DAUER.TauschWahl
	w.laufe(dauer - 0.1)
	srv.schritt(0.2)
	assert(
		karte:GetAttribute("Phase") == "Tausch" and hud.Dunkelheit.Visible,
		"Wartezeit wird nicht zufällig verkürzt"
	)
	w.laufe(0.2)
	srv.schritt(0.2)
	assert(karte:GetAttribute("Phase") == "Akt" and not hud.Dunkelheit.Visible, "Maske beendet sich automatisch")
	if n == 2 then
		assert(hud.Tricks.Visible, "Gewählter Hasan kann nach schneller Fahrt echte Tricks auslösen")
		tippe(hud.Tricks.LichtAus, "Trick")
		w.laufe(Regeln.DAUER.TrickSperre + 0.2)
		srv.schritt(0.2)
		assert(karte:GetAttribute("Phase") == "Akt" and hud.Tricks.Visible, "Mindestens zweite Trickchance")
		tippe(hud.Tricks.Pappfigur, "Trick")
		w.laufe(1)
	else
		w.laufe(Regeln.DAUER.TrickSperre + 1.1)
	end
	srv.schritt(0.2)
	assert(
		karte:GetAttribute("Phase") == "Anklage" and hud.Anklage.Visible and not hud.Dunkelheit.Visible,
		"Sichtbare Anklage nach schneller Fahrt ohne weiteren Klick"
	)
	print(n, "Spieler: Touch-Fahrt, Maskentausch, Trickfenster, Anklage vollständig")
end
