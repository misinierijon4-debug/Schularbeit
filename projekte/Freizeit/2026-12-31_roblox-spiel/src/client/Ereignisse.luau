-- Bilder und Töne zu den Ereignissen des Regisseurs. Wann etwas kommt, bestimmt der Server.
local tags = game:GetService("CollectionService")
local service = game:GetService("SoundService")
local debris = game:GetService("Debris")
local Grusel = require(script.Parent:WaitForChild("Grusel"))
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))
local M = {}
local FLACH = Vector3.new(1, 0, 1)
local RAUCH = "rbxasset://textures/particles/explosion01_smoke_main.dds"

local function deckeUeber(ort, map)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { map }
	params.RespectCanCollide = true
	local treffer = workspace:Raycast(ort, Vector3.new(0, 20, 0), params)
	return Vector3.new(ort.X, treffer and treffer.Position.Y - 0.4 or 11, ort.Z)
end
local function staub(ort, menge, farbe, tempo, groesse)
	local punkt = Instance.new("Attachment")
	punkt.Parent = workspace.Terrain
	punkt.WorldPosition = ort
	local e = Instance.new("ParticleEmitter")
	e.Texture = RAUCH
	e.Color = ColorSequence.new(farbe)
	e.LightInfluence = 1
	e.Size = NumberSequence.new(groesse * 0.4, groesse)
	e.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	e.Lifetime = NumberRange.new(0.8, 1.6)
	e.Speed = NumberRange.new(tempo * 0.5, tempo)
	e.SpreadAngle = Vector2.new(35, 35)
	e.EmissionDirection = Enum.NormalId.Bottom
	e.Acceleration = Vector3.new(0, -6, 0)
	e.Rate = 0
	e.Parent = punkt
	e:Emit(menge)
	debris:AddItem(punkt, 8)
	return e
end

-- k: map, me, t, remote, anzeige, cfg
function M.neu(k)
	local api = {}
	local map, me, anzeige, t = k.map, k.me, k.anzeige, k.t
	local status = Grusel.lokal(k.cfg.Stimmung.Abstand)
	local bekannt = status.fruehestens
	local lauf = 0 -- zählt hoch, damit alte Abläufe aufhören
	local aufraeumen = {}
	local bebenBis, bebenStaerke = 0, 0

	local function ich()
		local c = me.Character
		return c and c.PrimaryPart and c.PrimaryPart.Position
	end
	-- Beben, das mit der Entfernung schwächer wird
	local function erschuettere(ort, staerke, dauer)
		local hier = ich()
		if hier then
			bebenStaerke = staerke * math.clamp(1 - (ort - hier).Magnitude / 60, 0, 1)
			bebenBis = os.clock() + dauer
		end
	end
	local function warne(worte, dauer, gefahr)
		if not me:GetAttribute("Statue") then
			anzeige.warne(t(worte), dauer, gefahr)
		end
	end
	local function ende()
		lauf += 1
		local alt = aufraeumen
		aufraeumen = {}
		for _, f in alt do
			f()
		end
	end

	local ABLAUF = {}
	-- Schläge wandern durch die Rohre bis genau über euch. Dann ist es still.
	function ABLAUF.Klopfen(d, aktuell)
		for i = 1, 6 do
			local ort = deckeUeber(d.von:Lerp(d.ort, i / 6), map)
			if Geraeusch.hat("Rohrschlag") then
				Geraeusch.spiele("Rohrschlag", ort, 0.6 + 0.1 * i, 0.9 + 0.05 * (i % 3), 110)
			else
				Geraeusch.spiele("Aufprall", ort, 0.5 + 0.09 * i, 0.42 + 0.02 * (i % 3), 110)
			end
			erschuettere(ort, 0.05 + 0.02 * i, 0.25)
			if i > 3 then
				staub(ort, 5, Color3.fromRGB(110, 98, 84), 4, 1.6)
			end
			task.wait(0.8 - 0.07 * i)
			if not aktuell() then
				return
			end
		end
	end
	-- Das Bild dazu macht client/Rohrruf.luau. Hier steht es nur, damit die kleinen Schreckmomente so lange warten
	function ABLAUF.Rohrruf() end
	-- Schwere Schritte rennen hinter euch vorbei, aber da ist niemand
	function ABLAUF.Schritte(d, aktuell)
		local quer = Vector3.new(d.ort.Z - d.von.Z, 0, d.von.X - d.ort.X).Unit
		local vorbei = d.ort + (d.von - d.ort).Unit * 16
		for i = 0, 9 do
			local ort = vorbei + quer * (i * 9 - 40)
			Geraeusch.spiele("Schritt" .. i % 4 + 1, ort, 1, 0.8, 85)
			erschuettere(ort, 0.12, 0.2)
			task.wait(0.3)
			if not aktuell() then
				return
			end
		end
	end
	-- Alle freien Spinde in der Nähe rütteln, dann schlägt einer auf
	function ABLAUF.Spinde(d, aktuell)
		local tueren = {}
		for _, tuer in tags:GetTagged("Spindtuer") do
			local spind = tuer.Parent
			if spind and not spind:GetAttribute("Besetzt") and ((spind.Position - d.ort) * FLACH).Magnitude < 34 then
				table.insert(tueren, { tuer = tuer, lage = tuer:GetPivot(), ort = spind.Position })
			end
		end
		table.sort(tueren, function(a, b)
			return (a.ort - d.ort).Magnitude < (b.ort - d.ort).Magnitude
		end)
		if #tueren == 0 then
			return
		end
		local angel = CFrame.new(-1.84, 0, 0)
		local function drehe(e, winkel)
			if e.tuer.Parent then
				e.tuer:PivotTo(e.lage * angel * CFrame.Angles(0, -winkel, 0) * angel:Inverse())
			end
		end
		table.insert(aufraeumen, function()
			for _, e in tueren do
				drehe(e, 0)
			end
		end)
		local start, naechster = os.clock(), 0
		while os.clock() - start < 1.9 do
			local zeit = os.clock() - start
			for i, e in tueren do
				drehe(e, 0.07 * math.abs(math.sin(zeit * 23 + i * 2)) * math.min(1, zeit))
			end
			if zeit > naechster then
				naechster = zeit + 0.17
				local e = tueren[math.random(#tueren)]
				Geraeusch.spiele("Aufprall", e.ort, 0.35, 1 + 0.5 * math.random(), 70, 2)
			end
			task.wait()
			if not aktuell() then
				return
			end
		end
		for _, e in tueren do
			drehe(e, 0)
		end
		task.wait(0.7)
		if not aktuell() then
			return
		end
		local eine = tueren[1]
		Geraeusch.spiele("Aufprall", eine.ort, 1.2, 0.55, 90)
		erschuettere(eine.ort, 0.2, 0.3)
		for i = 1, 6 do
			drehe(eine, 1.5 * i / 6)
			task.wait()
		end
		task.wait(1.2)
		if aktuell() then
			Geraeusch.spiele("Aufprall", eine.ort, 0.8, 0.8, 90)
			drehe(eine, 0)
		end
	end
	-- Eine Lampe nach der anderen stirbt, immer näher bei euch
	function ABLAUF.Lampen(d, aktuell)
		local liste = {}
		for _, l in tags:GetTagged("Lampe") do
			if l.Enabled and ((l.Parent.Position - d.ort) * FLACH).Magnitude < 75 then
				table.insert(liste, l)
			end
		end
		table.sort(liste, function(a, b)
			return (a.Parent.Position - d.ort).Magnitude > (b.Parent.Position - d.ort).Magnitude
		end)
		local runde, aus = map:GetAttribute("Runde"), {}
		table.insert(aufraeumen, function()
			if map:GetAttribute("Runde") ~= runde or not map:GetAttribute("Strom") then
				return
			end
			for _, l in aus do
				l.Enabled = true
				l.Parent.Material = Enum.Material.Neon
			end
		end)
		for i, l in liste do
			l.Enabled = false
			l.Parent.Material = Enum.Material.Metal
			table.insert(aus, l)
			Geraeusch.spiele("Schalter", l.Parent.Position, 0.9, 0.55, 110, 3)
			task.wait(math.clamp(3.6 / #liste, 0.15, 0.5))
			if not aktuell() then
				return
			end
			if i == #liste then
				Geraeusch.spiele("Atem", nil, 0.5, 0.7, nil, 3.2)
			end
		end
	end
	-- Plötzlich ist alles still. Er lauscht. Wer jetzt läuft, wird gehört.
	function ABLAUF.Stille(d, aktuell)
		warne("Er lauscht. Beweg dich nicht!", d.gesamt, true)
		anzeige.rand("Stille", 0.75)
		local laut = {}
		for _, name in { "Nachtschicht", "ChocoAlan", "Musik" } do
			local gruppe = service:FindFirstChild(name)
			if gruppe then
				laut[gruppe] = gruppe.Volume
			end
		end
		table.insert(aufraeumen, function()
			anzeige.rand("Stille", 0)
			anzeige.still()
			for gruppe, wert in laut do
				gruppe.Volume = wert
			end
		end)
		for i = 9, 0, -1 do
			for gruppe, wert in laut do
				gruppe.Volume = wert * i / 10
			end
			task.wait(0.06)
			if not aktuell() then
				return
			end
		end
		task.wait(math.max(0, d.vorlauf - 0.6))
		if aktuell() then
			Geraeusch.spiele("Atem", nil, 0.45, 0.62, nil, d.dauer)
		end
	end
	-- Drei schwere Schläge, dann kommt er nachsehen
	function ABLAUF.Kontrolle(d, aktuell)
		warne("Er kommt. Versteck dich!", d.vorlauf + 1, true)
		for i = 1, 3 do
			Geraeusch.spiele("Hall", nil, 0.16 + 0.05 * i, 0.5, nil, 5)
			erschuettere(d.ort, 0.13 + 0.04 * i, 0.4)
			task.wait(d.vorlauf / 4)
			if not aktuell() then
				return
			end
		end
		Geraeusch.spiele("Kichern" .. math.random(3), nil, 0.5, 0.75)
	end
	-- Ein Rohr zischt immer lauter und platzt. Der Knall lockt ihn an.
	function ABLAUF.Rohrbruch(d, aktuell)
		warne("Das Rohr platzt gleich. Weg hier!", d.vorlauf, true)
		local zischen =
			Geraeusch.spiele(Geraeusch.hat("Dampf") and "Dampf" or "Luft", d.ort, 0.3, 1.6, 90, d.vorlauf + 1)
		zischen.Looped = true
		local dampf = Color3.fromRGB(190, 180, 170)
		table.insert(aufraeumen, function()
			zischen:Stop()
		end)
		for i = 1, 10 do
			zischen.Volume = 0.3 + 0.14 * i
			zischen.PlaybackSpeed = 1.6 + 0.08 * i
			staub(d.ort, 1 + math.floor(i / 2), dampf, 6 + i, 1.5 + 0.2 * i)
			task.wait(d.vorlauf / 10)
			if not aktuell() then
				return
			end
		end
		zischen:Stop()
		if Geraeusch.hat("Rohrbruch") then
			Geraeusch.spiele("Rohrbruch", d.ort, 1.2, 1, 140)
		else
			Geraeusch.spiele("Hall", d.ort, 0.9, 0.8, 140)
		end
		Geraeusch.spiele("Wasser", d.ort, 0.9, 0.6, 100)
		erschuettere(d.ort, 0.5, 0.7)
		staub(d.ort, 40, dampf, 22, 6)
		for _ = 1, 8 do
			staub(d.ort, 10, Color3.fromRGB(74, 38, 20), 16, 2.2) -- heiße Schokolade
			task.wait(0.25)
			if not aktuell() then
				return
			end
		end
	end

	-- Alan hat dich entdeckt: sofort warnen, solange er noch steht
	local entdecktBis = 0
	local function entdeckt()
		warne("Alan hat dich gesehen! Lauf!", math.max(0.5, entdecktBis - os.clock()), true)
	end
	me:GetAttributeChangedSignal("Entdeckt"):Connect(function()
		entdecktBis = os.clock() + 3
		entdeckt()
		Geraeusch.spiele(Geraeusch.hat("Entdeckt") and "Entdeckt" or "Schreck", nil, 0.6)
	end)

	k.ereignis.OnClientEvent:Connect(function(name, d)
		if name == "Ende" then
			ende()
			if os.clock() < entdecktBis then
				entdeckt() -- das abgebrochene Ereignis darf die Warnung nicht löschen
			end
		elseif name == "Gehoert" then
			ende()
			warne("Er hat dich gehört!", 2.5, true)
			Geraeusch.spiele("Schreck", nil, 0.7)
		elseif ABLAUF[name] then
			ende()
			local nummer = lauf
			-- Kleine Schreckmomente machen so lange Pause
			Grusel.sperren(status, os.clock() + d.gesamt + 8)
			bekannt = status.fruehestens
			task.spawn(ABLAUF[name], d, function()
				return nummer == lauf
			end)
		end
	end)

	function api.schritt()
		if status.fruehestens ~= bekannt then
			bekannt = status.fruehestens
			k.remote:FireServer("Schreck")
		end
	end
	function api.beben()
		return os.clock() < bebenBis and bebenStaerke or 0
	end
	return api
end
return M
