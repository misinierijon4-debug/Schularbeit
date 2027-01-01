-- Weltpunkte der vorhandenen vier Scheiben vor der Innenwand. X steigt zur Rückwand.
local V = Vector3.new
local M = {
	name = "Spiegelkabinett",
	mitte = V(0, 3, 33),
	z = { -23, -17.2, -11, -5 },
	pult = V(54, 3, -14),
	matte = V(52, 3, -14),
	schritte = { V(0, 0, -4), V(0, 0, 4), V(4, 0, 0), V(-4, 0, 0) },
	innen = { { 59, -20 }, { 60, -7 }, { 52, -23 }, { 57, -9 }, { 54, -18 }, { 60, -13 }, { 52, -5 } },
	aussen = { { 47, -29 }, { 48, -9 }, { 55, 1 } },
	-- Abstand zu den Rändern lässt auch ohne Springen Platz für den Rückweg.
	reihen = 6,
	laeufe = 6,
	vergleiche = 4,
	folgen = { 3, 4, 4, 5 },
}
function M.ort(seite, i)
	return V(seite == 1 and 49 or 59, 3, M.z[i])
end
function M.feld(seite, reihe, spur)
	return V((seite == 1 and 50 or 60) + spur * 2.1, 3, -27 + 4 * reihe)
end
function M.drin(p)
	return p.X > 44 and p.X < 65.4 and p.Z > -33 and p.Z < 5 and p.Y > 0.5 and p.Y < 7
end
return M
