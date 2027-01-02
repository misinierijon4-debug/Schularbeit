-- Eine Besonderheit pro Nacht und die vier Bilder in einem Zug, mit dem echten Runde.luau:
-- Reihenfolge der Karten, jede Karte einzeln, Zutat doppelt, zwei Sender, jemand geht, Neustart.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local Sprache = require("../src/shared/Sprache")
local neuesSpiel = require("./spielrunde")
local V = r.Vector3.new
local B = cfg.Besonderheit
local LABOR, BUERO = V(-60, 5, -90), V(-60, 5, 40)

-- Beide Sprachen
for _, name in B.Karten do
	local texte = (B.Texte :: any)[name]
	for _, text in { texte.kopf, texte.ziel } do
		local fr, da = Sprache.franzoesisch(text)
		assert(da and fr ~= text, text)
	end
end
assert(Sprache.franzoesisch(B.Texte.Echo.ziel) == "Les boîtes résonnent deux fois.")
assert(string.find(B.Texte.Guss.ziel, tostring(B.Kuehlzeit), 1, true), "Die Ansage nennt eine falsche Zeit")

-- Reihenfolge: erst normal, dann nie zweimal dieselbe, und je drei Nächte kommen alle dran
local welten = {}
for _ = 1, 60 do
	local karten = require("./attrappe").neu().lade("src/server/Besonderheit")
	assert(karten.ziehe() == nil, "Die erste Runde ist normal")
	local vorher
	for _ = 1, 10 do
		local satz = {}
		for _ = 1, #B.Karten do
			local k = karten.ziehe()
			assert(table.find(B.Karten, k) and k ~= vorher, "Zweimal dieselbe Karte hintereinander")
			local gilt = 0
			for _, name in B.Karten do
				gilt += karten.ist(name) and 1 or 0
			end
			assert(gilt == 1 and karten.ist(k), "Es gilt genau eine Karte")
			satz[k], vorher = true, k
		end
		for _, name in B.Karten do
			assert(satz[name], name .. " kommt zu selten")
		end
		welten[vorher] = true
	end
end
assert(welten.Echo and welten.Guss and welten.Lieferung)

-- Fabrik mit Tafel, Tresor und Räumen. karte: gilt in jeder Runde, nil lässt den Zufall machen
local function spiel(anzahl, erzwungen)
	local s = neuesSpiel(anzahl, function(welt, karte)
		welt.neu("Part", { Name = "Tresor", CFrame = r.CFrame.new(BUERO), Size = V(1, 1, 1) }, { "Tresor" }).Parent =
			karte
		welt.neu("Part", { Name = "Tafel", CFrame = r.CFrame.new(LABOR), Size = V(1, 1, 1) }, { "Zeichentafel" }).Parent =
			karte
		local tuer = welt.neu("Model", { Name = "Tresortuer" }, { "Tresortuer" })
		tuer.PrimaryPart = welt.neu("Part", { CFrame = r.CFrame.new(BUERO), CanCollide = true })
		tuer.Parent = karte
		for _, platz in karte:GetChildren() do
			if platz.tags.ZutatPlatz then
				local ort = cfg.Orte[platz:GetAttribute("Zutat")]
				local raum = welt.neu("Model", { Name = string.match(ort, "/ (.+)$") })
				raum.Parent = karte
				platz.Parent = raum
			end
		end
		if erzwungen then
			local karten = welt.lade("src/server/Besonderheit")
			karten.ziehe = function()
				return erzwungen
			end
			karten.ist = function(name)
				return name == erzwungen
			end
		end
	end)
	function s.strom()
		while s.phase() == "Ankommen" or s.phase() == "Strom" do
			local fund = s.funde("Sicherung")[1]
			if fund then
				s.benutze(fund)
			end
			s.benutze(s.karte.Sicherungskasten, -3)
			s.laufe(0.1)
		end
		assert(s.phase() == "Rezept")
	end
	function s.hol(name)
		s.benutze(s.funde(name)[1])
	end
	function s.kessel()
		for _, name in cfg.Zutaten do
			if s.funde(name)[1] then
				s.hol(name)
			end
		end
		s.benutze(s.karte.Kessel, 0, 17)
	end
	function s.stelle(p, ort)
		p.Character.PrimaryPart.CFrame = r.CFrame.new(ort.X, 3, ort.Z + 2)
	end
	s.sende = s.welt.shared.Steuerung.OnServerEvent.feuere
	function s.post(name, p)
		local liste = {}
		for _, g in s.welt.gesendet do
			if g.name == name and (not p or g.p == p) then
				table.insert(liste, g.daten == nil and "leer" or g.daten)
			end
		end
		return liste
	end
	-- Liest die vier Bilder von der Tafel
	function s.lies(p)
		s.stelle(p, LABOR)
		s.laufe(0.4)
		local liste = s.post("Tafel", p)
		assert(type(liste[#liste]) == "table", "Vor der Tafel ist nichts zu sehen")
		return liste[#liste]
	end
	function s.oeffne(p, code)
		s.stelle(p, BUERO)
		s.sende(p, "Tresor", code)
		assert(s.karte.Tresor:GetAttribute("Offen"))
		s.laufe(1)
	end
	function s.verliere()
		for i, p in s.leute do
			p:SetAttribute("Leben", 1)
			p.Character.PrimaryPart.CFrame = r.CFrame.new(60 * i, 3, -120)
			s.fange(p, "Welle")
		end
		assert(s.phase() == "Verloren")
	end
	return s
end

-- Ganzes Spiel: Runde 1 ohne, danach jede Runde eine andere Karte
do
	local s = spiel(2)
	assert(s.karte:GetAttribute("Besonderheit") == nil)
	local letzte
	for runde = 2, 8 do
		s.verliere()
		s.laufe(cfg.Pause + 1)
		local k = s.karte:GetAttribute("Besonderheit")
		assert(s.karte:GetAttribute("Runde") == runde and table.find(B.Karten, k) and k ~= letzte)
		letzte = k
	end
end

-- Expressguss: 12 statt 25 Sekunden. Mit den anderen Karten bleibt es bei 25
for _, k in B.Karten do
	local s = spiel(1, k)
	s.strom()
	s.kessel()
	assert(s.phase() == "Kuehlen")
	local dauer = k == "Guss" and B.Kuehlzeit or cfg.Kuehlzeit
	assert(math.abs(s.karte:GetAttribute("GussBis") - s.welt.zeit - dauer) < 0.1, "Der Countdown stimmt nicht")
	s.laufe(dauer - 0.5)
	assert(s.phase() == "Kuehlen", k .. ": zu früh fertig")
	s.laufe(1)
	assert(s.phase() == "Schluessel", k .. ": zu spät fertig")
end
-- Ein Guss der alten Runde macht in der neuen keinen Schlüssel fertig
do
	local s = spiel(1, "Guss")
	s.strom()
	s.kessel()
	s.verliere()
	s.laufe(cfg.Pause + 1)
	assert(s.phase() == "Ankommen" and s.karte.Schluessel.Transparency == 1)
end

-- Offene Lieferung, 1 bis 4 Spieler: alles liegt draußen, der Lieferschein nennt den Raum
for n = 1, 4 do
	for _, zuerst in { "Tresor", "draussen" } do
		local s = spiel(n, "Lieferung")
		s.strom()
		assert(not s.karte:GetAttribute("TresorZiel"), "Der Tresor ist freiwillig")
		assert(s.karte:GetAttribute("Lieferschein") == true)
		local name, raum = string.match(s.karte:GetAttribute("Aufgabe"), "^(.+) %((.+)%)$")
		for _, zutat in cfg.Zutaten do
			assert(#s.funde(zutat) == 1, zutat .. " fehlt draußen")
		end
		assert(s.funde(name)[1]:GetAttribute("Raum") == raum, "Der Lieferschein nennt den falschen Raum")
		local _, da = Sprache.franzoesisch(s.karte:GetAttribute("Aufgabe"))
		assert(da, s.karte:GetAttribute("Aufgabe"))
		local code = s.lies(s.leute[1])
		if zuerst == "Tresor" then
			s.oeffne(s.leute[1], code)
			assert(#s.funde(name) == 2, "Die Zutat liegt auch im Tresor")
			local zweiter = s.funde(name)[2].ProximityPrompt
			s.hol(name)
			zweiter.Triggered.feuere(s.leute[1])
		else
			s.hol(name)
			s.oeffne(s.leute[1], code)
		end
		assert(#s.funde(name) == 0 and s.karte:GetAttribute("Zutaten") == 1, "Die doppelte Zutat zählt zweimal")
		assert(not s.karte:GetAttribute("Lieferschein"), "Der Lieferschein bleibt stehen")
		assert(not s.karte.Kessel:GetAttribute("Bereit"))
		s.kessel()
		assert(s.phase() == "Kuehlen")
	end
end
-- Ohne diese Karte bleibt es zu zweit beim Tresor, allein liegt alles draußen, und niemand bekommt einen Lieferschein
for n = 1, 2 do
	local s = spiel(n, "Echo")
	s.strom()
	assert(s.karte:GetAttribute("TresorZiel") == (n == 2) and not s.karte:GetAttribute("Lieferschein"))
	local draussen = 0
	for _, zutat in cfg.Zutaten do
		draussen += #s.funde(zutat)
	end
	assert(draussen == (n == 2 and 2 or 3))
end
-- Wechsel von zwei Spielern zu einem, wenn der Tresor schon gefüllt ist.
-- Er bleibt als zweiter Lösungsweg brauchbar; Fortschritt und Duplikatschutz bleiben erhalten.
for _, weg in { "geschlossen", "offen", "eingepackt" } do
	local s = spiel(2, "Echo")
	s.strom()
	local fehlend
	for _, name in cfg.Zutaten do
		if #s.funde(name) == 0 then
			fehlend = name
		end
	end
	assert(fehlend and s.karte:GetAttribute("TresorZiel"))
	assert(s.karte:GetAttribute("Suchraum") == "Labor", "Tresorauftrag verweist auf die falsche Zutat")
	if weg ~= "geschlossen" then
		s.oeffne(s.leute[1], s.lies(s.leute[1]))
		assert(s.karte:GetAttribute("Suchraum") == "Büro", "Offenes Fach verweist noch auf das Labor")
		if weg == "eingepackt" then
			s.hol(fehlend)
		end
	end
	s.gehe(s.leute[2])
	assert(s.karte:GetAttribute("Solo") and not s.karte:GetAttribute("TresorZiel"), "Allein bleibt der Tresor Pflicht")
	assert(#s.funde(fehlend) == (weg == "geschlossen" and 1 or weg == "offen" and 2 or 0))
	if weg == "geschlossen" then
		assert(s.funde(fehlend)[1]:GetAttribute("Raum") ~= "Büro")
		s.oeffne(s.leute[1], s.lies(s.leute[1]))
		assert(#s.funde(fehlend) == 2)
	end
	s.kessel()
	assert(#s.funde(fehlend) == 0 and s.phase() == "Kuehlen")
end
-- In der echten Karte liegen die Zutaten nur in Räumen, die auf dem Lieferschein übersetzt sind
for _, p in r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik:GetDescendants() do
	if p:HasTag("ZutatPlatz") then
		local raum = require("../src/server/Fundorte").raum(p:FindFirstAncestor("Fabrik"), p)
		local text = `{p:GetAttribute("Zutat")} ({raum})`
		local _, da = Sprache.franzoesisch(text)
		assert(da, text)
	end
end

-- Echo im Blech: der Wurf mit dem echten Dosen.luau, einmal je Karte
for _, k in { "Echo", "Guss" } do
	local s = spiel(1, k)
	local welt, p = s.welt, s.leute[1]
	local laerm, echos = {}, {}
	local monster, dosen = welt.lade("src/server/Monster"), welt.lade("src/server/Dosen")
	monster.laerm = function(ort)
		table.insert(laerm, { ort, welt.zeit })
	end
	monster.echo = function(ort)
		table.insert(echos, { ort, welt.zeit })
	end
	-- Die Dose landet auf dem Boden
	local decke = welt.blockiert
	welt.blockiert = function(von, weg)
		local y = von.Y + weg.Y
		return y < 0 and { Position = von + weg * (von.Y / -weg.Y), Instance = s.karte } or decke(von, weg)
	end
	s.laufe(cfg.Ruhe) -- Alan ist wach
	table.clear(laerm)
	local function wirf()
		s.stelle(p, welt.workspace.ChocoAlan.PrimaryPart.Position + V(0, 0, 40))
		p:SetAttribute("Dose", true)
		dosen.befehl(p, "Werfen", V(0, 0, 1))
	end
	wirf()
	s.laufe(8)
	assert(#laerm == 1 and #s.post("Dosenwurf") == 1)
	if k == "Echo" then
		assert(#echos == 1 and echos[1][1] == laerm[1][1], "Das Echo klingt woanders")
		assert(math.abs(echos[1][2] - laerm[1][2] - B.Echopause) < 0.1)
		assert(#s.post("Dosenecho") == 1 and s.post("Dosenecho")[1].ort == laerm[1][1])
		-- Endet die Runde vorher, kommt kein Echo mehr, auch nicht in der nächsten
		wirf()
		s.laufe(2)
		s.verliere()
		s.laufe(cfg.Pause + 5)
		assert(#echos == 1 and #s.post("Dosenecho") == 1, "Ein altes Echo klingt nach")
	else
		assert(#echos == 0 and #s.post("Dosenecho") == 0)
	end
end
-- Der echte Alan: Auf der Streife geht er zum Echo. Eine Jagd stört es nicht, und nachgeholt wird es nie
do
	local function alan(vorbereiten, dauer)
		local welt = require("./attrappe").neu()
		welt.alanVorlage()
		local start = welt.neu("Part", { CFrame = r.CFrame.new(0, 3, 0) })
		local monster = welt.lade("src/server/Monster")
		monster.anpassen(1)
		local p = welt.spieler("A", 0, -30)
		p:SetAttribute("Schutz", 1e9)
		local modell = monster.start(start, { start }, function()
			return true
		end, function() end, function() end, function()
			return "Strom"
		end, V(500, 0, 0))
		local nahe = math.huge
		local ort = V(60, 0, 60)
		vorbereiten(welt, monster, p, ort)
		welt.laufe(dauer, function()
			nahe = math.min(nahe, ((modell.PrimaryPart.Position - ort) * V(1, 0, 1)).Magnitude)
			return false
		end)
		return nahe, modell
	end
	assert(alan(function(welt, monster, _, ort)
		welt.laufe(1)
		monster.echo(ort)
	end, 14) < 5, "Auf der Streife hört er das Echo nicht")
	-- Erst die Dose, drei Sekunden später das Echo: Er bleibt länger dort, als ohne
	assert(alan(function(welt, monster, _, ort)
		welt.laufe(1)
		monster.laerm(ort)
		welt.laufe(3)
		monster.echo(ort)
	end, 14) < 5)
	local function jagd(dann)
		return function(welt, monster, p, ort)
			p:SetAttribute("Schutz", 0)
			welt.laufe(cfg.Schrecksekunde + cfg.Starren + 8, function()
				-- läuft immer knapp vor ihm her
				local modell = welt.workspace.ChocoAlan
				p.Character.PrimaryPart.CFrame = r.CFrame.new(modell.PrimaryPart.Position + V(0, 0, -16))
				return modell:GetAttribute("Zustand") == "Jagd"
			end)
			assert(welt.workspace.ChocoAlan:GetAttribute("Zustand") == "Jagd", "Er jagt nicht")
			dann(welt, monster, p, ort)
		end
	end
	assert(alan(
		jagd(function(welt, monster, p, ort)
			monster.echo(ort)
			welt.laufe(1)
			p:SetAttribute("Schutz", 1e9) -- weg: Er sucht noch, gibt auf und streift wieder
			monster.echo(ort)
		end),
		30
	) > 40, "Das Echo lenkt eine Jagd um oder wird nachgeholt")
	-- Nach der Jagd wirkt ein neues Echo wieder
	assert(alan(
		jagd(function(welt, monster, p, ort)
			p:SetAttribute("Schutz", 1e9)
			p.Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, -300)
			monster.echo(ort)
			welt.laufe(cfg.Gedaechtnis + 25)
			monster.echo(ort)
		end),
		30
	) < 5)
	-- Benommen oder gerade auf dem Rückzug: verfallen, nicht aufgehoben
	for _, was in { "benommen", "geh" } do
		assert(alan(function(welt, monster, _, ort)
			if was == "benommen" then
				monster.benommen(4, true)
			else
				monster.geh(V(60, 0, 60), 4)
			end
			welt.laufe(1)
			monster.echo(ort)
		end, 25) > 40, was .. ": Das Echo wird nachgeholt")
	end
end

-- Vier Bilder in einem Zug: was der Server durchlässt
do
	local s = spiel(3, "Echo")
	local a, b, c = table.unpack(s.leute)
	s.strom()
	local code = table.clone(s.lies(a))
	local function schick(p, bilder, runde)
		s.sende(p, "Reihe", { runde = runde or s.karte:GetAttribute("Runde"), bilder = bilder })
	end
	local function angekommen()
		return #s.post("Reihe")
	end
	-- Unsinn, falsche Runde, zu weit weg, keine Sicht, versteckt oder gefangen: nichts geht hinaus
	for _, falsch in
		{
			{},
			{ 1, 2, 3 },
			{ 1, 2, 3, 7 },
			{ 0, 1, 2, 3 },
			{ 1, 1, 2, 3 },
			{ 1.5, 2, 3, 4 },
			{ "1", 2, 3, 4 },
			{ 0 / 0, 1, 2, 3 },
			5,
			"1234",
		}
	do
		schick(a, falsch)
	end
	for _, falsch in { 5, "x", true, {} } do
		s.sende(a, "Reihe", falsch)
	end
	s.sende(a, "Reihe")
	schick(a, code, s.karte:GetAttribute("Runde") - 1)
	schick(b, code)
	for _, name in { "Statue", "Versteckt", "Griff" } do
		a:SetAttribute(name, true)
		schick(a, code)
		a:SetAttribute(name, nil)
	end
	local frei = s.welt.blockiert
	s.welt.blockiert = function()
		return { Position = LABOR, Instance = s.karte }
	end
	schick(a, code)
	s.welt.blockiert = frei
	assert(angekommen() == 0, "Eine ungültige Reihe geht hinaus")
	for _, antwort in s.post("ReiheDa") do
		assert(antwort == false, "Die Ablehnung wird nicht gezeigt")
	end
	-- Gültig: alle anderen bekommen die ganze Reihe. Zwei Sender gleichzeitig vermischen sich nicht
	s.stelle(b, LABOR)
	local andere = { code[4], code[3], code[2], code[1] }
	schick(a, code)
	schick(b, andere)
	assert(angekommen() == 4 and #s.post("Reihe", c) == 2)
	for i, d in s.post("Reihe", c) do
		assert(d.von == (i == 1 and a or b))
		assert(table.concat(d.bilder, "") == table.concat(i == 1 and code or andere, ""))
	end
	assert(#s.post("Reihe", a) == 1 and #s.post("Reihe", b) == 1, "Der Sender bekommt seine eigene Reihe")
	schick(a, code)
	assert(angekommen() == 4, "Dauersenden geht nicht")
	-- Der Vorrat an normalen Rufen ist noch voll
	local vorher = #s.post("Ruf", c)
	for _ = 1, cfg.Duo.RufVorrat do
		s.sende(a, "Ruf", 2)
	end
	assert(#s.post("Ruf", c) == vorher + cfg.Duo.RufVorrat, "Die Bilder verbrauchen Hilferufe")
	-- Mit den Bildern von a öffnet c den Tresor
	s.oeffne(c, s.post("Reihe", c)[1].bilder)
	-- Nach der Runde geht nichts mehr hinaus. In der neuen Runde gilt ein neuer Code
	s.laufe(cfg.Duo.Reihe.Pause)
	s.verliere()
	for _, p in s.leute do
		p:SetAttribute("Statue", false)
	end
	s.stelle(a, LABOR)
	schick(a, code)
	assert(angekommen() == 4, "Nach dem Ende geht noch eine Reihe hinaus")
	local tafeln = s.post("Tafel", a)
	assert(tafeln[#tafeln] == "leer", "Die Tafel bleibt nach der Runde stehen")
	s.laufe(cfg.Pause + 1)
	assert(not s.karte.Tresor:GetAttribute("Offen"))
	local neu = s.lies(a)
	schick(a, neu, 1)
	assert(angekommen() == 4)
	schick(a, neu)
	assert(angekommen() == 6)
end
-- Nach dem Strom geht jemand: Wer bleibt, liest die Bilder selbst und schafft den Tresor, mit jeder Karte
for _, k in B.Karten do
	for n = 2, 4 do
		local s = spiel(n, k)
		s.strom()
		s.lies(s.leute[n])
		while #s.leute > 1 do
			s.gehe(s.leute[#s.leute])
		end
		assert(s.karte:GetAttribute("Solo"))
		local p = s.leute[1]
		local code = s.lies(p)
		s.sende(p, "Reihe", { runde = 1, bilder = code })
		assert(#s.post("Reihe") == 0, "Allein gibt es niemanden zum Schicken")
		s.oeffne(p, code)
		s.kessel()
		assert(s.phase() == "Kuehlen", `{k}, {n} Spieler: allein nicht zu schaffen`)
	end
end
print(
	"Besonderheiten: 60 Server mit je 31 Runden, jede Karte einzeln, Bildreihe mit zwei Sendern und nach einem Abschied."
)
