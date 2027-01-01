-- Nacht 3 als Prototyp: Ankunftsfilm, Kunst, Pause, Mathe, Glocke. Musik, Sport und das gemalte Gesicht kommen später.
-- Hier steht nur der Ablauf. Kunst: Kunststunde/Stunde.luau, Mathe: Mathe.luau, Roan: Roan.luau.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local Zahlen = require(Shared.Nachsitzen.Zahlen)
local Zimmer = require(Shared.Nachsitzen.Zimmer)
local Kunst = require(Shared.Kunststunde.Zahlen)
local Griffweite = require(Shared.Schule.Regeln).Zahlen.Griff
local Requisiten = require(script.Parent.Requisiten)
local Vorlage = require(script.Parent.Vorlage)
local Mathe = require(script.Parent.Mathe)
local Pause = require(script.Parent.Pause)
local Schrecken = require(script.Parent.Schrecken)
local Stunde = require(script.Parent.Parent.Kunststunde.Stunde)
local Schule = require(script.Parent.Parent.Schule.Start)
local M = {}

-- zufall(n): nur für den Test austauschbar
function M.start(map, zufall)
	local api = {}
	local wuerfel = not zufall and Random.new()
	zufall = zufall or function(n)
		return wuerfel:NextInteger(1, n)
	end
	Zimmer.richte()
	Requisiten.baue(map)
	Vorlage.lege()
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Nachsitzen"
	remote.Parent = ReplicatedStorage

	local phase, phaseSeit, runde = "", 0, 0
	local film, gestimmt, bereit = nil, {}, {}
	local figur = {} -- Spieler -> Figur, um eine neue Figur zu bemerken

	local function jetzt()
		return workspace:GetServerTimeNow()
	end
	local function wurzel(p)
		return p.Character and p.Character.PrimaryPart
	end
	local function setze(name, wert)
		map:SetAttribute(name, wert)
	end
	local function phaseAuf(neu)
		phase, phaseSeit = neu, jetzt()
		setze("Phase", neu)
		setze("PhaseSeit", phaseSeit)
	end
	local function versetze(p, ort, blick)
		local w = wurzel(p)
		if w then
			w.AssemblyLinearVelocity = Vector3.zero
			p.Character:PivotTo(CFrame.lookAt(ort, ort + blick))
		end
	end
	local function nummer(p)
		return table.find(Players:GetPlayers(), p) or 1
	end
	local function inKlasse(p)
		local s = Kunst.Start[(nummer(p) - 1) % 4 + 1]
		versetze(p, Vector3.new(s[1], 3.2, s[2]), -Vector3.zAxis)
	end
	local function handelt(p)
		return wurzel(p) ~= nil and p:GetAttribute("Welt") ~= "Kreide" and not p:GetAttribute("Gegriffen") and not film
	end

	------------------------------------------------------------------ Knöpfe. Das Aussehen kommt aus client/Anzeige.luau
	local zuletzt = {}
	local function prompt(teil, ding, tat, tue)
		local k = Instance.new("ProximityPrompt")
		k.ObjectText, k.ActionText = ding, tat
		k.Style = Enum.ProximityPromptStyle.Custom
		k.MaxActivationDistance = 8
		k.HoldDuration = 0
		k.RequiresLineOfSight = false
		k.Parent = teil
		k.Triggered:Connect(function(p)
			local w = wurzel(p)
			-- Das Handy kann alles behaupten. Ort und Tempo prüft der Server
			if k.Enabled and w and jetzt() - (zuletzt[p] or 0) >= 0.2 then
				if (w.Position - teil.Position).Magnitude <= k.MaxActivationDistance + 1 then
					zuletzt[p] = jetzt()
					tue(p)
				end
			end
		end)
		return k
	end

	------------------------------------------------------------------ Türen, Spinde, Licht, Lärm der Schule
	local zimmertueren = {}
	local mathe
	Schule.laerm.hoere(function(ort, staerke)
		if phase == "Mathe" and ort.Y > Zahlen.Oben - 2 then
			mathe.roan.laerm(ort, staerke)
		end
	end)
	Schule.start({
		map = map,
		bereit = handelt,
		spieler = function()
			return Players:GetPlayers()
		end,
		zufall = zufall,
		sage = function(p, text, dauer)
			remote:FireClient(p, "Satz", { text = text, dauer = dauer or 3 })
		end,
		prompt = function(teil, ding, tat, fn)
			local k = prompt(teil, ding, tat, function(p)
				if handelt(p) then
					fn(p)
				end
			end)
			k.MaxActivationDistance = Griffweite - 1
			if teil:GetAttribute("Art") == "Tuer" and teil:GetAttribute("Raum") == "Klassenzimmer 1a" then
				table.insert(zimmertueren, { teil, k })
			end
			return k
		end,
	})
	local function zimmer(zu)
		for _, t in zimmertueren do
			t[1]:SetAttribute("Offen", not zu)
			t[1]:SetAttribute("Knall", false)
			t[1]:SetAttribute("Seit", jetzt())
			t[2].ActionText = zu and "Öffnen" or "Schließen"
			t[2].Enabled = not zu
		end
		Requisiten.sperre(map, "Zimmer", zu)
	end

	------------------------------------------------------------------ Filme: alle sehen dasselbe, alle stehen still
	local function halten(an)
		for _, p in Players:GetPlayers() do
			if wurzel(p) then
				wurzel(p).Anchored = an
			end
		end
	end
	local function spiele(daten, danach)
		table.clear(gestimmt)
		daten.seit = jetzt() + 0.5
		daten.spieler = math.clamp(#Players:GetPlayers(), 1, 4)
		film = { bis = daten.seit + daten.dauer + 0.2, danach = danach }
		halten(true)
		remote:FireAllClients("Film", daten)
	end
	local function filmSchritt()
		local alle = #Players:GetPlayers() > 0
		for _, p in Players:GetPlayers() do
			alle = alle and gestimmt[p] == true
		end
		if alle or jetzt() > film.bis then
			local danach = film.danach
			film = nil
			halten(false)
			remote:FireAllClients("FilmEnde")
			danach()
		end
	end

	------------------------------------------------------------------ Die Stunden
	local stunde, malknopf, pausenspiel, schrecken
	local function pause()
		zimmer(false)
		Requisiten.sperre(map, "Oben", false)
		pausenspiel.start()
		schrecken.runde()
		for _, p in Players:GetPlayers() do
			p:SetAttribute("Welt", "Schule")
		end
		phaseAuf("Pause")
	end
	stunde = Stunde.start(map, {
		remote = remote,
		fertig = function(p)
			local leute = Players:GetPlayers()
			table.sort(leute, function(a, b)
				return a == p and b ~= p
			end)
			local namen = {}
			for i, q in leute do
				namen[i] = q.Name
			end
			spiele({ name = "Kunst", dauer = Zahlen.Film.Kunst, leute = namen }, pause)
		end,
	})
	for _, o in map:GetDescendants() do
		if o:IsA("ProximityPrompt") then
			o.Style = Enum.ProximityPromptStyle.Custom
			if o.Parent == map["Klassenzimmer 1a"].Tafel then
				malknopf = o
			end
		end
	end

	local function kunst()
		phaseAuf("Stunde")
		stunde.beginne()
	end
	local function imFlur(p)
		local w = wurzel(p)
		if not w or w.Position.Y < Zahlen.Oben then
			return false
		end
		local x, z = math.abs(w.Position.X), math.abs(w.Position.Z)
		return math.max(x, z) < Zahlen.Flur.Aussen and math.max(x, z) > Zahlen.Flur.Innen
	end
	local obenSeit
	local function matheAuf()
		pausenspiel.ende()
		Requisiten.sperre(map, "Oben", true)
		for _, p in Players:GetPlayers() do
			if not imFlur(p) then
				-- Nachzügler stehen oben an der Treppe
				versetze(p, Vector3.new(-29 + nummer(p) * 1.8, Zahlen.Oben + 3.2, 26), Vector3.new(0.3, 0, -1).Unit)
			end
		end
		phaseAuf("Mathe")
		mathe.start()
	end
	local function pausenSchritt()
		local alle = #Players:GetPlayers() > 0
		for _, p in Players:GetPlayers() do
			local w = wurzel(p)
			if w then
				alle = alle and imFlur(p)
			end
		end
		pausenspiel.schritt()
		obenSeit = alle and (obenSeit or jetzt()) or nil
		if jetzt() - phaseSeit > Zahlen.Pause.Dauer or obenSeit and jetzt() - obenSeit > 4 then
			obenSeit = nil
			matheAuf()
		end
	end
	local function sage(p, text)
		remote:FireClient(p, "Satz", { text = text, dauer = 3 })
	end
	pausenspiel = Pause.neu({
		map = map,
		zufall = zufall,
		spieler = function()
			return Players:GetPlayers()
		end,
		wurzel = wurzel,
		prompt = prompt,
		sage = sage,
	})
	schrecken = Schrecken.neu({
		map = map,
		zufall = zufall,
		spieler = function()
			return phase == "Mathe" and mathe.frei() or Players:GetPlayers()
		end,
		ruhig = function()
			return phase == "Pause"
				or not map:GetAttribute("Gejagt")
					and (map:GetAttribute("Gefangen") or 0) == 0
					and map:GetAttribute("RZustand") ~= "Fang"
		end,
	})
	mathe = Mathe.neu({
		sage = sage,
		alle = function(name, daten)
			remote:FireAllClients(name, daten)
		end,
		map = map,
		zufall = zufall,
		spieler = function()
			return Players:GetPlayers()
		end,
		wurzel = wurzel,
		versetze = versetze,
		prompt = prompt,
		geschafft = function()
			phaseAuf("Ende")
		end,
	})
	api.mathe = mathe

	local function beginne()
		runde += 1
		mathe.ende("Ruhe")
		mathe.raeume()
		pausenspiel.ende()
		map:SetAttribute("SchreckArt", nil)
		Schule.runde()
		zimmer(true)
		Requisiten.sperre(map, "Oben", true)
		for _, p in Players:GetPlayers() do
			p:SetAttribute("Welt", "Schule")
			p:SetAttribute("Schwamm", nil)
			inKlasse(p)
		end
		phaseAuf("Ankunft")
		spiele({
			name = "Ankunft",
			kurz = runde > 1,
			dauer = runde > 1 and Zahlen.Film.Kurz or Zahlen.Film.Lang,
		}, kunst)
	end

	------------------------------------------------------------------ Takt
	local function neueFigur(p)
		local alt = figur[p]
		figur[p] = p.Character
		local mensch = p.Character:FindFirstChildOfClass("Humanoid")
		if mensch then
			mensch.WalkSpeed = Kunst.Schritt
		end
		if film then
			wurzel(p).Anchored = true
		end
		if phase == "Mathe" then
			if alt then
				mathe.weg(p)
			end
			p:SetAttribute("Welt", "Schule")
			mathe.stelleOben(p)
		end
	end
	function api.schritt()
		for p in table.clone(figur) do
			if not p.Parent then
				figur[p], gestimmt[p], bereit[p], zuletzt[p] = nil, nil, nil, nil
				mathe.weg(p)
				Schule.weg(p)
			end
		end
		for _, p in Players:GetPlayers() do
			if not p:GetAttribute("Kreide") then
				p:SetAttribute("Kreide", Kunst.Kreide)
			end
			if wurzel(p) then
				if figur[p] ~= p.Character then
					neueFigur(p)
				end
				-- Niemand fällt aus der Welt
				if wurzel(p).Position.Y < -10 and p:GetAttribute("Welt") ~= "Kreide" and not film then
					if phase == "Mathe" then
						mathe.stelleOben(p)
					else
						inKlasse(p)
					end
				end
			end
		end
		malknopf.Enabled = phase == "Stunde" and not film
		if film then
			filmSchritt()
		elseif phase == "Stunde" then
			stunde.schritt()
			-- Die Kunststunde meldet ihr Ende über fertig(). Ihre eigene Phase „Film“ gilt auch hier
		elseif phase == "Pause" then
			pausenSchritt()
			schrecken.schritt()
		elseif phase == "Mathe" then
			mathe.schritt()
			schrecken.schritt()
		end
	end

	remote.OnServerEvent:Connect(function(p, name, wert)
		if name == "Da" then
			bereit[p] = true
		elseif name == "Weiter" and film then
			gestimmt[p] = true
		elseif name == "Malen" or name == "Hilfe" then
			if film then
				return
			elseif phase == "Stunde" then
				stunde.nachricht(p, name, wert)
			elseif phase == "Mathe" and name == "Malen" then
				remote:FireClient(p, "Ergebnis", mathe.male(p, wert))
			elseif phase == "Mathe" then
				mathe.hilf(p, wert)
			end
		elseif name == "Wurf" and phase == "Mathe" and not film then
			mathe.wirf(p, wert)
		elseif name == "Nochmal" and phase == "Ende" and jetzt() - phaseSeit > 4 then
			beginne()
		end
	end)

	task.spawn(function()
		-- Der Film beginnt, wenn alle Handys so weit sind. Ein kaputtes Handy hält niemanden auf
		setze("Phase", "Ankunft")
		local von = jetzt()
		while jetzt() - von < Zahlen.Warten do
			local alle = #Players:GetPlayers() > 0
			for _, p in Players:GetPlayers() do
				alle = alle and bereit[p] == true
			end
			if alle then
				break
			end
			task.wait(0.1)
		end
		beginne()
		while map.Parent do
			api.schritt()
			task.wait(0.1)
		end
	end)
	return api
end
return M
