-- Berechnet zufällige Punkte in einem Ring um den Startpunkt.
local Positionen = {}

-- `zufall` liefert Zahlen von 0 bis 1 (z. B. math.random).
function Positionen.imRing(innen: number, aussen: number, zufall: () -> number): (number, number)
	local winkel = zufall() * 2 * math.pi
	local abstand = innen + (aussen - innen) * zufall()
	return math.cos(winkel) * abstand, math.sin(winkel) * abstand
end

return Positionen
