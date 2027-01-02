-- Nacht 1, die Fabrik. Genau der Ablauf, der früher in init.server.luau stand.
local Server = script.Parent.Parent
local M = {}
local laeuft, bereit = false, false
local frist = 0

-- Darf schon beginnen, bevor die Gruppe da ist. Läuft nur einmal.
function M.vorladen(karte)
	if laeuft then
		return
	end
	laeuft = true
	frist = os.clock() + 5
	-- 3D-Teile der Karte laden nebenher. Bis sie da sind, stehen die einfachen Ersatzteile.
	task.spawn(require(Server.Ausstattung).laden, karte)
	task.spawn(function()
		local ok, fehler = pcall(function()
			require(Server.Figur).laden()
		end)
		bereit = true
		if not ok then
			warn("Alan: Ersatzfigur wird verwendet: " .. tostring(fehler))
		end
	end)
end

function M.start(karte, stufe)
	M.vorladen(karte)
	-- Kurze Importe erhalten den Vorzug. Ein langsamer Assetserver darf den bereits
	-- mitgelieferten Alan und damit die gesamte Gruppe nicht am Spielen hindern.
	while not bereit and os.clock() < frist do
		task.wait(0.05)
	end
	local Ankunft = require(Server.Ankunft)
	local Runde = require(Server.Runde)
	Ankunft.warte()
	-- Vor der ersten Runde, danach bleibt die Stufe auf diesem Server gleich
	require(Server.Stufenwahl).gilt(stufe or Ankunft.stufe())
	Runde.start()
end

return M
