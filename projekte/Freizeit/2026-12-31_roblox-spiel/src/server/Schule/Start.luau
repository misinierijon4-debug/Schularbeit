-- Verbindet alle benutzbaren Dinge der Schule. Läuft nicht von selbst los: Erst start(umgebung) beginnt etwas.
-- umgebung = {
--   map,                                 -- das Model „Nachsitzen“
--   prompt(teil, name, tat, fn),         -- wie in Runde.luau; prüft Abstand und gibt den Knopf zurück
--   bereit(spieler),                     -- lebt, ist nicht versteckt und nicht gefangen
--   spieler(),                           -- Liste aller Spieler
--   sage(spieler, text, dauer),          -- kurzer Satz nur für diesen Spieler
--   zufall(n),                           -- 1 bis n
-- }
local CollectionService = game:GetService("CollectionService")
local Alltag = require(script.Parent.Alltag)
local MODULE = {
	require(script.Parent.Tueren),
	require(script.Parent.Licht),
	require(script.Parent.Spinde),
	require(script.Parent.Brunnen),
	require(script.Parent.Mischen),
	Alltag,
}
local Schreck = require(script.Parent.Schreck)
local M = {
	laerm = require(script.Parent.Laerm),
	tueren = MODULE[1],
	alltag = Alltag,
}

function M.start(umgebung)
	local dinge = {}
	for _, ding in CollectionService:GetTagged("Ding") do
		if ding:IsDescendantOf(umgebung.map) then
			local art = ding:GetAttribute("Art")
			dinge[art] = dinge[art] or {}
			table.insert(dinge[art], ding)
		end
	end
	for _, liste in dinge do
		-- Immer dieselbe Reihenfolge, egal wie Roblox sie liefert
		table.sort(liste, function(a, b)
			local p, q = a.Position, b.Position
			return p.X * 1000 + p.Z < q.X * 1000 + q.Z
		end)
	end
	for _, m in MODULE do
		m.start(umgebung, dinge)
	end
	M.runde()
	task.spawn(function()
		while umgebung.map.Parent do
			task.wait(0.1)
			for _, m in MODULE do
				if m.schritt then
					m.schritt(umgebung.spieler())
				end
			end
		end
	end)
end
-- Neue Runde: alles wieder wie am Anfang
function M.runde()
	Schreck.runde()
	for _, m in MODULE do
		m.runde()
	end
end
function M.weg(p)
	for _, m in MODULE do
		if m.weg then
			m.weg(p)
		end
	end
end
return M
