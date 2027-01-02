-- Alan entkommen: Fallgitter, Dampf, Dosentreffer und Losreißen.
-- Zuerst die echte Karte, dann die Regeln mit dem echten Server-Code.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local g = require("./gelaende")
local alles = require("../src/shared/Level/Fabrik")
local Sprache = require("../src/shared/Sprache")
local cfg = alles.Flucht
local V, C = r.Vector3.new, r.CFrame
local map = r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik
local fehler = {}
local function pruefe(ok, text)
	if not ok then
		table.insert(fehler, text)
	end
end

------------------------------------------------------------------ Die Karte
local gitter, ventile, start, ziele, raeume = {}, {}, nil, {}, {}
for _, p in map:GetDescendants() do
	if p:HasTag("Fallgitter") then
		table.insert(gitter, p)
	elseif p:HasTag("Dampfventil") then
		table.insert(ventile, p)
	elseif p:HasTag("SpielerStart") then
		start = p.CFrame.Position
	elseif p:HasTag("Raum") then
		table.insert(raeume, p)
	end
	for _, tag in { "SicherungPlatz", "DosenPlatz", "BatteriePlatz", "WellenRohr", "MonsterWeg", "MonsterStart" } do
		if p:HasTag(tag) then
			table.insert(ziele, { tag, p.CFrame.Position })
		end
	end
end
local unten = {} -- so weit fallen die drei Lagen, wie in server/Flucht.luau
for _, modell in gitter do
	local lagen = 0
	for i = 1, 3 do
		local p = modell:FindFirstChild("Lage" .. i)
		pruefe(p and p.CanCollide and p.Anchored, "Lage fehlt")
		lagen += 1
		local ruhe = p.CFrame.Position
		-- In Ruhe steckt es unsichtbar im Sturz: Alan kommt durch
		local boden = ruhe.Y - 10.65
		pruefe(ruhe.Y - p.Size.Y / 2 >= boden + 10, "Gitter hängt in der Tür")
		local verdeckt = false
		for _, m in map:GetDescendants() do
			if m:IsA("BasePart") and m.Name == "Sturz" then
				local d, s = m.CFrame:PointToObjectSpace(ruhe), m.Size / 2
				verdeckt = verdeckt
					or math.abs(d.X) < s.X + 0.1 and math.abs(d.Y) + 0.6 <= s.Y and math.abs(d.Z) < s.Z + 0.1
			end
		end
		pruefe(verdeckt, `Gitter ist in Ruhe zu sehen: {ruhe}`)
		unten[p] = p.CFrame + V(0, cfg.Gitter.Luecke + (i - 0.5) * 1.2 - 10.65, 0)
	end
	pruefe(lagen == 3)
end
local OFFEN = { Verriegelt = true, Riegel = true }
local function wege(teile, radius, hoehe)
	return g.laufen(g.spalten(teile, radius), V(start.X, 0, start.Z), hoehe)
end
local normal = wege(g.teile(map, OFFEN), 1.49, 5.5)
-- Alle Gitter unten: Spieler kommen trotzdem überall hin, Alan durch keine dieser Türen
for p, lage in unten do
	p.CFrame = lage
end
local teile = g.teile(map, OFFEN)
local spieler, alan = wege(teile, 1.49, 5.5), wege(teile, 1, 8)
local stellen = 0
for k, stock in normal.gesehen do
	for nr in stock do
		stellen += 1
		if not (spieler.gesehen[k] and spieler.gesehen[k][nr]) then
			pruefe(false, `Mit Gittern unten kommt niemand nach {k}`)
			break
		end
	end
end
pruefe(stellen > 10000, "Zu wenig geprüft")
for _, z in ziele do
	pruefe(normal.bei(z[2].X, z[2].Z, z[2].Y - 2.6, 3.5), z[1] .. " unerreichbar")
end
for _, modell in gitter do
	local p = modell.Lage1.CFrame
	pruefe(
		not alan.bei(p.Position.X, p.Position.Z, p.Position.Y - cfg.Gitter.Luecke - 0.6, 2),
		`Alan passt durch {p.Position}`
	)
end
-- An jeden Hebel und jedes Ventil kommt man heran, und es steht nichts dazwischen
local function erreichbar(p, wo)
	local ort = p.CFrame.Position
	-- Ein Pult davor stört nicht: Gezogen wird aus bis zu 12 Studs
	local da = false
	for _, weit in { 2.6, 3.4 } do
		local davor = ort + p.CFrame.LookVector * weit
		da = da or normal.bei(davor.X, davor.Z, ort.Y - 4.4, 2)
	end
	pruefe(da, `{wo}: davor kann niemand stehen ({ort})`)
end
local hebel = 0
for _, modell in gitter do
	local seiten = 0
	for _, p in modell:GetChildren() do
		if p:HasTag("Fallhebel") then
			hebel += 1
			erreichbar(p, "Hebel")
			local o = (modell.Lage1.CFrame * C.new(0, -4, 0)):PointToObjectSpace(p.CFrame.Position)
			seiten += math.sign(o.Z)
			pruefe(math.abs(o.X) < 7, "Hebel zu weit von der Tür")
		end
	end
	pruefe(seiten == 0, "Auf jeder Seite der Tür ist ein Hebel")
end
pruefe(hebel == 2 * #gitter)
for _, p in ventile do
	erreichbar(p, "Ventil")
end
-- In jedem Raum gibt es mindestens ein Ventil und eine Tür mit Gitter (der Keller hat zwei Rampen)
for _, raum in raeume do
	local c, s = raum.CFrame.Position, raum.Size / 2
	local tueren, dampf = 0, 0
	local function drin(p, rand)
		return math.abs(p.X - c.X) < s.X + rand and math.abs(p.Z - c.Z) < s.Z + rand and math.abs(p.Y - c.Y) < 14
	end
	for _, modell in gitter do
		tueren += drin(modell.Lage1.CFrame.Position, 1.5) and 1 or 0
	end
	for _, p in ventile do
		dampf += p.Parent == raum.Parent and 1 or 0
	end
	-- In den Keller führen zwei Rampen, deren Türen stehen oben und zählen zu den Räumen dort
	pruefe(tueren >= 1 or raum.Parent.Name == "Keller", raum.Parent.Name .. ": keine Tür mit Gitter")
	pruefe(dampf == 1, raum.Parent.Name .. ": kein Ventil")
end
local neue = #gitter * 9 + #ventile * 5
pruefe(neue <= 300, neue .. " neue Teile")
for i = 1, math.min(#fehler, 25) do
	print(fehler[i])
end
assert(#fehler == 0, #fehler .. " Fehler in der Karte")

------------------------------------------------------------------ Die Regeln
-- Ein Gang entlang z mit einer Tür bei z = 0 und einem Ventil bei z = -30
local function neueWelt(anzahl)
	local welt = require("./attrappe").neu()
	welt.alanVorlage()
	local karte = welt.neu("Model", { Name = "Fabrik" })
	karte.Parent = welt.workspace
	local modell = welt.neu("Model", { Name = "Fallgitter" }, { "Fallgitter" })
	modell.Parent = karte
	for i = 1, 3 do
		welt.neu("Part", { Name = "Lage" .. i, CFrame = C.new(0, 10.65, 0) }).Parent = modell
	end
	local s = { welt = welt, karte = karte, modell = modell, gefangen = {}, gerannt = {}, knopf = {}, leute = {} }
	for i, seite in { -1, 1 } do
		local ort = V(5.3, 4.8, seite * 1.4)
		local h = welt.neu(
			"Part",
			{ Name = "Hebel" .. i, CFrame = C.lookAt(ort, ort + V(0, 0, seite)) },
			{ "Fallhebel" }
		)
		h.Parent = modell
	end
	local ort = V(-20, 4.2, -30)
	s.nabe = welt.neu("Part", { Name = "Ventil", CFrame = C.lookAt(ort, ort + V(1, 0, 0)) }, { "Dampfventil" })
	s.nabe.Parent = karte
	s.monster, s.flucht, s.halten =
		welt.lade("src/server/Monster"), welt.lade("src/server/Flucht"), welt.lade("src/server/Halten")
	s.monster.anpassen(anzahl or 1)
	s.flucht.start({
		map = karte,
		prompt = function(teil, name, tat, fn, weite)
			for _, text in { name, tat } do
				local _, da = Sprache.franzoesisch(text)
				assert(da, text)
			end
			assert(weite and weite > 8)
			s.knopf[teil.Name] = fn
		end,
		renne = function(p)
			s.gerannt[p] = true
		end,
	})
	s.flucht.runde()
	for i = 1, anzahl or 1 do
		s.leute[i] = welt.spieler("S" .. i, i * 2, -60)
	end
	function s.lege(p, x, z)
		p.Character.PrimaryPart.CFrame = C.new(x, 3, z)
	end
	-- Alan startet bei z und läuft Streife zwischen zwei Punkten
	function s.starte(z, phase)
		s.phase = phase or "Strom"
		local a = welt.neu("Part", { CFrame = C.new(0, 3, z) })
		s.alan = s.monster.start(a, { a }, function()
			return true
		end, function(p, grund)
			if
				not s.flucht.faengt(p, grund, function()
					table.insert(s.gefangen, p)
					s.flucht.gefangen(p)
					p:SetAttribute("Statue", true)
				end)
			then
				table.insert(s.gefangen, p)
				p:SetAttribute("Statue", true)
			end
		end, function() end, function()
			return s.phase
		end, V(500, 0, 0))
		welt.task.spawn(function()
			while true do
				welt.task.wait(0.15)
				s.flucht.schritt(0.15, s.alan, s.phase)
			end
		end)
	end
	function s.ort()
		return s.alan.PrimaryPart.Position
	end
	function s.zustand()
		return s.alan:GetAttribute("Zustand")
	end
	return s
end
local function fern(s)
	for _, p in s.leute do
		p:SetAttribute("Schutz", 1e9)
	end
end

-- Gitter: Er kommt nicht hindurch, greift nicht hindurch, und danach geht es weiter. In jeder Phase, 1 bis 4 Spieler
for phase in alles.Tempo do
	for anzahl = 1, 4 do
		local s = neueWelt(anzahl)
		for i, p in s.leute do
			s.lege(p, i - 2, -4) -- dicht hinter dem Gitter
		end
		s.starte(20, phase)
		s.welt.laufe(0.3)
		s.knopf.Hebel1(s.leute[1])
		assert(s.modell:GetAttribute("Unten") and math.abs(s.modell.Lage1.Position.Y - cfg.Gitter.Luecke - 0.6) < 0.01)
		s.welt.laufe(cfg.Gitter.Unten - 0.5, function()
			assert(s.ort().Z > 1.5, `Alan läuft durch das Gitter: {phase}`)
			return false
		end)
		assert(#s.gefangen == 0 and not s.leute[1]:GetAttribute("Griff"), "Er greift durch das Gitter")
		s.welt.laufe(1)
		assert(not s.modell:GetAttribute("Unten"), "Das Gitter bleibt unten")
		assert(math.abs(s.modell.Lage1.Position.Y - 10.65) < 0.01)
		-- Gleich noch einmal ziehen geht nicht: Er ist nie auf Dauer eingesperrt
		s.knopf.Hebel2(s.leute[1])
		assert(not s.modell:GetAttribute("Unten"))
		assert(
			s.welt.laufe(12, function()
				return s.ort().Z < 0.5 or #s.gefangen > 0
			end),
			"Nach dem Gitter bleibt er hängen"
		)
	end
end
-- Auch wer ohne Pause an allen Hebeln zieht, hält ihn nicht für immer auf
do
	local s = neueWelt(1)
	s.lege(s.leute[1], 0, -200)
	fern(s)
	s.starte(6)
	local zu = 0
	s.welt.laufe(120, function()
		s.knopf.Hebel1(s.leute[1])
		s.knopf.Ventil(s.leute[1])
		zu += s.modell:GetAttribute("Unten") and 0.03 or 0
		return false
	end)
	assert(zu < 0.4 * 120, `Das Gitter war {zu} von 120 Sekunden unten`)
end
-- Genau darunter: benommen statt eingeklemmt
do
	local s = neueWelt(1)
	fern(s)
	s.starte(0.5)
	s.welt.laufe(0.2)
	s.knopf.Hebel1(s.leute[1])
	s.welt.laufe(0.3)
	assert(s.zustand() == "Benommen")
	s.welt.laufe(1)
	assert(
		not s.modell:GetAttribute("Unten") and math.abs(s.modell.Lage1.Position.Y - 10.65) < 0.01,
		"Es springt wieder hoch"
	)
	s.welt.laufe(cfg.Gitter.Betaeubung)
	s.monster.laerm(V(0, 3, -30))
	assert(
		s.welt.laufe(12, function()
			return s.ort().Z < -20
		end),
		"Er steckt unter dem Gitter fest"
	)
end
-- Eine Tür mit Rolltor: Der Hebel geht erst, wenn das Rolltor in der Flucht verschwindet
do
	local s = neueWelt(1)
	fern(s)
	local ordner = s.welt.neu("Folder", { Name = "Nachtschicht" })
	ordner.Parent = s.karte
	local rolltor = s.welt.neu("Part", { Name = "Rolltor", CFrame = C.new(0, 5, 0) })
	rolltor.Parent = ordner
	s.starte(20)
	s.welt.laufe(0.3)
	assert(s.modell.Hebel1:GetAttribute("Zu"))
	s.knopf.Hebel1(s.leute[1])
	assert(not s.modell:GetAttribute("Unten"))
	rolltor:Destroy()
	s.phase = "Flucht"
	s.welt.laufe(0.3)
	s.knopf.Hebel1(s.leute[1])
	assert(s.modell:GetAttribute("Unten"))
	-- Rundenende mitten drin: alles wieder offen
	s.flucht.schluss()
	assert(not s.modell:GetAttribute("Unten") and math.abs(s.modell.Lage1.Position.Y - 10.65) < 0.01)
end
-- Dampf: Er wird benommen, wenn er hineinläuft. Hinter der Wand und nach dem Ende wirkt nichts
for _, fall in { { 0, true }, { -30, false } } do
	local s = neueWelt(1)
	fern(s)
	s.starte(-30)
	s.alan.PrimaryPart.CFrame = C.new(fall[1] == 0 and -12 or -26, 3, -30)
	s.welt.laufe(0.1)
	s.knopf.Ventil(s.leute[1])
	s.welt.laufe(0.4)
	assert((s.zustand() == "Benommen") == fall[2], "Dampf wirkt falsch bei " .. fall[1])
	if fall[2] then
		assert(s.nabe:GetAttribute("DampfBis") > s.welt.zeit)
		s.welt.laufe(cfg.Dampf.Betaeubung + 0.5)
		assert(s.zustand() ~= "Benommen", "Er wacht wieder auf")
		s.knopf.Ventil(s.leute[1])
		s.welt.laufe(0.5)
		assert(s.zustand() ~= "Benommen", "Das Ventil braucht eine Pause")
	end
end
-- Losreißen: einmal in jedem Leben, mit dem Knopf oder mit „Rennen“. Wer nichts tut, wird gefangen
for _, art in { "Losreissen", "Rennen", "nichts" } do
	for anzahl = 1, 4 do
		local s = neueWelt(anzahl)
		local p = s.leute[1]
		s.lege(p, 0, -30)
		p.Character.PrimaryPart.CFrame *= C.Angles(0, 0, 0)
		s.starte(-26)
		assert(
			s.welt.laufe(20, function()
				return p:GetAttribute("Griff") ~= nil
			end),
			"Er packt nicht zu"
		)
		assert(s.zustand() ~= nil and p.Character.PrimaryPart.Anchored and #s.gefangen == 0)
		s.welt.laufe(0.3)
		assert(s.zustand() == "Fang")
		s.welt.laufe(1)
		if art == "nichts" then
			s.welt.laufe(cfg.Griff.Zeit + cfg.Griff.Kulanz)
			assert(#s.gefangen == 1 and not p:GetAttribute("Griff"))
		else
			s.flucht.befehl(p, art)
			assert(not p:GetAttribute("Griff") and not p.Character.PrimaryPart.Anchored and s.gerannt[p])
			s.welt.laufe(0.3)
			assert(s.zustand() == "Benommen")
			-- Losrennen: Er holt einen nicht mehr ein, auch wenn man erst eine Sekunde zögert
			s.welt.laufe(1)
			s.welt.laufe(5, function()
				p.Character.PrimaryPart.CFrame += V(0, 0, -alles.Rennen * 0.03)
				return false
			end)
			assert(#s.gefangen == 0 and (s.ort() - p.Character.PrimaryPart.Position).Magnitude > 90)
			-- Beim zweiten Mal im selben Leben ist es ernst
			assert(s.flucht.faengt(p, "Sicht", function() end) == false)
			s.flucht.zurueck(p)
			assert(s.flucht.faengt(p, "Sicht", function() end) == true, "Neue Runde, neue Chance")
		end
	end
end
-- Ein Befehl ohne Griff bewirkt nichts, die Welle hält niemand auf
do
	local s = neueWelt(2)
	fern(s)
	s.starte(-100)
	s.welt.laufe(0.3)
	assert(s.flucht.befehl(s.leute[1], "Losreissen") == true and s.zustand() ~= "Benommen")
	assert(not s.flucht.faengt(s.leute[1], "Welle", function() end))
	-- Alan verschwindet mitten im Griff: Man ist wieder frei
	assert(s.flucht.faengt(s.leute[1], "Sicht", function()
		error("darf nicht mehr fangen")
	end))
	assert(s.leute[1].Character.PrimaryPart.Anchored)
	s.alan:Destroy()
	s.welt.laufe(5)
	assert(not s.leute[1]:GetAttribute("Griff") and not s.leute[1].Character.PrimaryPart.Anchored)
end
-- Zu zweit: Ein Treffer mit der Dose befreit den Freund. Und danach ist er kurz unempfindlich
do
	local s = neueWelt(2)
	fern(s)
	s.starte(-30)
	s.welt.laufe(0.3)
	assert(s.flucht.faengt(s.leute[1], "Sicht", function() end))
	assert(s.monster.benommen(alles.Dosen.Betaeubung))
	assert(not s.leute[1]:GetAttribute("Griff"), "Der Freund kommt nicht frei")
	s.welt.laufe(cfg.Griff.Betaeubung + 0.3)
	assert(s.zustand() ~= "Benommen" and not s.monster.benommen(4), "Er lässt sich endlos betäuben")
	s.welt.laufe(cfg.Zaeh)
	assert(s.monster.benommen(4))
end
-- Dose: Ein Wurf auf Alan trifft, auch wenn er rennt. Ein Wurf daneben lockt ihn wie immer
local treffer = 0
for _, fall in
	{
		{ 12, 0, 0, true },
		{ 25, 0, 0, true },
		{ 40, 0, 0, true },
		{ 30, 14, 0, true }, -- läuft auf den Werfer zu
		{ 18, 0, 3, true }, -- knapp vorbei gezielt
		{ 25, 0, 12, false },
	}
do
	local welt = require("./attrappe").neu()
	local karte = welt.neu("Model", { Name = "Fabrik" })
	karte.Parent = welt.workspace
	for i = 1, alles.Dosen.Anzahl + 3 do
		welt.neu("Part", { CFrame = C.new(i * 20, 0.5, 30) }, { "DosenPlatz" }).Parent = karte
	end
	welt.blockiert = function(von, weg)
		return von.Y + weg.Y < 0 and { Position = von + weg * (von.Y / -weg.Y), Instance = karte } or nil
	end
	local dosen, ereignisse, monster =
		welt.lade("src/server/Dosen"), welt.lade("src/server/Ereignisse"), welt.lade("src/server/Monster")
	local laerm, benommen = 0, 0
	monster.laerm = function()
		laerm += 1
	end
	monster.benommen = function(dauer)
		benommen += dauer
		return true
	end
	local nimm
	local d = {
		map = karte,
		bereit = function()
			return true
		end,
		prompt = function(teil, _, _, fn)
			nimm = function(p)
				fn(p, welt.neu("ProximityPrompt"))
			end
		end,
	}
	ereignisse.start(d)
	dosen.start(d)
	dosen.runde()
	local p = welt.spieler("A", 0, 0)
	local ziel = welt.neu("Model", { Name = "ChocoAlan" })
	ziel.PrimaryPart = welt.neu("Part", { CFrame = C.new(fall[3], 3, -fall[1]) })
	ziel.Parent = welt.workspace
	dosen.schritt(0, ziel, "Strom")
	nimm(p)
	dosen.befehl(p, "Werfen", V(0, 0, -1))
	welt.laufe(2, function()
		ziel.PrimaryPart.CFrame += V(0, 0, fall[2] * 0.03)
		return false
	end)
	assert((benommen > 0) == fall[4], `Wurf auf {fall[1]} Studs, {fall[3]} daneben: {benommen}`)
	assert((laerm == 1) == not fall[4], "Trifft sie, lockt sie ihn nicht noch zusätzlich")
	treffer += benommen > 0 and 1 or 0
end
print(
	`Flucht: {#gitter} Fallgitter, {#ventile} Ventile ({neue} Teile), Spieler kommen immer durch, Alan steckt nie fest, {treffer} Würfe trafen.`
)
