-- Spielt den Weg der Gruppen mit dem echten Server-Code nach: Hof, eigener Server, Karte, Heimweg.
-- Jeder Server ist eine eigene nachgebaute Welt. Roblox selbst (Wechsel, Ladezeiten) prüft nur ein Test auf dem Handy.
-- Start: lune run tests/naechte
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local serde = require("@lune/serde")
local Attrappe = require("./attrappe")
local Naechte = require("../src/shared/Naechte")
local V = r.Vector3.new
Attrappe.vorlesen("src")
local hofmodell = r.deserializeModel(fs.readFile("karte/Lobby.rbxm"))[1]

-- o: privat (Server einer Gruppe), besitzer, studio, teleport (Funktion statt des normalen Wechsels)
local function server(o)
	local welt = Attrappe.neu()
	local s = { welt = welt, gestartet = {}, abreisen = {}, geladen = {}, attribut = nil }
	local d = welt.dienste
	d.PrivateServerId = o.privat and "abc" or ""
	d.PrivateServerOwnerId = o.besitzer or 0
	d.PlaceId = 1
	d.Players.kinder = {}
	d.Players.PlayerAdded, d.Players.PlayerRemoving = welt.signal(), welt.signal()
	d.RunService.IsStudio = function()
		return o.studio == true
	end
	local nummer = 0
	d.HttpService = {
		GenerateGUID = function()
			nummer += 1
			return "server" .. nummer
		end,
	}
	d.TeleportService.TeleportInitFailed = welt.signal()
	d.TeleportService.TeleportAsync = function(_, _, liste, optionen)
		table.insert(
			s.abreisen,
			{ liste = liste, server = optionen.werte.ReservedServerId, daten = optionen.Daten, zeit = welt.zeit }
		)
		if o.teleport then
			o.teleport(s, liste)
			return
		end
		for _, p in liste do
			s.geht(p)
		end
	end

	-- Hof, Fabrik und Kunststunde, nur mit dem, was der Server liest
	local hof = welt.neu("Model", { Name = "Lobby" })
	s.feld = {}
	for _, echt in hofmodell:GetDescendants() do
		local nr = echt:GetAttribute("Portal")
		if nr or echt:IsA("SpawnLocation") then
			local p = welt.neu(echt.ClassName, { Name = echt.Name, CFrame = echt.CFrame, Size = echt.Size })
			p:SetAttribute("Portal", nr)
			p.Parent = hof
			if nr then
				s.feld[nr] = echt.CFrame.Position
			end
		end
	end
	hof.Parent = welt.workspace
	local function karte(name, ort, eltern)
		local m = welt.neu("Model", { Name = name })
		for i = 1, 4 do
			welt.neu(
				"SpawnLocation",
				{ Name = "SpielerStart", Enabled = true, CFrame = r.CFrame.new(ort + V(i * 3, 0, 0)) }
			).Parent =
				m
		end
		m.Parent = eltern
		return m
	end
	s.fabrik = karte("Fabrik", V(0, 0, 0), welt.workspace)
	local lager = welt.neu("Folder", { Name = "Karten" })
	lager.Parent = welt.lager
	s.kirmes = karte("Kirmes", V(-16, 0, 60), lager)
	s.nachsitzen = karte("Nachsitzen", V(-48, 0, 16), lager)
	s.kunst = karte("Kunststunde", V(-60, 0, 9), lager)

	local function leise(pfad)
		welt.ersetze(pfad, { start = function() end })
	end
	leise("src/server/Sprachwahl")
	welt.ersetze("src/server/Speicher", {
		start = function() end,
		sichere = function(p, grenze)
			if o.sichere then
				return o.sichere(s, p, grenze)
			end
			return true
		end,
	})
	leise("src/server/Heft")
	welt.ersetze("src/server/Ausstattung", {
		laden = function(k)
			table.insert(s.geladen, k.Name)
		end,
	})
	welt.ersetze("src/server/Figur", {
		laden = function()
			welt.task.wait(2)
			s.figur = true
		end,
	})
	welt.ersetze("src/server/Runde", {
		start = function()
			assert(s.figur, "Erst die Figur, dann die Runde")
			table.insert(s.gestartet, "Fabrik")
		end,
	})
	welt.ersetze("src/server/Kunststunde/Stunde", {
		start = function(k)
			assert(k == welt.workspace:FindFirstChild("Kunststunde"))
			table.insert(s.gestartet, "Kunststunde")
		end,
	})
	welt.ersetze("src/server/Kirmes/Start", {
		start = function(k)
			assert(k == welt.workspace:FindFirstChild("Kirmes"))
			table.insert(s.gestartet, "Kirmes")
		end,
	})
	welt.ersetze("src/server/Nachsitzen/Start", {
		start = function(k)
			assert(k == welt.workspace:FindFirstChild("Nachsitzen"))
			table.insert(s.gestartet, "Nachsitzen")
		end,
	})

	function s.attribut(name)
		return welt.shared:GetAttribute(name)
	end
	function s.kommt(nr, daten, ohneFigur)
		local p = welt.spieler("S" .. nr, 0, 800)
		p.UserId = nr
		p.Parent = d.Players
		p.GetJoinData = function()
			return { TeleportData = daten }
		end
		p.CharacterAdded = welt.signal()
		local figur = p.Character
		if ohneFigur then
			p.Character = nil
		end
		d.Players.PlayerAdded.feuere(p)
		return p, figur
	end
	function s.geht(p)
		d.Players.PlayerRemoving.feuere(p)
		welt.geht(p)
	end
	function s.stelle(p, ort)
		p.Character.PrimaryPart.CFrame = r.CFrame.new(ort)
	end
	function s.laufe(dauer)
		welt.laufe(dauer)
	end
	function s.an()
		welt.task.spawn(function()
			welt.lade("src/server/init.server")
		end)
	end
	-- Genau eine Karte steht in Workspace, und der Hof ist weg
	function s.nur(name)
		local da = {}
		for _, k in welt.workspace:GetChildren() do
			if
				k.Name == "Fabrik"
				or k.Name == "Kirmes"
				or k.Name == "Nachsitzen"
				or k.Name == "Kunststunde"
				or k.Name == "Lobby"
			then
				table.insert(da, k.Name)
			end
		end
		assert(#da == 1 and da[1] == name, `In Workspace: {table.concat(da, ", ")} statt {name}`)
		assert(not welt.lager:FindFirstChild("Karten"), "Die anderen Karten sind weg, ihre Marken auch")
	end
	return s
end

------------------------------------------------------------------ Hof: zwei Gruppen gleichzeitig, geschlossene bleiben stehen
local reisen = {}
do
	local hof = server({})
	hof.an()
	assert(hof.attribut("Betriebsart") == "Lobby" and not hof.welt.workspace:FindFirstChild("Fabrik"))
	assert(hof.attribut("Nacht") == nil)
	local a, b, c, d = hof.kommt(1), hof.kommt(2), hof.kommt(3), hof.kommt(4)
	for i, p in { a, b, c, d } do
		p:SetAttribute("Sprache", i % 2 == 0 and "fr" or "de")
	end
	hof.stelle(a, hof.feld[1])
	hof.stelle(b, hof.feld[1])
	hof.stelle(c, hof.feld[5])
	hof.stelle(d, hof.feld[4])
	hof.laufe(1)
	hof.laufe(29.4)
	assert(#hof.abreisen == 1 and #hof.abreisen[1].liste == 2, "Zu zweit geht es nach 10 Sekunden los")
	hof.laufe(3)
	assert(#hof.abreisen == 2 and hof.abreisen[2].liste[1] == c, "Die Testtür fährt für sich")
	assert(hof.abreisen[1].server and hof.abreisen[2].server and hof.abreisen[1].server ~= hof.abreisen[2].server)
	assert(hof.abreisen[1].daten.Nacht == "Fabrik" and hof.abreisen[2].daten.Nacht == "Kunststunde")
	assert(d:GetAttribute("Portal") == nil and d:GetAttribute("Reise") == nil, "Geschlossen nimmt niemanden mit")
	reisen = { hof.abreisen[1].daten, hof.abreisen[2].daten }
	-- Aussteigen kurz vor der Abfahrt: Niemand reist
	hof.stelle(d, hof.feld[1])
	hof.laufe(29.5)
	assert(d:GetAttribute("Portal") == 1)
	hof.stelle(d, V(0, 3, 805))
	hof.laufe(20)
	assert(#hof.abreisen == 2 and d:GetAttribute("Portal") == nil)
end

------------------------------------------------------------------ Der Gastgeber geht während des schwarzen Abfahrt-Vorlaufs
do
	local hof = server({})
	local frei = {}
	hof.welt.ersetze("src/server/Speicher", {
		start = function() end,
		stand = function(p)
			return { geschafft = frei[p] and { Fabrik = true } or {}, stuecke = {} }
		end,
	})
	hof.an()
	local gast, gastgeber = hof.kommt(10), hof.kommt(11)
	frei[gastgeber] = true
	gast:SetAttribute("Sprache", "de")
	gastgeber:SetAttribute("Sprache", "fr")
	hof.stelle(gast, hof.feld[2])
	hof.stelle(gastgeber, hof.feld[2])
	hof.laufe(10.7)
	assert(gast:GetAttribute("Reise") == "los" and gastgeber:GetAttribute("Reise") == "los")
	assert(#hof.abreisen == 0, "Die Gruppe sieht noch die schwarze Abfahrt")
	hof.geht(gastgeber)
	hof.laufe(2)
	assert(#hof.abreisen == 0, "Ein allein gebliebener Gast darf nach dem Abfahrtbild nicht ohne Gastgeber reisen")
	assert(gast:GetAttribute("Reise") == "fehler", "Gast muss es von der Lobby aus erneut versuchen können")
	hof.laufe(7)
	local neuerGastgeber = hof.kommt(12)
	frei[neuerGastgeber] = true
	neuerGastgeber:SetAttribute("Sprache", "fr")
	hof.stelle(neuerGastgeber, hof.feld[2])
	hof.stelle(gast, hof.feld[2])
	hof.laufe(13)
	assert(#hof.abreisen == 1 and #hof.abreisen[1].liste == 2 and hof.abreisen[1].daten.Nacht == "Kirmes")
end

------------------------------------------------------------------ Der Server der Gruppe: Jede Nacht lädt nur ihre Karte
for i, name in { "Fabrik", "Kunststunde" } do
	local s = server({ privat = true })
	s.an()
	s.laufe(1)
	assert(s.attribut("Betriebsart") == nil, "Ohne Spieler steht noch nichts fest")
	-- Die Figur erscheint erst nach der Ankunft, dann steht schon die richtige Karte
	local p = s.kommt(i == 1 and 1 or 3, reisen[i], true)
	s.nur(name)
	assert(s.attribut("Nacht") == name and s.attribut("Betriebsart") == (i == 1 and "Spiel" or "Nacht"))
	assert(p:GetAttribute("Sprache") == "de" and p:GetAttribute("Angekommen"))
	s.laufe(1)
	if i == 1 then
		assert(#s.gestartet == 0 and s.attribut("GruppeSoll") == 2 and p:GetAttribute("Reise") == "wartet")
		s.kommt(2, reisen[i])
	end
	s.laufe(4)
	assert(#s.gestartet == 1 and s.gestartet[1] == name and p:GetAttribute("Reise") == nil)
	-- Ein Nachzügler mit anderen Daten ändert nichts mehr
	local spaet = s.kommt(9, reisen[3 - i])
	s.laufe(40)
	s.nur(name)
	assert(#s.gestartet == 1 and s.attribut("Nacht") == name and spaet:GetAttribute("Angekommen"))
end

------------------------------------------------------------------ Widersprüche und gefälschte Daten
do
	local function erste(...)
		local s = server({ privat = true })
		s.an()
		s.laufe(0.5)
		for nr, daten in { ... } do
			s.kommt(nr, daten or nil)
		end
		s.laufe(30)
		assert(#s.gestartet == 1)
		s.nur(s.gestartet[1])
		return s.gestartet[1]
	end
	local function nacht(wert)
		return { Anzahl = 2, Nacht = wert }
	end
	assert(erste(nacht("Kunststunde"), nacht("Fabrik")) == "Kunststunde", "Der Erste legt die Nacht fest")
	assert(erste(nacht("Fabrik"), nacht("Kunststunde")) == "Fabrik")
	for _, n in Naechte.LISTE do
		assert(erste(nacht(n.schluessel)) == (n.offen and n.schluessel or "Fabrik"))
	end
	for _, boese in { false, "Kunststunde", nacht("Keller"), nacht(5), nacht({}), {} } do
		assert(erste(boese) == "Fabrik", "Gefälschte Daten führen in die Fabrik")
	end
	-- Wer schon steht, bevor der Server bereit ist, landet trotzdem in der richtigen Karte
	local s = server({ privat = true })
	local p = s.kommt(3, reisen[2])
	s.an()
	s.nur("Kunststunde")
	assert(p.Character.PrimaryPart.Position.X < -50, "Umgestellt")
	-- Auch die vorab geladene Fabrik muss Frühankömmlinge vom Lobby-Spawn holen.
	s = server({ privat = true })
	p = s.kommt(1, reisen[1])
	assert(p.Character.PrimaryPart.Position.Z > 700)
	s.an()
	s.nur("Fabrik")
	assert(math.abs(p.Character.PrimaryPart.Position.Z) < 8, "Keine Figur bleibt über dem entfernten Hof zurück")
	-- Auch der erste echte Respawn gehört nach dem Spawn der Rundenlogik, nicht der Karten-Einrichtung.
	-- Diese wird jetzt auch für die bereits vorhandene Fabrik aufgerufen.
	local ziel = V(18, 3.2, 14)
	p.CharacterAdded:Connect(function(c)
		c:PivotTo(r.CFrame.new(ziel))
	end)
	p.CharacterAdded.feuere(p.Character)
	s.laufe(0.2)
	assert(
		p.Character.PrimaryPart.Position == ziel,
		"Die Karten-Einrichtung übersetzt eine bereits gesetzte Figur erneut"
	)
	-- Die verspätete erste Figur einer anderen Nacht bekommt weiterhin den korrigierten Startpunkt.
	s = server({ privat = true })
	s.an()
	local ersteFigur
	p, ersteFigur = s.kommt(3, reisen[2], true)
	assert(p.RespawnLocation and p.RespawnLocation:IsDescendantOf(s.kunst))
	p.Character = ersteFigur
	p.CharacterAdded.feuere(ersteFigur)
	s.laufe(0.3)
	assert(p.Character.PrimaryPart.Position.X < -50, "Verspätete erste Figur kommt auf die richtige Karte")
	p.Character:PivotTo(r.CFrame.new(ziel))
	p.CharacterAdded.feuere(p.Character)
	s.laufe(0.2)
	assert(
		p.Character.PrimaryPart.Position == ziel,
		"Nach der ersten Figur darf kein eigener Respawn mehr verschoben werden"
	)
	-- Auch verspätete Fabrik-Charaktere dürfen nicht aus einer schon aktiven Rundenposition gezogen werden.
	s = server({ privat = true })
	s.an()
	p, ersteFigur = s.kommt(1, reisen[1], true)
	s.fabrik:SetAttribute("Phase", "Strom")
	p.Character = ersteFigur
	p.CharacterAdded:Connect(function(c)
		c:PivotTo(r.CFrame.new(ziel))
	end)
	p.CharacterAdded.feuere(ersteFigur)
	s.laufe(0.2)
	assert(p.Character.PrimaryPart.Position == ziel, "Die laufende Fabrik besitzt ihre Spawn-Positionen")
	-- Gekaufter privater Server: beginnt wie bisher im Hof
	s = server({ privat = true, besitzer = 77 })
	s.an()
	assert(s.attribut("Betriebsart") == "Lobby")
end

------------------------------------------------------------------ Wechsel klappt nicht: zurück auf den Hof und noch einmal
do
	local kaputt = true
	local hof = server({
		teleport = function(s, liste)
			if kaputt then
				error("kaputt")
			end
			for _, p in liste do
				s.geht(p)
			end
		end,
	})
	hof.an()
	local a = hof.kommt(1)
	a:SetAttribute("Sprache", "de")
	hof.stelle(a, hof.feld[5])
	hof.laufe(45)
	assert(#hof.abreisen == 3 and hof.abreisen[1].server == hof.abreisen[3].server)
	assert((a.Character.PrimaryPart.Position - hof.feld[5]).Magnitude > 8, "Steht wieder im Hof")
	assert(a:GetAttribute("Portal") == nil)
	kaputt = false
	hof.laufe(8)
	hof.stelle(a, hof.feld[5])
	hof.laufe(33)
	assert(#hof.abreisen == 4 and hof.abreisen[4].daten.Nacht == "Kunststunde")
end

------------------------------------------------------------------ Verspätete Fehler gehören zum damaligen Wechsel
do
	local hof = server({ teleport = function() end })
	hof.an()
	local p = hof.kommt(19)
	p:SetAttribute("Sprache", "de")
	hof.stelle(p, hof.feld[1])
	hof.laufe(33)
	assert(#hof.abreisen == 1)
	local function melde(nr)
		local daten = table.clone(hof.abreisen[nr].daten)
		hof.welt.dienste.TeleportService.TeleportInitFailed.feuere(p, { Name = "Failure" }, "Test", 1, {
			GetTeleportData = function()
				return daten
			end,
		})
	end
	melde(1)
	hof.laufe(4)
	assert(#hof.abreisen == 2, "Aktueller Fehler löst einen neuen Versuch aus")
	melde(1)
	hof.laufe(4)
	assert(#hof.abreisen == 2, "Verspäteter Fehler verbraucht keinen weiteren Versuch")
	melde(2)
	hof.laufe(4)
	assert(#hof.abreisen == 3 and hof.abreisen[1].server == hof.abreisen[3].server)
	melde(3)
	assert(p:GetAttribute("Reise") == "fehler")
	hof.laufe(7)
	hof.stelle(p, hof.feld[5])
	hof.laufe(33)
	assert(#hof.abreisen == 4 and p:GetAttribute("Reise") == "los")
	melde(3)
	hof.laufe(4)
	assert(
		#hof.abreisen == 4 and p:GetAttribute("Reise") == "los",
		"Ein alter Fehler darf die neue Fahrt nicht berühren"
	)
end

------------------------------------------------------------------ Heimweg aus der Kunststunde, mittendrin und am Ende
do
	local s = server({ privat = true })
	s.an()
	local a, b = s.kommt(3, reisen[2]), s.kommt(4, reisen[2])
	s.laufe(3)
	local schild = s.welt.workspace:FindFirstChild("Heimweg")
	local griff = schild.Griff.ProximityPrompt
	assert(griff.HoldDuration >= 0.5, "Niemand geht aus Versehen")
	griff.Triggered.feuere(a)
	griff.Triggered.feuere(a)
	s.laufe(2)
	assert(#s.abreisen == 1 and #s.abreisen[1].liste == 1 and s.abreisen[1].liste[1] == a)
	assert(s.abreisen[1].server == nil and s.abreisen[1].daten.Nacht == nil, "Zurück auf den öffentlichen Hof")
	assert(s.abreisen[1].daten.Sprachen["3"] == "de", "Die Sprache reist mit")
	assert(#s.gestartet == 1 and b.Parent, "Die anderen spielen weiter")
	s.welt.shared.Heimweg.OnServerEvent.feuere(b)
	s.laufe(2)
	assert(#s.abreisen == 2)
end

------------------------------------------------------------------ Auch der Heimweg anderer Nächte berücksichtigt die letzten Speichervorgänge
do
	local speicherAufrufe, gespeichert = 0, false
	local s = server({
		privat = true,
		sichere = function(w, p, grenze)
			speicherAufrufe += 1
			assert(grenze == 3, "Speicher darf Heimweg nicht unbegrenzt aufhalten")
			w.welt.task.wait(2.8)
			gespeichert = true
			return true
		end,
		teleport = function(w, liste)
			assert(gespeichert, "Heimweg wartet nicht auf letzten Speicherstand")
			for _, p in liste do
				w.geht(p)
			end
		end,
	})
	s.an()
	local a, b = s.kommt(1, { Nacht = "Kirmes" }), s.kommt(2, { Nacht = "Kirmes" })
	s.laufe(4)
	local heimweg = s.welt.workspace.Heimweg.Griff.ProximityPrompt
	heimweg.Triggered.feuere(a)
	s.welt.shared.Heimweg.OnServerEvent.feuere(a) -- derselbe Spieler tippt gleich noch einmal
	s.laufe(1.5)
	assert(speicherAufrufe == 1 and #s.abreisen == 0, "Vor dem Wechsel genau einmal speichern")
	s.laufe(3)
	assert(#s.abreisen == 1 and s.abreisen[1].liste[1] == a and b.Parent, "Er wartet nicht auf andere Spieler")

	-- Speicherausfall: Die Person muss trotzdem aus der Nacht zurückkehren dürfen.
	s = server({
		privat = true,
		sichere = function(w, _, grenze)
			w.welt.task.wait(grenze)
			return false
		end,
	})
	s.an()
	a = s.kommt(1, { Nacht = "Nachsitzen" })
	s.laufe(4)
	s.welt.shared.Heimweg.OnServerEvent.feuere(a)
	s.laufe(5)
	assert(#s.abreisen == 1, "Ein fehlgeschlagener Speicher darf den Heimweg nicht sperren")
end

------------------------------------------------------------------ Studio: Hof, Tür und Aufzug auf demselben Server
for nr, name in { [1] = "Fabrik", [5] = "Kunststunde" } do
	local s = server({ studio = true })
	s.an()
	s.laufe(1)
	assert(s.attribut("Betriebsart") == "Lobby" and s.welt.workspace:FindFirstChild("Fabrik"))
	local a = s.kommt(1)
	a:SetAttribute("Sprache", "de")
	s.stelle(a, s.feld[nr])
	s.laufe(40)
	s.nur(name)
	assert(#s.abreisen == 0 and #s.gestartet == 1 and s.gestartet[1] == name, name)
	local ort = a.Character.PrimaryPart.Position
	assert(math.abs(ort.Z) < 40 and (ort.X < -50) == (nr == 5), `Steht nicht am Start: {ort}`)
	assert(a:GetAttribute("Reise") == nil)
end

------------------------------------------------------------------ Das Handy: nichts von der Fabrik, gleiches Licht wie im eigenen Ort
do
	local welt = Attrappe.neu()
	local ich = welt.spieler("A", 0, 0)
	local gui = welt.neu("PlayerGui")
	gui.Parent = ich
	ich.PlayerGui = gui
	welt.dienste.Players.LocalPlayer = ich
	ich:SetAttribute("Angekommen", true)
	-- Auf dem echten Client können die beiden Attribute zu verschiedenen Zeiten ankommen.
	-- Nacht/Fabrik existiert gar nicht: Der Client darf bei fehlendem Nachtschlüssel nicht dahin springen.
	welt.shared:SetAttribute("Betriebsart", "unbekannt")
	local modus, modusFertig
	welt.task.spawn(function()
		modus = welt.lade("src/client/Betriebsart").start()
		modusFertig = true
	end)
	welt.laufe(0.2)
	assert(not modusFertig, "Unerwarteter Modus darf nicht vorzeitig die Fabrik starten")
	welt.shared:SetAttribute("Betriebsart", "Nacht")
	welt.laufe(0.2)
	assert(not modusFertig, "Bei verspätetem Nacht-Attribut hat der Client voreilig das falsche Modul gewählt")
	welt.shared:SetAttribute("Nacht", "Kirmes")
	welt.laufe(0.2)
	assert(modus == "Kirmes", "Sobald der Schlüssel repliziert ist, startet die gewählte Nacht")
	welt.shared:SetAttribute("Nacht", "Kunststunde")
	welt.shared:SetAttribute("Betriebsart", "Nacht")
	assert(welt.lade("src/client/Betriebsart").start() == "Kunststunde")
	welt.shared:SetAttribute("Betriebsart", "Spiel")
	assert(welt.lade("src/client/Betriebsart").start() == nil, "Die Fabrik läuft wie immer")

	local licht = welt.dienste.Lighting
	welt.neu("Atmosphere", { Name = "Dunst" }).Parent = licht
	local gruppe = welt.neu("SoundGroup", { Name = "ChocoAlan", Volume = 1 })
	gruppe.Parent = welt.dienste.SoundService
	local karte = welt.neu("Model", { Name = "Kunststunde" })
	karte.Parent = welt.workspace
	welt.neu("RemoteEvent", { Name = "Kunststunde" }).Parent = welt.shared
	welt.neu("RemoteEvent", { Name = "Heimweg" }).Parent = welt.shared
	local schild = welt.neu("Part", { Name = "Heimweg" })
	local aufschrift = welt.neu("SurfaceGui", { Name = "Aufschrift" })
	local text = welt.neu("TextLabel", { Name = "Text" })
	local griff = welt.neu("Part", { Name = "Griff" })
	local prompt = welt.neu("ProximityPrompt")
	text.Parent, aufschrift.Parent = aufschrift, schild
	prompt.Parent, griff.Parent = griff, schild
	schild.Parent = welt.workspace
	local gestartet = 0
	welt.ersetze("src/client/Kunststunde/Start", {
		start = function(k)
			assert(k == karte)
			gestartet += 1
		end,
	})
	local Nacht = welt.lade("src/client/Nacht/Kunststunde")
	for _, name in Nacht.FABRIK do
		welt.objekte["src/client/" .. name] = { Enabled = true }
	end
	welt.lade("src/shared/Sprache").aktuell = "fr"
	Nacht.start()
	assert(gestartet == 1 and gruppe.Volume == 0, "Die Töne der Fabrik sind aus")
	assert(#Nacht.FABRIK == 3)
	for _, name in Nacht.FABRIK do
		assert(welt.objekte["src/client/" .. name].Enabled == false)
		assert(fs.isFile(`src/client/{name}.client.luau`) or fs.isFile(`src/client/{name}/init.client.luau`), name)
	end
	-- Gleiches Licht wie in kunststunde.project.json
	local soll = serde.decode("json", fs.readFile("kunststunde.project.json")).tree.Lighting
	local function gleich(ist, wert, was)
		if type(wert) == "table" then
			assert(math.abs(ist.R - wert[1]) + math.abs(ist.G - wert[2]) + math.abs(ist.B - wert[3]) < 1e-3, was)
		else
			assert(math.abs(ist - wert) < 1e-3, was)
		end
	end
	for _, k in { "Ambient", "OutdoorAmbient" } do
		gleich(licht[k], soll["$properties"][k], k)
	end
	for k, wert in soll.Dunst["$properties"] do
		gleich(licht.Dunst[k], wert, k)
	end
	-- Knopf erst am Ende, über „Noch einmal“, und groß genug für ein flaches Handy (320 hoch)
	local knopf = gui.Heimweg.Lobby
	welt.laufe(1)
	assert(not knopf.Visible and text.Text == "RETOUR AU LOBBY" and prompt.ActionText == "Retour au lobby")
	karte:SetAttribute("Phase", "Ende")
	welt.laufe(5)
	assert(knopf.Visible and knopf.Text == "Retour au lobby")
	assert(-knopf.Position.Y.Offset >= 26 + 58 + 8, "Liegt auf „Noch einmal“")
	assert(-knopf.Position.Y.Offset + knopf.Size.Y.Offset < 320 / 2 and knopf.Size.Y.Offset >= 44)
	knopf.Activated.feuere()
	assert(#welt.befehle == 1)
	ich:SetAttribute("Reise", "lobby")
	welt.laufe(1)
	assert(not knopf.Visible)
	karte:SetAttribute("Phase", "Stunde")
	ich:SetAttribute("Reise", nil)
	welt.laufe(1)
	assert(not knopf.Visible, "In der nächsten Stunde ist der Bildschirm frei")
end
print(
	"Nächte geprüft: Auswahl im Hof, eigene Server, Karten, Widersprüche, Fehler beim Wechsel, Studio und Heimweg."
)
