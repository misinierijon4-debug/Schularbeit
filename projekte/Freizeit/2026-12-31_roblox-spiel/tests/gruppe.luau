-- Mehr Spieler, mehr Aufgaben: ganze Runden mit dem echten Runde.luau für 1 bis 4 Spieler.
-- Dabei gehen Spieler mittendrin oder werden gefangen. Die Runde muss trotzdem immer zu gewinnen sein.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local Gruppe = require("../src/shared/Gruppe")
local V = r.Vector3.new

-- Die Zahlen
local G = cfg.Gruppe
local vorher
for n = 1, 4 do
	local w = Gruppe.fuer(cfg, n)
	for phase, v in w.Tempo do
		assert(v[1] < v[2] and v[2] < cfg.Rennen, `Bei {n} Spielern ist Alan in {phase} zu schnell`)
		assert(not vorher or v[2] >= vorher.Tempo[phase][2])
	end
	assert(not vorher or w.Ziel > vorher.Ziel and w.Gedaechtnis >= vorher.Gedaechtnis)
	assert(not vorher or w.Rohrpause <= vorher.Rohrpause and w.Spinde >= vorher.Spinde)
	vorher = w
end
assert(Gruppe.fuer(cfg, 1).Ziel == cfg.Ziel)
for n = 1, 2 do
	local w = Gruppe.fuer(cfg, n)
	assert(w.Gedaechtnis == cfg.Gedaechtnis and w.Rohrpause == cfg.Rohrpause)
	for phase, v in cfg.Tempo do
		assert(w.Tempo[phase][1] == v[1] and w.Tempo[phase][2] == v[2], "Bis zu zweit bleibt Alan, wie er ist")
	end
end
-- Wer etwas festhält und entdeckt wird, drückt nach einer halben Sekunde auf Rennen und entkommt,
-- auch wenn er vorher schon rennend an die Kette gelaufen ist. Alan ist echt, der Gang frei.
local function entkommt(n, abstand, phase)
	local welt = require("./attrappe").neu()
	welt.alanVorlage()
	local start = welt.neu("Part", { CFrame = r.CFrame.new(0, 3, 0) })
	local monster, halten = welt.lade("src/server/Monster"), welt.lade("src/server/Halten")
	monster.anpassen(n)
	local p = welt.spieler("A", 0, -abstand)
	local wurzel = p.Character.PrimaryPart
	p:SetAttribute("Tempo", "Rennen")
	halten.fasse(p, "Tor", start, r.CFrame.new(wurzel.Position, wurzel.Position - V(0, 0, 1)))
	local gefangen, gewarnt, rennt = false, nil, false
	monster.start(start, { start }, function()
		return not gefangen
	end, function()
		gefangen = true
	end, function() end, function()
		return phase
	end, V(500, 0, 0))
	local kraft = cfg.Ausdauer
	welt.laufe(12, function()
		gewarnt = gewarnt or p:GetAttribute("Entdeckt")
		if gewarnt and not rennt and welt.zeit > gewarnt + 0.5 then
			rennt = true
			-- wie der Knopf in init.client.luau
			local befehl = p:GetAttribute("Tempo") == "Rennen" and "Schritt" or "Rennen"
			halten.befehl(p, befehl)
			assert(
				befehl == "Rennen" and not p:GetAttribute("Haelt") and not wurzel.Anchored,
				"Hängt an der Kette fest"
			)
		end
		if rennt then
			local tempo = kraft > 0 and cfg.Rennen or cfg.Schritt
			kraft -= phase == "Flucht" and 0.015 or 0.03
			wurzel.CFrame += V(0, 0, -tempo * 0.03)
			wurzel.AssemblyLinearVelocity = V(0, 0, -tempo)
		end
		return gefangen
	end)
	return gewarnt and not gefangen
end
for n = 1, 4 do
	for _, phase in { "Strom", "Rezept", "Schluessel", "Flucht" } do
		for _, abstand in { 12, 25, 40 } do
			if phase ~= "Flucht" or abstand > 20 then
				for _ = 1, 5 do
					assert(
						entkommt(n, abstand, phase),
						`{n} Spieler, {phase}, {abstand} Studs: kein Entkommen vom Griff`
					)
				end
			end
		end
	end
end
assert(Gruppe.fuer(cfg, 9).Ziel == G.Sicherungen[4] and Gruppe.fuer(cfg, 0).Ziel == cfg.Ziel)
-- Weniger Spieler: immer erfüllbar, für jeden Stand
for alt = 1, 6 do
	for gefunden = 0, alt do
		for eingesetzt = 0, math.min(gefunden, alt - 1) do
			for n = 1, 4 do
				local neu = Gruppe.weniger(cfg, n, alt, gefunden, eingesetzt)
				assert(neu <= alt and neu >= gefunden and neu > eingesetzt)
			end
		end
	end
end
-- Die Karte hat genug Plätze
local map = r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik
local plaetze = 0
for _, p in map:GetDescendants() do
	plaetze += p:HasTag("SicherungPlatz") and 1 or 0
end
local kasten = map.Stromraum
for i = 1, G.Sicherungen[4] do
	assert(kasten:FindFirstChild("Sockel" .. i), "Am Kasten fehlt Platz " .. i)
end
assert(plaetze >= G.Sicherungen[4] * 2, "Zu wenige Verstecke, die Runden würden sich gleichen")

-- Auf der gebauten Karte genau ein Eingangsplatz, im nächsten Durchlauf der andere.
local fundorte = require("../src/server/Fundorte")
local marken, kammer = {}, nil
for _, p in map:GetDescendants() do
	if p:HasTag("SicherungPlatz") then
		table.insert(marken, p)
	elseif p:HasTag("Kammerplatz") then
		kammer = p
	end
end
assert(kammer)
for n = 1, 4 do
	local letzter
	for _ = 1, 30 do
		local liste, erster = fundorte.sicherungen(map, marken, kammer, G.Sicherungen[n], n == 1, letzter)
		assert(erster and erster ~= letzter and table.find(liste, kammer))
		assert(#liste == G.Sicherungen[n] + (n == 1 and 1 or 0))
		local gesehen, empfang = {}, 0
		for _, ort in liste do
			assert(not gesehen[ort])
			gesehen[ort] = true
			if fundorte.raum(map, ort) == "Eingang" then
				empfang += 1
			end
		end
		assert(empfang == 1)
		letzter = erster
	end
end
assert(#fundorte.sicherungen(map, { marken[1] }, nil, 4, false) == 1)

local function neuesSpiel(anzahl)
	local welt = require("./attrappe").neu()
	local neu = welt.neu
	local karte = neu("Model", { Name = "Fabrik" })
	karte.Parent = welt.workspace
	local function teil(tag, x, y, z)
		local p = neu("Part", { Name = tag, CFrame = r.CFrame.new(x, y, z), Size = r.Vector3.one }, { tag })
		p.Parent = karte
		return p
	end
	for i = 1, 4 do
		teil("SpielerStart", i * 5, 3, 20)
	end
	for i = 1, 8 do
		teil("SicherungPlatz", i * 12, 1, -30)
		teil("MonsterWeg", i * 12, 3, -60)
	end
	for i = 1, 6 do
		neu("Part", { Name = "Sockel" .. i }).Parent = karte
	end
	teil("Kammerplatz", -112, 1, -9)
	teil("Taschenlampe", 5, 4, 10)
	teil("Sicherungskasten", 92, 3, -2)
	for i, name in cfg.Zutaten do
		teil("ZutatPlatz", i * 40 + 12, 3, -80):SetAttribute("Zutat", name)
	end
	teil("Kessel", 0, 17, -100)
	teil("Schluessel", 200, 4, -45)
	teil("Ausgang", 0, 5, 30)
	teil("Kurbel", -8.85, 4, 28.5)
	teil("Kurbel", 8.85, 4, 28.5)
	teil("Flucht", 0, 3, 36)
	teil("MonsterStart", 100, 3, -80)
	welt.alanVorlage()
	local gegangen = {}
	welt.dienste.Players.PlayerAdded = { Connect = function() end }
	welt.dienste.Players.PlayerRemoving = {
		Connect = function(_, f)
			table.insert(gegangen, f)
		end,
	}
	welt.blockiert = function(von, weg)
		return von.Y < 12 and von.Y + weg.Y > 12 and { Position = V(von.X, 12, von.Z), Instance = karte } or nil
	end
	local s = { welt = welt, karte = karte, leute = {} }
	for i = 1, anzahl do
		local p = welt.spieler("S" .. i, i * 5, 20)
		p.CharacterAdded = { Connect = function() end }
		s.leute[i] = p
	end
	-- Ohne Welle und Geist, dafür kann der Test selbst jemanden fangen lassen
	welt.ersetze("src/server/Vorspann", { zeigen = function() end })
	welt.ersetze("src/server/Regie", {
		neu = function()
			local nichts = function() end
			return {
				begin = nichts,
				stop = nichts,
				flucht = nichts,
				ziel = nichts,
				tick = function(_, _, _, catch)
					s.fange = catch
				end,
			}
		end,
	})
	local alan = welt.lade("src/server/Monster")
	local start, laerm = alan.start, alan.laerm
	s.starts, s.krach = 0, 0
	alan.start = function(...)
		s.starts += 1
		return start(...)
	end
	alan.laerm = function(ort)
		s.krach += 1
		return laerm(ort)
	end
	local runde = welt.lade("src/server/Runde")
	welt.task.spawn(runde.start)
	function s.laufe(dauer)
		welt.laufe(dauer, function()
			for _, p in s.leute do
				p:SetAttribute("Schutz", 1e9) -- Alan sieht niemanden
			end
			return false
		end)
	end
	function s.phase()
		return karte:GetAttribute("Phase")
	end
	-- Der erste, der kann, geht hin und drückt den Knopf
	function s.benutze(ding, dx, dy, dz)
		for _, p in s.leute do
			if not p:GetAttribute("Statue") then
				local ort = ding.Position
				p.Character.PrimaryPart.CFrame = r.CFrame.new(ort.X + (dx or 0), dy or 3, ort.Z + (dz or 2))
				ding.ProximityPrompt.Triggered.feuere(p)
				return p
			end
		end
		error("Niemand kann mehr etwas tun")
	end
	function s.funde(name)
		local liste = {}
		for _, o in karte:GetChildren() do
			if o.tags.Fund and (not name or o.Name == name) then
				table.insert(liste, o)
			end
		end
		return liste
	end
	function s.sichtbar()
		local zahl = 0
		for i = 1, 6 do
			zahl += karte["Sockel" .. i].Transparency == 0 and 1 or 0
		end
		return zahl
	end
	function s.gehe(p)
		for _, f in gegangen do
			f(p)
		end
		table.remove(s.leute, table.find(s.leute, p))
		welt.geht(p)
		s.laufe(0.5)
	end
	s.laufe(1)
	return s
end
-- Weckgründe unabhängig von der Stromphase und vom Lampenbesitz.
for n = 1, 4 do
	local s = neuesSpiel(n)
	s.benutze(s.karte.Taschenlampe)
	s.laufe(8)
	assert(s.starts == 0 and s.phase() == "Ankommen")
	s.benutze(s.karte.Sicherungskasten)
	assert(s.starts == 0, "Leerer Kasten darf nicht wecken")
	local fund = s.funde("Sicherung")
	local knopf = fund[1].ProximityPrompt
	s.benutze(fund[1])
	knopf.Triggered.feuere(s.leute[n])
	assert(s.karte:GetAttribute("Gefunden") == 1 and s.phase() == "Strom")
	assert(s.starts == 0 and s.krach == 0 and s.karte:GetAttribute("ErsterFund"))
	s.benutze(fund[2])
	s.benutze(fund[3])
	assert(s.starts == 1 and s.krach == 2)
	s.laufe(46)
	assert(s.starts == 1, "Kein zweiter Alan nach Ablauf der Frist")
end
do
	local s = neuesSpiel(2)
	s.benutze(s.funde("Sicherung")[1])
	s.benutze(s.karte.Sicherungskasten)
	assert(s.starts == 1 and s.krach == 1 and s.karte:GetAttribute("Sicherungen") == 1)
end
for _, erster in { true, false } do
	local s = neuesSpiel(2)
	if erster then
		s.benutze(s.funde("Sicherung")[1])
	end
	s.laufe(43.5)
	assert(s.starts == 0)
	s.laufe(1.5)
	assert(s.starts == 1)
	s.benutze(s.funde("Sicherung")[1])
	assert(s.starts == 1 and s.krach == 1)
end
do
	local s = neuesSpiel(2)
	for _, p in s.leute do
		s.fange(p)
	end
	s.laufe(cfg.Pause + 2)
	assert(s.karte:GetAttribute("Runde") == 2)
	s.laufe(23)
	assert(s.starts == 0, "Ein alter Timer weckt die neue Runde")
end
-- Grenzfälle ohne Rundungsfehler des Simulators.
for _, zeit in { 2.9, 3.1 } do
	for _, klopfen in { true, false } do
		local w = require("./attrappe").neu()
		w.lade("src/server/Duo").start()
		local rettung = w.lade("src/server/Rettung")
		local p = w.spieler("A", 0, 0)
		w.spieler("B", 10, 0)
		p:SetAttribute("Statue", true)
		rettung.neu(p)
		assert(not rettung.schritt(p, zeit, true))
		if klopfen then
			rettung.klopfen(p, p:GetAttribute("FangId"))
			assert(p:GetAttribute("Rettung") == zeit, "Der Bonus darf sich nicht addieren")
		end
		rettung.schritt(p, 0.1, false)
		assert(p:GetAttribute("Rettung") == (zeit > 3 and 3 or klopfen and 2 or 0))
	end
end
do
	local s = neuesSpiel(3)
	local a, b, c = table.unpack(s.leute)
	local sende = s.welt.shared.Steuerung.OnServerEvent.feuere
	local nah, fern = r.CFrame.new(5, 3, 20), r.CFrame.new(50, 3, 20)
	a.Character.PrimaryPart.CFrame = r.CFrame.new(2, 3, 20)
	c.Character.PrimaryPart.CFrame = fern
	b.Character.PrimaryPart.CFrame = fern
	s.fange(a)
	local id = a:GetAttribute("FangId")
	sende(a, "Klopfen", id + 1)
	sende(b, "Klopfen", id)
	assert(a:GetAttribute("Rettung") == 0)
	local vorherRufe = #s.welt.gesendet
	sende(a, "Klopfen", id)
	sende(a, "Klopfen", id)
	assert(#s.welt.gesendet == vorherRufe + 2 and s.krach == 0)
	assert(s.welt.gesendet[vorherRufe + 1].daten.nr == 3)
	s.laufe(1)
	assert(a:GetAttribute("Rettung") == 2)
	b.Character.PrimaryPart.CFrame = nah
	local alt = s.welt.blockiert
	s.welt.blockiert = function(von, weg)
		if weg.Magnitude < 6 then
			return { Instance = s.karte }
		end
		return alt(von, weg)
	end
	s.laufe(1)
	assert(a:GetAttribute("Rettung") == 2, "Rettung durch Wand")
	s.welt.blockiert = alt
	s.laufe(0.6)
	b.Character.PrimaryPart.CFrame, c.Character.PrimaryPart.CFrame = fern, nah
	s.laufe(0.7)
	assert(a:GetAttribute("Rettung") >= 3, "Helferwechsel hat Fortschritt gelöscht")
	c.Character.PrimaryPart.CFrame = fern
	s.laufe(0.4)
	assert(a:GetAttribute("Rettung") == 3)
	b.Character.PrimaryPart.CFrame, c.Character.PrimaryPart.CFrame = nah, nah
	s.laufe(2)
	assert(a:GetAttribute("Statue"), "Zwei Helfer zählen doppelt")
	s.laufe(1.5)
	assert(not a:GetAttribute("Statue") and not a:GetAttribute("FangId"))
	s.fange(a)
	sende(a, "Klopfen", id)
	assert(a:GetAttribute("Rettung") == 0 and not a:GetAttribute("Geklopft"))
	s.gehe(c)
	s.gehe(b)
	s.laufe(4)
	assert(not a:GetAttribute("Statue") and not a:GetAttribute("FangId"))
end
print("Fundorte, Aufwachen, Stillstand, Klopfen und Rettungswechsel geprüft.")
-- Spielt von jedem Stand aus bis zum Sieg
local function gewinne(s, wo)
	local schritte = 0
	while s.phase() == "Ankommen" or s.phase() == "Strom" do
		schritte += 1
		assert(schritte < 20, wo .. ": Der Strom geht nicht an, " .. s.karte:GetAttribute("Aufgabe"))
		local fund = s.funde("Sicherung")[1]
		if fund then
			s.benutze(fund)
		end
		s.benutze(s.karte.Sicherungskasten, -3)
		s.laufe(0.2)
	end
	assert(s.phase() == "Rezept", wo)
	for _, name in cfg.Zutaten do
		local zutat = s.funde(name)[1]
		assert(zutat, name .. " fehlt")
		s.benutze(zutat)
	end
	s.benutze(s.karte.Kessel, 0, 17)
	s.laufe(cfg.Kuehlzeit + 1)
	assert(s.phase() == "Schluessel", wo .. ": " .. s.phase())
	s.benutze(s.karte.Schluessel)
	assert(s.phase() == "Flucht")
	s.benutze(s.karte.Ausgang, 0, 3, -3)
	assert(s.karte:GetAttribute("TorStand") == 0 and s.phase() == "Flucht")
	assert(s.karte:GetAttribute("Aufgabe") == cfg.Kurbeltext)
	local p = s.benutze(s.karte.Kurbel, 0, 3, -2.4)
	s.laufe(1)
	local hoch = s.karte.Ausgang.Position.Y
	assert(hoch > 5 and hoch < 5 + cfg.Duo.Kurbel.Hub, "Das Tor hebt sich beim Kurbeln")
	s.laufe(cfg.Duo.Kurbel.Zeit[4])
	assert(s.phase() == "Tor" and not p:GetAttribute("Haelt"), wo)
	p.Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, 34)
	s.laufe(0.5)
	assert(s.phase() == "Sieg", wo)
end
local runden = 0
for n = 1, 4 do
	local s = neuesSpiel(n)
	assert(#s.funde("Sicherung") == (n == 1 and G.Sicherungen[1] + 1 or G.Sicherungen[n]))
	assert(s.sichtbar() == G.Sicherungen[n])
	gewinne(s, n .. " Spieler")
	runden += 1
	-- Die nächste Runde fängt sauber von vorn an, auch wenn inzwischen jemand fehlt
	if n > 1 then
		s.gehe(s.leute[n])
	end
	s.laufe(cfg.Pause + 1)
	assert(s.karte:GetAttribute("Runde") == 2 and s.karte:GetAttribute("TorStand") == nil)
	assert(s.sichtbar() == G.Sicherungen[math.max(1, n - 1)] and s.karte.Ausgang.Position.Y == 5)
	gewinne(s, n .. " Spieler, zweite Runde")
	runden += 1
end
-- Zu jedem Zeitpunkt gehen alle bis auf einen, der gerade frei oder eine Statue ist
for n = 2, 4 do
	for gefunden = 0, G.Sicherungen[n] do
		for eingesetzt = 0, math.min(gefunden, G.Sicherungen[n] - 1) do
			for _, statue in { false, true } do
				local s = neuesSpiel(n)
				for _ = 1, gefunden do
					s.benutze(s.funde("Sicherung")[1])
				end
				for _ = 1, eingesetzt do
					s.benutze(s.karte.Sicherungskasten, -3)
				end
				s.laufe(0.3)
				local rest = s.leute[1]
				if statue then
					for _, p in s.leute do
						p.Character.PrimaryPart.CFrame = r.CFrame.new(60 * table.find(s.leute, p), 3, -120)
					end
					s.fange(rest)
					assert(rest:GetAttribute("Statue"))
				end
				while #s.leute > 1 do
					s.gehe(s.leute[#s.leute])
				end
				local wo = `{n} Spieler, {gefunden} gefunden, {eingesetzt} eingesetzt, Statue {statue}`
				assert(s.karte:GetAttribute("Solo") and s.phase() ~= "Verloren", wo)
				if statue then
					s.laufe(4)
					assert(not rest:GetAttribute("Statue") and rest:GetAttribute("Leben") == cfg.Leben - 1, wo)
				end
				gewinne(s, wo)
				runden += 1
			end
		end
	end
end
-- Einer geht, zwei bleiben: Es bleibt ein Spiel zu zweit, und zwei Statuen verlieren weiterhin
local s = neuesSpiel(3)
s.gehe(s.leute[3])
assert(not s.karte:GetAttribute("Solo") and s.sichtbar() == G.Sicherungen[2])
for i, p in s.leute do
	p.Character.PrimaryPart.CFrame = r.CFrame.new(60 * i, 3, -120)
	s.fange(p)
end
assert(s.phase() == "Verloren")
print(`1 bis 4 Spieler: {runden} ganze Runden gewonnen, egal wer wann geht.`)
