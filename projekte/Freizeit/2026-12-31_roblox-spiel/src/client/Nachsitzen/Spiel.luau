-- Nacht 3 auf dem Handy: verbindet Filme, Malen, Roan, Kreidewelt und die Anzeige der Fabrik.
-- Entscheidet nichts. Was gilt, steht in den Attributen, die der Server setzt.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Client = script.Parent.Parent
local Sprache = require(Shared.Sprache)
local Zahlen = require(Shared.Nachsitzen.Zahlen)
local Ablauf = require(Shared.Nachsitzen.Ablauf)
local Texte = require(Shared.Nachsitzen.Texte)
local Weg = require(Shared.Nachsitzen.Weg)
local Zimmer = require(Shared.Nachsitzen.Zimmer)
local Schilder = require(Shared.Level.NachsitzenTexte)
local Kunst = require(Shared.Kunststunde.Zahlen)
local Kunstablauf = require(Shared.Kunststunde.Ablauf)
local Anzeige = require(Client.Anzeige)
local Warnring = require(Client.Warnring)
local Sprachwahl = require(Client.Sprachwahl)
local Film = require(Client.FilmNachsitzen)
local Linien = require(Client.Kunststunde.Linien)
local Malen = require(Client.Kunststunde.Malen)
local Bild = require(Client.Kunststunde.Bild)
local Hand = require(Client.Kunststunde.Hand)
local Ton = require(Client.Kunststunde.Ton)
local Schule = require(Client.Schule.Start)
local Figur = require(script.Parent.Figur)
local Gemaltes = require(script.Parent.Gemaltes)
local Uebungen = require(script.Parent.Uebungen)
local Schrecken = require(script.Parent.Schrecken)
local neu, sag = Linien.neu, Texte.sag
local M = {}

function M.start(map)
	Zimmer.richte()
	local me = Players.LocalPlayer
	local gui = me:WaitForChild("PlayerGui")
	local remote = ReplicatedStorage:WaitForChild("Nachsitzen")
	local function sende(name, wert)
		remote:FireServer(name, wert)
	end
	local function jetzt()
		return workspace:GetServerTimeNow()
	end

	------------------------------------------------------------------ Kamera und Steuerung
	local steuerung
	task.spawn(function()
		pcall(function()
			steuerung = (require(me.PlayerScripts:WaitForChild("PlayerModule", 10)) :: any):GetControls()
		end)
	end)
	local gesperrt = {}
	local function sperre(wer, an)
		gesperrt[wer] = not an or nil
		if steuerung then
			pcall(function()
				if next(gesperrt) then
					steuerung:Disable()
				else
					steuerung:Enable()
				end
			end)
		end
	end
	local function zurueck()
		local kamera = workspace.CurrentCamera
		kamera.CameraType = Enum.CameraType.Custom
		kamera.FieldOfView = 70
		local mensch = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		if mensch then
			kamera.CameraSubject = mensch
		end
	end
	local function figuren(sicht)
		for _, p in Players:GetPlayers() do
			if p.Character then
				for _, o in p.Character:GetDescendants() do
					if o:IsA("BasePart") then
						o.LocalTransparencyModifier = sicht
					end
				end
			end
		end
	end

	------------------------------------------------------------------ Anzeige im Stil der Fabrik
	local schirm = neu("ScreenGui", "Nachsitzen", gui, {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		DisplayOrder = 5,
	})
	local flaeche = neu("ScreenGui", "Nachsitzenwarnung", gui, {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.None,
		DisplayOrder = 12,
	})
	local anzeige = Anzeige.neu(schirm, UserInputService.TouchEnabled, function() end, 0)
	local nochmal = neu("TextButton", "Nochmal", schirm, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -26),
		Size = UDim2.fromOffset(230, 58),
		BackgroundColor3 = Color3.fromRGB(20, 12, 8),
		BackgroundTransparency = 0.1,
		Font = Enum.Font.GothamBold,
		TextSize = 19,
		TextColor3 = Color3.fromRGB(243, 227, 200),
		Text = "",
		Modal = true,
		Visible = false,
	})
	neu("UICorner", "Ecke", nochmal, { CornerRadius = UDim.new(0, 18) })
	neu("UIStroke", "Rand", nochmal, {
		Color = Linien.BERNSTEIN,
		Thickness = 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
	nochmal.Activated:Connect(function()
		sende("Nochmal")
	end)

	local bild = Bild.neu(map, { nurKreide = true })
	local hand = Hand.neu(bild.eigenes, me)
	local gemaltes = Gemaltes.neu(map)
	local ton = Ton.neu()
	local roan = Figur.neu(map)
	-- Töne aus der Welt werden mit der Entfernung leiser
	local function tonOrt(name, tempo, ort)
		ton(
			name,
			tempo,
			ort and math.clamp(1.15 - (workspace.CurrentCamera.CFrame.Position - ort).Magnitude / 60, 0.12, 1)
		)
	end
	local uebungen = Uebungen.neu({
		map = map,
		ton = tonOrt,
		rolle = function()
			return me:GetAttribute("Rolle")
		end,
	})
	local schrecken = Schrecken.neu({ map = map, me = me, ton = tonOrt })
	-- Stand der Aufgabe, wie ihn Ablauf.luau braucht
	local function aufgabe()
		local drin = false
		for _, p in Players:GetPlayers() do
			drin = drin or p:GetAttribute("Innen") == true
		end
		return {
			Aufgabe = map:GetAttribute("Aufgabe"),
			Markiert = map:GetAttribute("Markiert"),
			Tuer = map:GetAttribute("MaltuerNr"),
			Bruecke = map:GetAttribute("Strafbruecke"),
			Falsch = map:GetAttribute("Falsch") or 1,
			Drin = drin,
		}
	end
	local function ichBin(nr)
		return {
			Nr = nr,
			Rolle = me:GetAttribute("Rolle"),
			Innen = me:GetAttribute("Innen"),
			Gejagt = map:GetAttribute("Gejagt") == me.Name,
		}
	end
	Schule.start(map)
	-- Der Warnring der Fabrik fragt nach Alan. Hier heißt er Roan, und in der Kreidewelt ist man vor ihm sicher
	local phase = nil
	local warnring = Warnring.neu({
		me = setmetatable({}, {
			__index = function(_, name)
				if name == "GetAttribute" then
					return function(_, was)
						return was == "Statue" and (phase ~= "Mathe" or me:GetAttribute("Welt") == "Kreide")
					end
				end
				return me[name]
			end,
		}),
		cfg = { Warnung = Zahlen.Warnung, Monster = "Roan" },
		bau = Anzeige.bau,
		flaeche = flaeche,
		gui = gui,
		map = map,
	})

	------------------------------------------------------------------ Malen: an der großen Tafel, an den Rolltafeln, in der Strafe
	local ziel -- nil = große Tafel in 1a, 0 = Straftafel, sonst Nummer der Rolltafel
	local malen
	malen = Malen.neu({
		gui = gui,
		sende = sende,
		wunsch = function()
			if ziel == 0 then
				return "Bruecke"
			elseif ziel then
				local z = aufgabe()
				if z.Aufgabe == "Gang" then
					return z.Drin and "Bruecke" or "Tuer"
				elseif z.Aufgabe ~= "Bild" then
					return "Strichmann"
				end
				-- Die Form, die dort hängt, ob richtig oder falsch. Mehr verrät die Anzeige nicht
				local b = map.Mathebilder:FindFirstChild(tostring(ziel))
				return b and b:GetAttribute("Art")
			end
			return Kunstablauf.wunsch(Kunstablauf.lies(map, jetzt()))
		end,
		tafel = function()
			if ziel == 0 then
				return Weg.STRAFTAFEL * CFrame.new(0, 0, 4.4)
			end
			return ziel and Weg.TAFELN[ziel] * CFrame.new(0, 0, 4.9) or nil
		end,
		steuerung = function(an)
			sperre("Malen", an)
		end,
		zurueck = function()
			figuren(0)
			zurueck()
		end,
	})
	local filmAn = false
	local function tafel(teil, nr)
		task.spawn(function()
			teil:WaitForChild("ProximityPrompt").Triggered:Connect(function()
				if nr and nr > 0 and not Ablauf.malt(aufgabe(), ichBin(nr)) then
					return -- Dieser Druck heißt „Zeigen“ oder „Hineingehen“, das macht der Server
				elseif nr == 0 and me:GetAttribute("Innen") and me:GetAttribute("Rolle") ~= "Beide" then
					return
				elseif not filmAn and not me:GetAttribute("Gegriffen") then
					ziel = nr
					malen.auf()
				end
			end)
		end)
	end
	tafel(map["Klassenzimmer 1a"]:WaitForChild("Tafel"), nil)
	for nr in Weg.TAFELN do
		tafel(map:WaitForChild("Rolltafeln"):WaitForChild(tostring(nr)):WaitForChild("Platte"), nr)
	end
	tafel(map.Kreidewelt:WaitForChild("Straftafel"), 0)

	------------------------------------------------------------------ Sprache
	local deutsch = setmetatable({}, { __mode = "k" })
	local setzt = false
	local function uebersetze(o)
		if o:IsA("TextLabel") then
			deutsch[o] = deutsch[o] or o.Text
			o.Text = Sprache.aktuell == "fr" and Schilder[deutsch[o]] or sag(deutsch[o])
		elseif o:IsA("ProximityPrompt") then
			if not deutsch[o] then
				deutsch[o] = { o.ObjectText, o.ActionText }
				-- Der Server wechselt zwischen „Öffnen“ und „Schließen“
				o:GetPropertyChangedSignal("ActionText"):Connect(function()
					if not setzt then
						deutsch[o][2] = o.ActionText
						uebersetze(o)
					end
				end)
			end
			setzt = true
			o.ObjectText, o.ActionText = sag(deutsch[o][1]), sag(deutsch[o][2])
			setzt = false
		end
	end
	local function sprache(wahl)
		Sprache.aktuell = wahl
		for _, o in map:GetDescendants() do
			uebersetze(o)
		end
		nochmal.Text = sag("Noch einmal")
	end
	map.DescendantAdded:Connect(uebersetze)
	local function fertigGewaehlt()
		sende("Da")
	end
	local schon = me:GetAttribute("Sprache")
	if schon == "de" or schon == "fr" then
		sprache(schon)
		fertigGewaehlt()
	else
		sprache(string.sub(me.LocaleId, 1, 2) == "fr" and "fr" or "de")
		sperre("Sprache", false)
		Sprachwahl.fenster(flaeche, function(wahl)
			sprache(wahl)
			sperre("Sprache", true)
			fertigGewaehlt()
		end)
	end

	------------------------------------------------------------------ Filme
	local ende
	local function filmFertig()
		filmAn, ende = false, nil
		sperre("Film", true)
		figuren(0)
		zurueck()
	end
	local function leute(namen)
		local aus = {}
		for _, name in namen or {} do
			local p = Players:FindFirstChild(name)
			if p and p.Character then
				table.insert(aus, p.Character)
			end
		end
		return aus
	end
	local function starteFilm(daten)
		malen.zu()
		if ende then
			ende()
		end
		filmAn = true
		sperre("Film", false)
		local alle = {}
		for _, p in Players:GetPlayers() do
			if p.Character then
				table.insert(alle, p.Character)
			end
		end
		local o = {
			roan = ReplicatedStorage:WaitForChild("RoanFilm"),
			spieler = daten.spieler or 1,
			sprache = Sprache.aktuell,
			start = daten.seit,
			fertig = filmFertig,
		}
		if not daten.nurIch then
			o.stimme = function()
				sende("Weiter")
			end
		end
		local ok, wert = pcall(function()
			if daten.name == "Ankunft" then
				o.klasse, o.wiederholung = map["Klassenzimmer 1a"], daten.kurz == true
				return Film.spiele(o)
			end
			o.film, o.karte, o.verstecken = daten.name, map, alle
			o.gaeste = leute(daten.leute)
			return Film.runde(o)
		end)
		if ok then
			ende = wert
		else
			-- Ohne Film geht es trotzdem weiter
			warn("Nachsitzen, Film:", wert)
			filmFertig()
		end
	end
	-- Ein Tipp in die Welt wirft den Schwamm dorthin, wohin der Finger zeigt
	local function wirf(x, y)
		if
			map:GetAttribute("Aufgabe") == "Augen"
			and not filmAn
			and not malen.offen()
			and me:GetAttribute("Rolle") ~= "Auge"
		then
			sende("Wurf", workspace.CurrentCamera:ScreenPointToRay(x, y).Direction)
		end
	end
	UserInputService.TouchTap:Connect(function(punkte, belegt)
		if not belegt and punkte[1] then
			wirf(punkte[1].X, punkte[1].Y)
		end
	end)
	UserInputService.InputBegan:Connect(function(eingabe, belegt)
		if not belegt and eingabe.UserInputType == Enum.UserInputType.MouseButton1 then
			wirf(eingabe.Position.X, eingabe.Position.Y)
		end
	end)
	local satz, satzBis = "", 0
	remote.OnClientEvent:Connect(function(name, daten)
		if name == "Ergebnis" then
			malen.ergebnis(daten)
			if daten.ok then
				ton("Echt")
			end
		elseif name == "Film" then
			starteFilm(daten)
		elseif name == "FilmEnde" then
			if ende then
				ende()
			end
		elseif name == "Wurf" then
			uebungen.wurf(daten)
		elseif name == "Satz" then
			satz, satzBis = daten.text, os.clock() + daten.dauer
		end
	end)

	------------------------------------------------------------------ Kreidewelt von der Seite, wie in der Kunststunde
	local altModus, warDrin
	local function kreideblick(drin, dt)
		if drin and not altModus then
			altModus = me.CameraMode
			me.CameraMode = Enum.CameraMode.Classic
			pcall(function()
				UserSettings():GetService("UserGameSettings").RotationType = Enum.RotationType.MovementRelative
			end)
		elseif not drin and altModus then
			me.CameraMode = altModus
			altModus = nil
			figuren(0)
			zurueck()
		end
		local w = me.Character and me.Character.PrimaryPart
		if not drin or not w or malen.offen() then
			return
		end
		local k, kamera = Kunst.Kreidewelt.Kamera, workspace.CurrentCamera
		local links, rechts = k.Links, k.Rechts
		if me:GetAttribute("Straft") or me:GetAttribute("Innen") then
			links, rechts = Zahlen.Strafe.Tafel, Zahlen.Strafe.Loch[2]
		end
		local x = math.clamp(w.Position.X + 3, links, rechts)
		if
			kamera.CameraType == Enum.CameraType.Scriptable
			and math.abs(kamera.CFrame.X - x) < 30
			and kamera.CFrame.Y < 0
		then
			x = kamera.CFrame.X + (x - kamera.CFrame.X) * (1 - math.exp(-5 * dt))
		end
		kamera.CameraType = Enum.CameraType.Scriptable
		kamera.CFrame = CFrame.new(x, Kunst.Kreidewelt.Y + k.Hoehe, k.Abstand)
		kamera.Focus = w.CFrame
		kamera.FieldOfView = k.Winkel
		figuren(0)
	end

	------------------------------------------------------------------ Die Lampen der anderen
	local function lampen()
		for _, p in Players:GetPlayers() do
			local w = p ~= me and p.Character and p.Character.PrimaryPart
			if w and not w:FindFirstChild("Lampenschein") then
				neu("SpotLight", "Lampenschein", w, {
					Face = Enum.NormalId.Front,
					Angle = 70,
					Range = 34,
					Brightness = 1.3,
					Color = Color3.fromRGB(255, 230, 194),
				})
			end
		end
	end

	------------------------------------------------------------------ Der eine Satz oben
	local function oben(drin)
		local z = aufgabe()
		z.Phase = phase
		z.Rest = Zahlen.Pause.Dauer - (jetzt() - (map:GetAttribute("PhaseSeit") or 0))
		z.Gong = map:GetAttribute("Gong")
		z.Gefangen = map:GetAttribute("Gefangen") or 0
		z.Verdorben = jetzt() < (map:GetAttribute("VerdorbenBis") or 0)
		local w = me.Character and me.Character.PrimaryPart
		local kopf, text, alarm
		if phase == "Stunde" then
			kopf, alarm = "KUNST", false
			text = Kunstablauf.satz(Kunstablauf.lies(map, jetzt()), {
				Kreide = drin,
				Griff = map:GetAttribute("GriffBei") == me.Name,
			}) or ""
		else
			kopf, text, alarm = Ablauf.satz(z, {
				Straft = me:GetAttribute("Straft"),
				Innen = me:GetAttribute("Innen"),
				Rolle = me:GetAttribute("Rolle"),
				Bruecke = map:GetAttribute("Strafbruecke"),
				Gejagt = map:GetAttribute("Gejagt") == me.Name,
				Fehler = jetzt() < (me:GetAttribute("FehlerBis") or 0),
				Oben = w ~= nil and w.Position.Y > Zahlen.Oben - 2,
			})
		end
		kopf = sag(kopf)
		if phase == "Mathe" and not alarm then
			kopf ..= ` {map:GetAttribute("Richtig") or 0}/{map:GetAttribute("Soll") or 0}`
		elseif phase == "Pause" then
			local rest = math.max(0, math.ceil(Zahlen.Pause.Dauer - (jetzt() - (map:GetAttribute("PhaseSeit") or 0))))
			kopf ..= string.format(" 0:%02d", rest)
		end
		local hinweis = os.clock() < satzBis and sag(satz) or ""
		schirm.Enabled = not filmAn and not malen.offen()
		anzeige.zeige({
			aufgabe = sag(text),
			kopf = kopf,
			alarm = alarm,
			ausblenden = text == "",
			solo = true,
			leben = 0,
			maxLeben = 0,
			team = "",
			kraft = 100,
			hinweis = hinweis,
			-- Rennen, Schleichen und Lampe gibt es in dieser Nacht nicht
			gefangen = true,
			versteckt = false,
		})
		nochmal.Visible = phase == "Ende" and jetzt() - (map:GetAttribute("PhaseSeit") or 0) > 4.5
	end

	-- Wer malt, sieht beim falschen Bild leere Tafeln, bis der andere auf eine zeigt. Und jeder Knopf sagt, was er tut
	local verdeckt = setmetatable({}, { __mode = "k" })
	local rahmen
	local function tafeln()
		local z = aufgabe()
		local blind = z.Aufgabe == "Bild" and me:GetAttribute("Rolle") == "Hand" and not map:GetAttribute("Gong")
		for _, m in map.Mathebilder:GetChildren() do
			local nr = tonumber(m.Name)
			if nr then
				local zu = blind and z.Markiert ~= nr
				if verdeckt[m] ~= zu then
					verdeckt[m] = zu
					for _, p in m:GetChildren() do
						if p.Name ~= "Kern" then
							p.Transparency = zu and 1 or 0
						end
					end
				end
			end
		end
		if rahmen and rahmen.nr ~= z.Markiert then
			rahmen.teil:Destroy()
			rahmen = nil
		end
		if z.Markiert and not rahmen then
			local t = neu("Model", "Zeigerahmen", workspace, {})
			local b, h = Zahlen.Tafel.Breite / 2 - 0.1, Zahlen.Tafel.Hoehe / 2 - 0.1
			Uebungen.linien(
				t,
				Weg.TAFELN[z.Markiert] * CFrame.new(0, 0, 0.16),
				{ { { -b, -h }, { -b, h }, { b, h }, { b, -h }, { -b, -h } } },
				0.12
			)
			rahmen = { nr = z.Markiert, teil = t }
		end
		for nr in Weg.TAFELN do
			local k = map.Rolltafeln[tostring(nr)].Platte:FindFirstChild("ProximityPrompt")
			if k then
				local tat = Ablauf.knopf(z, ichBin(nr))
				if (deutsch[k] and deutsch[k][2]) ~= tat then
					k.ActionText = tat
				end
			end
		end
		local kiste = map:FindFirstChild("Kiste")
		local k = kiste and kiste.PrimaryPart and kiste.PrimaryPart:FindFirstChild("ProximityPrompt")
		local leiter = map:GetAttribute("Leiter")
		local tat = leiter and leiter ~= me.Name and "Hochsteigen" or "Räuberleiter"
		if k and deutsch[k] and deutsch[k][2] ~= tat then
			k.ActionText = tat
		end
	end

	local filmGesehen = false
	local wischte, war = nil, { Kreide = 0 }
	local function toene()
		local wisch = map:GetAttribute("WischSeit")
		local stufe = wisch and math.floor((jetzt() - wisch) / 0.9) or nil
		if stufe and stufe ~= wischte and stufe <= 3 then
			ton("Wischen", stufe < 2 and 0.35 or 0.7)
		end
		wischte = stufe
		local kreide = me:GetAttribute("Kreide") or 0
		if kreide > war.Kreide then
			ton("Kreide")
		end
		war.Kreide = kreide
		local gong = map:GetAttribute("Gong")
		if gong and not war.Gong then
			ton("Echt", 0.5)
		end
		war.Gong = gong
	end

	RunService.RenderStepped:Connect(function(dt)
		phase = map:GetAttribute("Phase")
		local drin = me:GetAttribute("Welt") == "Kreide"
		if drin ~= warDrin then
			warDrin = drin
			malen.zu()
			-- Der erste Gang in die Tafel: sechs Sekunden Film, nur auf diesem Handy
			if drin and phase == "Stunde" and not filmGesehen then
				filmGesehen = true
				starteFilm({ name = "Kreidewelt", seit = jetzt(), spieler = 1, nurIch = true })
			end
		end
		if me:GetAttribute("Gegriffen") or phase ~= "Stunde" and phase ~= "Mathe" then
			malen.zu()
		end
		if filmAn then
			if phase == "Ankunft" then
				figuren(1)
			end
		else
			kreideblick(drin, dt)
			if malen.offen() then
				figuren(1)
				malen.schritt()
			end
		end
		bild.schritt(dt)
		gemaltes.schritt()
		tafeln()
		uebungen.schritt(dt, phase)
		schrecken.schritt(not filmAn and not malen.offen() and not drin and (phase == "Mathe" or phase == "Pause"))
		roan.schritt(dt, phase, filmAn)
		hand.schritt(dt, not filmAn and (not drin or malen.offen()), malen.offen())
		warnring.schritt(dt, workspace.CurrentCamera)
		lampen()
		oben(drin)
		toene()
	end)
	return { roan = roan }
end
return M
