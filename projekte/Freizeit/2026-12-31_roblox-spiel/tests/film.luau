-- Vorspann und Schlussbild: Zeitplan, Texte, Ton, Kulisse und vor allem: Die Runde beginnt immer.
-- Start: lune run tests/film
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local r = require("@lune/roblox")
local Drehbuch = require("../src/shared/Drehbuch")
local Sprache = require("../src/shared/Sprache")
local HandyStart = require("../src/shared/HandyStart")
local FilmZeiten = require("../src/shared/FilmZeiten") :: any
local ToeneZeiten = require("../src/shared/ToeneZeiten") :: any
local cfg = require("../src/shared/Level/Fabrik") :: any

------------------------------------------------------------------ Zeitplan: lückenlos, richtige Länge, eine Schreckstelle
local GRENZEN = { lang = { 45, 60 }, kurz = { 3, 5 }, schluss = { 5, 10 } }
local function text(s, woher)
	local _, ganz = Sprache.franzoesisch(s)
	assert(ganz, `Französisch fehlt ({woher}): {s}`)
	assert(utf8.len(s) <= 62, "zu lang für einen Untertitel: " .. s)
end
for art, film in Drehbuch.Filme do
	local g = GRENZEN[art]
	assert(film.dauer >= g[1] and film.dauer <= g[2], art .. ": falsche Länge")
	local ende = 0
	for _, e in film.einstellungen do
		assert(e.von == ende and e.bis > e.von, `{art}: Lücke vor {e.name}`)
		local k = e.kamera
		assert(k[1][1] == e.von and (#k == 1 or k[#k][1] == e.bis), `{art}: Kamera in {e.name} deckt die Zeit nicht ab`)
		for i = 2, #k do
			assert(k[i][1] > k[i - 1][1])
		end
		ende = e.bis
	end
	assert(ende == film.dauer, art .. ": endet zu früh")
	for name, spur in film.spuren do
		for i = 2, #spur do
			assert(spur[i][1] >= spur[i - 1][1], `{art}: Spur {name} läuft rückwärts`)
		end
	end
	ende = 0
	for _, s in film.texte do
		assert(s.von >= ende and s.bis - s.von >= 1.5 and s.bis <= film.dauer, art .. ": Text zu kurz oder doppelt")
		-- höchstens 18 Zeichen je Sekunde, sonst kann man es nicht lesen
		assert(utf8.len(s.text) / (s.bis - s.von) <= 18, "zu schnell weg: " .. s.text)
		text(s.text, art)
		if s.unter then
			text(s.unter, art)
		end
		ende = s.bis
	end
	for _, e in film.toene do
		assert(ToeneZeiten[e.name] and e.von < film.dauer, `{art}: Geräusch {e.name} fehlt`)
		assert(not ToeneZeiten[e.name].schleife or e.bis, `{art}: Schleife {e.name} hört nie auf`)
	end
	for t = 0, film.dauer, 0.05 do
		local z = Drehbuch.bild(art, t)
		for i = 1, 3 do
			assert(z.kamera.ort[i] == z.kamera.ort[i] and z.kamera.blick[i] == z.kamera.blick[i])
		end
		assert(z.kamera.winkel > 20 and z.kamera.winkel < 90)
	end
end
for phase, s in Drehbuch.Saetze do
	assert(cfg.Tempo[phase], "unbekannte Phase " .. phase)
	text(s, "Satz")
end
local lang = Drehbuch.Filme.lang
local schrecken = 0
for _, e in lang.toene do
	schrecken += e.name == "Schreck" and 1 or 0
end
assert(schrecken == 1, "genau eine Schreckstelle")

-- Ton und Bild treffen sich
local marken = FilmZeiten.Marken
assert(
	Drehbuch.wert(lang.spuren.augen, marken.Schreck) == 1.4
		and Drehbuch.wert(lang.spuren.augen, marken.Schreck - 0.05) < 0.7
)
assert(Drehbuch.wert(lang.spuren.tor, marken.Tor) == 0 and Drehbuch.wert(lang.spuren.tor, marken.Tor - 0.05) > 0)
local torKurz = Drehbuch.Filme.kurz.spuren.tor
assert(Drehbuch.wert(torKurz, marken.TorKurz) == 0 and Drehbuch.wert(torKurz, marken.TorKurz - 0.05) > 0)
assert(FilmZeiten.kurz >= lang.dauer and FilmZeiten.schluss >= FilmZeiten.kurz + Drehbuch.Filme.kurz.dauer)
assert(cfg.Pause > Drehbuch.Filme.schluss.dauer + 1, "Die nächste Runde würde das Schlussbild abschneiden")
assert(Drehbuch.NACHZUEGLER + lang.dauer < Drehbuch.GRENZE, "Nachzügler sehen den Film nicht zu Ende")

------------------------------------------------------------------ Kulisse: klein, weit weg, ohne Marken
local spiel = r.deserializePlace(fs.readFile("spiel.rbxlx"))
local kulisse = spiel.ReplicatedStorage.Kulisse
local teile, rollen = 0, {}
for _, o in kulisse:GetDescendants() do
	assert(#o:GetTags() == 0, "Marke in der Kulisse: " .. o.Name) -- sonst hielte das Spiel sie für die Fabrik
	assert(not o:IsA("BaseScript"))
	if o:IsA("BasePart") then
		teile += 1
		assert(o.Anchored and not o.CanCollide and not o.CanTouch and not o.CanQuery, o.Name .. " ist nicht nur Bild")
		assert(math.abs(o.CFrame.Position.X) < 400 and math.abs(o.CFrame.Position.Z) < 400)
	end
	local rolle = o:GetAttribute("Rolle")
	if rolle then
		rollen[rolle] = true
	end
end
assert(teile <= 1000, teile .. " Teile")
for rolle in string.gmatch(fs.readFile("src/client/Film/Buehne.luau"), "rollen%.(%w+)") do
	assert(rollen[rolle], "Rolle fehlt: " .. rolle)
end
for _, o in spiel.Workspace.Fabrik:GetDescendants() do
	if o:IsA("BasePart") then
		assert(
			(o.CFrame.Position - r.Vector3.new(unpack(Drehbuch.ORT))).Magnitude > 1500,
			"Kulisse zu nah an der Fabrik"
		)
	end
end

------------------------------------------------------------------ Server: src/server/Vorspann.luau mit nachgebauter Uhr
-- Jeder Spieler ist eine Tabelle: kommt, sprache, fertig, weg (Sekunden, nil = nie)
local function spiele(plan, runden, kaputt)
	local uhr = 0
	local players = { liste = {}, hoerer = {} }
	local remote = { hoerer = {} }
	local function ereignis(o)
		return {
			Connect = function(_, f)
				table.insert(o.hoerer, f)
			end,
		}
	end
	remote.OnServerEvent = ereignis(remote)
	players.PlayerAdded = ereignis(players)
	function players.GetPlayers()
		return table.clone(players.liste)
	end
	local alle = {}
	for i, p in plan do
		local s = {
			Name = "Spieler" .. i,
			plan = p,
			werte = {},
			filme = {},
			Character = { PrimaryPart = { Anchored = false } },
		}
		function s:GetAttribute(name)
			return self.werte[name]
		end
		function s:SetAttribute(name, wert)
			self.werte[name] = wert
			if name == "Film" then
				table.insert(self.filme, wert)
				if wert ~= "aus" then
					self.ersterStart = self.ersterStart or uhr
				end
				self.seit = uhr
			end
		end
		alle[i] = s
	end
	local function tick()
		for _, s in alle do
			if not s.da and not s.gegangen and uhr >= s.plan.kommt then
				s.da, s.Parent = true, players
				table.insert(players.liste, s)
				for _, f in players.hoerer do
					f(s)
				end
			end
			if s.da and s.plan.weg and uhr >= s.plan.weg then
				s.da, s.gegangen, s.Parent = false, true, nil
				table.remove(players.liste, table.find(players.liste, s))
			end
			if s.da and s.plan.sprache and uhr >= s.plan.sprache then
				s.werte.Sprache = "de"
			end
			if s.plan.wurzelAb and uhr < s.plan.wurzelAb then
				s.Character.PrimaryPart = nil
			elseif not s.Character.PrimaryPart then
				s.Character.PrimaryPart = { Anchored = false }
			end
			if s.da and s.plan.bereit ~= false and uhr >= (s.plan.bereitAb or 0) then
				for _, f in remote.hoerer do
					f(s, "FilmBereit")
					-- Fremde Bereitschaft ist kein zusätzlicher Spieler.
					f({ Parent = players, Character = { PrimaryPart = {} } }, "FilmBereit")
				end
			end
			local film = s.werte.Film
			if
				s.da
				and film
				and film ~= "aus"
				and s.plan.schaut
				and uhr >= s.seit + math.min(s.plan.schaut, Drehbuch.Filme[film].dauer)
			then
				for _, f in remote.hoerer do
					f(s, "FilmFertig")
				end
			end
		end
	end
	local dienste = {
		Players = players,
		ReplicatedStorage = {
			Shared = { Drehbuch = Drehbuch, HandyStart = HandyStart },
			FindFirstChild = function()
				return nil
			end,
		},
	}
	local Vorspann = luau.load(fs.readFile("src/server/Vorspann.luau"), {
		debugName = "Vorspann",
		environment = {
			game = {
				GetService = function(_, name)
					return dienste[name]
				end,
			},
			require = function(m)
				return m
			end,
			script = {
				Parent = {
					FindFirstChild = function()
						return nil
					end,
				},
			},
			os = {
				clock = function()
					return uhr
				end,
			},
			task = {
				wait = function(s)
					uhr += s
					assert(uhr < 2000, "Der Server hängt im Film fest")
					tick()
				end,
				spawn = function() end,
			},
			warn = function() end,
		},
	})()
	tick()
	local dauer = {}
	for i = 1, runden or 1 do
		local beginn = uhr
		Vorspann.zeigen(remote, function(s)
			if kaputt then
				error("Figur fehlt")
			end
			s.gestellt = (s.gestellt or 0) + 1
		end)
		dauer[i] = uhr - beginn
		for _, s in players.liste do
			assert(s.werte.Film == "aus", "Film nicht beendet")
			assert(not s.Character.PrimaryPart.Anchored, "Figur steht noch fest")
		end
		for _ = 1, 100 do -- die Runde
			uhr += 0.1
			tick()
		end
	end
	return dauer, alle
end
local function nahe(a, b)
	return math.abs(a - b) < 0.35
end

-- Allein: ganzer Film, danach nur noch die kurze Fassung
local d, s = spiele({ { kommt = 0, sprache = 0, schaut = 100 } }, 3)
assert(nahe(d[1], 57) and nahe(d[2], 4.6) and nahe(d[3], 4.6))
assert(table.concat(s[1].filme, " ") == "lang aus kurz aus kurz aus")
-- Ein Gerät ist schon sprachlich bekannt, hat aber die Benutzeroberfläche noch nicht
-- aufgebaut. Der komplette lange Film soll für beide erst danach beginnen.
d, s = spiele({
	{ kommt = 0, sprache = 0, schaut = 100 },
	{ kommt = 0, sprache = 0, schaut = 100, bereitAb = 12 },
})
assert(
	s[1].ersterStart >= 12 and s[2].ersterStart >= 12 and nahe(d[1], 12 + 57),
	"Intro startet vor dem langsamen Gerät"
)
-- Ein verfrühtes Bereitschaftspaket einer noch nicht gespawnten Figur reicht nicht.
d, s = spiele({
	{ kommt = 0, sprache = 0, schaut = 3 },
	{ kommt = 0, sprache = 0, schaut = 100, wurzelAb = 11 },
})
assert(s[1].ersterStart >= 11 and s[2].ersterStart >= 11 and nahe(d[1], 11 + 57), "Bereitschaft ohne Figur zählt mit")
-- Fehlendes Gerät: exakt begrenzte Startwartezeit, danach gilt die normale Filmfrist.
d, s = spiele({ { kommt = 0, sprache = 0, bereit = false } })
assert(nahe(s[1].ersterStart, HandyStart.WARTEZEIT) and nahe(d[1], HandyStart.WARTEZEIT + Drehbuch.GRENZE))
-- Überspringen
d = spiele({ { kommt = 0, sprache = 0, schaut = 3 } })
assert(nahe(d[1], 3))
-- Einer springt weiter, der andere schaut: Es geht erst los, wenn beide fertig sind
d = spiele({ { kommt = 0, sprache = 0, schaut = 3 }, { kommt = 0, sprache = 0, schaut = 100 } })
assert(nahe(d[1], 57))
-- Ein Handy meldet sich nie: spätestens nach 75 Sekunden
d = spiele({ { kommt = 0, sprache = 0 }, { kommt = 0, sprache = 0, schaut = 2 } })
assert(d[1] >= 74 and d[1] <= Drehbuch.GRENZE + 0.3)
-- Der Einzige, der noch schaut, geht
d = spiele({ { kommt = 0, sprache = 0, weg = 20 }, { kommt = 0, sprache = 0, schaut = 2 } })
assert(nahe(d[1], 20))
-- Alle gehen
d = spiele({ { kommt = 0, sprache = 0, weg = 10 } })
assert(nahe(d[1], 10))
-- Kurz nach Beginn dazu: sieht den Film noch. Spät dazu: gleich ins Spiel, ohne die anderen aufzuhalten
d, s = spiele({
	{ kommt = 0, sprache = 0, schaut = 100 },
	{ kommt = 5, sprache = 8, schaut = 100 },
	{ kommt = 30, sprache = 32, schaut = 100 },
})
assert(nahe(d[1], 65) and s[2].filme[1] == "lang" and s[3].filme[1] == "aus")
-- Mitten in der Runde dazu: sofort im Spiel, in der nächsten Runde wie alle
d, s = spiele({ { kommt = 0, sprache = 0, schaut = 5 }, { kommt = 9, sprache = 12, schaut = 100 } }, 2)
assert(table.concat(s[2].filme, " ") == "aus kurz aus")
-- Sprache spät oder nie gewählt
d, s = spiele({ { kommt = 0, sprache = 25, schaut = 100 } })
assert(nahe(d[1], 82) and s[1].filme[1] == "lang")
d = spiele({ { kommt = 0 } })
assert(nahe(d[1], Drehbuch.SPRACHWAHL))
-- Ein Fehler beim Aufstellen hält die Runde nicht auf
d = spiele({ { kommt = 0, sprache = 0, schaut = 100 } }, 1, true)
assert(d[1] < 1)

------------------------------------------------------------------ Vor der ersten Runde ist nichts benutzbar
local flow = require("../src/server/Ablauf")
local vorher = flow.neu(cfg)
flow.aktion(vorher, "Verloren")
assert(not flow.aktiv(vorher) and not flow.aktion(vorher, "Wecken") and not flow.aktion(vorher, "Finden"))
local runde = fs.readFile("src/server/Runde.luau")
local a, b = string.find(runde, "vorspann.zeigen(input, reset)", 1, true), string.find(runde, "\t\tbegin()", 1, true)
assert(a and b and a < b, "Die Runde darf erst nach dem Vorspann beginnen")

local client = spiel.StarterPlayer.StarterPlayerScripts.Client
assert(client.Film:IsA("ModuleScript") and client.Film.Buehne:IsA("ModuleScript"))
print(`Film geprüft: {teile} Teile, Zeitplan lückenlos, 14 Abläufe auf dem Server enden immer in der Runde.`)
