-- Führt aus, was der Regisseur (Regisseur.luau) bestimmt. Bilder und Töne macht client/Ereignisse.luau.
-- Jede Gefahr meldet sich vorher und hat eine richtige Antwort:
--   Stille: stehen bleiben oder schleichen. Kontrolle: verstecken. Rohrbruch: weggehen.
local players = game:GetService("Players")
local tags = game:GetService("CollectionService")
local shared = game:GetService("ReplicatedStorage")
local cfg = require(shared.Shared.Config)
local Regie = require(script.Parent.Regisseur)
local Monster = require(script.Parent.Monster)
local Rufe = require(script.Parent.Rufe)
local M = {}
local FLACH = Vector3.new(1, 0, 1)
local zahlen = cfg.Regie
local map, sender
local regie, aktiv
local gemeldet = {}

local function lebende()
	local liste = {}
	for _, p in players:GetPlayers() do
		if p.Character and p.Character.PrimaryPart and not p:GetAttribute("Statue") then
			table.insert(liste, p)
		end
	end
	return liste
end
local function abstand(a, b)
	return ((a - b) * FLACH).Magnitude
end
local function anzahlNah(tag, ort, weite, pruefe)
	local n = 0
	for _, v in tags:GetTagged(tag) do
		local teil = v:IsA("BasePart") and v or v.Parent
		-- Andere Stockwerke zählen nicht
		if
			math.abs(teil.Position.Y - ort.Y) < 8
			and abstand(teil.Position, ort) < weite
			and (not pruefe or pruefe(v))
		then
			n += 1
		end
	end
	return n
end
-- Beim ersten Mal in der Runde ist mehr Zeit, damit man das Zeichen lernt
local function vorlauf(name)
	return zahlen.Vorlauf[name] * (regie.mal[name] == 1 and zahlen.ErstesMal or 1)
end
-- Eine Stelle, an der ein Rohr platzen kann: in der Nähe und vom Spieler aus zu sehen
local function rohrstelle(ort)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { map }
	params.RespectCanCollide = true
	local liste = {}
	for _, v in tags:GetTagged("MonsterWeg") do
		local d = abstand(v.Position, ort)
		if d > 5 and d < 20 and not workspace:Raycast(ort, v.Position - ort, params) then
			table.insert(liste, v)
		end
	end
	if #liste == 0 then
		return nil
	end
	local unten = liste[math.random(#liste)].Position
	local decke = workspace:Raycast(unten, Vector3.new(0, 18, 0), params)
	return unten, Vector3.new(unten.X, decke and decke.Position.Y - 0.3 or 11, unten.Z)
end
local function irgendwoher(ort)
	local winkel = math.random() * 2 * math.pi
	return ort + Vector3.new(math.cos(winkel), 0, math.sin(winkel)) * 42
end

-- Welle, Geist und große Flucht haben Vorrang (Regie.luau und Finale.luau)
local function andereGefahr()
	if map:GetAttribute("Welle") or map:GetAttribute("Warnung") then
		return true
	end
	for _, p in players:GetPlayers() do
		if p:GetAttribute("GeistOrt") then
			return true
		end
	end
	return false
end
-- So lange beginnt auch Regie.luau nichts
local function belege(dauer)
	map:SetAttribute("EreignisBis", workspace:GetServerTimeNow() + dauer + cfg.Gefahren.AbstandEreignisse)
end

-- moeglich(ort, alan): geht es gerade? start(ort): liefert Dauer, Daten für die Bildschirme, schritt(jetzt)
local EREIGNISSE = {}
EREIGNISSE.Klopfen = {
	start = function(ort)
		return 6, { ort = ort, von = irgendwoher(ort) }
	end,
}
EREIGNISSE.Schritte = {
	start = function(ort)
		return 5, { ort = ort, von = irgendwoher(ort) }
	end,
}
EREIGNISSE.Spinde = {
	moeglich = function(ort)
		return anzahlNah("Versteck", ort, 28, function(v)
			return not v:GetAttribute("Besetzt")
		end) > 0
	end,
	start = function(ort)
		return 5, { ort = ort }
	end,
}
EREIGNISSE.Lampen = {
	moeglich = function(ort)
		return map:GetAttribute("Strom") == true
			and anzahlNah("Lampe", ort, 60, function(l)
				return l.Enabled
			end) > 1
	end,
	start = function(ort)
		return 9, { ort = ort }
	end,
}
-- Alan ahmt einen Satz nach, den man schon kennt. Nur Bild und Ton: Er hört nichts, geht nirgendwohin und tut nichts.
-- Liefert die Rufnummer (nil bei der Anzeige) und wer den echten Satz gesehen hat. Nur die sehen auch den falschen
local function bekannterSatz()
	if map:GetAttribute("Solo") then
		local p = players:GetPlayers()[1]
		return nil, p and p:GetAttribute("AnzeigeGelesen") and { p } or {}
	end
	return zahlen.Rohrruf.Ruf, Rufe.kennen(zahlen.Rohrruf.Pause)
end
EREIGNISSE.Rohrruf = {
	moeglich = function()
		local _, wer = bekannterSatz()
		return map:GetAttribute("Strom") == true and #wer > 0
	end,
	start = function(ort)
		local nr, wer = bekannterSatz()
		local winkel = math.random() * 2 * math.pi
		local rohr = ort + Vector3.new(math.cos(winkel), 0, math.sin(winkel)) * zahlen.Rohrruf.Weite
		return zahlen.Rohrruf.Dauer, { ort = rohr, nr = nr, wer = wer }
	end,
}
EREIGNISSE.Stille = {
	start = function()
		local warnung = vorlauf("Stille")
		local ab = os.clock() + warnung
		local bis = ab + zahlen.Stille
		Monster.lausche(bis)
		local bewegt = {}
		return warnung + zahlen.Stille,
			{ vorlauf = warnung, dauer = zahlen.Stille },
			function(jetzt)
				if jetzt < ab then
					return
				end
				for _, p in lebende() do
					local v = p.Character.PrimaryPart.AssemblyLinearVelocity * FLACH
					local laut = v.Magnitude > zahlen.ZuSchnell
						and p:GetAttribute("Tempo") ~= "Schleichen"
						and not p:GetAttribute("Versteckt")
						and (p:GetAttribute("Schutz") or 0) < workspace:GetServerTimeNow()
					bewegt[p] = laut and (bewegt[p] or 0) + 1 or 0
					if bewegt[p] >= 2 then
						Monster.lausche(0)
						Monster.laerm(p.Character.PrimaryPart.Position)
						sender:FireClient(p, "Gehoert")
						return true
					end
				end
				return
			end
	end,
}
EREIGNISSE.Kontrolle = {
	moeglich = function(ort, alan)
		local d = abstand(alan.Position, ort)
		return d > 45 and d < 110 and anzahlNah("Versteck", ort, 45) > 0
	end,
	start = function(ort)
		local warnung = vorlauf("Kontrolle")
		local ab = os.clock() + warnung
		local los = false
		return warnung + 12,
			{ ort = ort, vorlauf = warnung },
			function(jetzt)
				if not los and jetzt >= ab then
					los = true
					Monster.laerm(ort)
				end
			end
	end,
}
EREIGNISSE.Rohrbruch = {
	moeglich = function(ort)
		return rohrstelle(ort) ~= nil
	end,
	start = function(ort)
		local warnung = vorlauf("Rohrbruch")
		local ab = os.clock() + warnung
		local unten, oben = rohrstelle(ort)
		local los = false
		return warnung + 5,
			{ ort = oben, vorlauf = warnung },
			function(jetzt)
				if not los and jetzt >= ab then
					los = true
					Monster.laerm(unten)
				end
			end
	end,
}

local function beenden(name)
	aktiv = nil
	belege(0)
	Monster.lausche(0)
	Monster.keinSprung(0)
	sender:FireAllClients("Ende", { name = name })
end
-- Für andere Regeln, die allen etwas zeigen wollen
function M.sende(name, daten)
	sender:FireAllClients(name, daten)
end
function M.start(d)
	map = d.map
	sender = Instance.new("RemoteEvent")
	sender.Name = "Ereignis"
	sender.Parent = shared
end
function M.runde()
	if aktiv then
		beenden(regie.laeuft)
	end
	regie = Regie.neu(zahlen, math.random, os.clock())
end
-- Runde vorbei: nichts darf in den Film hinüberlaufen
function M.schluss()
	if aktiv then
		beenden(regie.laeuft)
	end
	regie = nil
end
-- Dann hat Alan schon mit jemandem zu tun
local BESCHAEFTIGT = { "Jagd", "Starren", "Fang", "Benommen" }
function M.schritt(_, beast, phase)
	if not regie then
		return
	end
	local jetzt = os.clock()
	local alan = beast and beast.Parent and beast.PrimaryPart
	local zustand = alan and beast:GetAttribute("Zustand")
	local gefahr = andereGefahr()
	if gefahr then
		Regie.warte(regie, jetzt + cfg.Gefahren.AbstandEreignisse)
	end
	local leute = lebende()
	local ziel = #leute > 0 and leute[math.random(#leute)].Character.PrimaryPart.Position or nil
	local lage = {
		jagd = table.find(BESCHAEFTIGT, zustand) ~= nil or phase == "Flucht" or phase == "Tor" or #leute == 0,
		-- Kam er gerade aus den Rohren, ist das schon Schreck genug
		frei = not gefahr and zustand == "Streife" and jetzt - (beast:GetAttribute("Sprung") or -100) > 8,
		moeglich = function(name)
			local pruefe = EREIGNISSE[name].moeglich
			return not pruefe or pruefe(ziel, alan)
		end,
	}
	if aktiv and aktiv(jetzt) then
		Regie.dauer(regie, jetzt)
	end
	local was, name = Regie.schritt(regie, jetzt, lage)
	if was == "Start" then
		local dauer, daten, schritt = EREIGNISSE[name].start(ziel)
		daten.gesamt = dauer
		aktiv = schritt or function() end
		Regie.dauer(regie, jetzt + dauer)
		belege(dauer)
		Monster.keinSprung(jetzt + dauer)
		sender:FireAllClients(name, daten)
	elseif was == "Ende" then
		beenden(name)
	end
end
-- Auf dem Bildschirm lief gerade ein kleiner Schreckmoment: kurz nichts Neues beginnen
function M.befehl(p, befehl)
	if befehl ~= "Schreck" then
		return false
	end
	local jetzt = os.clock()
	if regie and jetzt - (gemeldet[p] or -100) > 50 then
		gemeldet[p] = jetzt
		Regie.warte(regie, jetzt + 10)
	end
	return true
end
function M.weg(p)
	gemeldet[p] = nil
end
return M
