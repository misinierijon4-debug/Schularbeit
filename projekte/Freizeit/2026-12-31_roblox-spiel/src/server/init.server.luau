local karte = workspace:WaitForChild("Fabrik")
require(script.Ausstattung).einrichten(karte, game:GetService("ServerStorage"):FindFirstChild("Fabrikteile"))
require(script.Runde).start()
