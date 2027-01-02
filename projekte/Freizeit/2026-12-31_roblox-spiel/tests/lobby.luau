-- Prüft die Lobby: Regeln der Aufzüge, Wechsel zwischen den Servern, Pause nach der Runde, Karte und Texte.
-- Roblox ist hier nachgebaut, die Uhr läuft künstlich. Den echten Wechsel prüft nur ein Test auf dem Handy.
-- Start: lune run tests/lobby
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local r = require("@lune/roblox")
local regeln = require("../src/shared/Portalregeln")
local Sprache = require("../src/shared/Sprache")
local stufen = require("../src/shared/Schwierigkeit")
local cfg = require("../src/shared/Level/Fabrik")

-- Lädt ein Modul aus dem Spiel und gibt ihm nachgebaute Dienste
local function lade(pfad, umgebung)
	return luau.load(luau.compile(fs.readFile(pfad)), { debugName = pfad, environment = umgebung or {} })()
end

-- Die echten Nächte und eine Fassung, in der alle offen sind (für die Regeln, die für jeden Aufzug gelten)
local Naechte = require("../src/shared/Naechte")
local AlleOffen = lade("src/shared/Naechte.luau")
for _, nacht in AlleOffen.LISTE do
	nacht.offen = true
end

------------------------------------------------------------------ Künstliche Uhr
local jetzt, plan = 0, {}
local function spaeter(dauer, f, ...)
	table.insert(plan, { zeit = jetzt + dauer, f = f, werte = { ... } })
end
local function vor(sekunden)
	local ziel = jetzt + sekunden
	while true do
		local nr
		for i, e in plan do
			if e.zeit <= ziel + 1e-6 and (not nr or e.zeit < plan[nr].zeit - 1e-9) then
				nr = i
			end
		end
		if not nr then
			break
		end
		local e = table.remove(plan, nr)
		jetzt = math.max(jetzt, e.zeit)
		e.f(table.unpack(e.werte))
	end
	jetzt = ziel
end
local function starte(f, ...)
	local faden = coroutine.create(f)
	local function weiter(...)
		local ok, fehler = coroutine.resume(faden, ...)
		assert(ok, fehler)
	end
	weiter(...)
	return faden
end
local task = {
	delay = spaeter,
	wait = function(dauer)
		local faden = coroutine.running()
		spaeter(dauer or 0.03, function()
			local ok, fehler = coroutine.resume(faden)
			assert(ok, fehler)
		end)
		coroutine.yield()
	end,
	spawn = starte,
}
local os = {
	clock = function()
		return jetzt
	end,
}

------------------------------------------------------------------ Regeln der Aufzüge
local function rest(s, i)
	return s[i].ende and s[i].ende - jetzt
end
do
	local s = regeln.neu()
	assert(#s == 4 and #regeln.schritt(s, 0, {}) == 0 and s[1].ende == nil, "Leere Aufzüge stehen still")
	regeln.schritt(s, 0, { { "a" } })
	assert(rest(s, 1) == 30, "Allein 30 Sekunden")
	assert(#regeln.schritt(s, 29.9, { { "a" } }) == 0)
	local ab = regeln.schritt(s, 30, { { "a" } })
	assert(#ab == 1 and ab[1].portal == 1 and #ab[1].gruppe == 1 and s[1].ende == nil, "Allein nach 30 s los")

	s = regeln.neu()
	regeln.schritt(s, 0, { {}, { "a" } })
	regeln.schritt(s, 5, { {}, { "a", "b" } })
	assert(s[2].ende == 15, "Zu zweit 10 Sekunden")
	regeln.schritt(s, 8, { {}, { "a", "b", "c" } })
	assert(s[2].ende == 15, "Wer dazukommt, verlängert nicht")
	regeln.schritt(s, 9, { {}, { "a", "b", "c", "d" } })
	assert(s[2].ende == 14, "Zu viert 5 Sekunden")
	regeln.schritt(s, 10, { {}, { "e", "a", "b", "c", "d" } })
	assert(#s[2].dabei == 4 and s[2].voll[1] == "e" and s[2].ende == 14, "Der Fünfte hat keinen Platz")
	regeln.schritt(s, 11, { {}, { "e", "a", "b", "c" } })
	assert(#s[2].dabei == 4 and table.find(s[2].dabei, "e") and #s[2].voll == 0, "Der Fünfte rückt nach")

	-- Kurz vor der Abfahrt kommt jemand dazu: Es bleibt bei der früheren Zeit
	s = regeln.neu()
	regeln.schritt(s, 0, { { "a" } })
	regeln.schritt(s, 28, { { "a", "b" } })
	assert(s[1].ende == 30)
	assert(#regeln.schritt(s, 30, { { "a", "b" } })[1].gruppe == 2)
	-- Einer steigt aus: Der andere fährt nicht plötzlich allein los
	s = regeln.neu()
	regeln.schritt(s, 0, { { "a", "b" } })
	assert(#regeln.schritt(s, 10, { { "a" } }) == 0 and s[1].ende == 40, "Aussteigen startet die Zeit neu")
	regeln.schritt(s, 12, {})
	assert(s[1].ende == nil and #s[1].dabei == 0, "Leerer Aufzug beginnt von vorn")
	-- Aussteigen im letzten Augenblick: Er fährt ohne den, der draußen steht
	local knapp = regeln.neu()
	regeln.schritt(knapp, 0, { { "a", "b" } })
	assert(#regeln.schritt(knapp, 9.9, { { "a" } }) == 0 and knapp[1].ende > 30, "Zu zweit, einer springt ab")
	regeln.schritt(knapp, 20, { { "a" } })
	assert(#regeln.schritt(knapp, 39.9, { {} }) == 0 and knapp[1].ende == nil, "Allein und noch ausgestiegen")
	-- Nach der Abfahrt ist er kurz unterwegs. Wer wartet, kommt danach als Erster hinein
	local weg = regeln.neu(5)
	assert(#weg == 5)
	regeln.schritt(weg, 0, { [5] = { "a", "b", "c", "d" } })
	assert(#regeln.schritt(weg, 5, { [5] = { "a", "b", "c", "d", "e" } })[1].gruppe == 4)
	assert(weg[5].zurueck == 5 + regeln.RUECKKEHR and regeln.RUECKKEHR <= 5, "Die Wartezeit ist kurz")
	regeln.schritt(weg, 6, { [5] = { "e" } })
	assert(#weg[5].dabei == 0 and weg[5].voll[1] == "e" and not weg[5].ende, "Unterwegs steigt niemand ein")
	regeln.schritt(weg, 8, { [5] = { "f", "g", "h", "i", "e" } })
	regeln.schritt(weg, 9, { [5] = { "f", "g", "h", "i", "e" } })
	assert(#weg[5].dabei == 4 and weg[5].dabei[1] == "e" and #weg[5].voll == 1 and not weg[5].zurueck)
	regeln.schritt(s, 13, { { "a" } })
	assert(s[1].ende == 43)
	-- Zwei Aufzüge gleichzeitig
	s = regeln.neu()
	regeln.schritt(s, 0, { { "a", "b" }, { "c", "d" } })
	assert(#regeln.schritt(s, 10, { { "a", "b" }, { "c", "d" } }) == 2)
	assert(regeln.imFeld(3.9, 0, 4, 4, false) and not regeln.imFeld(4.5, 0, 4, 4, false))
	assert(regeln.imFeld(4.5, 0, 4, 4, true) and not regeln.imFeld(5.3, 0, 4, 4, true), "Etwas Wackeln ist erlaubt")
end

------------------------------------------------------------------ Lobby oder Spiel?
local Betriebsart = lade("src/server/Betriebsart.luau")
assert(Betriebsart.STUDIO == "Lobby")
assert(Betriebsart.bestimme(false, "", 0, "Spiel") == "Lobby", "Öffentlicher Server ist die Lobby")
assert(Betriebsart.bestimme(false, "abc", 0, "Lobby") == "Spiel", "Server der Gruppe ist das Spiel")
assert(Betriebsart.bestimme(false, "abc", 77, "Spiel") == "Lobby", "Gekaufter privater Server ist eine Lobby")
assert(Betriebsart.bestimme(true, "", 0, "Lobby") == "Lobby" and Betriebsart.bestimme(true, "", 0, "Spiel") == "Spiel")
assert(Betriebsart.bestimme(true, "abc", 0, "Lobby") == "Lobby", "In Studio zählt der Schalter")

------------------------------------------------------------------ Nachgebaute Spieler
local spieler = {}
local ereignisse = { PlayerAdded = {}, PlayerRemoving = {} }
local function signal(name)
	return {
		Connect = function(_, f)
			table.insert(ereignisse[name], f)
		end,
	}
end
local players = {
	GetPlayers = function()
		return table.clone(spieler)
	end,
	PlayerAdded = signal("PlayerAdded"),
	PlayerRemoving = signal("PlayerRemoving"),
}
local function mensch(nummer, werte, daten)
	local p = { UserId = nummer, Parent = players, werte = werte or {} }
	function p.GetAttribute(_, k)
		return p.werte[k]
	end
	function p.SetAttribute(_, k, v)
		p.werte[k] = v
	end
	function p.GetJoinData()
		return { TeleportData = daten }
	end
	local wurzel = { Position = r.Vector3.new(0, 3, 800) }
	p.Character = {
		PrimaryPart = wurzel,
		FindFirstChildOfClass = function()
			return { Health = 100 }
		end,
		PivotTo = function(_, wohin)
			wurzel.Position = wohin.Position
		end,
	}
	table.insert(spieler, p)
	for _, f in ereignisse.PlayerAdded do
		f(p)
	end
	return p
end
local function geht(p)
	p.Parent = nil
	table.remove(spieler, table.find(spieler, p))
	for _, f in ereignisse.PlayerRemoving do
		f(p)
	end
end
local function leeren()
	spieler, plan = {}, {}
	ereignisse.PlayerAdded, ereignisse.PlayerRemoving = {}, {}
end

------------------------------------------------------------------ Mitgebrachte Daten (fälschbar)
local function reisedaten(naechte)
	return lade("src/server/Reisedaten.luau", {
		game = {
			GetService = function()
				return {
					WaitForChild = function(_, name)
						assert(name == "Shared")
						return {
							WaitForChild = function(_, k)
								return k
							end,
						}
					end,
				}
			end,
		},
		require = function(name)
			assert(name == "Naechte")
			return naechte
		end,
	})
end
local Reisedaten = reisedaten(Naechte)
do
	local a, b = mensch(11, { Sprache = "de" }), mensch(22, { Sprache = "fr" })
	local daten = Reisedaten.packen({ a, b })
	local s, n = Reisedaten.lesen(daten, 22)
	assert(s == "fr" and n == 2 and Reisedaten.lesen(daten, 11) == "de")
	assert(Reisedaten.lesen(daten, 33) == nil, "Fremde bekommen das Sprachfenster")
	assert(Reisedaten.packen({ mensch(1, { Sprache = "xx" }) }).Sprachen["1"] == nil)
	for _, boese in
		{
			false,
			"de",
			5,
			{},
			{ Sprachen = "de", Anzahl = "4" },
			{ Sprachen = { ["7"] = { "de" } }, Anzahl = 99 },
			{ Sprachen = { ["7"] = "en" }, Anzahl = 1.5 },
			{ Sprachen = { ["7"] = true }, Anzahl = -3 },
			{ Anzahl = 0 / 0 },
			{ Anzahl = math.huge },
		}
	do
		local sprache, anzahl = Reisedaten.lesen(boese, 7)
		assert(sprache == nil and anzahl == 1, "Gefälschte Daten müssen abgelehnt werden")
	end
	assert(select(2, Reisedaten.lesen(nil, 7)) == 1)
	-- Die Nacht: nur bekannte und offene, alles andere führt in die Fabrik
	local function nacht(wert)
		return (select(3, Reisedaten.lesen({ Anzahl = 1, Nacht = wert }, 7)))
	end
	for _, n in Naechte.LISTE do
		assert(nacht(n.schluessel) == (n.offen and n.schluessel or "Fabrik"), n.schluessel)
		assert(Reisedaten.packen({ a }, n.schluessel).Nacht == n.schluessel)
	end
	for _, boese in { "fabrik", "", "Lobby", "../Kirmes", 2, 5, true, { "Kunststunde" }, 0 / 0 } do
		assert(nacht(boese) == "Fabrik", "Gefälschte Nacht")
	end
	assert(nacht(nil) == "Fabrik" and select(3, Reisedaten.lesen("x", 7)) == "Fabrik")
	assert(Naechte.pruefe(nil).schluessel == "Fabrik" and Naechte.finde(Naechte.STANDARD).offen)
	-- Die Schwierigkeit reist mit, nur bekannte Stufen zählen
	assert(select(4, Reisedaten.lesen(Reisedaten.packen({ a }, "Fabrik", "Schwer"), 11)) == "Schwer")
	for _, wert in { "schwer", "Albtraum", 3, true, {} } do
		assert(stufen.pruefe(select(4, Reisedaten.lesen({ Anzahl = 1, Stufe = wert }, 7))) == nil)
	end
	assert(not Reisedaten.bereit(nil, 100, 0, 1) and not Reisedaten.bereit(0, 24, 1, 2))
	assert(Reisedaten.bereit(0, 1, 2, 2) and Reisedaten.bereit(0, 25, 1, 2) and not Reisedaten.bereit(0, 25, 0, 2))
	leeren()
end

------------------------------------------------------------------ Wechsel mit Fehlern
local Reise = lade("src/server/Reise.luau", {
	script = { Parent = { Reisedaten = "Reisedaten" } },
	require = function()
		return Reisedaten
	end,
})
local function reisebuero(teleport)
	leeren()
	local b = { versuche = {}, server = {}, daten = {}, kennung = {}, zaehler = 0 }
	b.api = Reise.neu({
		da = function(p)
			return p.Parent == players
		end,
		nummer = function()
			b.zaehler += 1
			return "server" .. b.zaehler
		end,
		melde = function(p, z)
			p:SetAttribute("Reise", z)
		end,
		spaeter = spaeter,
		warnung = function() end,
		teleport = function(liste, reise, kennung)
			table.insert(b.versuche, liste)
			table.insert(b.daten, reise.daten)
			table.insert(b.kennung, kennung)
			table.insert(b.server, reise.server or "öffentlich")
			teleport(liste, reise)
		end,
	})
	table.insert(ereignisse.PlayerRemoving, b.api.weg)
	return b
end
do
	-- Klappt sofort
	local b = reisebuero(function(liste)
		for _, p in liste do
			geht(p)
		end
	end)
	local a, c = mensch(1), mensch(2)
	b.api.schicke({ a, c }, "Spiel")
	assert(a.werte.Reise == "los" and #b.versuche == 0, "Erst wird es schwarz, dann geht es los")
	vor(60)
	assert(#b.versuche == 1 and #b.versuche[1] == 2 and not b.api.unterwegs(a))
	assert(a.werte.Reise == "los")

	-- Roblox wirft jedes Mal einen Fehler: dreimal versuchen, dann aufgeben
	b = reisebuero(function()
		error("kaputt")
	end)
	a, c = mensch(1), mensch(2)
	b.api.schicke({ a, c }, "Spiel")
	vor(2)
	assert(a.werte.Reise == "nochmal")
	vor(20)
	assert(#b.versuche == 3 and a.werte.Reise == "fehler" and c.werte.Reise == "fehler")
	assert(not b.api.unterwegs(a) and not b.api.unterwegs(c), "Beide dürfen wieder mitspielen")
	assert(b.server[1] == b.server[2] and b.server[2] == b.server[3], "Alle Versuche führen zum selben Server")
	-- Danach geht es von vorn, und die alte Notbremse stört die neue Reise nicht
	vor(15)
	b.api.schicke({ a }, "Lobby")
	assert(a.werte.Reise == "lobby")
	vor(10)
	assert(b.server[4] == "öffentlich")

	-- Nur einer der Gruppe scheitert: Er kommt allein auf denselben Server nach
	b = reisebuero(function(liste)
		geht(liste[1])
	end)
	a, c = mensch(1), mensch(2)
	b.api.schicke({ a, c }, "Spiel")
	vor(2)
	b.api.fehlschlag(c, "Failure", b.kennung[1])
	b.api.fehlschlag(c, "Failure", b.kennung[1]) -- doppelte Meldung zählt nur einmal
	b.api.fehlschlag(a, "Failure", b.kennung[1]) -- ist schon weg
	vor(4)
	assert(#b.versuche == 2 and #b.versuche[2] == 1 and b.versuche[2][1] == c and b.server[1] == b.server[2])

	-- Andrang bei Roblox: länger warten. „IsTeleporting“ ist kein Fehler.
	b = reisebuero(function() end)
	a = mensch(1)
	b.api.schicke({ a }, "Spiel")
	vor(2)
	b.api.fehlschlag(a, "IsTeleporting", b.kennung[1])
	assert(a.werte.Reise == "los")
	b.api.fehlschlag(a, "Flooded", b.kennung[1])
	vor(10)
	assert(#b.versuche == 1)
	vor(6)
	assert(#b.versuche == 2)
	-- Roblox meldet gar nichts: Notbremse
	vor(45)
	assert(a.werte.Reise == "fehler" and not b.api.unterwegs(a), "Niemand bleibt im Schwarzen hängen")

	-- Jemand verlässt das Spiel vor der Abfahrt
	b = reisebuero(function() end)
	a, c = mensch(1), mensch(2)
	b.api.schicke({ a, c }, "Spiel")
	geht(a)
	vor(2)
	assert(#b.versuche == 1 and #b.versuche[1] == 1 and b.versuche[1][1] == c)
	assert(
		b.daten[1].Anzahl == 1,
		"Wer vor dem ersten Wechsel geht, darf am Ziel nicht 25 Sekunden Wartezeit auslösen"
	)
	-- Bei einem Wiederholungsversuch bleibt die ursprüngliche Reisegruppe zusammen.
	b = reisebuero(function() end)
	a, c = mensch(1), mensch(2)
	b.api.schicke({ a, c }, "Spiel", "Kirmes", "Schwer", function(liste)
		return table.find(liste, a) ~= nil -- der Gastgeber reist zuerst
	end)
	vor(2)
	geht(a)
	b.api.fehlschlag(c, "Failure", b.kennung[1])
	vor(4)
	assert(b.daten[1].Anzahl == 2 and b.daten[2] == b.daten[1] and b.daten[2].Stufe == "Schwer")
	-- Alle weg: kein Versuch
	b = reisebuero(function() end)
	a = mensch(1)
	b.api.schicke({ a }, "Spiel")
	geht(a)
	vor(60)
	assert(#b.versuche == 0)
	leeren()
end

------------------------------------------------------------------ Die echte Schleife der Lobby
local lobbyModell = r.deserializeModel(fs.readFile("karte/Lobby.rbxm"))[1]
local function attribute()
	local a = {}
	return {
		werte = a,
		SetAttribute = function(_, k, v)
			a[k] = v
		end,
		WaitForChild = function(_, k)
			return k == "Shared" and {
				WaitForChild = function(_, name)
					return name
				end,
			} or nil
		end,
	}
end
do
	leeren()
	local geschickt, unterwegs, fabrikWeg = {}, {}, false
	local wohin = {}
	local karten = {
		Lobby = lobbyModell,
		Fabrik = {
			GetDescendants = function()
				return {}
			end,
			Destroy = function()
				fabrikWeg = true
			end,
		},
	}
	local module = {
		Portalregeln = regeln,
		Naechte = AlleOffen,
		Reise = {
			unterwegs = function(p)
				return unterwegs[p]
			end,
			schicke = function(gruppe, ziel, nacht, stufe)
				assert(ziel == "Spiel" and stufe == "Mittel", "Die gewählte Stufe fährt nicht mit")
				table.insert(geschickt, gruppe)
				table.insert(wohin, nacht)
				for _, p in gruppe do
					unterwegs[p] = true
				end
			end,
		},
		Ausstattung = { laden = function() end },
		Speicher = {
			stand = function()
				return {
					geschafft = { Fabrik = true, Kirmes = true, Nachsitzen = true, Puppenhaus = true },
					stuecke = { Fabrik = true },
					sieg = true,
					klemmt = false,
					laedt = false,
				}
			end,
		},
		Stufenwahl = {
			fuer = function(gruppe)
				assert(#gruppe > 0)
				return "Mittel"
			end,
		},
	}
	local dienste = { Players = players, ReplicatedStorage = attribute() }
	local Lobby = lade("src/server/Lobby.luau", {
		game = {
			GetService = function(_, name)
				return dienste[name]
			end,
		},
		workspace = {
			WaitForChild = function(_, name)
				return karten[name]
			end,
			GetServerTimeNow = function()
				return jetzt
			end,
		},
		script = {
			Parent = { Reise = "Reise", Ausstattung = "Ausstattung", Speicher = "Speicher", Stufenwahl = "Stufenwahl" },
		},
		require = function(name)
			return assert(module[name], name)
		end,
		task = task,
		Vector3 = r.Vector3,
		CFrame = r.CFrame,
	})
	local feld = {}
	for _, o in lobbyModell:GetDescendants() do
		local nr = o:GetAttribute("Portal")
		if nr then
			feld[nr] = o.CFrame.Position
		end
	end
	local a, b, c = mensch(1, { Sprache = "de" }), mensch(2, { Sprache = "fr" }), mensch(3)
	starte(Lobby.start, false)
	assert(fabrikWeg, "Die Fabrik wird in der Lobby nicht gebraucht")
	local function stelle(p, wo)
		p.Character.PrimaryPart.Position = wo
	end
	vor(1)
	assert(a.werte.Portal == nil and lobbyModell:GetAttribute("Zahl1") == 0)
	stelle(a, feld[2] + r.Vector3.new(0, 12, 0)) -- auf dem Dach, nicht in der Kabine
	vor(1)
	assert(a.werte.Portal == nil and lobbyModell:GetAttribute("Zahl2") == 0, "Auf dem Dach zählt niemand mit")
	stelle(a, feld[2] + r.Vector3.new(0, 4, 0)) -- auch beim Springen innerhalb der Kabine
	stelle(c, feld[2]) -- hat noch keine Sprache gewählt und zählt deshalb nicht
	vor(1)
	assert(a.werte.Portal == 2 and c.werte.Portal == nil and lobbyModell:GetAttribute("Zahl2") == 1)
	local bis = lobbyModell:GetAttribute("Ende2") - jetzt
	assert(bis > 28 and bis <= 30)
	stelle(b, feld[2])
	vor(1)
	bis = lobbyModell:GetAttribute("Ende2") - jetzt
	assert(bis > 8 and bis <= 10 and b.werte.Portal == 2)
	-- Einer verlässt den Server mitten im Countdown
	geht(b)
	vor(1)
	assert(lobbyModell:GetAttribute("Zahl2") == 1 and lobbyModell:GetAttribute("Ende2") - jetzt > 28)
	vor(28)
	assert(#geschickt == 0)
	vor(2)
	assert(#geschickt == 1 and #geschickt[1] == 1 and geschickt[1][1] == a)
	assert(wohin[1] == AlleOffen.LISTE[2].schluessel, "Jeder Aufzug fährt in seine eigene Nacht")
	assert(lobbyModell:GetAttribute("Zurueck2") > jetzt, "Die Anzeige weiß, wann er wieder da ist")
	vor(1)
	assert(a.werte.Portal == nil and lobbyModell:GetAttribute("Zahl2") == 0 and #geschickt == 1)
	-- Wechsel gescheitert: Er steht wieder auf dem Hof und kann es noch einmal versuchen
	unterwegs[a] = nil
	a.werte.Reise = "fehler"
	vor(1)
	assert((a.Character.PrimaryPart.Position - feld[2]).Magnitude > 8, "Nach einem Fehler raus aus dem Aufzug")
	a.werte.Reise = nil
	stelle(a, feld[3])
	vor(1)
	assert(a.werte.Portal == 3)
	-- Wer herunterfällt, kommt zurück. Tote und fehlende Figuren stören nicht.
	stelle(a, r.Vector3.new(0, -80, 800))
	a.Character.PrimaryPart.AssemblyLinearVelocity = nil
	vor(1)
	assert(a.Character.PrimaryPart.Position.Y > 0 and a.werte.Portal == nil)
	a.Character = nil
	vor(1)
	leeren()
end

------------------------------------------------------------------ Die echten Nächte: geschlossen bleibt geschlossen
do
	leeren()
	lobbyModell = r.deserializeModel(fs.readFile("karte/Lobby.rbxm"))[1]
	local geschickt = {}
	local unterwegs = {}
	local module = {
		Portalregeln = regeln,
		Naechte = Naechte,
		Reise = {
			unterwegs = function(p)
				return unterwegs[p]
			end,
			schicke = function(gruppe, ziel, nacht)
				assert(ziel == "Spiel" and Naechte.finde(nacht).offen)
				table.insert(geschickt, { nacht = nacht, gruppe = gruppe })
				for _, p in gruppe do
					unterwegs[p] = true
				end
			end,
		},
		Ausstattung = { laden = function() end },
		Speicher = {
			stand = function()
				return { geschafft = {}, stuecke = {}, sieg = false, klemmt = false, laedt = false }
			end,
		},
		Stufenwahl = {
			fuer = function()
				return "Leicht"
			end,
		},
	}
	local dienste = { Players = players, ReplicatedStorage = attribute() }
	local karten = {
		Lobby = lobbyModell,
		Fabrik = {
			GetDescendants = function()
				return {}
			end,
			Destroy = function() end,
		},
	}
	local Lobby = lade("src/server/Lobby.luau", {
		game = {
			GetService = function(_, name)
				return dienste[name]
			end,
		},
		workspace = {
			WaitForChild = function(_, name)
				return karten[name]
			end,
			GetServerTimeNow = function()
				return jetzt
			end,
		},
		script = {
			Parent = { Reise = "Reise", Ausstattung = "Ausstattung", Speicher = "Speicher", Stufenwahl = "Stufenwahl" },
		},
		require = function(name)
			return assert(module[name], name)
		end,
		task = task,
		Vector3 = r.Vector3,
		CFrame = r.CFrame,
	})
	local feld = {}
	for _, o in lobbyModell:GetDescendants() do
		local nr = o:GetAttribute("Portal")
		if nr then
			feld[nr] = o.CFrame.Position
		end
	end
	starte(Lobby.start, false)
	local leute = {}
	for nr in Naechte.LISTE do
		leute[nr] = mensch(nr, { Sprache = "de" })
		leute[nr].Character.PrimaryPart.Position = feld[nr] or r.Vector3.new(0, 3, 800)
	end
	local zweiter = mensch(20, { Sprache = "fr" })
	zweiter.Character.PrimaryPart.Position = feld[1]
	vor(1)
	-- Alle sind neu: Auch eine offene Nacht nimmt sie erst mit, wenn die davor geschafft ist
	local function darf(nr)
		return Naechte.LISTE[nr].offen and Naechte.fehlt(nr, {}) == nil
	end
	for nr, n in Naechte.LISTE do
		local p = leute[nr]
		assert(p.werte.Portal == (darf(nr) and nr or nil) and p.werte.PortalVoll == nil, n.name)
	end
	vor(60)
	-- Fabrik und Testtür sind gleichzeitig losgefahren, jede Gruppe für sich. Sonst niemand
	local offen = 0
	for nr, n in Naechte.LISTE do
		if darf(nr) then
			offen += 1
		end
		for _, g in geschickt do
			assert((g.nacht == n.schluessel) == (table.find(g.gruppe, leute[nr]) ~= nil), n.name)
		end
	end
	assert(#geschickt == offen, `{#geschickt} Abfahrten`)
	for _, g in geschickt do
		assert(#g.gruppe == (g.nacht == "Fabrik" and 2 or 1))
	end
	leeren()
end

------------------------------------------------------------------ Ankunft: auf die Gruppe warten
local function ankunft()
	leeren()
	local lager = attribute()
	local dienste = { Players = players, ReplicatedStorage = lager }
	return lade("src/server/Ankunft.luau", {
		game = {
			GetService = function(_, name)
				return dienste[name]
			end,
		},
		script = { Parent = { Reisedaten = 1 } },
		require = function(name)
			return name == "Schwierigkeit" and stufen or Reisedaten
		end,
		task = task,
		os = os,
	}),
		lager
end
do
	local function warte(A)
		local stand = {}
		starte(function()
			A.start()
			A.halten()
			A.warte()
			stand.los = jetzt
		end)
		return stand
	end
	local zuZweit = { Sprachen = { ["1"] = "de", ["2"] = "fr" }, Anzahl = 2, Stufe = "Mittel" }
	-- Beide kommen an
	local A, lager = ankunft()
	local stand = warte(A)
	vor(40)
	assert(not stand.los, "Ohne Spieler beginnt nichts")
	local a = mensch(1, {}, zuZweit)
	vor(3)
	assert(not stand.los and a.werte.Reise == "wartet" and a.werte.Angekommen and a.werte.Sprache == "de")
	assert(lager.werte.GruppeDa == 1 and lager.werte.GruppeSoll == 2)
	local b = mensch(2, {}, zuZweit)
	vor(3)
	assert(stand.los and a.werte.Reise == nil and b.werte.Reise == nil and b.werte.Sprache == "fr")
	-- Ein Nachzügler sieht kein Wartebild mehr
	local spaet = mensch(3, {}, { Anzahl = 1, Stufe = "Schwer" })
	assert(A.stufe() == "Mittel", "Ein Nachzügler darf die Stufe nicht ändern")
	assert(spaet.werte.Reise == nil and spaet.werte.Angekommen and spaet.werte.Sprache == nil)
	-- Einer kommt nie an: nach 25 Sekunden trotzdem los
	A = ankunft()
	stand = warte(A)
	a = mensch(1, {}, zuZweit)
	local seit = jetzt
	vor(24)
	assert(not stand.los)
	vor(3)
	assert(stand.los and stand.los - seit < 25.5 and a.werte.Reise == nil)
	-- Der Erste geht wieder: Der Nächste bekommt die volle Wartezeit
	A = ankunft()
	stand = warte(A)
	a = mensch(1, {}, zuZweit)
	vor(20)
	geht(a)
	vor(1)
	mensch(2, {}, zuZweit)
	vor(20)
	assert(not stand.los)
	vor(6)
	assert(stand.los)
	leeren()
end

------------------------------------------------------------------ Nach der Runde
do
	leeren()
	local gewaehlt
	local abgereist = {}
	local gesichert = {}
	local lager = { SetAttribute = function() end }
	local dienste = { Players = players, ReplicatedStorage = lager }
	local Nachrunde = lade("src/server/Nachrunde.luau", {
		game = {
			GetService = function(_, name)
				return dienste[name]
			end,
		},
		Instance = {
			new = function()
				return {
					OnServerEvent = {
						Connect = function(_, f)
							gewaehlt = f
						end,
					},
				}
			end,
		},
		script = { Parent = { Reise = 1 } },
		require = function()
			return {
				hatSieg = function()
					return false
				end,
				sichere = function(p)
					table.insert(gesichert, p)
				end,
				schicke = function(liste, ziel)
					assert(ziel == "Lobby" and #liste == 1)
					assert(gesichert[#gesichert] == liste[1], "Vor der Fahrt muss gespeichert werden")
					table.insert(abgereist, liste[1])
				end,
				unterwegs = function(p)
					return p.werte.Reise == "lobby"
				end,
			}
		end,
		task = task,
		os = os,
	})
	assert(Nachrunde.weiter(0, 22, {}), "Niemand mehr da")
	local function pause()
		local stand, seit = {}, jetzt
		starte(function()
			Nachrunde.warten(cfg.Pause)
			stand.nach = jetzt - seit
		end)
		return stand
	end
	local a, b = mensch(1), mensch(2)
	local stand = pause()
	vor(cfg.Pause - 1)
	assert(not stand.nach)
	vor(2)
	assert(stand.nach, "Ohne Wahl geht es weiter")
	gewaehlt(a, "Lobby")
	assert(#abgereist == 0, "Während der Runde zählt keine Wahl")
	stand = pause()
	gewaehlt(a, "Nochmal")
	gewaehlt(b, "Unsinn")
	vor(3)
	assert(not stand.nach)
	gewaehlt(b, "Lobby")
	gewaehlt(b, "Lobby") -- doppelt getippt
	vor(1)
	assert(#abgereist == 1 and abgereist[1] == b and not stand.nach, "Erst ist der Abreisende weg")
	geht(b)
	vor(1)
	assert(stand.nach and stand.nach < 6, "Alle haben gewählt: sofort weiter")
	-- Wechsel klappt nicht: Er spielt weiter mit
	b = mensch(2)
	stand = pause()
	gewaehlt(a, "Nochmal")
	gewaehlt(b, "Lobby")
	vor(4)
	b.werte.Reise = "fehler"
	vor(1)
	assert(stand.nach and stand.nach < 6)
	-- Wechsel hängt: Die anderen warten nicht ewig
	b.werte.Reise = nil
	stand = pause()
	gewaehlt(a, "Nochmal")
	gewaehlt(b, "Lobby")
	vor(cfg.Pause + 9)
	assert(stand.nach)
	leeren()
end

------------------------------------------------------------------ Karte
local teile, rollen, starts, felder = {}, {}, {}, {}
for _, o in lobbyModell:GetDescendants() do
	assert(#o:GetTags() == 0, "Marken gehören der Fabrik: " .. o.Name)
	if o:IsA("BasePart") then
		table.insert(teile, o)
		assert(o.Anchored, o.Name .. " ist nicht verankert")
		assert(o.CFrame.Position.Z > 600, o.Name .. " liegt zu nah an der Fabrik")
	end
	if o:IsA("SpawnLocation") then
		assert(o.Neutral and o.Enabled)
		table.insert(starts, o)
	end
	local nr = o:GetAttribute("Portal")
	if nr then
		assert(not felder[nr])
		felder[nr] = o
	end
	local rolle = o:GetAttribute("Rolle")
	if rolle then
		rollen[rolle .. (o:GetAttribute("Nr") or "")] = o
	end
end
-- Grenze aus lobby-detail.md für den neuen Hof (vorher 1200)
assert(#teile <= 2500, `{#teile} Teile sind zu viele`)
assert(#felder == (Naechte.offen(5) and 5 or 4) and #starts >= 4)
local noetig = { "Fenster", "Schatten", "Auge", "Warnlicht", "Laterne2" }
for i = 1, 4 do
	for _, name in { "Anzeige", "Feld", "Rand", "Kabine", "Platz1", "Platz2", "Platz3", "Platz4" } do
		table.insert(noetig, name .. i)
	end
end
for _, name in noetig do
	assert(rollen[name], `Rolle {name} fehlt, der Client kann sie nicht steuern`)
end
for i = 1, 4 do
	assert(rollen["Anzeige" .. i].Aufschrift.Text:IsA("TextLabel"))
	assert(rollen["Kabine" .. i]:FindFirstChild("Hoflicht"))
	assert(felder[i].Size.X >= 7 and felder[i].Size.Z >= 7, "Vier Figuren brauchen Platz")
end
assert(rollen.Laterne2:FindFirstChild("Hoflicht"))
if Naechte.offen(5) then
	assert(rollen.Anzeige5.Aufschrift.Text:IsA("TextLabel") and rollen.Kabine5:FindFirstChild("Hoflicht"))
	assert(rollen.Platz45 and rollen.Rand5 and rollen.Feld5)
	assert(felder[5].Size.X >= 7 and felder[5].Size.Z >= 7, "Vier Figuren brauchen Platz")
end
do
	local lichter, schatten = 0, 0
	for _, o in lobbyModell:GetDescendants() do
		if o:IsA("Light") then
			lichter += 1
			schatten += o.Shadows and 1 or 0
		end
	end
	assert(lichter <= 20 and schatten <= 4, `{lichter} Lichter, {schatten} mit Schatten`)
end
-- Über jedem Aufzug steht der Name aus Naechte.luau, und nur geschlossene haben ein Gitter
for i = 1, 4 do
	local gitter, name = 0, false
	for _, o in lobbyModell["Aufzug" .. i]:GetDescendants() do
		gitter += o.Name == "Sperre" and 1 or 0
		name = name or o:IsA("TextLabel") and o.Text == Naechte.LISTE[i].name
	end
	assert(name, "Der Name der Nacht fehlt: " .. i)
	assert(gitter == (Naechte.offen(i) and 0 or 1), "Gitter passt nicht zu Naechte.luau: " .. i)
end
local breit = math.abs(felder[1].CFrame.Position.X - felder[2].CFrame.Position.X)
assert(breit > felder[1].Size.X + 2 * regeln.RAND, "Aufzüge dürfen sich nicht überlappen")
-- Zu Fuß: Vom Start kommt man in jeden Aufzug, aber nicht aus dem Hof hinaus
local gelaende = require("./gelaende")
local spalten = gelaende.spalten(gelaende.teile(lobbyModell, { Riegel = true }), 1) -- der Riegel geht beim Spieler auf
local wege = gelaende.laufen(spalten, starts[1].CFrame.Position, 5.5)
for i, f in felder do
	local ort = f.CFrame.Position
	-- Vor jeden kommt man zu Fuß, hinein nur in die offenen
	if i <= 4 then
		assert(wege.bei(ort.X, ort.Z + f.Size.Z / 2 + 4, 0, 2), `Vor Aufzug {i} ist kein Platz`)
	end
	assert(
		(wege.bei(ort.X, ort.Z, 0, 2) ~= nil) == Naechte.offen(i),
		`Aufzug {i} ist {Naechte.offen(i) and "nicht erreichbar" or "nicht abgesperrt"}`
	)
end
-- Vom Start sieht man jeden Aufzug: Zwischen den Augen und seinem Eingang steht nichts Großes
do
	local hindernis = {}
	for _, p in teile do
		local s = p.Size
		if p.Transparency < 0.9 and s.Y > 1 and math.max(s.X, s.Z) > 0.6 then
			table.insert(hindernis, p)
		end
	end
	for _, s in starts do
		local auge = s.CFrame.Position + r.Vector3.new(0, 5, 0)
		for i = 1, 4 do
			local f = felder[i]
			local frei = 0
			for _, dx in { -3, 0, 3 } do
				for _, y in { 5, 9 } do
					local ziel = f.CFrame.Position + r.Vector3.new(dx, 0, f.Size.Z / 2 + 3)
					ziel = r.Vector3.new(ziel.X, y, ziel.Z)
					local zu = false
					for _, p in hindernis do
						local a, b = p.CFrame:PointToObjectSpace(auge), p.CFrame:PointToObjectSpace(ziel)
						local von, bis = 0, 1
						for _, k in { "X", "Y", "Z" } do
							local o, d, h = (a :: any)[k], (b :: any)[k] - (a :: any)[k], (p.Size :: any)[k] / 2
							if math.abs(d) < 1e-6 then
								if math.abs(o) > h then
									bis = -1
								end
							else
								local t1, t2 = (-h - o) / d, (h - o) / d
								von, bis = math.max(von, math.min(t1, t2)), math.min(bis, math.max(t1, t2))
							end
						end
						if von <= bis then
							zu = true
							break
						end
					end
					frei += zu and 0 or 1
				end
			end
			assert(frei >= 3, `Aufzug {i} ist vom Startpunkt {s.CFrame.Position} verdeckt ({frei}/6)`)
		end
	end
end
for _, s in starts do
	assert(wege.bei(s.CFrame.Position.X, s.CFrame.Position.Z, 0, 2), "Startpunkt ist verstellt")
end
local mitte = starts[1].CFrame.Position
for k in wege.gesehen do
	local x = math.floor(k / 1000) -- die Lobby liegt bei Z = 800, also ist Z hier immer zwischen 0 und 999
	local z = k - x * 1000
	assert(math.abs(x) < 43 and math.abs(z - mitte.Z) < 60, `Loch im Zaun bei {x}/{z}`)
end
-- 3D-Teile: nur solche, die auch die Fabrik benutzt (dann muss nichts Neues hochgeladen werden)
local bekannt, benutzt = {}, 0
for _, o in r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik:GetDescendants() do
	if o:GetAttribute("Bauteil") then
		bekannt[o:GetAttribute("Bauteil")] = true
	end
end
for _, o in lobbyModell:GetDescendants() do
	local name = o:GetAttribute("Bauteil")
	if name then
		benutzt += 1
		assert(bekannt[name], `Bauteil {name} gibt es nicht`)
	end
end

------------------------------------------------------------------ Texte, die der Client zusammensetzt
local farbe = {
	fromRGB = function(...)
		return table.concat({ ... }, ",")
	end,
}
local stumm = {
	WaitForChild = function(_, name)
		return name
	end,
}
local Anzeige = lade("src/client/Lobby.luau", {
	game = {
		GetService = function()
			return {
				WaitForChild = function()
					return stumm
				end,
			}
		end,
	},
	script = { Parent = stumm },
	Color3 = farbe,
	require = function(name)
		return name == "Sprache" and Sprache or name == "Portalregeln" and regeln or name == "Naechte" and Naechte or {}
	end,
})
local anzahl = 0
local function franzoesisch(text, erwartet)
	anzahl += 1
	local fr, ganz = Sprache.franzoesisch(text)
	assert(ganz, "Französisch fehlt: " .. text)
	assert(not erwartet or fr == erwartet, `{text} -> {fr}`)
end
franzoesisch((Anzeige.tafel(0, nil)), "LIBRE")
assert(Anzeige.tafel(2, 12) == "2/4 · 12 s")
for zahl = 1, 4 do
	franzoesisch((Anzeige.tafel(zahl, 12)))
	franzoesisch(Anzeige.hinweis(zahl, 12, false))
end
assert(Anzeige.hinweis(0, nil, false) == nil)
franzoesisch(Anzeige.hinweis(0, nil, true))
-- Voll oder unterwegs: Die Anzeige sagt, wann er wieder da ist
assert(Anzeige.tafel(4, 5) == `VOLL · {5 + regeln.RUECKKEHR} s` and Anzeige.tafel(0, nil, 3) == "WIEDER DA IN 3 s")
franzoesisch((Anzeige.tafel(0, nil, 3)), "RETOUR DANS 3 s")
franzoesisch((Anzeige.tafel(4, 5)), "COMPLET · 9 s")
for _, tuer in { false, true } do
	franzoesisch(Anzeige.hinweis(0, 5, true, nil, tuer))
	franzoesisch(Anzeige.hinweis(0, nil, true, 3, tuer))
end
assert(string.find(Anzeige.hinweis(0, 5, true), "In 9 s ist er wieder da", 1, true))
-- Die Zeile oben passt auf ein kleines Handy quer (568 breit): 56 % davon bei der kleinsten Schrift von 11 Punkten
for _, text in
	{
		Anzeige.hinweis(1, 30, false),
		Anzeige.hinweis(4, 30, false),
		Anzeige.hinweis(0, 30, true),
		Anzeige.hinweis(0, 30, true, nil, true),
		Anzeige.hinweis(0, nil, true, 3),
		Anzeige.hinweis(0, nil, true, 3, true),
		Anzeige.hinweis(0, nil, true),
	}
do
	for _, wort in { text, (Sprache.franzoesisch(text)) } do
		assert((utf8.len(wort) :: number) * 11 * 0.6 <= 568 * 0.56, "Zu lang fürs Handy: " .. wort)
	end
end
franzoesisch("Geht zusammen in einen Aufzug")
franzoesisch("Warte auf deine Freunde 1/2", "On attend tes amis 1/2")
-- Alle festen Texte des Fensters nach der Runde stehen auch in der Übersetzung
for _, text in { "Noch eine Nacht?", "Nochmal", "Zur Lobby", "Ohne Wahl geht es gleich weiter" } do
	assert(string.find(fs.readFile("src/client/Nachrunde.luau"), text, 1, true), text)
	franzoesisch(text)
end
for _, o in lobbyModell:GetDescendants() do
	if o:IsA("TextLabel") then
		franzoesisch(o.Text)
	end
end
print(`Lobby geprüft: {#teile} Teile, {benutzt} 3D-Bauteile, {anzahl} Texte, Aufzüge, Wechsel, Ankunft und Pause.`)
