-- Die Kunststunde wurde in einem Nachbau geübt. Im echten Klassenzimmer 1a steht das Pult mitten vor der Tafel.
-- Nur dafür ein paar andere Plätze. Server und Handy rufen richte() auf, bevor die Stunde beginnt.
local Zahlen = require(script.Parent.Parent.Kunststunde.Zahlen)
local Bewegung = require(script.Parent.Parent.Kunststunde.Bewegung)
local M = {}

function M.richte()
	Zahlen.Zurueck = 9.5 -- wer aus der Tafel kommt, steht hinter dem Pult
	Zahlen.Griffplatz = { -53.4, 1.1, 4 }
	Zahlen.Start = { { -50.6, 9.5 }, { -47, 9.5 }, { -54, 9.5 }, { -43.6, 9.5 } }
	Zahlen.Roan.Ecke = { -55.4, 9.5 }
	for _, w in Bewegung.WEGE do
		if w[2] == "Ecke" then
			w[3] = { { -40.8, 24 }, { -40.8, 9.5 } }
		end
	end
	Bewegung.BLICK.Ecke = { 1, -0.45 } -- zum Pult, auf dem getanzt wird
	table.clear(Bewegung.LAUF)
	for i, p in { { -44.2, 3.4 }, { -42.8, 4.6 }, { -42.8, 8.6 }, { -45.4, 9.3 } } do
		Bewegung.LAUF[i] = p
	end
	Bewegung.TANZ = Vector3.new(-48, 3.35, 6.4)
end
return M
