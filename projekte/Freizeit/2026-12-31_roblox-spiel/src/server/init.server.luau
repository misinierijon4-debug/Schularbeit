-- Der öffentliche Server ist die Lobby, jede Gruppe spielt auf ihrem eigenen Server (Betriebsart.luau).
local Betriebsart = require(script.Betriebsart)
local Ankunft = require(script.Ankunft)
local art = Betriebsart.jetzt()
Betriebsart.setze(art)
require(script.Sprachwahl).start()
Ankunft.start()
require(script.Speicher).start()
if art == "Lobby" then
	require(script.Heft).start()
	-- Kehrt nur in Studio zurück, wenn eine Gruppe losfährt
	require(script.Lobby).start(game:GetService("RunService"):IsStudio())
end
-- Ab hier: das Spiel
Ankunft.halten()
workspace:WaitForChild("Lobby"):Destroy()
Betriebsart.setze("Spiel")
-- 3D-Teile der Karte laden nebenher. Bis sie da sind, stehen die einfachen Ersatzteile.
task.spawn(require(script.Ausstattung).laden, workspace:WaitForChild("Fabrik"))
-- Zuerst die echte Figur holen, denn die Runde kopiert sie gleich beim Start.
require(script.Figur).laden()
local Runde = require(script.Runde)
Ankunft.warte()
Runde.start()
