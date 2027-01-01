-- Der öffentliche Server ist die Lobby, jede Gruppe spielt auf ihrem eigenen Server (Betriebsart.luau).
local Betriebsart = require(script.Betriebsart)
local Ankunft = require(script.Ankunft)
local Stufenwahl = require(script.Stufenwahl)
local stufe -- nur in Studio, sonst reist sie mit
local art = Betriebsart.jetzt()
Betriebsart.setze(art)
require(script.Sprachwahl).start()
Ankunft.start()
require(script.Speicher).start()
if art == "Lobby" then
	require(script.Heft).start()
	Stufenwahl.start()
	-- Kehrt nur in Studio zurück, wenn eine Gruppe losfährt
	stufe = require(script.Lobby).start(game:GetService("RunService"):IsStudio())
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
-- Vor der ersten Runde, danach bleibt die Stufe auf diesem Server gleich
Stufenwahl.gilt(stufe or Ankunft.stufe())
Runde.start()
