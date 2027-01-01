-- Die Kunststunde: Spielregeln auf dem Server, allein und zu zweit.
-- Läuft nicht von selbst los: Erst start() beginnt etwas. Das fertige Spiel merkt von dieser Datei nichts.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Shared = ReplicatedStorage.Shared.Kunststunde
local Zahlen = require(Shared.Zahlen)
local Ablauf = require(Shared.Ablauf)
local Bewegung = require(Shared.Bewegung)
local Bau = require(script.Parent.Bau)
local Tafel = require(script.Parent.Tafel)
local M = {}
local K, D, R = Zahlen.Kreidewelt, Zahlen.Dauer, Zahlen.Roan

-- nacht: nur in Nacht 3. Dann führt sie Takt und Post selbst: nacht.remote, nacht.fertig(p) statt Film und Ende
function M.start(map, nacht)
	local api = {}
	local remote = nacht and nacht.remote
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = "Kunststunde"
		remote.Parent = ReplicatedStorage
	end
	local gemaltes, ausgang = map.Gemaltes, nil
	local tafelteil
	for _, o in map:GetDescendants() do
		if CollectionService:HasTag(o, "Tafel") then
			tafelteil = o
		elseif CollectionService:HasTag(o, "Ausgang") then
			ausgang = o
		end
	end
	local kanten, bahn = {}, map.Kreidewelt.Fahrbahn
	for _, o in map.Kreidewelt:GetChildren() do
		if o.Name == "Kante" then
			table.insert(kanten, o)
		end
	end
	local function jetzt()
		return workspace:GetServerTimeNow()
	end
	local runde, phase, phaseSeit = 0, "Stunde", 0
	local seit = {} -- Sonne, Tuer, Bruecke, Mann: Beginn oder nil
	local gewischt, film, getippt = false, nil, {}
	local roan = { von = "Sitz", nach = "Sitz", seit = 0 }
	local tafel

	local function wurzel(p)
		local c = p.Character
		return c and c.PrimaryPart
	end
	local function drin(p)
		return p:GetAttribute("Welt") == "Kreide"
	end
	local function versetze(p, ort, blick)
		if wurzel(p) then
			p.Character:PivotTo(CFrame.lookAt(ort, ort + blick))
		end
	end
	local function weg(name)
		for _, o in gemaltes:GetChildren() do
			if o.Name == name then
				o:Destroy()
			end
		end
	end
	local function setze(name, wert)
		map:SetAttribute(name, wert)
	end

	local function phaseAuf(neu)
		phase, phaseSeit = neu, jetzt()
		setze("Phase", neu)
	end

	------------------------------------------------------------------ Roan
	local function roanOrt()
		return Bewegung.roan(roan.von, roan.nach, jetzt() - roan.seit)
	end
	local function geh(nach)
		roan = { von = roan.nach, nach = nach, seit = jetzt() }
		setze("RoanVon", roan.von)
		setze("RoanNach", nach)
		setze("RoanSeit", roan.seit)
	end
	local function roanSchritt()
		local ort, _, _, da = roanOrt()
		-- Frei ist der Ausgang nur, wenn er dem Strichmännchen nachgeht. Vorbeirennen gilt nicht
		setze("RoanFrei", roan.nach == "Ecke" and (ort - ausgang.Position).Magnitude > Zahlen.Ausgang.RoanWeite)
		if not da then
			return
		end
		local stelle, draussen = roan.nach, map:GetAttribute("GriffOrt") == "Zimmer"
		local mann = seit.Mann and jetzt() - seit.Mann
		if stelle == "Sitz" and map:GetAttribute("Besucht") then
			geh("Tafel")
		elseif stelle == "Tafel" and draussen and not map:GetAttribute("WischSeit") then
			geh("Tuer")
		elseif stelle == "Tuer" and mann and mann > 1.5 and mann < D.Strichmann - 6 then
			geh("Ecke")
		elseif stelle == "Ecke" then
			if mann then
				roan.geschaut = jetzt()
			elseif jetzt() - (roan.geschaut or roan.seit) > R.Zurueck then
				geh("Tuer")
			end
		end
	end

	------------------------------------------------------------------ Was gemalt ist, wird echt
	local function brueckeAuf(an)
		bahn.CanCollide = an
		for _, k in kanten do
			k.CanCollide = not an
		end
	end
	local function ebene(platz)
		return CFrame.new(platz[1], platz[2], Zahlen.Tafel.Z + 0.12)
	end
	local ECHT = {}
	function ECHT.Sonne()
		local p = Zahlen.Platz.Sonne
		local m = Bau.form(gemaltes, "Sonne", "Sonne", ebene(p), p[3], nil, 0.13)
		local l = Instance.new("PointLight")
		l.Name = "Licht"
		l.Color = Color3.fromRGB(255, 214, 140)
		l.Range, l.Brightness, l.Shadows = 44, 0, true
		l.Parent = m.PrimaryPart
	end
	function ECHT.Tuer()
		local p, t = Zahlen.Platz.Tuer, Zahlen.Maltuer
		Bau.form(gemaltes, "TuerBild", "Tuer", ebene(p), p[3], nil, 0.13)
		-- Groß an der Wand, der Raum liegt westlich davon
		local wand = CFrame.new(t.X, t.Hoehe / 2 + 0.05, t.Z) * CFrame.Angles(0, -math.pi / 2, 0)
		local m = Bau.form(gemaltes, "Tuer", "Tuer", wand, t.Hoehe, nil, 0.2)
		m:SetAttribute("Seit", jetzt() + 0.5)
		-- Dahinter ist es schwarz wie in der Kreidewelt. So sieht man, dass sie offen ist
		local loch = Instance.new("Part")
		loch.Name = "Dunkel"
		loch.Size = Vector3.new(t.Breite - 0.5, t.Hoehe - 0.5, 0.04)
		loch.CFrame = wand * CFrame.new(0, 0, -0.12)
		loch.Color, loch.Material = Color3.new(), Enum.Material.Neon
		loch.Anchored, loch.CastShadow = true, false
		loch.CanCollide, loch.CanTouch, loch.CanQuery = false, false, false
		loch.Parent = m
	end
	function ECHT.Bruecke()
		local p = Zahlen.Platz.Bruecke
		Bau.form(gemaltes, "BrueckeBild", "Bruecke", ebene(p), nil, 2.2, 0.07)
		-- Oberkante der Fahrbahn genau auf Bodenhöhe
		Bau.form(gemaltes, "Bruecke", "Bruecke", CFrame.new((K.Loch[1] + K.Loch[2]) / 2, K.Y - 1.95, 2.3), nil, 11, 0.2)
		brueckeAuf(true)
	end
	function ECHT.Strichmann()
		-- Fünf Glieder und der Kopf, client/Bild.luau bewegt sie
		local linien = {}
		for _, s in Bewegung.glieder(0, 0, "Steht") do
			table.insert(linien, { { s[1], s[2] }, { s[3], s[4] } })
		end
		local p = Zahlen.Platz.Strichmann
		Bau.linien(gemaltes, "Strichmann", CFrame.new(p[1], p[2] - 1.3, Zahlen.Tafel.Z + 0.2), linien, 0.15)
	end
	local SCHLUESSEL = { Sonne = "Sonne", Tuer = "Tuer", Bruecke = "Bruecke", Strichmann = "Mann" }

	local function allein()
		return #Players:GetPlayers() <= 1
	end
	local function jemandDrin()
		for _, p in Players:GetPlayers() do
			if drin(p) then
				return true
			end
		end
		return false
	end

	local function stand()
		return Ablauf.lies(map, jetzt())
	end
	tafel = Tafel.neu({
		ort = tafelteil.Position,
		darf = function(p)
			return phase == "Stunde" and not drin(p)
		end,
		wunsch = function()
			return Ablauf.wunsch(stand())
		end,
		schon = function(art)
			return seit[SCHLUESSEL[art]] ~= nil
		end,
		gemalt = function(_, art)
			seit[SCHLUESSEL[art]] = jetzt()
			setze(SCHLUESSEL[art], true)
			ECHT[art]()
		end,
	})

	------------------------------------------------------------------ Hin und her zwischen den Welten
	local function nummer(p)
		return table.find(Players:GetPlayers(), p) or 1
	end
	local function hinein(p)
		p:SetAttribute("Welt", "Kreide")
		setze("Besucht", true)
		versetze(p, Vector3.new(K.Ankunft - nummer(p) * 1.5, K.Y + 3, 0), Vector3.xAxis)
	end
	local function hinaus(p)
		p:SetAttribute("Welt", "Schule")
		versetze(p, Vector3.new(Zahlen.Tafel.X - 1 + nummer(p) * 2.4, 3.2, Zahlen.Zurueck), Vector3.zAxis)
	end
	local function griffZurueck()
		setze("GriffBei", nil)
	end
	local function sanft(p)
		versetze(p, Vector3.new(K.Sanft - nummer(p) * 1.5, K.Y + 3, 0), Vector3.xAxis)
	end

	local function kreideSchritt(p, ort)
		local da = ort.X - K.Loch[1]
		if ort.Y < K.Y - 4 or (not seit.Bruecke and da > 0.5) then
			sanft(p) -- niemand stürzt, und drüben strandet niemand
		elseif ort.X < K.Fenster then
			if map:GetAttribute("GriffBei") == p.Name and map:GetAttribute("GriffOrt") == "Kreidewelt" then
				setze("GriffOrt", "Zimmer")
				griffZurueck()
			end
			hinaus(p)
		elseif
			map:GetAttribute("GriffOrt") == "Kreidewelt"
			and not map:GetAttribute("GriffBei")
			and math.abs(ort.X - K.Griff) < K.GriffWeite
		then
			setze("GriffBei", p.Name)
		end
		-- Roan wischt genau einmal, und erst, wenn er an der Tafel steht
		if not gewischt and seit.Bruecke and roan.nach == "Tafel" and da > 1 and da < 30 then
			local _, _, _, steht = roanOrt()
			if steht and jetzt() - seit.Bruecke > 0.8 then
				gewischt = true
				setze("WischSeit", jetzt())
			end
		end
	end
	local function zimmerSchritt(p, ort)
		local t = Zahlen.Maltuer
		if ort.Y < -10 then
			versetze(p, Vector3.new(Zahlen.Start[1][1], 3.2, Zahlen.Start[1][2]), -Vector3.zAxis)
		elseif
			seit.Tuer
			and jetzt() - seit.Tuer > D.TuerAuf
			and math.abs(ort.X - t.X) < 2.6
			and math.abs(ort.Z - t.Z) < t.Breite / 2
		then
			hinein(p)
		end
	end
	local function wischSchritt()
		local w = map:GetAttribute("WischSeit")
		if w and jetzt() - w > R.Warnung + R.Wischen then
			if seit.Bruecke then
				-- Erst landen alle sanft am Anfang, dann ist die Brücke weg
				for _, p in Players:GetPlayers() do
					if drin(p) and wurzel(p) and wurzel(p).Position.X > K.Loch[1] - 1 then
						sanft(p)
					end
				end
				seit.Bruecke = nil
				setze("Bruecke", nil)
				weg("Bruecke")
				weg("BrueckeBild")
				brueckeAuf(false)
			end
			if jetzt() - w > R.Warnung + R.Wischen + 0.7 then
				setze("WischSeit", nil)
			end
		end
	end
	local function vergehen()
		if seit.Sonne and jetzt() - seit.Sonne > D.Sonne then
			seit.Sonne = nil -- „Sonne“ an der Karte bleibt: Die erste ist geschafft
			weg("Sonne")
		end
		if seit.Mann and jetzt() - seit.Mann > D.Strichmann then
			seit.Mann = nil
			setze("Mann", nil)
			weg("Strichmann")
		end
		if seit.Tuer then
			if jetzt() - seit.Tuer > 2.5 then
				weg("TuerBild")
			end
			-- Allein bleibt sie offen, solange man sie noch braucht
			local bleibt = allein() and map:GetAttribute("GriffOrt") == "Kreidewelt"
			if jetzt() - seit.Tuer > D.Tuer and not bleibt then
				seit.Tuer = nil
				setze("Tuer", nil)
				weg("Tuer")
			end
		end
	end

	------------------------------------------------------------------ Türgriff und Ausgang
	local function knopf(teil, ding, tat, tue)
		local k = Instance.new("ProximityPrompt")
		k.ObjectText, k.ActionText = ding, tat
		k.MaxActivationDistance = 9
		k.RequiresLineOfSight = false
		k.HoldDuration = 0
		k.Parent = teil
		if tue then
			k.Triggered:Connect(tue)
		end
		return k
	end
	local griffplatz = Instance.new("Part")
	griffplatz.Name = "Griffplatz"
	griffplatz.Size, griffplatz.Transparency = Vector3.one, 1
	griffplatz.Anchored = true
	griffplatz.CanCollide, griffplatz.CanTouch, griffplatz.CanQuery = false, false, false
	griffplatz.CFrame = CFrame.new(Zahlen.Griffplatz[1], Zahlen.Griffplatz[2], Zahlen.Griffplatz[3])
	griffplatz.Parent = map
	local nimm = knopf(griffplatz, "Türgriff", "Nehmen", function(p)
		if
			phase == "Stunde"
			and map:GetAttribute("GriffOrt") == "Zimmer"
			and not map:GetAttribute("GriffBei")
			and not drin(p)
		then
			setze("GriffBei", p.Name)
		end
	end)
	knopf(tafelteil, "Tafel", "Malen").MaxActivationDistance = Zahlen.Malen.Abstand - 2
	local beginneFilm
	local raus = knopf(ausgang, "Ausgang", "Türgriff einstecken", function(p)
		if
			phase == "Stunde"
			and map:GetAttribute("GriffBei") == p.Name
			and map:GetAttribute("RoanFrei")
			and not drin(p)
		then
			beginneFilm(p)
		end
	end)

	------------------------------------------------------------------ Film und Ende
	local function halten(an)
		for _, p in Players:GetPlayers() do
			if wurzel(p) then
				wurzel(p).Anchored = an
			end
		end
	end
	function beginneFilm(wer)
		setze("GriffOrt", "Tuer")
		griffZurueck()
		for _, p in Players:GetPlayers() do
			if drin(p) then
				hinaus(p)
			end
		end
		if not nacht then
			halten(true)
		end
		for name in table.clone(seit) do
			seit[name] = nil
		end
		gemaltes:ClearAllChildren()
		brueckeAuf(false)
		if nacht then
			phaseAuf("Film")
			nimm.Enabled, raus.Enabled = false, false
			nacht.fertig(wer)
			return
		end
		-- Genau so, wie alle gerade stehen. Der am Ausgang steht vorn in der Liste
		local leute = {}
		for _, p in Players:GetPlayers() do
			local w = wurzel(p)
			if w then
				local blick = w.CFrame.LookVector
				table.insert(leute, p == wer and 1 or #leute + 1, { w.Position.X, w.Position.Z, blick.X, blick.Z })
			end
		end
		table.clear(getippt)
		film = { seit = jetzt() + 0.2, kurz = runde > 1, leute = leute }
		phaseAuf("Film")
		remote:FireAllClients("Film", film)
	end
	local function filmSchritt()
		local alle = #Players:GetPlayers() > 0
		for _, p in Players:GetPlayers() do
			alle = alle and getippt[p] == true
		end
		local dauer = film.kurz and Zahlen.Film.Kurz or Zahlen.Film.Lang
		if alle or jetzt() > film.seit + dauer then
			halten(false)
			phaseAuf("Ende")
		end
	end

	local function beginne()
		runde += 1
		for name in table.clone(seit) do
			seit[name] = nil
		end
		gemaltes:ClearAllChildren()
		brueckeAuf(false)
		gewischt, film = false, nil
		for _, name in { "Sonne", "Tuer", "Bruecke", "Mann", "Besucht", "GriffBei", "WischSeit" } do
			setze(name, nil)
		end
		setze("GriffOrt", "Kreidewelt")
		roan = { von = "Sitz", nach = "Sitz", seit = jetzt() }
		setze("RoanVon", "Sitz")
		setze("RoanNach", "Sitz")
		setze("RoanSeit", roan.seit)
		setze("RoanFrei", false)
		phaseAuf("Stunde")
		for _, p in Players:GetPlayers() do
			p:SetAttribute("Kreide", Zahlen.Kreide)
			tafel.weg(p)
			if runde > 1 then
				p:SetAttribute("Welt", "Schule")
				local s = Zahlen.Start[(nummer(p) - 1) % 4 + 1]
				versetze(p, Vector3.new(s[1], 3.2, s[2]), -Vector3.zAxis)
			end
		end
	end

	------------------------------------------------------------------ Takt
	local figur = {} -- Spieler -> Figur, um einen Neustart der Figur zu bemerken
	function api.schritt()
		for p in table.clone(figur) do
			if not p.Parent then
				figur[p], getippt[p] = nil, nil
				tafel.weg(p)
				if map:GetAttribute("GriffBei") == p.Name then
					griffZurueck()
				end
			end
		end
		for _, p in Players:GetPlayers() do
			if not p:GetAttribute("Kreide") then
				p:SetAttribute("Kreide", Zahlen.Kreide)
			end
			if wurzel(p) and figur[p] ~= p.Character then
				-- Neu da oder neu erschienen: immer im Zimmer
				if figur[p] and map:GetAttribute("GriffBei") == p.Name then
					griffZurueck()
				end
				figur[p] = p.Character
				p:SetAttribute("Welt", "Schule")
				local mensch = p.Character:FindFirstChildOfClass("Humanoid")
				if mensch then
					mensch.WalkSpeed = Zahlen.Schritt
				end
				if phase == "Film" then
					wurzel(p).Anchored = true
				end
			end
		end
		setze("Allein", allein())
		setze("Drin", jemandDrin())
		if phase == "Stunde" then
			for _, p in Players:GetPlayers() do
				local w = wurzel(p)
				if w and figur[p] then
					if drin(p) then
						kreideSchritt(p, w.Position)
					else
						zimmerSchritt(p, w.Position)
					end
				end
			end
			wischSchritt()
			vergehen()
			roanSchritt()
		elseif phase == "Film" then
			filmSchritt()
		elseif jetzt() - phaseSeit > Zahlen.Ende then
			beginne()
		end
		nimm.Enabled = phase == "Stunde"
			and map:GetAttribute("GriffOrt") == "Zimmer"
			and map:GetAttribute("GriffBei") == nil
		raus.Enabled = phase == "Stunde"
			and map:GetAttribute("GriffBei") ~= nil
			and map:GetAttribute("RoanFrei") == true
	end

	function api.nachricht(p, name, wert)
		if name == "Malen" then
			remote:FireClient(p, "Ergebnis", tafel.male(p, wert))
		elseif name == "Hilfe" then
			tafel.hilf(p, wert)
		elseif name == "Weiter" and phase == "Film" then
			getippt[p] = true
		elseif name == "Nochmal" and phase == "Ende" and jetzt() - phaseSeit > Zahlen.Film.Ruhe then
			beginne()
		end
	end
	api.beginne = beginne
	if nacht then
		return api
	end
	remote.OnServerEvent:Connect(api.nachricht)
	beginne()
	task.spawn(function()
		while map.Parent do
			api.schritt()
			task.wait(0.1)
		end
	end)
	return api
end

return M
