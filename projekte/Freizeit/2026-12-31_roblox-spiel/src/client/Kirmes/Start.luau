-- Handy-Oberfläche für Nacht 2 „Hasans Kirmes“.
-- Sparsame Anzeigen, zwei Daumen genügen, Deutsch & Französisch, ohne Lesen über Symbole verständlich.
-- Der Client zeigt nur das, was der Server ihm sendet – er kennt nie, wer ein anderer Hasan ist.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Regeln = require(Shared:WaitForChild("Kirmes"):WaitForChild("Regeln"))
local Texte = require(Shared:WaitForChild("Kirmes"):WaitForChild("Texte"))

local M = {}

local function istFr(spieler: Player): boolean
	return spieler:GetAttribute("Sprache") == "fr"
end

local function knopf(
	eltern: Instance,
	name: string,
	text: string,
	pos: UDim2,
	groesse: UDim2,
	farbe: Color3
): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
	b.Text = text
	b.Position = pos
	b.Size = groesse
	b.BackgroundColor3 = farbe
	b.BackgroundTransparency = 0.1
	b.TextColor3 = Color3.fromRGB(248, 236, 212)
	b.Font = Enum.Font.GothamBold
	b.TextScaled = true
	b.AutoButtonColor = true
	b.Parent = eltern
	local ecke = Instance.new("UICorner")
	ecke.CornerRadius = UDim.new(0, 14)
	ecke.Parent = b
	return b
end

function M.start(karte: Instance)
	local me = Players.LocalPlayer
	local remote = ReplicatedStorage:WaitForChild("Kirmes") :: RemoteEvent
	local gui = Instance.new("ScreenGui")
	gui.Name = "KirmesHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	gui.DisplayOrder = 4
	gui.Parent = me:WaitForChild("PlayerGui")

	local function tr(s: string): string
		return Texte.t(s, istFr(me))
	end

	-- Oben Mitte: schmale Statuszeile (Akt / Chips / Fortschritt)
	local status = Instance.new("TextLabel")
	status.Name = "Status"
	status.AnchorPoint = Vector2.new(0.5, 0)
	status.Position = UDim2.new(0.5, 0, 0, 12)
	status.Size = UDim2.fromOffset(320, 42)
	status.BackgroundColor3 = Color3.fromRGB(24, 15, 18)
	status.BackgroundTransparency = 0.25
	status.TextColor3 = Color3.fromRGB(252, 224, 168)
	status.Font = Enum.Font.GothamBold
	status.TextScaled = true
	status.Text = tr("HASANS KIRMES")
	status.Parent = gui
	local stEcke = Instance.new("UICorner")
	stEcke.CornerRadius = UDim.new(0, 14)
	stEcke.Parent = status

	-- Kurzer Hinweis-Balken (Spuren, Klatschen, Wahrsagerin, geheimer Auftrag)
	local meldung = Instance.new("TextLabel")
	meldung.Name = "Meldung"
	meldung.AnchorPoint = Vector2.new(0.5, 0)
	meldung.Position = UDim2.new(0.5, 0, 0, 62)
	meldung.Size = UDim2.fromOffset(360, 36)
	meldung.BackgroundColor3 = Color3.fromRGB(36, 18, 24)
	meldung.BackgroundTransparency = 0.2
	meldung.TextColor3 = Color3.fromRGB(255, 232, 188)
	meldung.Font = Enum.Font.GothamMedium
	meldung.TextScaled = true
	meldung.Visible = false
	meldung.Parent = gui

	local meldungBis = 0
	local function zeigeMeldung(text: string, sek: number)
		meldung.Text = text
		meldung.Visible = true
		meldungBis = os.clock() + sek
	end

	-- Vollbild-Dunkelheit & private Tausch-Wahl (nur beim Getauschten sichtbar, alle anderen sehen 5s Schwarz)
	local dunkel = Instance.new("Frame")
	dunkel.Name = "Dunkelheit"
	dunkel.Size = UDim2.fromScale(1, 1)
	dunkel.BackgroundColor3 = Color3.fromRGB(6, 4, 8)
	dunkel.BackgroundTransparency = 0
	dunkel.Visible = false
	dunkel.ZIndex = 10
	dunkel.Parent = gui

	local tauschBox = Instance.new("Frame")
	tauschBox.Name = "TauschWahl"
	tauschBox.AnchorPoint = Vector2.new(0.5, 0.5)
	tauschBox.Position = UDim2.fromScale(0.5, 0.5)
	tauschBox.Size = UDim2.fromOffset(320, 170)
	tauschBox.BackgroundColor3 = Color3.fromRGB(30, 12, 18)
	tauschBox.Visible = false
	tauschBox.ZIndex = 11
	tauschBox.Parent = dunkel
	local tEcke = Instance.new("UICorner")
	tEcke.CornerRadius = UDim.new(0, 18)
	tEcke.Parent = tauschBox

	local tauschTitel = Instance.new("TextLabel")
	tauschTitel.Size = UDim2.new(1, -20, 0, 56)
	tauschTitel.Position = UDim2.fromOffset(10, 12)
	tauschTitel.BackgroundTransparency = 1
	tauschTitel.TextColor3 = Color3.fromRGB(255, 224, 160)
	tauschTitel.Font = Enum.Font.GothamBold
	tauschTitel.TextScaled = true
	tauschTitel.Text = tr("Maske annehmen?")
	tauschTitel.ZIndex = 12
	tauschTitel.Parent = tauschBox

	local jaKnopf = knopf(
		tauschBox,
		"Annehmen",
		tr("ANNEHMEN"),
		UDim2.fromScale(0.06, 0.52),
		UDim2.fromScale(0.42, 0.36),
		Color3.fromRGB(148, 30, 40)
	)
	jaKnopf.ZIndex = 12
	local neinKnopf = knopf(
		tauschBox,
		"Ablehnen",
		tr("ABLEHNEN"),
		UDim2.fromScale(0.52, 0.52),
		UDim2.fromScale(0.42, 0.36),
		Color3.fromRGB(48, 42, 54)
	)
	neinKnopf.ZIndex = 12

	jaKnopf.Activated:Connect(function()
		tauschBox.Visible = false
		remote:FireServer({ art = "TauschWahl", annehmen = true })
	end)
	neinKnopf.Activated:Connect(function()
		tauschBox.Visible = false
		remote:FireServer({ art = "TauschWahl", annehmen = false })
	end)

	-- Rechter Daumen: kontextabhängige Aktionsknöpfe (Fahrt / Riesenrad / Haupttor / Befreien)
	local aktionKnopf = knopf(
		gui,
		"Aktion",
		"★",
		UDim2.new(1, -172, 1, -110),
		UDim2.fromOffset(156, 62),
		Color3.fromRGB(168, 112, 36)
	)
	aktionKnopf.Visible = false

	-- Private Hasan-Trickleiste (nur sichtbar, wenn der Server status == 1 gesendet hat)
	local trickLeiste = Instance.new("Frame")
	trickLeiste.Name = "Tricks"
	trickLeiste.AnchorPoint = Vector2.new(1, 1)
	trickLeiste.Position = UDim2.new(1, -16, 1, -184)
	trickLeiste.Size = UDim2.fromOffset(320, 56)
	trickLeiste.BackgroundTransparency = 1
	trickLeiste.Visible = false
	trickLeiste.Parent = gui

	local binHasan = false
	local tricksUebrig = 0

	for i, trickId in Regeln.TRICK_REIHE do
		local info = Regeln.TRICKS[trickId]
		local b = knopf(
			trickLeiste,
			trickId,
			tr(info.name),
			UDim2.new((i - 1) * 0.25, 2, 0, 0),
			UDim2.new(0.25, -4, 1, 0),
			Color3.fromRGB(122, 22, 34)
		)
		b.Activated:Connect(function()
			if binHasan and tricksUebrig > 0 then
				remote:FireServer({ art = "Trick", trick = trickId })
				tricksUebrig = math.max(0, tricksUebrig - 1)
				trickLeiste.Visible = binHasan and tricksUebrig > 0
			end
		end)
	end

	-- Karussell-Lichtsteuerung (nur wenn Spieler gefangen am Karussell sitzt)
	local lichtLeiste = Instance.new("Frame")
	lichtLeiste.Name = "KarussellLicht"
	lichtLeiste.AnchorPoint = Vector2.new(0.5, 1)
	lichtLeiste.Position = UDim2.new(0.5, 0, 1, -40)
	lichtLeiste.Size = UDim2.fromOffset(260, 56)
	lichtLeiste.BackgroundTransparency = 1
	lichtLeiste.Visible = false
	lichtLeiste.Parent = gui

	local linksKnopf = knopf(
		lichtLeiste,
		"Links",
		"◀ " .. tr("Links"),
		UDim2.fromScale(0, 0),
		UDim2.fromScale(0.48, 1),
		Color3.fromRGB(58, 86, 134)
	)
	local rechtsKnopf = knopf(
		lichtLeiste,
		"Rechts",
		tr("Rechts") .. " ▶",
		UDim2.fromScale(0.52, 0),
		UDim2.fromScale(0.48, 1),
		Color3.fromRGB(58, 86, 134)
	)
	linksKnopf.Activated:Connect(function()
		remote:FireServer({ art = "KarussellLicht", richtung = -1 })
	end)
	rechtsKnopf.Activated:Connect(function()
		remote:FireServer({ art = "KarussellLicht", richtung = 1 })
	end)

	-- Anklage-Auswahl im Zirkuszelt
	local anklageBox = Instance.new("Frame")
	anklageBox.Name = "Anklage"
	anklageBox.AnchorPoint = Vector2.new(0.5, 0.5)
	anklageBox.Position = UDim2.fromScale(0.5, 0.54)
	anklageBox.Size = UDim2.fromOffset(360, 260)
	anklageBox.BackgroundColor3 = Color3.fromRGB(22, 12, 18)
	anklageBox.BackgroundTransparency = 0.08
	anklageBox.Visible = false
	anklageBox.ZIndex = 8
	anklageBox.Parent = gui
	local aEcke = Instance.new("UICorner")
	aEcke.CornerRadius = UDim.new(0, 18)
	aEcke.Parent = anklageBox

	local anklageTitel = Instance.new("TextLabel")
	anklageTitel.Size = UDim2.new(1, -16, 0, 42)
	anklageTitel.Position = UDim2.fromOffset(8, 8)
	anklageTitel.BackgroundTransparency = 1
	anklageTitel.TextColor3 = Color3.fromRGB(255, 224, 160)
	anklageTitel.Font = Enum.Font.GothamBold
	anklageTitel.TextScaled = true
	anklageTitel.Text = tr("Wer war Hasan?")
	anklageTitel.Parent = anklageBox

	local anklageListe = Instance.new("Frame")
	anklageListe.Position = UDim2.fromOffset(12, 54)
	anklageListe.Size = UDim2.new(1, -24, 1, -64)
	anklageListe.BackgroundTransparency = 1
	anklageListe.Parent = anklageBox

	local function zeigeAnklage(ziele: { string }, namen: { [string]: string })
		for _, kind in anklageListe:GetChildren() do
			kind:Destroy()
		end
		anklageTitel.Text = tr("Wer war Hasan?")
		local anzahl = math.max(1, #ziele)
		local spalten = anzahl > 4 and 2 or 1
		local zeilen = math.ceil(anzahl / spalten)
		for idx, ziel in ziele do
			local sp = (idx - 1) % spalten
			local zl = math.floor((idx - 1) / spalten)
			local anzeige = namen[ziel] or ziel
			if ziel == "Niemand" or string.sub(anzeige, 1, 8) == "Besucher" then
				anzeige = tr(anzeige)
			end
			local b = knopf(
				anklageListe,
				"Wahl_" .. tostring(idx),
				anzeige,
				UDim2.new(sp / spalten, 4, zl / zeilen, 4),
				UDim2.new(1 / spalten, -8, 1 / zeilen, -8),
				ziel == "Niemand" and Color3.fromRGB(52, 66, 92) or Color3.fromRGB(132, 36, 44)
			)
			b.Activated:Connect(function()
				anklageBox.Visible = false
				remote:FireServer({ art = "Stimme", ziel = ziel })
			end)
		end
		anklageBox.Visible = true
	end

	-- Film-Schnittstelle (nutzt FilmKirmes wenn Vorlagen da sind, sonst ruhiger Platzhalter)
	local aktuellerFilmStop: (() -> ())? = nil
	local function spieleFilm(rundeNr: number, dauer: number)
		if aktuellerFilmStop then
			aktuellerFilmStop()
			aktuellerFilmStop = nil
		end
		local filmOrdner = script.Parent.Parent:FindFirstChild("FilmKirmes")
		local levelOrdner = Shared:FindFirstChild("Level")
		local filmDaten = levelOrdner and levelOrdner:FindFirstChild("KirmesFilm")
		local filmTexte = levelOrdner and levelOrdner:FindFirstChild("KirmesFilmTexte")
		local karussell = karte:FindFirstChild("Karussell")
		local hasanVorlage = ReplicatedStorage:FindFirstChild("Hasan")
		local maskeVorlage = ReplicatedStorage:FindFirstChild("MaskeLacht")
		if filmOrdner and filmDaten and filmTexte and karussell and hasanVorlage and maskeVorlage then
			local ok, stopFn = pcall(function()
				return require(filmOrdner).start({
					film = require(filmDaten),
					texte = require(filmTexte),
					fr = istFr(me),
					runde = rundeNr,
					start = workspace:GetServerTimeNow(),
					los = rundeNr * 17,
					gui = me.PlayerGui,
					gaeste = me.Character and { me.Character } or {},
					karussell = karussell,
					kartenNull = CFrame.new(),
					hasan = hasanVorlage,
					maske = maskeVorlage,
				})
			end)
			if ok and type(stopFn) == "function" then
				aktuellerFilmStop = stopFn
				return
			end
		end
		-- Platzhalter-Einblendung, falls Filmmodelle noch nicht montiert sind
		if rundeNr == 5 then
			zeigeMeldung(tr("Gutes Ende: Hasan gibt das Schokoladenstück."), math.min(dauer, 8))
		elseif rundeNr == 6 then
			zeigeMeldung(tr("Schlechtes Ende: In der Scheibe tragt ihr Masken."), math.min(dauer, 8))
		end
	end

	aktionKnopf.Activated:Connect(function()
		local phase = karte:GetAttribute("Phase")
		if phase == "Akt" then
			remote:FireServer({ art = "FahrtAktion", stoeren = false })
		elseif phase == "Finale" then
			if karte:GetAttribute("TorOffen") then
				remote:FireServer({ art = "Haupttor" })
			else
				remote:FireServer({ art = "Riesenrad" })
			end
		elseif phase == "Ende" then
			remote:FireServer({ art = "Nochmal" })
		end
	end)

	remote.OnClientEvent:Connect(function(paket)
		if type(paket) ~= "table" then
			return
		end
		local art = paket.art
		if art == "AktStart" then
			binHasan = false
			tricksUebrig = 0
			trickLeiste.Visible = false
			anklageBox.Visible = false
			zeigeMeldung(tr(paket.fahrt or "") .. " — " .. tr(paket.aufgabe or ""), 5)
		elseif art == "Tausch" then
			-- Alle sehen 5 Sekunden Dunkelheit; nur wer rolle == 1 bekam, sieht die private Masken-Wahl
			dunkel.Visible = true
			tauschTitel.Text = tr("Maske annehmen?")
			tauschBox.Visible = (paket.rolle == 1)
		elseif art == "TauschEnde" then
			dunkel.Visible = false
			tauschBox.Visible = false
			binHasan = (paket.status == 1)
			tricksUebrig = paket.tricks or 0
			trickLeiste.Visible = binHasan and tricksUebrig > 0
			if binHasan then
				zeigeMeldung(tr("Du bist jetzt Hasan") .. " — " .. tr("Störe heimlich die Fahrt"), 5)
			end
		elseif art == "Auftrag" then
			for _, a in Regeln.AUFTRAEGE_DUO do
				if a.id == paket.id then
					zeigeMeldung("[" .. a.symbol .. "] " .. tr(a.text), 6)
					break
				end
			end
		elseif art == "Hinweis" then
			zeigeMeldung(tr("Wahrsagerin") .. ": " .. tr(paket.text or ""), 6)
		elseif art == "TrickEffekt" then
			local spurText = tr(paket.spur or "")
			if paket.klatschen then
				zeigeMeldung(tr("Die Pappfiguren klatschen!") .. " (" .. spurText .. ")", 4)
			else
				zeigeMeldung(spurText, 4)
			end
		elseif art == "AnklageStart" then
			binHasan = false
			trickLeiste.Visible = false
			zeigeAnklage(paket.ziele or {}, paket.namen or {})
		elseif art == "AnklageErgebnis" then
			anklageBox.Visible = false
			if paket.richtig then
				zeigeMeldung(tr("Richtig! Die Maske fällt."), 5)
			else
				zeigeMeldung(tr("Daneben! Ein Chip fehlt."), 5)
			end
		elseif art == "FinaleStart" then
			binHasan = false
			trickLeiste.Visible = false
			anklageBox.Visible = false
			zeigeMeldung(tr("Alle zusammen! Zum Riesenrad!"), 6)
		elseif art == "TorOffen" then
			zeigeMeldung(tr("Über den Zaun und zum Haupttor!"), 6)
		elseif art == "Gefangen" then
			if paket.spielerId == me.UserId then
				zeigeMeldung(tr("Karussell-Licht drehen"), 5)
			end
		elseif art == "Befreit" then
			zeigeMeldung(tr("Freund befreit!"), 3)
		elseif art == "Film" then
			spieleFilm(paket.runde or 1, paket.dauer or 6)
		elseif art == "Ende" then
			trickLeiste.Visible = false
			anklageBox.Visible = false
			lichtLeiste.Visible = false
			local text = paket.gutesEnde and tr("Gutes Ende: Hasan gibt das Schokoladenstück.")
				or tr("Schlechtes Ende: In der Scheibe tragt ihr Masken.")
			zeigeMeldung(text, 10)
		end
	end)

	-- Laufende Anzeige-Aktualisierung (sparsam alle 0.25 s)
	task.spawn(function()
		while gui.Parent do
			local phase = karte:GetAttribute("Phase") or "Einlass"
			local akt = karte:GetAttribute("Akt") or 0
			local chips = karte:GetAttribute("Chips") or 0
			local stand = karte:GetAttribute("FahrtStand") or 0
			local ziel = karte:GetAttribute("FahrtZiel") or 0
			local gefangen = me:GetAttribute("Gefangen") == true

			if phase == "Akt" then
				local fahrt = karte:GetAttribute("Fahrt") or ""
				status.Text = `{tr("AKT " .. tostring(akt))} · {tr(fahrt)} ({stand}/{ziel}) · ★ {chips}`
				aktionKnopf.Visible = not gefangen
				aktionKnopf.Text = tr(fahrt)
			elseif phase == "Finale" then
				status.Text = `{tr("FINALE")} · ★ {chips}`
				aktionKnopf.Visible = not gefangen
				aktionKnopf.Text = karte:GetAttribute("TorOffen") and tr("HAUPTTOR") or tr("Riesenrad")
			elseif phase == "Ende" then
				status.Text = `{tr("HASANS KIRMES")} · ★ {chips}`
				aktionKnopf.Visible = true
				aktionKnopf.Text = tr("NOCH EINMAL")
			else
				status.Text = `{tr("HASANS KIRMES")} · ★ {chips}`
				aktionKnopf.Visible = false
			end

			lichtLeiste.Visible = gefangen
			if meldung.Visible and os.clock() > meldungBis then
				meldung.Visible = false
			end
			task.wait(0.25)
		end
	end)

	return gui
end

return M
