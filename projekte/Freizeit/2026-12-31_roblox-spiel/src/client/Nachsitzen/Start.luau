-- Handy-Oberfläche für Nacht 3 „Roans Nachsitzen“.
-- Sparsame Anzeigen, zwei Daumen, Deutsch & Französisch, Malfläche mit <= 64 Punkten,
-- Seitenansicht in der Kreidewelt, 2s-Kreideumriss in Musik und Gesichtsmalen am Ende.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Texte = require(Shared:WaitForChild("Nachsitzen"):WaitForChild("Texte"))
local Regeln = require(Shared:WaitForChild("Nachsitzen"):WaitForChild("Regeln"))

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
	b.TextColor3 = Color3.fromRGB(246, 244, 236)
	b.Font = Enum.Font.GothamBold
	b.TextScaled = true
	b.Parent = eltern
	local ecke = Instance.new("UICorner")
	ecke.CornerRadius = UDim.new(0, 14)
	ecke.Parent = b
	return b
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

	-- Obere Statuszeile (Stunde & Kreide-Stückanzeige ohne lange Texte)
	local status = Instance.new("TextLabel")
	status.Name = "Status"
	status.AnchorPoint = Vector2.new(0.5, 0)
	status.Position = UDim2.new(0.5, 0, 0, 12)
	status.Size = UDim2.fromOffset(330, 42)
	status.BackgroundColor3 = Color3.fromRGB(20, 24, 22)
	status.BackgroundTransparency = 0.22
	status.TextColor3 = Color3.fromRGB(240, 244, 232)
	status.Font = Enum.Font.GothamBold
	status.TextScaled = true
	status.Text = tr("ROANS NACHSITZEN")
	status.Parent = gui
	local stEcke = Instance.new("UICorner")
	stEcke.CornerRadius = UDim.new(0, 14)
	stEcke.Parent = status

	local meldung = Instance.new("TextLabel")
	meldung.Name = "Meldung"
	meldung.AnchorPoint = Vector2.new(0.5, 0)
	meldung.Position = UDim2.new(0.5, 0, 0, 62)
	meldung.Size = UDim2.fromOffset(360, 36)
	meldung.BackgroundColor3 = Color3.fromRGB(28, 34, 30)
	meldung.BackgroundTransparency = 0.18
	meldung.TextColor3 = Color3.fromRGB(252, 248, 220)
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

	-- Musik-Dunkelheit & 2-Sekunden-Kreideumriss-Blitz
	local musikSchwarz = Instance.new("Frame")
	musikSchwarz.Name = "MusikDunkel"
	musikSchwarz.Size = UDim2.fromScale(1, 1)
	musikSchwarz.BackgroundColor3 = Color3.fromRGB(5, 6, 8)
	musikSchwarz.BackgroundTransparency = 0.12
	musikSchwarz.Visible = false
	musikSchwarz.ZIndex = 1
	musikSchwarz.Parent = gui

	-- Mal-Schnellwahl (Tafel auf/zu — schickt Vorlagen-Striche oder gezeichnete Punkte <= 64)
	local malTafel = Instance.new("Frame")
	malTafel.Name = "MalTafel"
	malTafel.AnchorPoint = Vector2.new(0.5, 0.5)
	malTafel.Position = UDim2.fromScale(0.5, 0.52)
	malTafel.Size = UDim2.fromOffset(350, 220)
	malTafel.BackgroundColor3 = Color3.fromRGB(24, 38, 30)
	malTafel.BackgroundTransparency = 0.06
	malTafel.Visible = false
	malTafel.ZIndex = 8
	malTafel.Parent = gui
	local mEcke = Instance.new("UICorner")
	mEcke.CornerRadius = UDim.new(0, 18)
	mEcke.Parent = malTafel

	local tafelTitel = Instance.new("TextLabel")
	tafelTitel.Size = UDim2.new(1, -16, 0, 36)
	tafelTitel.Position = UDim2.fromOffset(8, 8)
	tafelTitel.BackgroundTransparency = 1
	tafelTitel.TextColor3 = Color3.fromRGB(242, 246, 236)
	tafelTitel.Font = Enum.Font.GothamBold
	tafelTitel.TextScaled = true
	tafelTitel.Text = "✎"
	tafelTitel.Parent = malTafel

	-- Gesichtsende: Links/Rechts Mund nach oben (gut) oder unten (schlecht)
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
	gesichtTitel.Text = tr("Male Roans Gesicht neu")
	gesichtTitel.Parent = gesichtBox

	local meineSeite = "Links"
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
	hochKnopf.Activated:Connect(function()
		remote:FireServer({ art = "GesichtMalen", seite = meineSeite, richtung = "Hoch" })
		if #Players:GetPlayers() <= 1 and meineSeite == "Links" then
			meineSeite = "Rechts"
		else
			gesichtBox.Visible = false
		end
	end)
	runterKnopf.Activated:Connect(function()
		remote:FireServer({ art = "GesichtMalen", seite = meineSeite, richtung = "Runter" })
		if #Players:GetPlayers() <= 1 and meineSeite == "Links" then
			meineSeite = "Rechts"
		else
			gesichtBox.Visible = false
		end
	end)

	-- Rechter Daumen: kontextabhängiger Knopf (Malen / Ton / Notausgang / Schwamm)
	local aktionKnopf =
		knopf(gui, "Aktion", "✎", UDim2.new(1, -172, 1, -110), UDim2.fromOffset(156, 62), Color3.fromRGB(54, 108, 76))
	aktionKnopf.Visible = false

	aktionKnopf.Activated:Connect(function()
		local phase = karte:GetAttribute("Phase")
		if phase == "Musik" then
			remote:FireServer({ art = "MusikTon" })
		elseif phase == "Sport" and karte:GetAttribute("SportAusgang") == true then
			remote:FireServer({ art = "Notausgang" })
		elseif karte:GetAttribute("RoterMann") == true and me:GetAttribute("Schwamm") == true then
			remote:FireServer({ art = "WischeRot" })
		else
			malTafel.Visible = not malTafel.Visible
		end
	end)

	-- Film-Schnittstelle zu FilmNachsitzen (falls Modelle da sind, sonst ruhige Einblendung)
	local filmStop: (() -> ())? = nil
	local function spieleFilm(filmName: string, dauer: number)
		if filmStop then
			filmStop()
			filmStop = nil
		end
		local filmOrdner = script.Parent.Parent:FindFirstChild("FilmNachsitzen")
		local roanVorlage = ReplicatedStorage:FindFirstChild("Roan")
		if filmOrdner and roanVorlage then
			local ok, stopFn = pcall(function()
				return require(filmOrdner).runde({
					film = filmName,
					karte = karte,
					roan = roanVorlage,
					spieler = #Players:GetPlayers(),
					gaeste = me.Character and { me.Character } or {},
					sprache = istFr(me) and "fr" or "de",
					start = workspace:GetServerTimeNow(),
				})
			end)
			if ok and type(stopFn) == "function" then
				filmStop = stopFn
				return
			end
		end
		if filmName == "Gut" then
			zeigeMeldung(tr("Gutes Ende: Es klingelt, alle laufen in die Sonne."), math.min(dauer, 10))
		elseif filmName == "Schlecht" then
			zeigeMeldung(tr("Schlechtes Ende: Ihr sitzt auf dem Klassenfoto aus Kreide."), math.min(dauer, 10))
		end
	end

	remote.OnClientEvent:Connect(function(paket)
		if type(paket) ~= "table" then
			return
		end
		local art = paket.art
		if art == "StundeStart" then
			gesichtBox.Visible = false
			zeigeMeldung(tr(paket.aufgabe or ""), 6)
		elseif art == "PauseStart" then
			zeigeMeldung(tr("Pause! Suche Kreide im Flur"), 5)
		elseif art == "Durchsage" then
			zeigeMeldung("📢 " .. tr(paket.text or ""), 6)
		elseif art == "WischWarnung" then
			zeigeMeldung(tr("Roan wischt gleich weg!"), 3)
		elseif art == "FormGemalt" then
			zeigeMeldung("✎ " .. tr(paket.form or ""), 3)
		elseif art == "RotGewischt" then
			zeigeMeldung(tr("Roter Strichmann! Nutze den Schwamm!"), 3)
		elseif art == "KreideDingDraussen" then
			zeigeMeldung(tr("Durch die Tafel geschoben"), 4)
		elseif art == "Befreit" then
			zeigeMeldung(tr("Freund in 3 s freigewischt!"), 4)
		elseif art == "GesichtStart" then
			meineSeite = (#Players:GetPlayers() > 1 and (me.UserId % 2 == 0)) and "Rechts" or "Links"
			gesichtTitel.Text = tr("Male Roans Gesicht neu")
			gesichtBox.Visible = true
		elseif art == "GesichtStand" then
			if paket.ergebnis == "Verwirrt" then
				meineSeite = (#Players:GetPlayers() > 1 and (me.UserId % 2 == 0)) and "Rechts" or "Links"
				gesichtBox.Visible = true
				zeigeMeldung(tr("Roan schaut verwirrt — nochmal!"), 5)
			end
		elseif art == "Hinweis" then
			zeigeMeldung(tr(paket.text or ""), paket.dauer or 4)
		elseif art == "Film" then
			spieleFilm(paket.film or "Kunst", paket.dauer or 6)
		elseif art == "Ende" then
			gesichtBox.Visible = false
			malTafel.Visible = false
		end
	end)

	-- Kreidewelt-Seitenansicht (nur wenn Spieler in der Kreidewelt ist)
	local kameraVerbindung = RunService.RenderStepped:Connect(function()
		local kam = workspace.CurrentCamera
		if not kam then
			return
		end
		if me:GetAttribute("Welt") == "Kreide" then
			local c = me.Character
			local r = c and (c.PrimaryPart or c:FindFirstChild("HumanoidRootPart"))
			if r then
				kam.CameraType = Enum.CameraType.Scriptable
				kam.CFrame = CFrame.lookAt(r.Position + Vector3.new(0, 2, 18), r.Position + Vector3.new(0, 2, 0))
			end
		elseif kam.CameraType == Enum.CameraType.Scriptable and not filmStop then
			kam.CameraType = Enum.CameraType.Custom
		end
	end)

	-- Status-Schleife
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

			aktionKnopf.Visible = phase ~= "Ende" and phase ~= "Gesicht"
			if phase == "Musik" then
				aktionKnopf.Text = "♪"
			elseif phase == "Sport" and karte:GetAttribute("SportAusgang") == true then
				aktionKnopf.Text = "→"
			else
				aktionKnopf.Text = "✎"
			end

			if meldung.Visible and os.clock() > meldungBis then
				meldung.Visible = false
			end
			task.wait(0.2)
		end
		kameraVerbindung:Disconnect()
	end)

	return gui
end

return M
