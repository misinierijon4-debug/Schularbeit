-- Handy-Oberfläche für Nacht 2 „Hasans Kirmes“.
-- Sparsame Anzeigen, zwei Daumen genügen, Deutsch & Französisch, ohne Lesen über Symbole verständlich.
-- Spielt echte Kamerafahrten für Intro/Rundenfilme an den Szene-Marken ab (synchron über Attribute),
-- zeigt klares Richtungsziel, Taschenlampen-/Renn-Knopf und die geheime Tausch-/Anklage-Auswahl.
local Players = game:GetService("Players")
local input = game:GetService("UserInputService")
local binding = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Regeln = require(Shared:WaitForChild("Kirmes"):WaitForChild("Regeln"))
local Texte = require(Shared:WaitForChild("Kirmes"):WaitForChild("Texte"))

local M = {}

local SZENE_NACH_RUNDE = {
	[1] = {
		kamera = "Einlass",
		de = "Willkommen auf Hasans Kirmes. Das Karussell dreht sich rückwärts...",
		fr = "Bienvenue à la fête foraine de Hasan. Le carrousel tourne à l'envers...",
	},
	[3] = {
		kamera = "AnklageRichtig",
		de = "Die Maske reißt auf — Hasan applaudiert euch langsam!",
		fr = "Le masque se fissure — Hasan vous applaudit lentement !",
	},
	[4] = {
		kamera = "Finale",
		de = "Hasan dreht den Kopf nach hinten. Ab jetzt spielen alle zusammen! Zum Riesenrad!",
		fr = "Hasan tourne la tête. Maintenant tous ensemble ! Vers la grande roue !",
	},
	[5] = {
		kamera = "GutesEnde",
		de = "Hasan nimmt die Maske ab und reicht euch das Schokoladenstück. Die Lichter gehen warm an.",
		fr = "Hasan retire son masque et vous offre le morceau de chocolat. Les lumières s'allument.",
	},
	[6] = {
		kamera = "SchlechtesEnde",
		de = "Ihr rennt durchs Tor — doch in der Scheibe der Kasse tragt ihr alle Masken.",
		fr = "Vous franchissez l'entrée — mais dans la vitre, vous portez tous des masques.",
	},
}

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
	b.TextWrapped = true
	b.AutoButtonColor = true
	b.Parent = eltern
	local ecke = Instance.new("UICorner")
	ecke.CornerRadius = UDim.new(0, 14)
	ecke.Parent = b
	return b
end

local function findeSzeneKamera(karte: Instance, name: string): CFrame?
	for _, o in CollectionService:GetTagged("Szene") do
		if o:IsDescendantOf(karte) and o:GetAttribute("Name") == name and o:IsA("BasePart") then
			return o.CFrame
		end
	end
	return nil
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

	-- Oben Mitte: schmale Statuszeile (Akt / Chips / Ziel + Entfernung)
	local status = Instance.new("TextLabel")
	status.Name = "Status"
	status.AnchorPoint = Vector2.new(0.5, 0)
	status.Position = UDim2.new(0.5, 0, 0, 12)
	status.Size = UDim2.fromOffset(360, 44)
	status.BackgroundColor3 = Color3.fromRGB(24, 15, 18)
	status.BackgroundTransparency = 0.22
	status.TextColor3 = Color3.fromRGB(252, 224, 168)
	status.Font = Enum.Font.GothamBold
	status.TextScaled = true
	status.TextWrapped = true
	status.Text = tr("HASANS KIRMES")
	status.Parent = gui
	local stEcke = Instance.new("UICorner")
	stEcke.CornerRadius = UDim.new(0, 14)
	stEcke.Parent = status

	-- Kurzer Hinweis-Balken
	local meldung = Instance.new("TextLabel")
	meldung.Name = "Meldung"
	meldung.AnchorPoint = Vector2.new(0.5, 0)
	meldung.Position = UDim2.new(0.5, 0, 0, 64)
	meldung.Size = UDim2.fromOffset(380, 38)
	meldung.BackgroundColor3 = Color3.fromRGB(36, 18, 24)
	meldung.BackgroundTransparency = 0.16
	meldung.TextColor3 = Color3.fromRGB(255, 232, 188)
	meldung.Font = Enum.Font.GothamMedium
	meldung.TextScaled = true
	meldung.TextWrapped = true
	meldung.Visible = false
	meldung.Parent = gui
	local mEcke = Instance.new("UICorner")
	mEcke.CornerRadius = UDim.new(0, 12)
	mEcke.Parent = meldung

	local meldungBis = 0
	local function zeigeMeldung(text: string, sek: number)
		meldung.Text = text
		meldung.Visible = true
		meldungBis = os.clock() + sek
	end

	-- Kino-Balken + Untertitel + Überspringen-Knopf für Intro & Rundenfilme
	local kino = Instance.new("ScreenGui")
	kino.Name = "KirmesKino"
	kino.ResetOnSpawn = false
	kino.IgnoreGuiInset = true
	kino.ScreenInsets = Enum.ScreenInsets.None
	kino.DisplayOrder = 20
	kino.Enabled = false
	kino.Parent = me:WaitForChild("PlayerGui")

	local obenBalken = Instance.new("Frame")
	obenBalken.Size = UDim2.fromScale(1, 0.11)
	obenBalken.BackgroundColor3 = Color3.new(0, 0, 0)
	obenBalken.BorderSizePixel = 0
	obenBalken.Parent = kino

	local untenBalken = Instance.new("Frame")
	untenBalken.AnchorPoint = Vector2.new(0, 1)
	untenBalken.Position = UDim2.fromScale(0, 1)
	untenBalken.Size = UDim2.fromScale(1, 0.16)
	untenBalken.BackgroundColor3 = Color3.new(0, 0, 0)
	untenBalken.BorderSizePixel = 0
	untenBalken.Parent = kino

	local untertitel = Instance.new("TextLabel")
	untertitel.AnchorPoint = Vector2.new(0.5, 0.5)
	untertitel.Position = UDim2.fromScale(0.5, 0.5)
	untertitel.Size = UDim2.fromScale(0.84, 0.72)
	untertitel.BackgroundTransparency = 1
	untertitel.TextColor3 = Color3.fromRGB(252, 232, 186)
	untertitel.Font = Enum.Font.GothamMedium
	untertitel.TextScaled = true
	untertitel.TextWrapped = true
	untertitel.Text = ""
	untertitel.Parent = untenBalken

	local skipKnopf = knopf(
		kino,
		"Ueberspringen",
		"⏭",
		UDim2.new(1, -96, 0, 18),
		UDim2.fromOffset(76, 40),
		Color3.fromRGB(48, 30, 34)
	)

	-- Vollbild-Dunkelheit & private Tausch-Wahl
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
	tauschTitel.TextWrapped = true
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
	jaKnopf.Modal = true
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

	-- Zwei kleine Daumenknöpfe rechts unten: Taschenlampe & Rennen (immer griffbereit)
	local lampeKnopf =
		knopf(gui, "Lampe", "🔦", UDim2.new(1, -74, 1, -184), UDim2.fromOffset(58, 52), Color3.fromRGB(68, 52, 30))
	lampeKnopf.Activated:Connect(function()
		me:SetAttribute("KirmesLampeAn", not (me:GetAttribute("KirmesLampeAn") ~= false))
	end)

	local rennKnopf =
		knopf(gui, "Rennen", "⚡", UDim2.new(1, -142, 1, -184), UDim2.fromOffset(58, 52), Color3.fromRGB(52, 68, 86))
	local rennFinger
	local function rennenEnde()
		rennFinger = nil
		me:SetAttribute("KirmesRennt", false)
	end
	rennKnopf.InputBegan:Connect(function(finger)
		if
			not rennFinger
			and gui.Enabled
			and (
				finger.UserInputType == Enum.UserInputType.Touch
				or finger.UserInputType == Enum.UserInputType.MouseButton1
			)
		then
			rennFinger = finger
			me:SetAttribute("KirmesRennt", true)
		end
	end)
	input.InputEnded:Connect(function(finger)
		if finger == rennFinger then
			rennenEnde()
		end
	end)
	if input.WindowFocusReleased then
		input.WindowFocusReleased:Connect(rennenEnde)
	end

	-- Kontextabhängiger Aktionsknopf (Fahrt / Riesenrad / Haupttor / Nochmal)
	local aktionKnopf = knopf(
		gui,
		"Aktion",
		"★",
		UDim2.new(1, -172, 1, -110),
		UDim2.fromOffset(156, 62),
		Color3.fromRGB(168, 112, 36)
	)
	aktionKnopf.Visible = false

	-- Private Hasan-Trickleiste (nur sichtbar, wenn Server status == 1 gesendet hat)
	local trickLeiste = Instance.new("Frame")
	trickLeiste.Name = "Tricks"
	trickLeiste.AnchorPoint = Vector2.new(1, 1)
	trickLeiste.Position = UDim2.new(1, -16, 1, -248)
	trickLeiste.Size = UDim2.fromOffset(320, 56)
	trickLeiste.BackgroundTransparency = 1
	trickLeiste.Visible = false
	trickLeiste.Parent = gui

	local binHasan = false
	local tricksUebrig = 0
	local trickAntwortBis, trickAb = 0, 0
	local trickKnoepfe = {}
	local function aktualisiereTricks()
		local jetzt = os.clock()
		local sichtbar = binHasan and tricksUebrig > 0 and karte:GetAttribute("Phase") == "Akt"
		trickLeiste.Visible = sichtbar
		local dauer = math.max(trickAb, trickAntwortBis) - jetzt
		local frei = sichtbar and dauer <= 0 and gui.Enabled
		for trickId, b in trickKnoepfe do
			b.Active = frei
			b.AutoButtonColor = frei
			b.BackgroundTransparency = frei and 0.1 or 0.4
			b.Text = tr(Regeln.TRICKS[trickId].name)
				.. (dauer > 0 and ("\n" .. tostring(math.ceil(dauer)) .. " s") or "")
		end
	end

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
		trickKnoepfe[trickId] = b
		b.Activated:Connect(function()
			if
				not gui.Enabled
				or not trickLeiste.Visible
				or not b.Active
				or os.clock() < math.max(trickAntwortBis, trickAb)
			then
				return
			end
			-- Der Server kann einen Tipp ablehnen (z. B. kurz nach einer Fahraktion).
			-- Weder ein solcher Versuch noch ein Doppeltipp verbraucht einen Trick im HUD.
			trickAntwortBis = os.clock() + 1.25
			aktualisiereTricks()
			remote:FireServer({ art = "Trick", trick = trickId })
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
	anklageTitel.TextWrapped = true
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
			b.Modal = true
			b.Activated:Connect(function()
				anklageBox.Visible = false
				remote:FireServer({ art = "Stimme", ziel = ziel })
			end)
		end
		anklageBox.Visible = true
	end

	-- Synchroner Film: Auch später verbundene Geräte spielen nur den noch laufenden Rest.
	local filmConn: RBXScriptConnection? = nil
	local letzteFilmId, letzteFilmZeit = "", -math.huge
	local filmKamera: Camera?
	local vorherTyp: Enum.CameraType?

	local function stoppeFilm()
		if filmConn then
			filmConn:Disconnect()
			filmConn = nil
		end
		kino.Enabled = false
		gui.Enabled = true
		me:SetAttribute("FilmLaeuft", false)
		if filmKamera and filmKamera.CameraType == Enum.CameraType.Scriptable then
			filmKamera.CameraType = vorherTyp or Enum.CameraType.Custom
		end
		filmKamera, vorherTyp = nil, nil
	end

	skipKnopf.Activated:Connect(stoppeFilm)

	local function spieleFilm(rundeNr: number, startZeit: number, dauer: number)
		local info = SZENE_NACH_RUNDE[rundeNr]
		if not info or dauer <= 0 then
			return
		end
		local filmId = `{rundeNr}:{startZeit}`
		if filmId == letzteFilmId or startZeit < letzteFilmZeit then
			return
		end
		local jetzt = workspace:GetServerTimeNow()
		if jetzt >= startZeit + dauer then
			return -- den beendeten Film niemals erneut öffnen
		end
		letzteFilmId, letzteFilmZeit = filmId, startZeit
		stoppeFilm()
		skipKnopf.Visible = true

		local basisCF = findeSzeneKamera(karte, info.kamera)
			or CFrame.lookAt(Vector3.new(0, 7, 38), Vector3.new(0, 8, 0))
		rennenEnde()
		me:SetAttribute("FilmLaeuft", true)
		gui.Enabled = false
		kino.Enabled = true
		untertitel.Text = istFr(me) and info.fr or info.de

		local function bild()
			local vergangen = workspace:GetServerTimeNow() - startZeit
			if vergangen >= dauer or not gui.Parent or not karte.Parent then
				stoppeFilm()
				return
			end
			local kam = workspace.CurrentCamera
			if kam then
				if filmKamera ~= kam then
					if filmKamera and filmKamera.CameraType == Enum.CameraType.Scriptable then
						filmKamera.CameraType = vorherTyp or Enum.CameraType.Custom
					end
					filmKamera, vorherTyp = kam, kam.CameraType
				end
				local u = math.clamp(vergangen / dauer, 0, 1)
				kam.CameraType = Enum.CameraType.Scriptable
				-- Sanfte Kamerafahrt um die Szene-Marke
				local schwenk = CFrame.new(math.sin(u * math.pi) * 3.5, math.sin(u * math.pi) * 1.2, -u * 4.0)
				kam.CFrame = basisCF * schwenk
			end
		end
		filmConn = RunService.RenderStepped:Connect(bild)
		bild()
	end

	-- Letzte Attributänderung und das Ereignis werden in demselben Takt zusammengefasst.
	local function pruefeFilmAttribut()
		local rundeNr = karte:GetAttribute("FilmRunde")
		local startZeit = karte:GetAttribute("FilmStart")
		local dauer = karte:GetAttribute("FilmDauer")
		if type(rundeNr) == "number" and type(startZeit) == "number" and type(dauer) == "number" then
			spieleFilm(rundeNr, startZeit, dauer)
		end
	end
	for _, name in { "FilmRunde", "FilmStart", "FilmDauer" } do
		karte:GetAttributeChangedSignal(name):Connect(function()
			task.defer(pruefeFilmAttribut)
		end)
	end
	task.defer(pruefeFilmAttribut)

	-- Das Karussell meldet Fänge öffentlich; nur der Server entscheidet über die Befreiung.
	local function wurzel(p)
		local c = p.Character
		return c and (c.PrimaryPart or c:FindFirstChild("HumanoidRootPart"))
	end
	local function naechsterGefangener()
		local hier = wurzel(me)
		if not hier or me:GetAttribute("Gefangen") or me:GetAttribute("Entkommen") then
			return nil
		end
		local bester, grenze = nil, 14
		for _, p in Players:GetPlayers() do
			if p ~= me and p:GetAttribute("Gefangen") and not p:GetAttribute("Entkommen") then
				local dort = wurzel(p)
				if dort then
					local abstand = (hier.Position - dort.Position).Magnitude
					if abstand < grenze or (abstand == grenze and (not bester or p.UserId < bester.UserId)) then
						bester, grenze = p, abstand
					end
				end
			end
		end
		return bester
	end
	local gezeigt, angetippt, nochmalAb = nil, nil, 0
	local function nutzeAktion()
		if not gui.Enabled or not aktionKnopf.Visible then
			return
		end
		local phase = karte:GetAttribute("Phase")
		if phase == "Akt" then
			remote:FireServer({ art = "FahrtAktion", stoeren = false })
		elseif phase == "Finale" then
			if me:GetAttribute("Gefangen") or me:GetAttribute("Entkommen") then
				return
			end
			local ziel = naechsterGefangener()
			if gezeigt ~= ziel then
				return -- Beschriftung vor einem anderen Befehl erst aktualisieren.
			elseif ziel then
				if angetippt ~= ziel or os.clock() >= nochmalAb then
					angetippt, nochmalAb = ziel, os.clock() + Regeln.DAUER.Befreien
					remote:FireServer({ art = "Befreien", zielId = ziel.UserId })
				end
			elseif karte:GetAttribute("TorOffen") then
				remote:FireServer({ art = "Haupttor" })
			else
				remote:FireServer({ art = "Riesenrad" })
			end
		elseif phase == "Ende" and not me:GetAttribute("NochmalBereit") then
			remote:FireServer({ art = "Nochmal" })
		end
	end
	aktionKnopf.Activated:Connect(nutzeAktion)
	-- In der gesperrten Ego-Perspektive lässt sich ein Bildschirmknopf am PC nicht gezielt anklicken.
	local tasteName = "KirmesAktion"
	if input.KeyboardEnabled then
		binding:BindAction(tasteName, function(_, state)
			if
				state ~= Enum.UserInputState.Begin
				or not gui.Enabled
				or not aktionKnopf.Visible
				or input:GetFocusedTextBox()
				or tauschBox.Visible
				or anklageBox.Visible
			then
				return Enum.ContextActionResult.Pass
			end
			nutzeAktion()
			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.Q)
	end

	remote.OnClientEvent:Connect(function(paket)
		if type(paket) ~= "table" then
			return
		end
		local art = paket.art
		if art == "AktStart" then
			binHasan = false
			tricksUebrig = 0
			trickAntwortBis, trickAb = 0, 0
			trickLeiste.Visible = false
			anklageBox.Visible = false
			zeigeMeldung(tr(paket.fahrt or "") .. " — " .. tr(paket.aufgabe or ""), 6)
		elseif art == "Tausch" then
			dunkel.Visible = true
			tauschTitel.Text = tr("Maske annehmen?")
			tauschBox.Visible = (paket.rolle == 1)
		elseif art == "TauschEnde" then
			dunkel.Visible = false
			tauschBox.Visible = false
			binHasan = (paket.status == 1)
			tricksUebrig = paket.tricks or 0
			trickAntwortBis, trickAb = 0, 0
			aktualisiereTricks()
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
			-- Dieser bereits öffentliche, rollenlose Effekt bestätigt genau einen
			-- erfolgreichen Trick. Nur das örtliche Hasan-Handy zieht einen ab.
			if binHasan and Regeln.TRICKS[paket.trick] and karte:GetAttribute("Phase") == "Akt" then
				tricksUebrig = math.max(0, tricksUebrig - 1)
				trickAntwortBis = 0
				trickAb = os.clock() + Regeln.DAUER.TrickSperre
				aktualisiereTricks()
			end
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
			spieleFilm(paket.runde or 1, paket.start or workspace:GetServerTimeNow(), paket.dauer or 8)
		elseif art == "Ende" then
			binHasan = false
			trickLeiste.Visible = false
			anklageBox.Visible = false
			lichtLeiste.Visible = false
			local text = paket.gutesEnde and tr("Gutes Ende: Hasan gibt das Schokoladenstück.")
				or tr("Schlechtes Ende: In der Scheibe tragt ihr Masken.")
			zeigeMeldung(text, 10)
		end
	end)

	-- Laufende Anzeige mit Entfernung zum aktuellen Ziel
	local function zielAbstandText(zielPos: Vector3?): string
		local c = me.Character
		local r = c and (c.PrimaryPart or c:FindFirstChild("HumanoidRootPart"))
		if not r or not zielPos then
			return ""
		end
		local m = math.floor((r.Position - zielPos).Magnitude / 3.5)
		return ` ({m} m)`
	end

	task.spawn(function()
		while gui.Parent do
			local phase = karte:GetAttribute("Phase") or "Einlass"
			local akt = karte:GetAttribute("Akt") or 0
			local chips = karte:GetAttribute("Chips") or 0
			local stand = karte:GetAttribute("FahrtStand") or 0
			local ziel = karte:GetAttribute("FahrtZiel") or 0
			local gefangen = me:GetAttribute("Gefangen") == true
			gezeigt = phase == "Finale" and naechsterGefangener() or nil
			if gezeigt ~= angetippt then
				angetippt = nil
			end

			if phase == "Akt" then
				local fahrt = karte:GetAttribute("Fahrt") or ""
				local fInfo = Regeln.FAHRT_NACH_ID[fahrt]
				local zielPos = fInfo and Vector3.new(fInfo.ort[1], fInfo.ort[2], fInfo.ort[3]) or nil
				status.Text =
					`{tr("AKT " .. tostring(akt))} · → {tr(fahrt)}{zielAbstandText(zielPos)} · {stand}/{ziel} · ★ {chips}`
				aktionKnopf.Visible = not gefangen
				aktionKnopf.Text = tr(fahrt)
			elseif phase == "Finale" then
				local tor = karte:GetAttribute("TorOffen") == true
				local zielPos = tor and Vector3.new(0, 4, 74) or Vector3.new(0, 4, -56)
				status.Text = `{tr("FINALE")} · → {tor and tr("HAUPTTOR") or tr("Riesenrad")}{zielAbstandText(
					zielPos
				)} · ★ {chips}`
				aktionKnopf.Visible = not gefangen and not me:GetAttribute("Entkommen")
				aktionKnopf.Text = gezeigt and tr("Maske abnehmen (3 s)") or (tor and tr("HAUPTTOR") or tr("Riesenrad"))
			elseif phase == "Ende" then
				status.Text = `{tr("HASANS KIRMES")} · ★ {chips}`
				aktionKnopf.Visible = true
				aktionKnopf.Text = me:GetAttribute("NochmalBereit") and tr("Auf Mitspieler warten") or tr("NOCH EINMAL")
			else
				status.Text = `{tr("HASANS KIRMES")} · {tr("EINLASS")} · ★ {chips}`
				aktionKnopf.Visible = false
			end

			if aktionKnopf.Visible and input.KeyboardEnabled and not input.TouchEnabled then
				aktionKnopf.Text ..= "  [Q]"
			end
			aktualisiereTricks()
			lichtLeiste.Visible = gefangen and phase == "Finale"
			if meldung.Visible and os.clock() > meldungBis then
				meldung.Visible = false
			end
			task.wait(0.25)
		end
		rennenEnde()
		stoppeFilm()
		binding:UnbindAction(tasteName)
	end)

	-- Während die anderen Handys laden bleibt das gewohnte Kinobild stehen;
	-- das eigentliche Intro hat weiterhin seinen normalen Überspringen-Knopf.
	local wartend = false
	local function wartebild()
		if karte:GetAttribute("WarteAufHandy") == true and not filmConn and not karte:GetAttribute("FilmStart") then
			wartend = true
			rennenEnde()
			me:SetAttribute("FilmLaeuft", true)
			gui.Enabled = false
			kino.Enabled = true
			skipKnopf.Visible = false
			untertitel.Text = istFr(me) and "En attente des joueurs…" or "Warte auf alle Handys …"
		elseif wartend then
			wartend = false
			if not filmConn then
				stoppeFilm()
			end
			skipKnopf.Visible = true
		end
	end
	karte:GetAttributeChangedSignal("WarteAufHandy"):Connect(wartebild)
	karte:GetAttributeChangedSignal("FilmStart"):Connect(wartebild)
	wartebild()

	-- Das erste Intro startet erst, wenn Film, Kamera und Eingabe verbunden sind.
	local HandyStart = require(Shared:WaitForChild("HandyStart"))
	task.spawn(HandyStart.meldeHandy, karte, gui, me, remote, function()
		return workspace.CurrentCamera
	end, os.clock, task.wait)

	return gui
end

return M
