-- Nacht 1, die Fabrik. Genau der Ablauf, der früher in init.server.luau stand.
local Server = script.Parent.Parent
local M = {}
local laeuft, bereit = false, false

-- Darf schon beginnen, bevor die Gruppe da ist. Läuft nur einmal.
function M.vorladen(karte)
	if laeuft then
		return
	end
	laeuft = true
	-- 3D-Teile der Karte laden nebenher. Bis sie da sind, stehen die einfachen Ersatzteile.
	task.spawn(require(Server.Ausstattung).laden, karte)
	task.spawn(function()
		require(Server.Figur).laden()
		bereit = true
	end)
end

function M.start(karte)
	M.vorladen(karte)
	-- Zuerst die echte Figur holen, denn die Runde kopiert sie gleich beim Start.
	while not bereit do
		task.wait()
	end
	local Runde = require(Server.Runde)
	require(Server.Ankunft).warte()
	Runde.start()
end

return M
