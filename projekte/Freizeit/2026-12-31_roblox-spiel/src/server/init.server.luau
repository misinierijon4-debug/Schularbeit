-- 3D-Teile der Karte laden nebenher. Bis sie da sind, stehen die einfachen Ersatzteile.
task.spawn(require(script.Ausstattung).laden, workspace:WaitForChild("Fabrik"))
-- Zuerst die echte Figur holen, denn die Runde kopiert sie gleich beim Start.
require(script.Sprachwahl).start()
require(script.Figur).laden()
require(script.Runde).start()
