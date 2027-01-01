-- Das Handy in der Kunststunde: verbindet Malen, Bilder, Kreidewelt-Kamera, Hand, Film und den kurzen Satz oben.
-- Läuft nicht von selbst los: Erst start(map) beginnt etwas. Das fertige Spiel merkt von dieser Datei nichts.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Sprache = require(Shared.Sprache)
local Zahlen = require(Shared.Kunststunde.Zahlen)
local Ablauf = require(Shared.Kunststunde.Ablauf)
local Texte = require(Shared.Kunststunde.Texte)
local Linien = require(script.Parent.Linien)
local Malen = require(script.Parent.Malen)
local Bild = require(script.Parent.Bild)
local Hand = require(script.Parent.Hand)
local Film = require(script.Parent.Film)
local Ton = require(script.Parent.Ton)
local Sprachwahl = require(script.Parent.Parent.Sprachwahl)
local neu, sag = Linien.neu, Texte.sag
local K = Zahlen.Kreidewelt
local M = {}

function M.start(map)
	local me = Players.LocalPlayer
	local gui = me:WaitForChild("PlayerGui")
	local remote = ReplicatedStorage:WaitForChild("Kunststunde")
	local function sende(name, wert)
		remote:FireServer(name, wert)
	end

	------------------------------------------------------------------ Kamera und Steuerung
	local steuerung
	pcall(function()
		steuerung = (require(me.PlayerScripts:WaitForChild("PlayerModule", 10)) :: any):GetControls()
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
	-- Bei fester Kamera blendet Roblox die Figuren nicht selbst ein und aus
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

	local bild = Bild.neu(map)
	local hand = Hand.neu(bild.eigenes, me)
	local ton = Ton.neu()
	local function wunsch()
		return Ablauf.wunsch(Ablauf.lies(map, workspace:GetServerTimeNow()))
	end
	local malen = Malen.neu({
		gui = gui,
		sende = sende,
		wunsch = wunsch,
		steuerung = function(an)
			sperre("Malen", an)
		end,
		zurueck = function()
			figuren(0)
			zurueck()
		end,
	})
	local film = Film.neu({
		gui = gui,
		map = map,
		eltern = bild.eigenes,
		sende = sende,
		steuerung = function(an)
			sperre("Film", an)
		end,
		zurueck = zurueck,
	})

	------------------------------------------------------------------ Der kurze Satz oben und der Knopf am Ende
	local schirm = neu("ScreenGui", "Kunststunde", gui, {
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		DisplayOrder = 5,
	})
	local satz = neu("TextLabel", "Satz", schirm, {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 14),
		Size = UDim2.new(0.86, 0, 0, 26),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 19,
		TextColor3 = Linien.KREIDE,
		TextStrokeTransparency = 0.4,
		TextTransparency = 1,
		Text = "",
	})
	local nochmal = neu("TextButton", "Nochmal", schirm, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -26),
		Size = UDim2.fromOffset(230, 58),
		BackgroundColor3 = Linien.DUNKEL,
		BackgroundTransparency = 0.1,
		Font = Enum.Font.GothamBold,
		TextSize = 19,
		TextColor3 = Linien.KREIDE,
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

	local phase, phaseSeit = nil, 0
	local worte, worteSeit
	local function oben(jetzt, drin)
		local neuerSatz
		if phase == "Stunde" then
			neuerSatz = Ablauf.satz(Ablauf.lies(map, jetzt), {
				Kreide = drin,
				Griff = map:GetAttribute("GriffBei") == me.Name,
			})
		elseif phase == "Ende" then
			neuerSatz = "Die Kunststunde ist vorbei."
		end
		if neuerSatz ~= worte then
			worte, worteSeit = neuerSatz, os.clock()
		end
		satz.Text = worte and sag(worte) or ""
		-- Sechs Sekunden zeigen, dann ist der Bildschirm wieder frei. Nach 25 Sekunden ohne Fortschritt noch einmal
		local t = worteSeit and (os.clock() - worteSeit) % 25 or 0
		local sicht = worte and not malen.offen() and math.clamp(math.min(t * 3, (6 - t) * 2), 0, 1) or 0
		satz.TextTransparency = 1 - sicht
		satz.TextStrokeTransparency = 1 - 0.6 * sicht
		nochmal.Text = sag("Noch einmal")
		nochmal.Visible = phase == "Ende" and jetzt - phaseSeit > Zahlen.Film.Ruhe + 0.5
	end

	------------------------------------------------------------------ Sprache: Schilder und Knöpfe in der Karte
	local deutsch = setmetatable({}, { __mode = "k" })
	local function uebersetze(o)
		if o:IsA("TextLabel") then
			deutsch[o] = deutsch[o] or o.Text
			o.Text = Texte.schild(deutsch[o])
		elseif o:IsA("ProximityPrompt") then
			deutsch[o] = deutsch[o] or { o.ObjectText, o.ActionText }
			o.ObjectText, o.ActionText = sag(deutsch[o][1]), sag(deutsch[o][2])
		end
	end
	local function sprache(wahl)
		Sprache.aktuell = wahl
		for _, o in map:GetDescendants() do
			uebersetze(o)
		end
	end
	map.DescendantAdded:Connect(uebersetze)
	local schon = me:GetAttribute("Sprache")
	if schon == "de" or schon == "fr" then
		sprache(schon)
	else
		sprache(string.sub(me.LocaleId, 1, 2) == "fr" and "fr" or "de")
		sperre("Sprache", false)
		Sprachwahl.fenster(schirm, function(wahl)
			sprache(wahl)
			sperre("Sprache", true)
			worteSeit = os.clock()
		end)
	end

	------------------------------------------------------------------ Tafel antippen
	for _, o in map:GetDescendants() do
		if o:HasTag("Tafel") then
			task.spawn(function()
				local knopf = o:WaitForChild("ProximityPrompt")
				knopf.Triggered:Connect(function()
					if phase == "Stunde" and me:GetAttribute("Welt") ~= "Kreide" and not film.laeuft() then
						malen.auf()
					end
				end)
			end)
		end
	end
	remote.OnClientEvent:Connect(function(name, daten)
		if name == "Ergebnis" then
			malen.ergebnis(daten)
			if daten.ok then
				ton("Echt")
			end
		elseif name == "Film" then
			malen.zu()
			film.start(daten)
		end
	end)

	------------------------------------------------------------------ Kreidewelt: Blick von der Seite wie in einem Bilderbuch
	local altModus
	local function kreideblick(drin, dt)
		if drin and not altModus then
			altModus = me.CameraMode
			me.CameraMode = Enum.CameraMode.Classic
			malen.zu()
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
		if not drin or not w then
			return
		end
		local k, kamera = K.Kamera, workspace.CurrentCamera
		local x = math.clamp(w.Position.X + 3, k.Links, k.Rechts)
		if
			kamera.CameraType == Enum.CameraType.Scriptable
			and math.abs(kamera.CFrame.X - x) < 30
			and kamera.CFrame.Y < 0
		then
			x = kamera.CFrame.X + (x - kamera.CFrame.X) * (1 - math.exp(-5 * dt)) -- folgt weich
		end
		kamera.CameraType = Enum.CameraType.Scriptable
		kamera.CFrame = CFrame.new(x, K.Y + k.Hoehe, k.Abstand)
		kamera.Focus = w.CFrame
		kamera.FieldOfView = k.Winkel
		figuren(0)
	end

	local letzterSchritt, wischte, malte = 0, nil, 0
	local function toene(jetzt)
		local weg = bild.roanweg()
		local schritt = weg and math.floor(weg / 3.5) or 0
		if schritt > 0 and schritt ~= letzterSchritt and me:GetAttribute("Welt") ~= "Kreide" then
			ton("Schritt")
		end
		letzterSchritt = schritt
		-- Der Schwamm: zweimal Warnung, dann der Wisch. Das hört man in beiden Welten
		local w = map:GetAttribute("WischSeit")
		local stufe = w and math.floor((jetzt - w) / 0.9) or nil
		if stufe and stufe ~= wischte and stufe <= 3 then
			ton("Wischen", stufe < 2 and 0.35 or 0.7)
		end
		wischte = stufe
		if film.laeuft() and os.clock() - malte > 0.35 then
			malte = os.clock()
			ton("Kreide")
		end
	end

	RunService.RenderStepped:Connect(function(dt)
		local jetzt = workspace:GetServerTimeNow()
		local neuePhase = map:GetAttribute("Phase")
		if neuePhase ~= phase then
			if neuePhase == "Stunde" then
				film.putzen()
			end
			phase, phaseSeit = neuePhase, jetzt
		end
		local drin = me:GetAttribute("Welt") == "Kreide" and phase == "Stunde"
		-- Ein Fehler im Film darf nie das Handy blockieren
		local ok, roan = pcall(film.schritt)
		if not ok then
			warn("Kunststunde, Film:", roan)
			film.ende()
			roan = nil
		end
		kreideblick(drin, dt)
		if film.laeuft() then
			figuren(0)
		elseif malen.offen() then
			figuren(1)
			malen.schritt()
		end
		bild.schritt(dt, roan)
		hand.schritt(dt, not film.laeuft() and not drin, malen.offen())
		oben(jetzt, drin)
		toene(jetzt)
	end)
end

return M
