-- Die freiwillige Herausforderung mit dem echten Runde.luau: nur nach einem Sieg, nur einstimmig, sonst normale Nacht.
local cfg = require("../src/shared/Level/Fabrik")
local Sprache = require("../src/shared/Sprache")
local neuesSpiel = require("./spielrunde")
local H = cfg.Herausforderung
assert(table.concat(H.Kurbelpause, " ") == "4.5 3 3 3")
assert(table.concat(cfg.Duo.Kurbel.Betaeubung, " ") == "4.5 5.5 6.5 7", "Das normale Spiel darf nicht schwerer werden")

local function spiel(anzahl, siege)
	local s = neuesSpiel(anzahl)
	s.speicher = s.welt.lade("src/server/Speicher")
	for i = 1, siege or anzahl do
		s.speicher.sieg(s.leute[i])
	end
	function s.waehle(p, w)
		s.welt.shared.Rundenwahl.OnServerEvent.feuere(p, w)
	end
	function s.verliere()
		for i, p in s.leute do
			p:SetAttribute("Leben", 1)
			p.Character.PrimaryPart.CFrame = require("@lune/roblox").CFrame.new(60 * i, 3, -120)
			s.fange(p, "Welle")
		end
		assert(s.phase() == "Verloren")
		s.laufe(0.5)
	end
	function s.neueRunde(runde)
		s.laufe(cfg.Pause + 10)
		assert(s.phase() == "Ankommen" and s.karte:GetAttribute("Runde") == runde, "Es geht nicht weiter")
		return s.karte:GetAttribute("Herausforderung")
	end
	-- So lange hält Alan nach dem Aufschließen still
	function s.pause()
		local monster = s.welt.lade("src/server/Monster")
		local alt, dauer = monster.betaeube, nil
		monster.betaeube = function(bis)
			dauer = bis - s.welt.zeit
		end
		local kurbeln = s.welt.lade("src/server/Kurbeln")
		kurbeln.beginne(function() end, function() end)
		kurbeln.runde()
		monster.betaeube = alt
		return dauer
	end
	return s
end
local function nah(a, b)
	return math.abs(a - b) < 0.01
end
local JA = "Herausforderung"

for n = 1, 4 do
	-- Alle wollen: Sie gilt für genau eine Runde
	local s = spiel(n)
	assert(s.karte:GetAttribute("Herausforderung") == nil and nah(s.pause(), cfg.Duo.Kurbel.Betaeubung[n]))
	s.verliere()
	assert(s.welt.shared:GetAttribute("Herausforderung") == true)
	for i, p in s.leute do
		assert(s.welt.shared:GetAttribute("Stimmen") == i - 1)
		s.waehle(p, JA)
		s.laufe(0.3)
	end
	assert(s.neueRunde(2) == "an" and nah(s.pause(), H.Kurbelpause[n]))
	assert(s.welt.shared:GetAttribute("Herausforderung") == false)
	-- Neustart ohne Wahl: wieder eine normale Nacht
	s.waehle(s.leute[1], JA) -- mitten in der Runde zählt keine Wahl
	s.verliere()
	assert(s.neueRunde(3) == nil and nah(s.pause(), cfg.Duo.Kurbel.Betaeubung[n]))
	-- Eine Gegenstimme oder jemand, der gar nicht wählt
	if n > 1 then
		for mal, gegen in { "Nochmal", false } do
			s.verliere()
			for i, p in s.leute do
				if i < n then
					s.waehle(p, JA)
				elseif gegen then
					s.waehle(p, gegen)
					s.waehle(p, JA) -- umentscheiden geht nicht, die erste Wahl zählt
				end
			end
			assert(s.neueRunde(3 + mal) == "nein" and nah(s.pause(), cfg.Duo.Kurbel.Betaeubung[n]))
		end
	end
end
-- Noch nie gewonnen, auch nur einer davon: Es gibt sie nicht, auch nicht für gefälschte Befehle
for siege = 0, 1 do
	local s = spiel(2, siege)
	s.verliere()
	assert(s.welt.shared:GetAttribute("Herausforderung") == false)
	s.waehle(s.leute[1], JA)
	s.waehle(s.leute[2], JA)
	assert(s.neueRunde(2) == nil)
end
-- Jemand geht während der Abstimmung: Es zählen die, die noch da sind
do
	local s = spiel(3)
	s.verliere()
	s.waehle(s.leute[1], JA)
	s.waehle(s.leute[2], JA)
	s.gehe(s.leute[3])
	assert(s.neueRunde(2) == "an" and nah(s.pause(), H.Kurbelpause[2]))
	-- Der Gegner geht nach seiner Stimme, einer bleibt übrig
	s.verliere()
	s.waehle(s.leute[1], "Nochmal")
	s.waehle(s.leute[2], JA)
	s.gehe(s.leute[1])
	assert(s.neueRunde(3) == "an")
	-- Der Einzige, der sie wollte, geht
	s = spiel(2)
	s.verliere()
	s.waehle(s.leute[1], JA)
	s.gehe(s.leute[1])
	assert(s.neueRunde(2) == nil)
end
-- Einer will zur Lobby, der Wechsel scheitert und er bleibt: Er hat nicht zugestimmt
do
	local s = spiel(2)
	s.welt.ersetze("src/server/Reise", {
		schicke = function(liste)
			liste[1]:SetAttribute("Reise", "fehler")
		end,
	})
	s.verliere()
	s.waehle(s.leute[1], JA)
	s.waehle(s.leute[2], "Lobby")
	assert(s.neueRunde(2) == "nein")
end
-- Wer erst kurz vor Ende der Wahl zur Lobby will, bleibt bis zum echten
-- Ende einer Reservierung draußen. Auch ein 45-Sekunden-Ausfall darf nicht hängen bleiben.
for _, klappt in { true, false } do
	local s = spiel(2)
	local w = s.welt
	local Reise = w.lade("src/server/Reise")
	local abfahrt = Reise.neu({
		da = function(p)
			return p.Parent ~= nil
		end,
		melde = function(p, wert)
			p:SetAttribute("Reise", wert)
			if wert == "fehler" then
				w.task.delay(6, function()
					p:SetAttribute("Reise", nil)
				end)
			end
		end,
		spaeter = w.task.delay,
		warnung = function() end,
		teleport = function() end, -- Roblox hat noch nicht geantwortet
	})
	-- Genau dieselbe Reise-Logik, nur der auslösende Roblox-Dienst ist nachgebaut.
	Reise.schicke, Reise.unterwegs = abfahrt.schicke, abfahrt.unterwegs
	s.verliere()
	s.waehle(s.leute[1], "Nochmal")
	s.laufe(cfg.Pause - 2)
	local p, start = s.leute[2], w.zeit
	s.waehle(p, "Lobby")
	s.laufe(15)
	assert(abfahrt.unterwegs(p) and p:GetAttribute("Reise") == "lobby")
	assert(s.phase() == "Verloren" and s.karte:GetAttribute("Runde") == 1, "Neue Runde zählt Spieler mit Reisebild")
	if klappt then
		abfahrt.weg(p)
		s.gehe(p)
		s.laufe(1)
		assert(s.phase() == "Ankommen" and s.karte:GetAttribute("Solo"))
	else
		s.laufe(Reise.GRENZE - (w.zeit - start) + 1)
		assert(not abfahrt.unterwegs(p) and p:GetAttribute("Reise") == "fehler")
		assert(s.phase() == "Ankommen" and not s.karte:GetAttribute("Solo"))
		assert(p:GetAttribute("Leben") == cfg.Leben)
	end
end
-- Kommt mittendrin jemand dazu, wird es wieder eine normale Nacht
do
	local dazu = {}
	local s = neuesSpiel(1, function(welt)
		welt.dienste.Players.PlayerAdded = {
			Connect = function(_, f)
				table.insert(dazu, f)
			end,
		}
	end)
	s.welt.lade("src/server/Speicher").sieg(s.leute[1])
	s.leute[1]:SetAttribute("Leben", 1)
	s.fange(s.leute[1], "Welle")
	s.laufe(0.5)
	s.welt.shared.Rundenwahl.OnServerEvent.feuere(s.leute[1], JA)
	s.laufe(cfg.Pause + 10)
	assert(s.karte:GetAttribute("Herausforderung") == "an")
	local p = s.welt.spieler("Neu", 10, 20)
	p.CharacterAdded = { Connect = function() end }
	for _, f in dazu do
		f(p)
	end
	assert(s.karte:GetAttribute("Herausforderung") == nil)
end
-- Ein echter Sieg zählt für alle, die da sind
do
	local s = neuesSpiel(2)
	local speicher = s.welt.lade("src/server/Speicher")
	local ablauf = s.welt.lade("src/server/Ablauf")
	assert(not speicher.hatSieg(s.leute[1]))
	-- Abkürzung: Der Ablauf springt gleich zum offenen Tor
	local echt = ablauf.aktion
	ablauf.aktion = function(stand, was, ...)
		stand.phase = was == "Einsetzen" and "Tor" or stand.phase
		return echt(stand, was, ...)
	end
	s.benutze(s.karte.Sicherungskasten, -3)
	s.leute[1].Character.PrimaryPart.CFrame = require("@lune/roblox").CFrame.new(0, 3, 36)
	s.laufe(0.5)
	assert(s.phase() == "Sieg", s.phase())
	assert(speicher.hatSieg(s.leute[1]) and speicher.hatSieg(s.leute[2]))
end

------------------------------------------------------------------ Anzeige oben: Ansage und Raumtipps, in beiden Sprachen
for _, sprache in { "de", "fr" } do
	for _, stand in { "an", "nein", "normal" } do
		for _, solo in { true, false } do
			local welt = require("./attrappe").neu()
			local karte = welt.neu("Model", { Name = "Fabrik" })
			karte.Parent = welt.workspace
			local ich = welt.spieler("A", 0, 0)
			ich:SetAttribute("Lampe", true)
			local worte = welt.lade("src/shared/Sprache")
			worte.aktuell = sprache
			local zeige = welt.lade("src/client/Aufgaben").neu(karte, ich)
			for name, wert in { Aufgabe = "Gelbe Sicherungen suchen", Suchraum = "Umkleide", Solo = solo, Ziel = 3 } do
				karte:SetAttribute(name, wert)
			end
			karte:SetAttribute("Herausforderung", stand ~= "normal" and stand or nil)
			karte:SetAttribute("Runde", 2)
			local gesehen = {}
			welt.laufe(cfg.Raumtipp.Warten + H.Ansage + 10, function()
				local ziel, kopf = zeige("Strom", false)
				gesehen[ziel] = (gesehen[ziel] or 0) + 0.03
				gesehen[kopf or ""] = true
				return false
			end)
			local t = worte.t
			local regel = solo and t("Keine Raumtipps.") or t("Keine Raumtipps, am Tor weniger Zeit.")
			assert((gesehen[regel] ~= nil) == (stand == "an"), "Falsche Ansage")
			assert((gesehen[t("Nicht alle wollten die Herausforderung.")] ~= nil) == (stand == "nein"))
			assert((gesehen[t("Such in der Umkleide.")] ~= nil) == (stand ~= "an"), "Raumtipp falsch: " .. stand)
			if stand == "an" then
				assert(nah(math.floor(gesehen[regel] + 0.5), H.Ansage) and gesehen[t("Herausforderung")])
			end
		end
	end
end
for text, fr in { ["Herausforderung"] = "Défi", ["Ottos Heft"] = "Le carnet d’Otto" } do
	assert(Sprache.franzoesisch(text) == fr)
end
print("Herausforderung: nur nach einem Sieg, einstimmig bei 1 bis 4 Spielern, für eine Nacht. Sonst normal.")
