-- Die Spieluhr am Kessel ist zu hören: erst das Aufziehen, dann tickt sie, dann klappert das Werk.
-- Nur vorhandene Geräusche. Wann es klappert und ob Alan kommt, entscheidet server/Spieluhr.luau.
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))
local M = {}
function M.neu(k)
	k.ereignis.OnClientEvent:Connect(function(name, d)
		if name == "Spieluhr" then
			if d.wer == k.me then
				k.anzeige.warne(k.t(`In {d.zeit} Sekunden klappert es hier. Schleich weg!`), 3.5)
			end
			for i = 1, 6 do
				Geraeusch.spiele("Schalter", d.ort, 0.55, 1.5 + 0.12 * i, 60, 2)
				task.wait(0.14)
			end
			for _ = 1, d.zeit - 1 do
				task.wait(0.9)
				Geraeusch.spiele("Schalter", d.ort, 0.35, 2.6, 60, 2)
			end
		elseif name == "Spieluhrwerk" then
			if Geraeusch.hat("Dose") then
				Geraeusch.spiele("Dose", d.ort, 1, 1.3, 150)
			end
			for i = 1, 14 do
				Geraeusch.spiele("Schalter", d.ort, 0.8, i % 2 == 0 and 2.1 or 1.7, 150, 2)
				Geraeusch.spiele("Aufprall", d.ort, 0.5, 2 + 0.3 * (i % 3), 150, 2)
				task.wait(0.17)
			end
		end
	end)
	return {}
end
return M
