-- Speichern mit nachgestelltem Speicher: Es darf nie etwas verloren gehen, und das Spiel darf nie darauf warten.
-- Ob Roblox wirklich speichert, prüft das nicht, dafür braucht es das veröffentlichte Spiel.
local r = require("@lune/roblox")
local fs = require("@lune/fs")
local attrappe = require("./attrappe")
local Zettel = require("../src/shared/Zettel")

-- Ein Lager für mehrere Server. verzug: so lange braucht jeder Zugriff. kaputt: "laden", "schreiben" oder nil
local function lager()
	local l = { daten = {}, verzug = 0.2, schreibt = 0, liest = 0 }
	return l
end
local welt = attrappe.neu()
local function server(l)
	local Speicher = welt.lade("src/server/Speicher")
	local s = { warnungen = 0, kaputt = {} }
	local d = {
		warte = welt.task.wait,
		starte = welt.task.spawn,
		uhr = function()
			return welt.zeit
		end,
		warnung = function()
			s.warnungen += 1
		end,
	}
	function d.laden(nr)
		welt.task.wait(l.verzug)
		l.liest += 1
		if s.kaputt.laden then
			error("Dienst nicht erreichbar")
		end
		local wert = l.daten[nr]
		return type(wert) == "table" and table.clone(wert) or wert
	end
	-- Wie bei Roblox: ändert den neuesten Stand in einem Zug, nil bricht ab
	function d.aktualisieren(nr, aendern)
		welt.task.wait(l.verzug)
		if s.kaputt.schreiben then
			error("Dienst nicht erreichbar")
		end
		local neu = aendern(l.daten[nr])
		if neu ~= nil then
			assert(type(neu) == "table")
			l.schreibt += 1
			l.daten[nr] = neu
		end
	end
	s.api = Speicher.neu(d)
	return s
end
local function gleich(stand, zettel, sieg)
	return stand ~= nil
		and table.concat(stand.Zettel or stand.zettel, " ") == zettel
		and (stand.Sieg or stand.sieg or false) == sieg
end
local NR = 4711

-- Neu hier, zwei Zettel, Sieg: Es stehen nur Nummern und der Sieg drin
do
	local l = lager()
	local s, p = server(l), {}
	s.api.kommt(p, NR)
	s.api.zettel(p, 3) -- noch bevor geladen ist
	assert(next(l.daten) == nil and not s.api.hatSieg(p))
	welt.laufe(1)
	assert(gleich(l.daten[NR], "3", false))
	s.api.zettel(p, 1)
	s.api.zettel(p, 1)
	s.api.sieg(p)
	assert(s.api.hatSieg(p))
	welt.laufe(1)
	assert(gleich(l.daten[NR], "1 3", true))
	for name in l.daten[NR] do
		assert(name == "Zettel" or name == "Sieg", "Es wird zu viel gespeichert: " .. name)
	end
	-- Nichts Neues: kein Schreiben
	local vorher = l.schreibt
	s.api.zettel(p, 3)
	s.api.sieg(p)
	welt.laufe(1)
	assert(l.schreibt == vorher)
end
-- Laden scheitert: spielen und lesen geht, geschrieben wird in dieser Sitzung nie, auch wenn der Dienst zurückkommt
do
	local l = lager()
	l.daten[NR] = { Zettel = { 1, 2, 4 }, Sieg = true }
	local s, p = server(l), {}
	s.kaputt.laden = true
	s.api.kommt(p, NR)
	s.api.zettel(p, 7)
	welt.laufe(20)
	assert(l.liest == 3 and s.warnungen == 3, "Es muss mehrmals versucht werden")
	s.kaputt.laden = false
	s.api.zettel(p, 8)
	s.api.sieg(p)
	local seit, sauber = welt.zeit, nil
	welt.task.spawn(function()
		sauber = s.api.sichere(p, 5)
	end)
	assert(sauber == false and welt.zeit == seit, "Die Fahrt zur Lobby darf darauf nicht warten")
	assert(s.api.hatSieg(p), "In der Sitzung gilt der Sieg trotzdem")
	welt.task.spawn(s.api.weg, p)
	welt.laufe(30)
	assert(l.schreibt == 0 and gleich(l.daten[NR], "1 2 4", true), "Unbekannter Stand wurde angefasst")
	-- Nur ein kurzer Aussetzer: Der zweite Versuch klappt, dann wird normal gespeichert
	s.kaputt.laden = true
	local q = {}
	s.api.kommt(q, NR)
	welt.laufe(1)
	s.kaputt.laden = false
	welt.laufe(5)
	s.api.zettel(q, 6)
	welt.laufe(1)
	assert(gleich(l.daten[NR], "1 2 4 6", true))
end
-- Ein Stand, den wir nicht verstehen, bleibt unberührt. Unbekannte Felder und Nummern bleiben erhalten
do
	local l = lager()
	l.daten[1] = "alt"
	l.daten[2] = { Zettel = "kaputt" }
	l.daten[3] = { Zettel = { 2, 12 }, Neues = 5 }
	local s = server(l)
	local a, b, c = {}, {}, {}
	for nr, p in { a, b, c } do
		s.api.kommt(p, nr)
		s.api.zettel(p, 1)
		s.api.sieg(p)
	end
	welt.laufe(3)
	assert(l.daten[1] == "alt" and l.daten[2].Zettel == "kaputt" and l.daten[2].Sieg == nil)
	assert(gleich(l.daten[3], "1 2 12", true) and l.daten[3].Neues == 5)
	-- Kommt der fremde Stand erst nach dem Laden dazu, bricht das Schreiben ab
	l.daten[3] = 17
	s.api.zettel(c, 4)
	welt.laufe(3)
	assert(l.daten[3] == 17)
	assert(s.api.stand(c).klemmt, "Ein abgebrochenes Update muss als Speicherfehler sichtbar sein")
	assert(not s.api.sichere(c, 1), "Unbekanntes Format darf nicht als gespeichert gemeldet werden")
	-- Auch ein späterer Schreibversuch in derselben Sitzung darf den unbekannten Stand nicht anfassen.
	l.daten[3] = { Zettel = { 9 } }
	s.api.zettel(c, 5)
	welt.laufe(3)
	assert(table.concat(l.daten[3].Zettel, " ") == "9")
	welt.laufe(6)
	local heft
	welt.task.spawn(function()
		heft = s.api.heft(c)
	end)
	welt.laufe(2)
	assert(heft and heft.klemmt and heft.ungesichert and s.api.stand(c).klemmt, "Nachlesen hat nichts gespeichert")
end
-- Der Speicher lädt bei der Abreise noch. Ohne erfolgreiches Laden gibt es keine Speicherbestätigung.
do
	local l = lager()
	l.verzug = 5
	local s, p = server(l), {}
	s.api.kommt(p, NR)
	local fertig
	welt.task.spawn(function()
		fertig = s.api.sichere(p, 0.5)
	end)
	welt.laufe(1)
	assert(fertig == false, "Laden darf nicht als erfolgreiche Sicherung gelten")
	welt.laufe(5)
	assert(s.api.sichere(p, 1), "Gelesener, unveränderter Stand muss sicher sein")
end
-- Speichern scheitert: weiterspielen, später nachholen, spätestens beim Verlassen
do
	local l = lager()
	local s, p = server(l), {}
	s.api.kommt(p, NR)
	welt.laufe(1)
	s.kaputt.schreiben = true
	s.api.zettel(p, 2)
	welt.laufe(30)
	assert(s.api.stand(p).klemmt, "Drei fehlgeschlagene Schreibversuche müssen sichtbar sein")
	assert(l.daten[NR] == nil and s.warnungen == 3, "Es darf nicht endlos weiterversucht werden")
	s.kaputt.schreiben = false
	s.api.zettel(p, 5)
	welt.laufe(2)
	assert(not s.api.stand(p).klemmt, "Erst eine bestätigte Sicherung hebt den Schreibfehler auf")
	assert(gleich(l.daten[NR], "2 5", false), "Der erste Zettel ist verloren")
	s.kaputt.schreiben = true
	s.api.sieg(p)
	welt.laufe(30)
	s.kaputt.schreiben = false
	welt.task.spawn(s.api.weg, p)
	welt.laufe(2)
	assert(gleich(l.daten[NR], "2 5", true), "Beim Verlassen wird nicht nachgeholt")
end
-- Zwei Server gleichzeitig mit demselben Spieler: Beide Funde bleiben, egal wer zuletzt schreibt
for _, zuerst in { 1, 2 } do
	local l = lager()
	l.daten[NR] = { Zettel = { 8 } }
	local s = { server(l), server(l) }
	local p = { {}, {} }
	for i = 1, 2 do
		s[i].api.kommt(p[i], NR)
	end
	welt.laufe(1)
	s[zuerst].api.zettel(p[zuerst], 1)
	s[3 - zuerst].api.zettel(p[3 - zuerst], 2)
	s[zuerst].api.sieg(p[zuerst])
	welt.laufe(3)
	assert(gleich(l.daten[NR], "1 2 8", true), "Ein Server hat den anderen überschrieben")
end
-- Serverwechsel in beide Richtungen, auch wenn der Speicher langsam ist
for _, verzug in { 0.2, 1.5, 3 } do
	local l = lager()
	l.verzug = verzug
	-- Spiel: ein Zettel, dann Sieg und sofort zur Lobby
	local spiel, p = server(l), {}
	spiel.api.kommt(p, NR)
	welt.laufe(10)
	spiel.api.zettel(p, 4)
	spiel.api.sieg(p)
	local los
	welt.task.spawn(function()
		spiel.api.sichere(p, 3)
		los = welt.zeit
	end)
	local seit = welt.zeit
	welt.laufe(4)
	assert(los and los - seit <= 3.2, "Die Fahrt wartet zu lange auf den Speicher")
	local lobby, q = server(l), {}
	lobby.api.kommt(q, NR)
	welt.task.spawn(spiel.api.weg, p)
	welt.laufe(12)
	local heft
	welt.task.spawn(function()
		heft = lobby.api.heft(q)
	end)
	welt.laufe(5)
	assert(gleich(heft, "4", true) and not heft.klemmt, `Verzug {verzug}: Das Heft zeigt einen alten Stand`)
	-- Und wieder ins Spiel: Der neue Server kennt den Sieg, der nächste Zettel kommt dazu
	welt.task.spawn(lobby.api.weg, q)
	local zweites, w = server(l), {}
	zweites.api.kommt(w, NR)
	welt.laufe(5)
	assert(zweites.api.hatSieg(w))
	zweites.api.zettel(w, 1)
	welt.laufe(5)
	assert(gleich(l.daten[NR], "1 4", true))
end
-- Die Lobby hat geladen, bevor der Spielserver fertig war: Beim Öffnen wird nachgelesen
do
	local l = lager()
	local lobby, p = server(l), {}
	lobby.api.kommt(p, NR)
	welt.laufe(1)
	l.daten[NR] = { Zettel = { 2, 3 }, Sieg = true }
	welt.laufe(6)
	local heft
	local function lies()
		heft = nil
		welt.task.spawn(function()
			heft = lobby.api.heft(p)
		end)
		welt.laufe(5)
		return heft
	end
	assert(gleich(lies(), "2 3", true))
	-- Klemmt der Speicher später, bleibt das Bekannte stehen
	lobby.kaputt.laden = true
	welt.laufe(6)
	assert(gleich(lies(), "2 3", true) and not heft.klemmt)
	-- Klemmt er von Anfang an, sagt das Heft es. Sobald es wieder geht, zeigt es die Zettel
	local q = {}
	lobby.api.kommt(q, NR)
	p = q
	assert(lies().klemmt and #heft.zettel == 0)
	welt.laufe(10)
	lobby.kaputt.laden = false
	assert(gleich(lies(), "2 3", true) and not heft.klemmt)
end
-- Der Server schließt, während noch etwas offen ist
do
	local l = lager()
	l.verzug = 1
	local s = server(l)
	local leute = {}
	for i = 1, 4 do
		leute[i] = {}
		s.api.kommt(leute[i], i)
	end
	welt.laufe(2)
	for i, p in leute do
		s.api.zettel(p, i)
	end
	welt.task.spawn(s.api.weg, leute[1])
	local fertig
	welt.task.spawn(function()
		s.api.schluss(25)
		fertig = true
	end)
	welt.laufe(3)
	assert(fertig)
	for i = 1, 4 do
		assert(gleich(l.daten[i], tostring(i), false))
	end
end

------------------------------------------------------------------ Die Verbindung zu Roblox, mit nachgestellten Diensten
local function verbunden(studio)
	local w = attrappe.neu()
	local da, weg, zu = {}, {}, nil
	local daten, zugriffe = {}, 0
	w.dienste.Players.PlayerAdded = {
		Connect = function(_, f)
			table.insert(da, f)
		end,
	}
	w.dienste.Players.PlayerRemoving = {
		Connect = function(_, f)
			table.insert(weg, f)
		end,
	}
	w.dienste.RunService.IsStudio = function()
		return studio
	end
	w.dienste.DataStoreService = {
		GetDataStore = function(_, name)
			assert(name == w.lade("src/server/Speicher").NAME)
			return {
				GetAsync = function(_, schluessel, frisch)
					zugriffe += 1
					assert(frisch.UseCache == false)
					return daten[schluessel], "Zusatzangaben"
				end,
				UpdateAsync = function(_, schluessel, aendern)
					zugriffe += 1
					local neu = table.pack(aendern(daten[schluessel], "Zusatzangaben"))
					assert(neu.n == 1)
					daten[schluessel] = neu[1] or daten[schluessel]
				end,
			}
		end,
	}
	w.dienste.BindToClose = function(_, f)
		zu = f
	end
	return w, daten, function()
		return zugriffe
	end, da, weg, function()
		zu()
	end
end
-- Nur bei Rückkehr vom eigenen Spiel liest der Hof nach, selbst ohne Öffnen des Hefts.
do
	local w, daten, zugriffe, da, weg = verbunden(false)
	w.dienste.PlaceId = 77
	local Speicher = w.lade("src/server/Speicher")
	Speicher.start(true)
	local function beitritt(id, quelle, verlassen)
		local p = w.spieler("Spieler" .. id, 0, 0)
		p.UserId = id
		p.GetJoinData = function()
			return { SourcePlaceId = quelle, TeleportData = { Anzahl = 1 } }
		end
		da[1](p)
		if verlassen then
			weg[1](p)
		end
		return p
	end
	local p = beitritt(1, 77)
	beitritt(2, 0)
	beitritt(3, 99)
	beitritt(4, 77, true)
	w.laufe(1)
	assert(zugriffe() == 4 and not Speicher.hatGeschafft(p, "Fabrik"))
	daten.s1 = { Sieg = true } -- der Spielserver ist erst nach Ankunft fertig
	w.laufe(15)
	assert(Speicher.hatGeschafft(p, "Fabrik") and zugriffe() == 5, "Genau eine frische Prüfung für den Rückkehrer")
	w.laufe(70)
	assert(zugriffe() == 5, "Kein dauerhaftes Polling")
end
do
	local w, daten, _, da, weg, zu = verbunden(false)
	local p = w.spieler("Geheimer Name", 0, 0)
	p.UserId = 99
	local Speicher = w.lade("src/server/Speicher")
	Speicher.start()
	-- Ein echter Zettel aus server/Zettel.luau, von einem gelesen: Der andere bekommt ihn nicht geschenkt
	local q = w.spieler("Zweiter", 0, 0)
	q.UserId = 100
	da[1](q)
	local karte = w.neu("Model", { Name = "Fabrik" })
	karte.Parent = w.workspace
	local lies = {}
	w.lade("src/server/Duo").an = function() end
	w.lade("src/server/Zettel").start({
		map = karte,
		prompt = function(_, _, _, fn)
			table.insert(lies, fn)
		end,
	})
	lies[2](p)
	w.laufe(1)
	assert(gleich(daten.s99, "2", false) and daten.s100 == nil, "Nur eigene gelesene Zettel zählen")
	assert(karte:GetAttribute("Zettel") == 1)
	for schluessel, wert in daten do
		assert(not string.find(schluessel, "Name") and wert.Name == nil)
	end
	w.task.spawn(weg[1], p)
	w.task.spawn(zu)
	w.laufe(1)
	-- Am Aushang in der Lobby: Jeder bekommt nur sein eigenes Heft, auch bei doppeltem Antippen
	local lobby = w.neu("Model", { Name = "Lobby" })
	lobby.Parent = w.workspace
	w.neu("Part", { Name = "Zettel" }).Parent = lobby
	da[1](p)
	w.lade("src/server/Heft").start()
	local griff = lobby.Zettel.Heftgriff
	local vorher = #w.gesendet
	griff.Triggered.feuere(p)
	griff.Triggered.feuere(q)
	w.laufe(6)
	assert(#w.gesendet == vorher + 2)
	for _, g in w.gesendet do
		if g.name == "Heft" then
			assert(gleich(g.daten, g.p == p and "2" or "", false))
		end
	end
end
do
	-- In Studio nie an echte Spielstände. Dort gilt der Stand bis zum Beenden
	local w, daten, zugriffe = verbunden(true)
	local p = w.spieler("A", 0, 0)
	p.UserId = 1
	local Speicher = w.lade("src/server/Speicher")
	Speicher.start()
	Speicher.zettel(p, 1)
	Speicher.sieg(p)
	w.laufe(1)
	assert(zugriffe() == 0 and next(daten) == nil, "Studio fasst echte Spielstände an")
	assert(gleich(Speicher.heft(p), "1", true))
end
-- Der Start in init.server.luau: vor der Lobby, damit auch dort geladen wird
local start = fs.readFile("src/server/init.server.luau")
assert(string.find(start, "Speicher%).start") < string.find(start, 'if art == "Lobby"'))
-- In der echten Lobby gibt es genau einen Aushang dafür, und man kommt nah genug heran
do
	local g = require("./gelaende")
	local modell = r.deserializeModel(fs.readFile("karte/Lobby.rbxm"))[1]
	local aushang, startpunkt = {}, nil
	for _, o in modell:GetDescendants() do
		if o.Name == "Zettel" then
			table.insert(aushang, o)
		end
		startpunkt = startpunkt or o:IsA("SpawnLocation") and o.CFrame.Position
	end
	assert(#aushang == 1 and aushang[1]:IsA("BasePart"))
	local ort = aushang[1].CFrame.Position
	local wege = g.laufen(g.spalten(g.teile(modell), 1), startpunkt, 5.5)
	assert(wege.bei(ort.X, ort.Z + 4, 0, 2), "Vor dem Aushang kann niemand stehen")
end
assert(#Zettel == 8)
print("Speicher: Laden und Schreiben gestört, zwei Server, Serverwechsel, Schließen und Studio nachgestellt.")
