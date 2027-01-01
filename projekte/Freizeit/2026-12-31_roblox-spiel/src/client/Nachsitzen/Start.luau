-- Handy-Oberfläche für Nacht 3 „Roans Nachsitzen“.
-- Sparsame Anzeigen, zwei Daumen, Deutsch & Französisch, Vorlagenwahl und eigenes Zeichnen (<= 64 Punkte),
-- Intro-Kamerafahrt, Taschenlampen-/Renn-Knopf, Seitenansicht in der Kreidewelt und Gesichtsende.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local input = game:GetService("UserInputService")
local binding = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Texte = require(Shared:WaitForChild("Nachsitzen"):WaitForChild("Texte"))
local Regeln = require(Shared:WaitForChild("Nachsitzen"):WaitForChild("Regeln"))
local Erkennen = require(Shared:WaitForChild("Nachsitzen"):WaitForChild("Erkennen"))
local Formen = require(Shared:WaitForChild("Kunststunde"):WaitForChild("Formen"))

local Maltafel = require(script.Parent:WaitForChild("Maltafel"))
local M = {}

local SZENEN = {
	Intro = {
		von = Vector3.new(-48, 6.5, 22),
		nach = Vector3.new(-48, 5.2, 2),
		de = "Nachsitzen bis 6 Uhr. Was du an die Tafel malst, wird echt — aber Roan malt mit.",
		fr = "Retenue jusqu'à 6 heures. Ce que tu dessines au tableau devient réel — mais Roan dessine aussi.",
	},
	Kunst = {
		von = Vector3.new(-44, 6, 16),
		nach = Vector3.new(-48, 5, 2),
		de = "Roan malt euch von hinten an die Tafel...",
		fr = "Roan vous dessine de dos sur le tableau...",
	},
	Sport = {
		von = Vector3.new(0, 14, -44),
		nach = Vector3.new(0, 4, -76),
		de = "Die Lichter der Turnhalle gehen aus. Malt Brücken bis zum Notausgang!",
		fr = "Les lumières du gymnase s'éteignent. Dessinez des ponts vers la sortie !",
	},
	Gut = {
		von = Vector3.new(-44, 6, 18),
		nach = Vector3.new(-48, 5, 2),
		de = "Es klingelt! Roan lächelt und reicht euch das Schokoladenstück.",
		fr = "La cloche sonne ! Roan sourit et vous offre le morceau de chocolat.",
	},
	Schlecht = {
		von = Vector3.new(0, 5, 44),
		nach = Vector3.new(0, 5, 58),
		de = "Auf dem Klassenfoto in der Vitrine sitzen jetzt auch ihr — aus Kreide.",
		fr = "Sur la photo de classe dans la vitrine, vous êtes maintenant dessinés à la craie.",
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
	b.TextColor3 = Color3.fromRGB(246, 244, 236)
	b.Font = Enum.Font.GothamBold
	b.TextScaled = true
	b.TextWrapped = true
	b.Parent = eltern
	local ecke = Instance.new("UICorner")
	ecke.CornerRadius = UDim.new(0, 14)
	ecke.Parent = b
	return b
end

local function kuerzeAuf64(striche: any)
	local gesamt = 0
	for _, s in striche do
		gesamt += #s
	end
	if gesamt <= 64 then
		return striche
	end
	local faktor = 64 / gesamt
	local aus = {}
	local zaehler = 0
	for _, s in striche do
		local ziel = math.max(2, math.floor(#s * faktor))
		local neu = {}
		for i = 1, ziel do
			local idx = math.max(1, math.min(#s, math.floor(1 + (i - 1) * (#s - 1) / math.max(1, ziel - 1))))
			table.insert(neu, s[idx])
			zaehler += 1
		end
		table.insert(aus, neu)
	end
	while zaehler > 64 do
		for _, s in aus do
			if #s > 2 and zaehler > 64 then
				table.remove(s, #s - 1)
				zaehler -= 1
			end
		end
	end
	return aus
end

local function vorlageFuer(form: string)
	if Formen.vorlagen[form] then
		return kuerzeAuf64(Formen.vorlagen[form][1])
	end
	if Erkennen.VORLAGEN_EXTRA[form] then
		return kuerzeAuf64(Erkennen.VORLAGEN_EXTRA[form][1])
	end
	return nil
end

function M.start(karte: Instance)
	local me = Players.LocalPlayer
	local remote = ReplicatedStorage:WaitForChild("Nachsitzen") :: RemoteEvent

	-- Schul-Details (Türen, Spinde, Bilder, Kreideblick) auf dem Handy starten
	local schuleOrdner = script.Parent.Parent:FindFirstChild("Schule")
	if schuleOrdner and schuleOrdner:FindFirstChild("Start") then
		pcall(function()
			require(schuleOrdner:WaitForChild("Start")).start(karte)
		end)
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "NachsitzenHUD"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	gui.DisplayOrder = 4
	gui.Parent = me:WaitForChild("PlayerGui")

	local function tr(s: string): string
		return Texte.t(s, istFr(me))
	end

	-- Obere Statuszeile (Stunde & Kreide-Stückanzeige)
	local status = Instance.new("TextLabel")
	status.Name = "Status"
	status.AnchorPoint = Vector2.new(0.5, 0)
	status.Position = UDim2.new(0.5, 0, 0, 12)
	status.Size = UDim2.fromOffset(350, 42)
	status.BackgroundColor3 = Color3.fromRGB(20, 24, 22)
	status.BackgroundTransparency = 0.22
	status.TextColor3 = Color3.fromRGB(240, 244, 232)
	status.Font = Enum.Font.GothamBold
	status.TextScaled = true
	status.TextWrapped = true
	status.Text = tr("ROANS NACHSITZEN")
	status.Parent = gui
	local stEcke = Instance.new("UICorner")
	stEcke.CornerRadius = UDim.new(0, 14)
	stEcke.Parent = status

	local meldung = Instance.new("TextLabel")
	meldung.Name = "Meldung"
	meldung.AnchorPoint = Vector2.new(0.5, 0)
	meldung.Position = UDim2.new(0.5, 0, 0, 62)
	meldung.Size = UDim2.fromOffset(370, 38)
	meldung.BackgroundColor3 = Color3.fromRGB(28, 34, 30)
	meldung.BackgroundTransparency = 0.16
	meldung.TextColor3 = Color3.fromRGB(252, 248, 220)
	meldung.Font = Enum.Font.GothamMedium
	meldung.TextScaled = true
	meldung.TextWrapped = true
	meldung.Visible = false
	meldung.Parent = gui
	local mlEcke = Instance.new("UICorner")
	mlEcke.CornerRadius = UDim.new(0, 12)
	mlEcke.Parent = meldung

	local meldungBis = 0
	local function zeigeMeldung(text: string, sek: number)
		meldung.Text = text
		meldung.Visible = true
		meldungBis = os.clock() + sek
	end

	-- Kino-Balken für Intro & Szenen
	local kino = Instance.new("ScreenGui")
	kino.Name = "NachsitzenKino"
	kino.ResetOnSpawn = false
	kino.IgnoreGuiInset = true
	kino.ScreenInsets = Enum.ScreenInsets.None
	kino.DisplayOrder = 20
	kino.Enabled = false
	kino.Parent = me:WaitForChild("PlayerGui")

	local oben = Instance.new("Frame")
	oben.Size = UDim2.fromScale(1, 0.11)
	oben.BackgroundColor3 = Color3.new(0, 0, 0)
	oben.BorderSizePixel = 0
	oben.Parent = kino

	local unten = Instance.new("Frame")
	unten.AnchorPoint = Vector2.new(0, 1)
	unten.Position = UDim2.fromScale(0, 1)
	unten.Size = UDim2.fromScale(1, 0.16)
	unten.BackgroundColor3 = Color3.new(0, 0, 0)
	unten.BorderSizePixel = 0
	unten.Parent = kino

	local untertitel = Instance.new("TextLabel")
	untertitel.AnchorPoint = Vector2.new(0.5, 0.5)
	untertitel.Position = UDim2.fromScale(0.5, 0.5)
	untertitel.Size = UDim2.fromScale(0.84, 0.72)
	untertitel.BackgroundTransparency = 1
	untertitel.TextColor3 = Color3.fromRGB(246, 246, 232)
	untertitel.Font = Enum.Font.GothamMedium
	untertitel.TextScaled = true
	untertitel.TextWrapped = true
	untertitel.Text = ""
	untertitel.Parent = unten

	local skipKnopf = knopf(
		kino,
		"Ueberspringen",
		"⏭",
		UDim2.new(1, -96, 0, 18),
		UDim2.fromOffset(76, 40),
		Color3.fromRGB(36, 48, 40)
	)

	-- Musik-Dunkelheit & 2-Sekunden-Kreideumriss
	local musikSchwarz = Instance.new("Frame")
	musikSchwarz.Name = "MusikDunkel"
	musikSchwarz.Size = UDim2.fromScale(1, 1)
	musikSchwarz.BackgroundColor3 = Color3.fromRGB(5, 6, 8)
	musikSchwarz.BackgroundTransparency = 0.12
	musikSchwarz.Visible = false
	musikSchwarz.ZIndex = 1
	musikSchwarz.Parent = gui

	-- Mit Finger oder Maus direkt auf die Tafel zeichnen; höchstens 64 Punkte gehen an den Server.
	local malTafel = Instance.new("Frame")
	malTafel.Name = "MalTafel"
	malTafel.AnchorPoint = Vector2.new(0.5, 0.5)
	malTafel.Position = UDim2.fromScale(0.5, 0.52)
	malTafel.Size = UDim2.fromScale(0.88, 0.72)
	local tafelGroesse = Instance.new("UISizeConstraint")
	tafelGroesse.MaxSize = Vector2.new(520, 360)
	tafelGroesse.Parent = malTafel
	malTafel.BackgroundColor3 = Color3.fromRGB(24, 38, 30)
	malTafel.BackgroundTransparency = 0.06
	malTafel.Visible = false
	malTafel.ZIndex = 8
	malTafel.Parent = gui
	local mEcke = Instance.new("UICorner")
	mEcke.CornerRadius = UDim.new(0, 18)
	mEcke.Parent = malTafel

	local tafelTitel = Instance.new("TextLabel")
	tafelTitel.Size = UDim2.new(1, -56, 0, 36)
	tafelTitel.Position = UDim2.fromOffset(12, 8)
	tafelTitel.BackgroundTransparency = 1
	tafelTitel.TextColor3 = Color3.fromRGB(242, 246, 236)
	tafelTitel.Font = Enum.Font.GothamBold
	tafelTitel.TextScaled = true
	tafelTitel.TextWrapped = true
	tafelTitel.Text = "✎ " .. tr("KUNST")
	tafelTitel.Parent = malTafel
	local function schulAktionErlaubt()
		return not me:GetAttribute("FilmLaeuft")
			and not me:GetAttribute("Gefangen")
			and me:GetAttribute("Welt") ~= "Kreide"
	end
	local malZeigen, malEnde = Maltafel.neu(malTafel, tafelTitel, knopf, tr, function(striche)
		local phase = karte:GetAttribute("Phase")
		if schulAktionErlaubt() and (phase == "Kunst" or phase == "Mathe" or phase == "Sport") then
			remote:FireServer({ art = "Malen", striche = striche })
		end
	end)
	-- Die sieben Vorlagen aus Revision 24 bleiben direkt erreichbar. Diese Ansicht
	-- und die eigene Maltafel sind alternativ sichtbar, nicht übereinander.
	local malAuswahl = Instance.new("Frame")
	malAuswahl.Name = "MalAuswahl"
	malAuswahl.AnchorPoint = Vector2.new(0.5, 0.5)
	malAuswahl.Position = UDim2.fromScale(0.5, 0.52)
	malAuswahl.Size = UDim2.fromScale(0.9, 0.72)
	malAuswahl.BackgroundColor3 = Color3.fromRGB(22, 42, 30)
	malAuswahl.Visible = false
	malAuswahl.ZIndex = 8
	malAuswahl.Parent = gui
	local wahlGroesse = Instance.new("UISizeConstraint")
	wahlGroesse.MaxSize = Vector2.new(430, 290)
	wahlGroesse.Parent = malAuswahl
	local wahlEcke = Instance.new("UICorner")
	wahlEcke.CornerRadius = UDim.new(0, 18)
	wahlEcke.Parent = malAuswahl
	local wahlTitel = Instance.new("TextLabel")
	wahlTitel.Size = UDim2.new(1, -56, 0, 36)
	wahlTitel.Position = UDim2.fromOffset(12, 8)
	wahlTitel.BackgroundTransparency = 1
	wahlTitel.TextColor3 = Color3.fromRGB(242, 246, 236)
	wahlTitel.Font = Enum.Font.GothamBold
	wahlTitel.TextScaled = true
	wahlTitel.Text = "✎ " .. tr("KUNST")
	wahlTitel.Parent = malAuswahl
	local function malOffen()
		return malAuswahl.Visible or malTafel.Visible
	end
	local function malSchliessen()
		malAuswahl.Visible = false
		malZeigen(false)
	end
	local function malOeffnen()
		if not schulAktionErlaubt() then
			return
		end
		malZeigen(false)
		malAuswahl.Visible = true
	end
	karte:GetAttributeChangedSignal("Phase"):Connect(malSchliessen)
	for _, a in { "Welt", "Gefangen" } do
		me:GetAttributeChangedSignal(a):Connect(function()
			if not schulAktionErlaubt() then
				malSchliessen()
			end
		end)
	end

	local zuKnopf =
		knopf(malAuswahl, "Zu", "✕", UDim2.new(1, -44, 0, 8), UDim2.fromOffset(36, 36), Color3.fromRGB(76, 38, 38))
	zuKnopf.Modal = true
	zuKnopf.Activated:Connect(malSchliessen)

	local FORMEN_SYMBOLE = {
		{ id = "Sonne", sym = "☀", kosten = 1 },
		{ id = "Tuer", sym = "🚪", kosten = 3 },
		{ id = "Strichmann", sym = "🏃", kosten = 2 },
		{ id = "Bruecke", sym = "🌉", kosten = 2 },
		{ id = "Leiter", sym = "🪜", kosten = 2 },
		{ id = "Schluessel", sym = "🔑", kosten = 2 },
		{ id = "Auge", sym = "👁", kosten = 1 },
	}
	for idx, eintrag in FORMEN_SYMBOLE do
		local sp = (idx - 1) % 4
		local zl = math.floor((idx - 1) / 4)
		local b = knopf(
			malAuswahl,
			eintrag.id,
			`{eintrag.sym} {tr(eintrag.id)} ({eintrag.kosten})`,
			UDim2.new(sp * 0.25, 6, 0.22 + zl * 0.37, 4),
			UDim2.new(0.25, -12, 0.33, -6),
			Color3.fromRGB(40, 68, 50)
		)
		b.Activated:Connect(function()
			local striche = vorlageFuer(eintrag.id)
			if striche then
				local phase = karte:GetAttribute("Phase")
				if
					malAuswahl.Visible
					and schulAktionErlaubt()
					and (phase == "Kunst" or phase == "Mathe" or phase == "Sport")
				then
					malSchliessen()
					remote:FireServer({ art = "Malen", striche = striche })
				end
			end
		end)
	end

	local zeichnen = knopf(
		malAuswahl,
		"Zeichnen",
		istFr(me) and "✎ À la main" or "✎ Selbst malen",
		UDim2.new(0.75, 6, 0.59, 4),
		UDim2.new(0.25, -12, 0.33, -6),
		Color3.fromRGB(55, 112, 80)
	)
	zeichnen.Activated:Connect(function()
		if malAuswahl.Visible then
			malAuswahl.Visible = false
			malZeigen(true)
		end
	end)

	-- Gesichtsende
	local gesichtBox = Instance.new("Frame")
	gesichtBox.Name = "GesichtEnde"
	gesichtBox.AnchorPoint = Vector2.new(0.5, 0.5)
	gesichtBox.Position = UDim2.fromScale(0.5, 0.55)
	gesichtBox.Size = UDim2.fromOffset(340, 190)
	gesichtBox.BackgroundColor3 = Color3.fromRGB(22, 34, 28)
	gesichtBox.Visible = false
	gesichtBox.ZIndex = 9
	gesichtBox.Parent = gui
	local gEcke = Instance.new("UICorner")
	gEcke.CornerRadius = UDim.new(0, 18)
	gEcke.Parent = gesichtBox

	local gesichtTitel = Instance.new("TextLabel")
	gesichtTitel.Size = UDim2.new(1, -16, 0, 44)
	gesichtTitel.Position = UDim2.fromOffset(8, 8)
	gesichtTitel.BackgroundTransparency = 1
	gesichtTitel.TextColor3 = Color3.fromRGB(250, 246, 224)
	gesichtTitel.Font = Enum.Font.GothamBold
	gesichtTitel.TextScaled = true
	gesichtTitel.TextWrapped = true
	gesichtTitel.Text = tr("Male Roans Gesicht neu")
	gesichtTitel.Parent = gesichtBox

	local hochKnopf = knopf(
		gesichtBox,
		"Hoch",
		"☺ " .. tr("Mund nach oben (Lächeln)"),
		UDim2.fromScale(0.06, 0.36),
		UDim2.fromScale(0.88, 0.26),
		Color3.fromRGB(48, 124, 72)
	)
	local runterKnopf = knopf(
		gesichtBox,
		"Runter",
		"☹ " .. tr("Mund nach unten"),
		UDim2.fromScale(0.06, 0.68),
		UDim2.fromScale(0.88, 0.26),
		Color3.fromRGB(112, 46, 46)
	)
	hochKnopf.Modal = true -- freie Maus nur während der sichtbaren Auswahl in der Ego-Perspektive
	local function gesichtAktualisieren()
		local seite = me:GetAttribute("GesichtSeite")
		gesichtBox.Visible = karte:GetAttribute("Phase") == "Gesicht" and (seite == "Links" or seite == "Rechts")
		if gesichtBox.Visible then
			malSchliessen()
			gesichtTitel.Text = tr("Male Roans Gesicht neu") .. " · " .. tr(seite)
		end
	end
	local function maleMund(richtung)
		local seite = me:GetAttribute("GesichtSeite")
		if karte:GetAttribute("Phase") == "Gesicht" and (seite == "Links" or seite == "Rechts") then
			remote:FireServer({ art = "GesichtMalen", seite = seite, richtung = richtung })
		end
	end
	hochKnopf.Activated:Connect(function()
		maleMund("Hoch")
	end)
	runterKnopf.Activated:Connect(function()
		maleMund("Runter")
	end)
	me:GetAttributeChangedSignal("GesichtSeite"):Connect(gesichtAktualisieren)
	karte:GetAttributeChangedSignal("Phase"):Connect(gesichtAktualisieren)
	gesichtAktualisieren()

	-- Taschenlampe & Rennen + Haupt-Aktionsknopf
	local lampeKnopf =
		knopf(gui, "Lampe", "🔦", UDim2.new(1, -74, 1, -184), UDim2.fromOffset(58, 52), Color3.fromRGB(68, 58, 34))
	lampeKnopf.Activated:Connect(function()
		me:SetAttribute("SchuleLampeAn", not (me:GetAttribute("SchuleLampeAn") ~= false))
	end)

	local rennKnopf =
		knopf(gui, "Rennen", "⚡", UDim2.new(1, -142, 1, -184), UDim2.fromOffset(58, 52), Color3.fromRGB(48, 66, 82))
	local rennFinger
	rennKnopf.InputBegan:Connect(function(e)
		if
			not rennFinger
			and not me:GetAttribute("FilmLaeuft")
			and (e.UserInputType == Enum.UserInputType.Touch or e.UserInputType == Enum.UserInputType.MouseButton1)
		then
			rennFinger = e
			me:SetAttribute("SchuleRennt", true)
		end
	end)
	local function rennEnde()
		rennFinger = nil
		me:SetAttribute("SchuleRennt", false)
	end
	local rennVerbindung = input.InputEnded:Connect(function(e)
		if e == rennFinger then
			rennEnde()
		end
	end)

	local rennFokus = input.WindowFocusReleased and input.WindowFocusReleased:Connect(rennEnde)

	local aktionKnopf =
		knopf(gui, "Aktion", "✎", UDim2.new(1, -172, 1, -110), UDim2.fromOffset(156, 62), Color3.fromRGB(54, 108, 76))
	aktionKnopf.Visible = false

	local function nutzeAktion()
		if not schulAktionErlaubt() then
			return
		end
		local phase = karte:GetAttribute("Phase")
		if phase == "Musik" then
			remote:FireServer({ art = "MusikTon" })
		elseif phase == "Sport" and karte:GetAttribute("SportAusgang") == true then
			remote:FireServer({ art = "Notausgang" })
		elseif phase == "Pause" or phase == "Ende" or phase == "Gesicht" then
			return
		elseif karte:GetAttribute("RoterMann") == true and me:GetAttribute("Schwamm") == true then
			remote:FireServer({ art = "WischeRot" })
		else
			if malOffen() then
				malSchliessen()
			else
				malOeffnen()
			end
		end
	end
	aktionKnopf.Activated:Connect(nutzeAktion)
	-- In der gesperrten Ego-Perspektive lässt sich ein Bildschirmknopf am PC nicht gezielt anklicken.
	local tasteName = "NachsitzenAktion"
	if input.KeyboardEnabled then
		binding:BindAction(tasteName, function(_, state)
			if
				state ~= Enum.UserInputState.Begin
				or not aktionKnopf.Visible
				or input:GetFocusedTextBox()
				or gesichtBox.Visible
			then
				return Enum.ContextActionResult.Pass
			end
			nutzeAktion()
			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.Q)
	end

	-- Optionaler Originalfilm, andernfalls die in Revision 24 eingeführte Kamerafahrt.
	local filmStop: (() -> ())? = nil
	local filmNr = 0
	local letzteFilmId, letzteFilmZeit = "", -math.huge
	local kreideKamera, typDavor
	local function beendeSeitenblick()
		if
			kreideKamera
			and kreideKamera == workspace.CurrentCamera
			and kreideKamera.CameraType == Enum.CameraType.Scriptable
		then
			kreideKamera.CameraType = typDavor
		end
		kreideKamera, typDavor = nil, nil
	end
	local function wiederSpielen()
		filmStop = nil
		kino.Enabled = false
		gui.Enabled = true
		me:SetAttribute("FilmLaeuft", false)
	end
	local function stoppeFilm()
		filmNr += 1
		local stop = filmStop
		filmStop = nil
		if stop then
			stop()
		end
		wiederSpielen()
	end
	skipKnopf.Modal = true
	skipKnopf.Activated:Connect(stoppeFilm)
	local function spieleFilm(filmName: string, startZeit: number, dauer: number)
		local id = `{filmName}:{startZeit}`
		if
			id == letzteFilmId
			or startZeit < letzteFilmZeit
			or dauer <= 0
			or workspace:GetServerTimeNow() >= startZeit + dauer
		then
			return
		end
		letzteFilmId, letzteFilmZeit = id, startZeit
		stoppeFilm()
		skipKnopf.Visible = true
		local dieseNr = filmNr
		beendeSeitenblick()
		malSchliessen()
		rennEnde()
		local function fertig()
			if dieseNr == filmNr then
				wiederSpielen()
			end
		end
		local info = SZENEN[filmName]
		local filmOrdner = script.Parent.Parent:FindFirstChild("FilmNachsitzen")
		local roanVorlage = ReplicatedStorage:FindFirstChild("Roan")
		if filmOrdner and roanVorlage and filmName ~= "Intro" then
			local ok, stopFn = pcall(function()
				return require(filmOrdner).runde({
					film = filmName,
					karte = karte,
					roan = roanVorlage,
					spieler = #Players:GetPlayers(),
					gaeste = me.Character and { me.Character } or {},
					sprache = istFr(me) and "fr" or "de",
					start = startZeit,
					fertig = fertig,
				})
			end)
			if ok and type(stopFn) == "function" then
				filmStop = stopFn
				me:SetAttribute("FilmLaeuft", true)
				gui.Enabled = false
				return
			end
		end
		if not info then
			return -- Unbekannte Szene verdrängt nicht die normale Kamera (z. B. Kreidewelt).
		end
		local kamera = workspace.CurrentCamera
		if not kamera then
			zeigeMeldung(istFr(me) and info.fr or info.de, math.min(dauer, 8))
			return
		end
		local laenge = dauer
		local vorher = { Kamera = kamera.CameraType, Ort = kamera.CFrame }
		local verbindung
		local aktiv = true
		filmStop = function()
			if not aktiv then
				return
			end
			aktiv = false
			if verbindung then
				verbindung:Disconnect()
			end
			if workspace.CurrentCamera == kamera and kamera.CameraType == Enum.CameraType.Scriptable then
				kamera.CameraType = vorher.Kamera
				kamera.CFrame = vorher.Ort
			end
			fertig()
		end
		me:SetAttribute("FilmLaeuft", true)
		gui.Enabled = false
		kino.Enabled = true
		untertitel.Text = istFr(me) and info.fr or info.de
		verbindung = RunService.RenderStepped:Connect(function()
			local vergangen = workspace:GetServerTimeNow() - startZeit
			if vergangen >= laenge or workspace.CurrentCamera ~= kamera then
				stoppeFilm()
				return
			end
			local u = math.clamp(vergangen / laenge, 0, 1)
			kamera.CameraType = Enum.CameraType.Scriptable
			local pos = info.von:Lerp(info.nach + (info.von - info.nach).Unit * 6, u)
			kamera.CFrame = CFrame.lookAt(pos, info.nach)
		end)
	end
	local function pruefeFilmAttribut()
		local name = karte:GetAttribute("FilmName")
		local startZeit = karte:GetAttribute("FilmStart")
		local dauer = karte:GetAttribute("FilmDauer")
		if type(name) == "string" and type(startZeit) == "number" and type(dauer) == "number" then
			spieleFilm(name, startZeit, dauer)
		end
	end
	for _, a in { "FilmName", "FilmStart", "FilmDauer" } do
		karte:GetAttributeChangedSignal(a):Connect(function()
			task.defer(pruefeFilmAttribut)
		end)
	end
	task.defer(pruefeFilmAttribut)

	-- Die bereits im Level angelegten Maltüren und Kreideort-Marken können auch
	-- mit dem Daumen bedient werden. Alle Regeln und Teleports prüft der Server.
	local weltKnopf =
		knopf(gui, "WeltAktion", "", UDim2.new(0.5, 0, 1, -24), UDim2.fromOffset(150, 50), Color3.fromRGB(56, 81, 73))
	weltKnopf.AnchorPoint = Vector2.new(0.5, 1)
	weltKnopf.Visible = false
	local function weltAktion()
		local phase = karte:GetAttribute("Phase")
		if
			phase == "Gesicht"
			or phase == "Ende"
			or not gui.Enabled
			or filmStop
			or malOffen()
			or me:GetAttribute("Gefangen")
		then
			return nil
		end
		local c = me.Character
		local wurzel = c and (c.PrimaryPart or c:FindFirstChild("HumanoidRootPart"))
		if not wurzel then
			return nil
		end
		if me:GetAttribute("Welt") == "Schule" and phase ~= "Pause" then
			local markeNah = false
			for _, marke in CollectionService:GetTagged("Maltuer") do
				if
					marke:IsA("BasePart")
					and marke:IsDescendantOf(karte)
					and (marke.Position - wurzel.Position).Magnitude <= 12
					and (wurzel.Position - marke.Position):Dot(marke.CFrame.LookVector) > 0.3
				then
					if marke:GetAttribute("KreideTuerOffen") == true then
						return "Kreide"
					end
					markeNah = true
				end
			end
			return markeNah and "ErstMalen" or nil
		elseif me:GetAttribute("Welt") == "Kreide" then
			local rueckweg = false
			for _, marke in CollectionService:GetTagged("Kreideort") do
				if
					marke:IsA("BasePart")
					and marke:IsDescendantOf(karte)
					and (marke.Position - wurzel.Position).Magnitude <= 12
				then
					local abschnitt, platz = marke:GetAttribute("Abschnitt"), marke:GetAttribute("Platz")
					if abschnitt == 6 and platz == 2 then
						if
							karte:GetAttribute("KreideBruecke") == true and not karte:GetAttribute("KreideDingDraussen")
						then
							return "Schieben"
						end
						rueckweg = true
					elseif abschnitt == 1 and platz == 1 then
						rueckweg = true
					end
				end
			end
			return rueckweg and "Schule" or nil
		end
		return nil
	end
	local weltTexte = {
		Kreide = "In die Kreidewelt",
		Schule = "Zurück in die Schule",
		ErstMalen = "Erst Tür malen",
		Schieben = "Ding hinausschieben",
	}
	local weltGezeigt, weltGesperrtBis = nil, 0
	local function nutzeWeltAktion()
		local neu = weltAktion()
		if not neu or neu ~= weltGezeigt or os.clock() < weltGesperrtBis then
			return -- die gerade gesehene Aktion, niemals Überraschung durch einen Wechsel
		end
		weltGesperrtBis = os.clock() + 0.5
		if neu == "ErstMalen" then
			zeigeMeldung(tr("Male eine Tür an der Tafel."), 4)
		elseif neu == "Schieben" then
			remote:FireServer({ art = "SchiebeDing" })
		else
			remote:FireServer({ art = "DurchTuer", welt = neu })
		end
	end
	weltKnopf.Activated:Connect(nutzeWeltAktion)
	local weltTaste = "NachsitzenWelt"
	if input.KeyboardEnabled then
		binding:BindAction(weltTaste, function(_, state)
			if state ~= Enum.UserInputState.Begin or not weltKnopf.Visible or input:GetFocusedTextBox() then
				return Enum.ContextActionResult.Pass
			end
			nutzeWeltAktion()
			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.T)
	end
	local function weltAnzeigen()
		weltGezeigt = weltAktion()
		weltKnopf.Visible = weltGezeigt ~= nil
		if weltGezeigt then
			weltKnopf.Text = tr(weltTexte[weltGezeigt])
			if input.KeyboardEnabled and not input.TouchEnabled then
				weltKnopf.Text ..= "  [T]"
			end
		end
	end

	-- Freiwischen: am Brett in der Schule, nie im Film oder mitten in einer Zeichnung.
	local rettung =
		knopf(gui, "Rettung", "", UDim2.new(1, -172, 1, -250), UDim2.fromOffset(156, 62), Color3.fromRGB(75, 111, 137))
	rettung.Visible = false
	local function rettungsziel()
		local phase = karte:GetAttribute("Phase")
		if
			phase == "Gesicht"
			or phase == "Ende"
			or filmStop
			or me:GetAttribute("FilmLaeuft")
			or malOffen()
			or me:GetAttribute("Welt") ~= "Schule"
			or me:GetAttribute("Gefangen")
		then
			return nil, false
		end
		local ziel
		for _, p in Players:GetPlayers() do
			if p ~= me and p:GetAttribute("Gefangen") == true and (not ziel or p.UserId < ziel.UserId) then
				ziel = p
			end
		end
		local c = me.Character
		local r = c and (c.PrimaryPart or c:FindFirstChild("HumanoidRootPart"))
		if not ziel or not r then
			return nil, false
		end
		for _, t in CollectionService:GetTagged("Tafel") do
			if t:IsA("BasePart") and t:IsDescendantOf(karte) and (t.Position - r.Position).Magnitude <= 18 then
				return ziel, true
			end
		end
		return ziel, false
	end
	local gesendetAn, wartenBis = nil, 0
	local function nutzeRettung()
		local ziel, nahe = rettungsziel()
		if ziel and not nahe then
			zeigeMeldung(tr("Geh näher an die Tafel."), 4)
		elseif ziel and (gesendetAn ~= ziel or os.clock() >= wartenBis) then
			gesendetAn, wartenBis = ziel, os.clock() + Regeln.DAUER.Befreien
			remote:FireServer({ art = "Freiwischen", zielId = ziel.UserId })
		end
	end
	rettung.Activated:Connect(nutzeRettung)
	local rettungsTaste = "NachsitzenRettung"
	if input.KeyboardEnabled then
		binding:BindAction(rettungsTaste, function(_, state)
			if state ~= Enum.UserInputState.Begin or not rettung.Visible or input:GetFocusedTextBox() then
				return Enum.ContextActionResult.Pass
			end
			nutzeRettung()
			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.R)
	end
	local function rettungAnzeigen()
		local ziel, nahe = rettungsziel()
		if not nahe or ziel ~= gesendetAn then
			gesendetAn = nil
		end
		rettung.Visible = ziel ~= nil
		if ziel then
			local label = if not nahe
				then "Zur Tafel"
				elseif gesendetAn and os.clock() < wartenBis then "Bleib an der Tafel!"
				else "Freund befreien (3 s)"
			rettung.Text = tr(label)
			if input.KeyboardEnabled and not input.TouchEnabled then
				rettung.Text ..= "  [R]"
			end
		end
	end

	remote.OnClientEvent:Connect(function(paket)
		if type(paket) ~= "table" then
			return
		end
		local art = paket.art
		if art == "TafelOeffnen" then
			local phase = karte:GetAttribute("Phase")
			if
				not filmStop
				and not me:GetAttribute("FilmLaeuft")
				and (phase == "Kunst" or phase == "Mathe" or phase == "Sport")
			then
				malOeffnen()
			end
		elseif art == "StundeStart" then
			gesichtBox.Visible = false
			zeigeMeldung(tr(paket.aufgabe or ""), 6)
		elseif art == "PauseStart" then
			zeigeMeldung(tr("Pause! Suche Kreide im Flur"), 5)
		elseif art == "Durchsage" then
			zeigeMeldung("📢 " .. tr(paket.text or ""), 6)
		elseif art == "WischWarnung" then
			zeigeMeldung(tr("Roan wischt gleich weg!"), 3)
		elseif art == "MalenErgebnis" and paket.erkannt == false then
			local grund = paket.grund
			local hinweis = if grund == "zu_weit"
				then "Geh näher an die Tafel."
				elseif grund == "keine_kreide" then "Du brauchst Kreide."
				elseif grund == "zu_schnell" then "Warte kurz und versuche es erneut."
				else "Form nicht erkannt. Versuche es noch einmal."
			zeigeMeldung(tr(hinweis), 4)
		elseif art == "FormGemalt" then
			zeigeMeldung("✎ " .. tr(paket.form or ""), 3)
		elseif art == "RotGewischt" then
			zeigeMeldung(tr("Roter Strichmann! Nutze den Schwamm!"), 3)
		elseif art == "KreideDingDraussen" then
			zeigeMeldung(tr("Durch die Tafel geschoben"), 4)
		elseif art == "GefangenKreide" then
			if paket.spielerId == me.UserId then
				zeigeMeldung(tr("Dein Freund kann dich an der Tafel befreien."), 5)
			else
				zeigeMeldung(tr("Zur Tafel! Dein Freund steckt fest."), 5)
			end
		elseif art == "Befreit" then
			zeigeMeldung(tr("Freund in 3 s freigewischt!"), 4)
		elseif art == "GesichtStart" or art == "GesichtStand" then
			gesichtAktualisieren()
			if paket.ergebnis == "Verwirrt" then
				zeigeMeldung(tr("Roan schaut verwirrt — nochmal!"), 5)
			end
		elseif art == "Hinweis" then
			zeigeMeldung(tr(paket.text or ""), paket.dauer or 4)
		elseif art == "Film" then
			local name = paket.film or "Kunst"
			local startZeit = paket.start
			if type(startZeit) ~= "number" then
				startZeit = workspace:GetServerTimeNow()
			end
			spieleFilm(name, startZeit, paket.dauer or 8)
		elseif art == "Ende" then
			gesichtBox.Visible = false
			malSchliessen()
		end
	end)

	-- Kreidewelt-Seitenansicht
	local kameraVerbindung = RunService.RenderStepped:Connect(function()
		local kam = workspace.CurrentCamera
		if not kam or filmStop then
			return
		end
		if me:GetAttribute("Welt") == "Kreide" then
			local c = me.Character
			local r = c and (c.PrimaryPart or c:FindFirstChild("HumanoidRootPart"))
			if r then
				if kreideKamera ~= kam then
					kreideKamera, typDavor = kam, kam.CameraType
				end
				kam.CameraType = Enum.CameraType.Scriptable
				kam.CFrame = CFrame.lookAt(r.Position + Vector3.new(0, 2, 18), r.Position + Vector3.new(0, 2, 0))
			end
		else
			beendeSeitenblick()
		end
	end)

	task.spawn(function()
		while gui.Parent do
			local phase = karte:GetAttribute("Phase") or "Kunst"
			local kreide = me:GetAttribute("Kreide") or Regeln.KREIDE_MAX
			local stuecke = string.rep("▮", math.clamp(kreide, 0, Regeln.KREIDE_MAX))
				.. string.rep("▯", math.max(0, Regeln.KREIDE_MAX - kreide))
			local weltTag = me:GetAttribute("Welt") == "Kreide" and (" · " .. tr("Kreidewelt")) or ""
			status.Text = `{tr(string.upper(phase))} · {stuecke}{weltTag}`

			local musikDunkel = karte:GetAttribute("Dunkel") == true and karte:GetAttribute("MusikUmriss") ~= true
			musikSchwarz.Visible = musikDunkel

			aktionKnopf.Visible = schulAktionErlaubt() and phase ~= "Ende" and phase ~= "Gesicht" and phase ~= "Pause"
			local freieDaumen = input.TouchEnabled
				and phase ~= "Ende"
				and phase ~= "Gesicht"
				and not filmStop
				and not malOffen()
			lampeKnopf.Visible, rennKnopf.Visible = freieDaumen, freieDaumen
			if not freieDaumen and rennFinger then
				rennEnde()
			end
			if phase == "Musik" then
				aktionKnopf.Text = "♪"
			elseif phase == "Sport" and karte:GetAttribute("SportAusgang") == true then
				aktionKnopf.Text = "→"
			else
				aktionKnopf.Text = "✎"
			end

			if aktionKnopf.Visible and input.KeyboardEnabled and not input.TouchEnabled then
				aktionKnopf.Text ..= "  [Q]"
			end
			weltAnzeigen()
			rettungAnzeigen()
			if meldung.Visible and os.clock() > meldungBis then
				meldung.Visible = false
			end
			task.wait(0.2)
		end
		binding:UnbindAction(tasteName)
		binding:UnbindAction(rettungsTaste)
		binding:UnbindAction(weltTaste)
		kameraVerbindung:Disconnect()
		stoppeFilm()
		rennEnde()
		rennVerbindung:Disconnect()
		if rennFokus then
			rennFokus:Disconnect()
		end
		kino:Destroy()
		beendeSeitenblick()
		malEnde()
	end)

	-- Während die anderen Handys laden bleibt das gewohnte Kinobild stehen;
	-- das eigentliche Intro hat weiterhin seinen normalen Überspringen-Knopf.
	local wartend = false
	local function wartebild()
		if karte:GetAttribute("WarteAufHandy") == true and not filmStop and not karte:GetAttribute("FilmStart") then
			wartend = true
			rennEnde()
			me:SetAttribute("FilmLaeuft", true)
			gui.Enabled = false
			kino.Enabled = true
			skipKnopf.Visible = false
			untertitel.Text = istFr(me) and "En attente des joueurs…" or "Warte auf alle Handys …"
		elseif wartend then
			wartend = false
			if not filmStop then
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
