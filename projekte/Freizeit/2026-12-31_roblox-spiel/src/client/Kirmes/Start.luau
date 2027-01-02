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
local J = require(Shared:WaitForChild("Kirmes"):WaitForChild("Jagd"))
local Nachtschirm = require(script.Parent:WaitForChild("Nachtschirm"))
local Nachtlicht = require(script.Parent:WaitForChild("Nachtlicht"))
local Nachtklang = require(script.Parent:WaitForChild("Nachtklang"))
local Wurfbude = require(script.Parent:WaitForChild("Wurfbude"))
local Musik = require(script.Parent:WaitForChild("Musik"))
local Laufgefuehl = require(Client:WaitForChild("Laufgefuehl"))
local Sichtfeld = require(Client:WaitForChild("Sichtfeld"))
local Fabrik = require(Shared:WaitForChild("Level"):WaitForChild("Fabrik"))
local Blick = require(script.Parent:WaitForChild("Blick"))
local Hasan = require(Client:WaitForChild("Monster"):WaitForChild("Hasan"))
local M = {}
function M.start(karte)
	local me = Players.LocalPlayer
	local gui = me:WaitForChild("PlayerGui")
	local remote = ReplicatedStorage:WaitForChild("Kirmes")
	local figur = workspace:WaitForChild("Hasan")
	local root = figur:WaitForChild("HumanoidRootPart")
	local k = { karte = karte, figur = figur, me = me, gui = gui, remote = remote }
	local blick = Blick.neu(k)
	local schirm = Nachtschirm.neu(k)
	-- Der Blick zuerst: Die anderen richten sich nach der Kamera
	local bude = Wurfbude.neu(k)
	k.wurf = bude.wurf
	local teile = { blick, schirm, Nachtlicht.neu(k), Nachtklang.neu(k), bude }
	-- Rennen fühlt sich an wie in der Fabrik: Wippen, Atem, eigene Schritte
	local sicht = Sichtfeld.neu()
	local lauf = Laufgefuehl.neu({
		me = me,
		sicht = sicht,
		cfg = { Wippen = Fabrik.Wippen, Rennen = J.RENNEN, Schritt = J.SCHRITT, Ausdauer = J.AUSDAUER },
	})
	local musik = Musik.neu() -- nur für den Film, in der Nacht spielt Nachtklang
	local gang = Hasan.neu(figur)
	local puppen = {}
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
		elseif name ~= "FilmAus" then
			for _, teil in teile do
				teil.post(name, d)
			end
		end
	end)

	------------------------------------------------------------------ Hasan: Der Server sagt, wo er ist, hier geht er weich dorthin
	local ort, tempo = nil :: CFrame?, Vector3.zero
	local function hasan(dt)
		local lage = figur:GetAttribute("Lage")
		if not lage then
			return
		end
		if not ort or (ort.Position - lage.Position).Magnitude > 10 then
			ort, tempo = lage, Vector3.zero
		else
			local neu = ort:Lerp(lage, 1 - math.exp(-13 * dt))
			tempo = tempo:Lerp((neu.Position - ort.Position) / math.max(dt, 0.001), 1 - math.exp(-9 * dt))
			ort = neu
		end
		root.CFrame = ort
	end
	RunService.PreSimulation:Connect(function(dt)
		if film or not ort or figur:GetAttribute("Da") ~= true then
			return
		end
		local weit = (workspace.CurrentCamera.CFrame.Position - root.Position).Magnitude
		gang:schritt(dt, workspace:GetServerTimeNow(), tempo, weit)
		-- Seine Doppelgänger nehmen einmal dieselbe Haltung an und erstarren. Nur der echte atmet
		local ordner = workspace:FindFirstChild("KirmesSpiel")
		for _, m in ordner and ordner:GetChildren() or {} do
			if m.Name == "Hasanpuppe" and m:GetAttribute("Da") and not puppen[m] then
				puppen[m] = true
				local starr = Hasan.neu(m)
				for _ = 1, 20 do
					starr:schritt(0.05, m:GetAttribute("ZustandSeit") or 0, Vector3.zero, 0)
				end
			end
		end
	end)

	------------------------------------------------------------------ Das Haupttor schwingt nach außen auf
	local fluegel = {}
	for name, seite in { TorfluegelLinks = 1, TorfluegelRechts = -1 } do
		local m = karte:FindFirstChild(name, true)
		if m then
			table.insert(fluegel, { modell = m, zu = m:GetPivot(), seite = seite })
		end
	end
	local offen = 0
	local function tor(jetzt)
		local seit = karte:GetAttribute("TorSeit")
		local a = seit and math.clamp((jetzt - seit) / J.FLUCHT.oeffnen, 0, 1) or 0
		if a ~= offen then
			offen = a
			for _, f in fluegel do
				f.modell:PivotTo(f.zu * CFrame.Angles(0, f.seite * math.rad(100) * a, 0))
			end
		end
	end

	RunService.RenderStepped:Connect(function(dt)
		local phase = karte:GetAttribute("Phase")
		if not phase then
			return
		end
		local jetzt = workspace:GetServerTimeNow()
		if not film then
			hasan(dt)
		end
		tor(jetzt)
		musik.schritt(dt, film and 0 or nil, phase, nil, not film)
		local t = jetzt - (karte:GetAttribute("Beginn") or jetzt)
		for _, teil in teile do
			teil.bild(dt, phase, t)
		end
		if not film then
			local kamera = workspace.CurrentCamera
			lauf.schritt(dt, kamera)
			sicht.schritt(dt, kamera)
			local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				local x, y = lauf.versatz()
				hum.CameraOffset = Vector3.new(x, y, 0)
			end
		end
	end)
	remote:FireServer("Bereit")
end
return M
