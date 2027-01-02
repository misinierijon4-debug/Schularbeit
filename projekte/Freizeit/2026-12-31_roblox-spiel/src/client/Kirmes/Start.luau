-- Hasans Kirmes auf dem Handy: verbindet Film, Welt und Oberfläche mit dem, was der Server meldet.
-- Läuft nicht von selbst los: Erst start(karte) beginnt etwas. Entscheidet nichts, jede Post an den Server ist nur ein Wunsch.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Sprache = require(Shared:WaitForChild("Sprache"))
local KirmesFilm = require(Shared:WaitForChild("Level"):WaitForChild("KirmesFilm"))
local Filmtexte = require(Shared:WaitForChild("Level"):WaitForChild("KirmesFilmTexte"))
local Client = script.Parent.Parent
local Film = require(Client:WaitForChild("FilmKirmes"))
local Sprachwahl = require(Client:WaitForChild("Sprachwahl"))
local Sicht = require(script.Parent:WaitForChild("Lichter"))
local Knopf = require(script.Parent:WaitForChild("Knopf"))
local Hasan = require(Client:WaitForChild("Monster"):WaitForChild("Hasan"))
local Musik = require(script.Parent:WaitForChild("Musik"))
local M = {}
function M.start(karte)
	local me = Players.LocalPlayer
	local gui = me:WaitForChild("PlayerGui")
	local remote = ReplicatedStorage:WaitForChild("Kirmes")
	local figur = workspace:WaitForChild("Hasan")
	local root = figur:WaitForChild("HumanoidRootPart")
	local spiel = Sicht.neu(karte, figur)
	local schirm = Knopf.neu(gui, me, remote)
	local musik = Musik.neu()
	local gang = Hasan.neu(figur)
	local film, stopp
	me.CameraMode = Enum.CameraMode.LockFirstPerson
	------------------------------------------------------------------ Sprache: Schilder gibt es doppelt, gezeigt wird eins
	local function sprache(wahl)
		Sprache.aktuell = wahl
		for _, o in karte:GetDescendants() do
			local nur = o:GetAttribute("Sprache")
			if nur and o:IsA("SurfaceGui") then
				o.Enabled = nur == wahl
			end
		end
	end
	local schon = me:GetAttribute("Sprache")
	if schon == "de" or schon == "fr" then
		sprache(schon)
	else
		sprache(string.sub(me.LocaleId, 1, 2) == "fr" and "fr" or "de")
		Sprachwahl.fenster(schirm.vorn, sprache)
	end
	karte.DescendantAdded:Connect(function(o)
		local nur = o:IsA("SurfaceGui") and o:GetAttribute("Sprache")
		if nur then
			o.Enabled = nur == Sprache.aktuell
		end
	end)

	------------------------------------------------------------------ Filme
	local function maske()
		for _, o in karte:GetDescendants() do
			if o:GetAttribute("Bauteil") == "MaskeLacht" then
				local beste
				for _, t in o:IsA("BasePart") and { o } or o:GetDescendants() do
					if
						t:IsA("BasePart")
						and t.Transparency < 1
						and (not beste or t.Size.Magnitude > beste.Size.Magnitude)
					then
						beste = t
					end
				end
				if beste then
					return beste
				end
			end
		end
		return nil
	end
	me:GetAttributeChangedSignal("Sprache"):Connect(function()
		local wahl = me:GetAttribute("Sprache")
		if wahl == "de" or wahl == "fr" then
			sprache(wahl)
		end
	end)
	local function filmAn(d)
		if stopp then
			stopp()
		end
		local gaeste = {}
		for i, id in d.gaeste do
			local p = Players:FindFirstChild(string.sub(id, 3))
			gaeste[i] = (p and p.Character) or me.Character
		end
		film = d
		stopp = Film.start({
			film = KirmesFilm,
			texte = Filmtexte,
			fr = Sprache.aktuell == "fr",
			start = d.start,
			los = d.los,
			kurz = d.kurz,
			gui = gui,
			gaeste = gaeste,
			karussell = karte:WaitForChild("Karussell"),
			kartenNull = CFrame.new(),
			hasan = figur,
			maske = maske(),
			ueberspringen = function()
				remote:FireServer("Weiter")
			end,
			fertig = function()
				if film == d then
					film, stopp = nil, nil
				end
			end,
		})
	end
	remote.OnClientEvent:Connect(function(name, d)
		if name == "Film" then
			filmAn(d)
		elseif name == "FilmAus" and stopp then
			stopp()
		elseif name == "Ton" then
			spiel.klang(d)
		end
	end)
	local schritt
	RunService.PreSimulation:Connect(function()
		local zeit = figur:GetAttribute("Schrittzeit")
		if not zeit or film or zeit == schritt then
			return
		end
		local delta = math.clamp(zeit - (schritt or 0), 0.001, 0.25)
		schritt = zeit
		gang:schritt(delta, zeit, figur:GetAttribute("Gang") or Vector3.zero, 0)
	end)
	local naechster, vorher = 0, nil
	RunService.RenderStepped:Connect(function(dt)
		local phase = karte:GetAttribute("Phase")
		if not phase then
			return
		end
		local jetzt = workspace:GetServerTimeNow()
		local t = jetzt - (karte:GetAttribute("Beginn") or jetzt)
		local ende = jetzt - (karte:GetAttribute("Schluss") or jetzt)
		local dunkel = karte:GetAttribute("Dunkel") == true
		local kamera = workspace.CurrentCamera
		local fahrt = phase == "Fahrt" and not film and karte:GetAttribute("Beginn") ~= nil
		if fahrt then
			if vorher ~= karte:GetAttribute("Beginn") then
				vorher = karte:GetAttribute("Beginn")
				if t < 3 and root.Position.Y > 0 then
					kamera.CFrame = CFrame.lookAt(kamera.CFrame.Position, root.Position + Vector3.new(0, 2, 0))
				end
			end
			if jetzt >= naechster then
				remote:FireServer("Blick", kamera.CFrame.LookVector)
				naechster = jetzt + 0.065
			end
			local holz = me.Character and me.Character:FindFirstChild("Holzmaske")
			if holz then
				for _, o in holz:GetChildren() do
					o.LocalTransparencyModifier = 1
				end
			end
		end
		local weit = fahrt and (root.Position - kamera.CFrame.Position).Magnitude or nil
		musik.schritt(
			dt,
			film and 0 or nil,
			phase,
			weit and weit < 25 and weit or nil,
			dunkel or (fahrt and (t < 5 or karte:GetAttribute("Pause")))
		)
		schirm.bild(karte, phase, t, ende, dunkel)
		spiel.bild(dt, phase, t, dunkel)
	end)
	remote:FireServer("Bereit")
end
return M
