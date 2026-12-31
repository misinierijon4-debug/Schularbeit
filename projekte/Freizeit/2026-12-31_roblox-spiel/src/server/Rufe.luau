-- Kurze Rufe an die Freunde. Vom Bildschirm kommt nur eine Nummer, und nur die Nummer geht weiter:
-- So liest jeder den Ruf in seiner Sprache, und niemand kann eigenen Text verschicken.
-- 1 bis 4 sind die Rufe aus Level/Fabrik.luau, danach kommen die Bilder für den Tresor.
local players = game:GetService("Players")
local shared = game:GetService("ReplicatedStorage")
local cfg = require(shared.Shared.Config).Duo
local Monster = require(script.Parent.Monster)
local Duo = require(script.Parent.Duo)
local M = {}
local vorrat, zuletzt, gehoert = {}, {}, {}
local alan
local letzte = #cfg.Rufe + #cfg.Zeichen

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
	if type(nr) ~= "number" or nr % 1 ~= 0 or nr < 1 or nr > letzte or not wurzel then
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
		ruf
		and ruf.laut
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
function M.schritt(_, beast)
	alan = beast
end
function M.weg(p)
	vorrat[p], zuletzt[p], gehoert[p] = nil, nil, nil
end
return M
