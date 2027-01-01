-- Macht aus Linien dünne Teile, die wie Kreide aussehen. Reine Rechnung: gleiche Eingabe, gleiches Ergebnis.
-- Weiße Kreide ist von den Spielern. Rote ist von Roan und immer zackig, damit man sie auch ohne Farben erkennt.
local Formen = require(script.Parent.Formen)
local M = {
	WEISS = Color3.fromRGB(226, 223, 208),
	ROT = Color3.fromRGB(206, 52, 40),
}

-- Kurze Stücke { x1, y1, x2, y2 } entlang der Linie, leicht wackelig
function M.stuecke(punkte, laenge, wackeln, zackig)
	local aus = {}
	local ax, ay = punkte[1][1], punkte[1][2]
	local nr = 0
	for i = 2, #punkte do
		local a, b = punkte[i - 1], punkte[i]
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local l = math.sqrt(dx * dx + dy * dy)
		if l > 1e-6 then
			local n = math.max(zackig and 2 or 1, math.round(l / laenge))
			for k = 1, n do
				nr += 1
				local u = k / n
				local versatz = 0
				if k < n then
					versatz = zackig and (nr % 2 == 0 and 1 or -1) * wackeln * 2.4
						or math.sin(nr * 2.7 + a[1] * 3.1 + b[2] * 1.7) * wackeln
				end
				local x, y = a[1] + dx * u - dy / l * versatz, a[2] + dy * u + dx / l * versatz
				table.insert(aus, { ax, ay, x, y })
				ax, ay = x, y
			end
		end
	end
	return aus
end

-- Lage und Größe eines Stücks auf einer Ebene: ebene zeigt mit X nach rechts, Y nach oben, Z zum Betrachter
function M.teil(ebene, s, dick)
	local dx, dy = s[3] - s[1], s[4] - s[2]
	local l = math.sqrt(dx * dx + dy * dy)
	return ebene * CFrame.new((s[1] + s[3]) / 2, (s[2] + s[4]) / 2, 0) * CFrame.Angles(0, 0, math.atan2(dy, dx)),
		Vector3.new(l + dick * 0.8, dick, dick * 0.5)
end

-- Saubere Form als Linien mit Mitte bei 0/0, y nach oben. hoch: Höhe, breit: stattdessen auf diese Breite bringen
function M.form(art, hoch, breit)
	local x1, y1, x2, y2 = Formen.kasten(Formen.sauber[art])
	local k = breit and breit / (x2 - x1) or hoch / (y2 - y1)
	local aus = {}
	for _, s in Formen.sauber[art] do
		local neu = {}
		for _, p in s do
			table.insert(neu, { (p[1] - (x1 + x2) / 2) * k, -(p[2] - (y1 + y2) / 2) * k })
		end
		table.insert(aus, neu)
	end
	return aus
end

return M
