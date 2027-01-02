-- Gemeinsame Maße für die sichtbare Fahrt, Sättel und die Sichtprüfung.
local M = {
	-- Freie Enden der Wege, außerhalb von Reling, Buden und Laternen.
	fundorte = {
		Vector3.new(-30, 1, -8),
		Vector3.new(30, 1, -8),
		Vector3.new(-20, 1, 28),
		Vector3.new(20, 1, 28),
	},
	pult = Vector3.new(0, 3, 15.8),
	strahler = { Vector3.new(-8, 3, 17), Vector3.new(8, 3, 17) },
	hoehen = { 3.25, 4.35, 3.7, 4.55, 3.2, 4.3, 3.75, 4.5 },
}
function M.pferd(i, winkel)
	return CFrame.Angles(0, winkel + (i - 1) * math.pi / 4, 0)
		* CFrame.new(0, M.hoehen[i], 9.75)
		* CFrame.Angles(0, math.pi / 2, 0)
end
function M.sattel(i, winkel)
	return M.pferd(i, winkel) * CFrame.new(0, 1.95, -0.75) * CFrame.Angles(0, math.pi, 0)
end
return M
