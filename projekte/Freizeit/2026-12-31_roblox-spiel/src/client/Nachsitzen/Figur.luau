-- Roan beim Spieler: Jedes Handy rechnet aus der Serverzeit aus, wo er ist, und bewegt ihn mit client/Monster/Roan.luau.
-- Der Server schickt nur „von, nach, seit, Tempo, Zustand“ als Attribute an der Karte.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Ersatz = require(Shared.Nachsitzen.Ersatz)
local Weg = require(Shared.Nachsitzen.Weg)
local Kunst = require(Shared.Kunststunde.Bewegung)
local Posen = require(Shared.RoanPosen)
local Dauer = require(Shared.Level.RoanBewegung).Dauer
local Roan = require(script.Parent.Parent.Monster.Roan)
local M = {}

function M.neu(map)
	local api = {}
	local modell = ReplicatedStorage:WaitForChild("RoanVorlage"):Clone()
	modell.Name = "Roan"
	modell.Parent = workspace
	local figur = Roan.neu(modell)
	local wurzel = modell:WaitForChild("HumanoidRootPart")
	local hoehe = modell:GetAttribute("Bodenabstand") or 3
	-- PLATZHALTER: Schritte aus den Geräuschen, die Roblox mitbringt. Man hört, aus welcher Richtung er kommt
	local tritt = Instance.new("Sound")
	tritt.Name = "Schritt"
	tritt.SoundId = "rbxasset://sounds/action_footsteps_plastic.mp3"
	tritt.Volume, tritt.PlaybackSpeed = 0.9, 0.45
	tritt.RollOffMode = Enum.RollOffMode.Linear
	tritt.RollOffMinDistance, tritt.RollOffMaxDistance = 8, 62
	tritt.Parent = wurzel

	local richtung = Vector3.zAxis
	local zustand, zustandSeit = nil, 0
	local sichtbar = true
	local gang, schritte = 0, 0

	-- In der Kunststunde schaut er nur zu. Die Haltung ergibt sich aus dem, was der Server dort meldet
	local function kunst(jetzt)
		local nach = map:GetAttribute("RoanNach") or "Sitz"
		local ort, blick, _, da =
			Kunst.roan(map:GetAttribute("RoanVon") or "Sitz", nach, jetzt - (map:GetAttribute("RoanSeit") or jetzt))
		local art, seit = "Ruhe", nil
		local wisch = map:GetAttribute("WischSeit")
		if not da then
			art = "Streife"
		elseif wisch and nach == "Tafel" then
			art, seit, blick = "Wegwischen", wisch + 0.8, Vector3.new(-0.35, 0, -1).Unit
		elseif nach == "Ecke" then
			art = "Suche"
		end
		return ort, blick, art, seit, not da and 6 or 0
	end
	local function mathe(jetzt)
		local von, nach = map:GetAttribute("RVon"), map:GetAttribute("RNach")
		if not von or not nach then
			return nil
		end
		local tempo = map:GetAttribute("RTempo") or 1
		local ort, blick, da = Weg.ort(von, nach, tempo, jetzt - (map:GetAttribute("RSeit") or jetzt))
		local art = map:GetAttribute("RZustand") or "Ruhe"
		if da and art == "Streife" then
			art = "Ruhe"
		end
		if da and not blick then
			blick = map:GetAttribute("RBlick")
		end
		-- Beim Zeigen und Greifen dreht er sich zu dem, den er meint
		if art == "Fang" or art == "Jagd" and da then
			local p = game:GetService("Players"):FindFirstChild(map:GetAttribute("Schuldiger") or "")
			local w = p and p.Character and p.Character.PrimaryPart
			local d = w and (w.Position - ort) * Vector3.new(1, 0, 1)
			if d and d.Magnitude > 0.3 and d.Magnitude < 12 then
				blick = d.Unit
			end
		end
		return ort, blick, art, map:GetAttribute("RZustandSeit"), da and 0 or tempo
	end

	local function zeige(an)
		if an ~= sichtbar then
			sichtbar = an
			modell.Parent = an and workspace or nil
		end
	end

	function api.schritt(dt, phase, film)
		local jetzt = workspace:GetServerTimeNow()
		local ort, blick, art, seit, tempo
		if film then
			ort = nil
		elseif phase == "Stunde" then
			ort, blick, art, seit, tempo = kunst(jetzt)
		elseif phase == "Mathe" or phase == "Ende" then
			ort, blick, art, seit, tempo = mathe(jetzt)
			if phase == "Ende" and seit and jetzt - seit > Dauer.Feierabend then
				ort = nil
			end
		end
		zeige(ort ~= nil)
		if ort then
			if blick and blick.Magnitude > 0.1 then
				-- Jagd dreht schnell, sonst wendet er ruhig
				local u = 1 - math.exp(-(art == "Jagd" and 14 or 7) * dt)
				local neu = richtung:Lerp(blick, u)
				richtung = neu.Magnitude > 0.05 and neu.Unit or blick
			end
			if art ~= zustand or seit and seit ~= zustandSeit then
				zustand, zustandSeit = art, seit or jetzt
				modell:SetAttribute("Zustand", art)
				modell:SetAttribute("ZustandSeit", zustandSeit)
				modell:SetAttribute("Schuldiger", map:GetAttribute("Schuldiger"))
			end
			wurzel.CFrame = CFrame.lookAt(ort + Vector3.new(0, hoehe, 0), ort + Vector3.new(0, hoehe, 0) + richtung)
			wurzel.AssemblyLinearVelocity = richtung * tempo
			figur:schritt(dt)
			gang += tempo * dt
			local n = math.floor(gang / (art == "Jagd" and 4.6 or 3.4))
			if n ~= schritte then
				schritte = n
				tritt.PlaybackSpeed = art == "Jagd" and 0.6 or 0.45
				tritt.TimePosition = 0
				tritt:Play()
			end
		end
		-- Die Haut der Ersatzfigur folgt den Gelenken, auch bei der Kopie im Film
		for _, m in CollectionService:GetTagged(Ersatz.TAG) do
			if m:IsDescendantOf(workspace) then
				Ersatz.folge(m)
			end
		end
	end
	function api.zustand()
		return zustand
	end
	api.modell = modell
	assert(Posen.ZUSTAENDE, "RoanPosen fehlt")
	return api
end
return M
