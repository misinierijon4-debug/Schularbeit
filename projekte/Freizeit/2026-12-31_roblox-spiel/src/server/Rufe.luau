-- Kurze Rufe an die Freunde. Vom Bildschirm kommt nur eine Nummer, und nur die Nummer geht weiter:
-- So liest jeder den Ruf in seiner Sprache, und niemand kann eigenen Text verschicken.
-- Die Nummern sind die Rufe aus Level/Fabrik.luau. Die Bilder für den Tresor schickt Tresor.luau.
local players = game:GetService("Players")
local shared = game:GetService("ReplicatedStorage")
local alles = require(shared.Shared.Config)
local cfg = alles.Duo
local Monster = require(script.Parent.Monster)
local Duo = require(script.Parent.Duo)
local M = {}
local vorrat, zuletzt, gehoert = {}, {}, {}
local kennt = {} -- wer in dieser Runde ein echtes „Komm her!“ gesehen oder gerufen hat, und seit wann
local NACHGEAHMT = alles.Regie.Rohrruf.Ruf
local alan

-- Jeder hat ein paar Rufe auf Vorrat, die langsam nachwachsen. Dauerrufen geht nicht
local function darf(p, jetzt)
	local rest = math.min(cfg.RufVorrat, (vorrat[p] or cfg.RufVorrat) + (jetzt - (zuletzt[p] or jetzt)) / cfg.RufPause)
	zuletzt[p] = jetzt
	if rest < 1 then
		vorrat[p] = rest
		return false
	end
	vorrat[p] = rest - 1
	return true
end
local function sende(p, nr, wurzel, andere)
	if nr == NACHGEAHMT then
		for _, q in andere do
			kennt[q] = os.clock()
		end
	end
	for _, q in andere do
		if q ~= p then
			Duo.an(q, "Ruf", { nr = nr, von = p, ort = wurzel.Position })
		end
	end
end
-- Einmaliger Hilferuf einer Statue. Der Rufvorrat und Alan bleiben unberührt.
function M.hilfe(p)
	sende(p, 3, p.Character.PrimaryPart, players:GetPlayers())
end
function M.befehl(p, name, nr)
	if name ~= "Ruf" then
		return false
	end
	local wurzel = p.Character and p.Character.PrimaryPart
	if type(nr) ~= "number" or nr % 1 ~= 0 or nr < 1 or nr > #cfg.Rufe or not wurzel then
		return true
	end
	local andere = players:GetPlayers()
	local jetzt = os.clock()
	if #andere < 2 or not darf(p, jetzt) then
		return true
	end
	sende(p, nr, wurzel, andere)
	-- Laute Rufe hört auch Alan. Eine Statue bekommt nur ein dumpfes Murmeln heraus
	local ruf = cfg.Rufe[nr]
	local ohr = alan and alan.Parent and alan.PrimaryPart
	if
		ruf.laut
		and ohr
		and not p:GetAttribute("Statue")
		and jetzt - (gehoert[p] or -math.huge) > cfg.LaermPause
		and (ohr.Position - wurzel.Position).Magnitude < cfg.RufHoerweite
	then
		gehoert[p] = jetzt
		Monster.laerm(wurzel.Position)
	end
	return true
end
-- Wer kennt den Ruf, den Alan nachahmt? Leer, solange der letzte echte noch keine `pause` Sekunden her ist
function M.kennen(pause)
	local liste = {}
	for _, p in players:GetPlayers() do
		if kennt[p] then
			if os.clock() - kennt[p] < pause then
				return {}
			end
			table.insert(liste, p)
		end
	end
	return liste
end
function M.runde()
	table.clear(kennt)
end
function M.schritt(_, beast)
	alan = beast
end
function M.weg(p)
	vorrat[p], zuletzt[p], gehoert[p], kennt[p] = nil, nil, nil, nil
end
return M
