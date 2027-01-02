-- Die drei Schwierigkeitsstufen. „Leicht“ ist genau das, was in Level/Fabrik.luau steht.
-- „Mittel“ und „Schwer“ nennen nur, was anders ist. Gewählt wird im Aufzug (server/Stufenwahl.luau).
-- In jeder Stufe gilt: Alan warnt vor dem Angriff, und wer rennt, ist schneller als er (tests/schwierigkeit.luau).
local M = {
	STANDARD = "Leicht",
	REIHE = { "Leicht", "Mittel", "Schwer" }, -- von leicht nach schwer
}

M.WERTE = {
	Leicht = {},
	Mittel = {
		-- Streife und Jagd. Gehen ist 13, Rennen 26
		Tempo = {
			Strom = { 9, 13.5 },
			Rezept = { 9.5, 14 },
			Kuehlen = { 10, 14.5 },
			Schluessel = { 10, 14.5 },
			Flucht = { 12, 16 },
			Tor = { 12, 16 },
		},
		Gruppe = { Vorsprung = 8 },
		Ruhe = 65,
		Reichweite = 42,
		Hoeren = 32,
		HoerenGehen = 10,
		Gedaechtnis = 5,
		Schrecksekunde = 2.1,
		SchreckAlarm = 1.15,
		Starren = 0.55,
		Naehe = 0.5,
		Rohrpause = 65,
		Abzug = 9,
		Ausdauer = 11,
		Batterie = { Haltbar = 150 },
		Dosen = { Betaeubung = 3.5 },
		Flucht = { Gitter = { Unten = 6 } },
		Luft = { Reaktion = 1.15 },
		Warnung = { Ringweite = 42 }, -- der Pfeil zeigt ihn immer schon, bevor er einen sehen kann
		Regie = { Ruhe = { 38, 60 }, Aufbau = { 25, 35 } },
		Gefahren = { WellenPause = { 125, 200 } },
	},
	Schwer = {
		Tempo = {
			Strom = { 10, 15 },
			Rezept = { 10.5, 15.5 },
			Kuehlen = { 11, 16 },
			Schluessel = { 11, 16 },
			Flucht = { 13, 17.5 },
			Tor = { 13, 17.5 },
		},
		Gruppe = { Vorsprung = 7 },
		Ruhe = 50,
		Reichweite = 50,
		Hoeren = 40,
		HoerenGehen = 13,
		Gedaechtnis = 7,
		Schrecksekunde = 1.6,
		SchreckAlarm = 1,
		Starren = 0.4,
		Naehe = 0.65,
		Rohrpause = 50,
		Abzug = 8,
		Leben = 2,
		Ausdauer = 10,
		Batterie = { Haltbar = 120 },
		Dosen = { Betaeubung = 3 },
		Flucht = { Gitter = { Unten = 5 } },
		Luft = { Reaktion = 1 },
		Warnung = { Herzweite = 70, Ringweite = 50 },
		Regie = { Ruhe = { 30, 50 }, Aufbau = { 25, 32 } },
		Gefahren = { WellenPause = { 100, 160 } },
	},
}

-- Nur bekannte Stufen, sonst nil. wert darf alles sein, auch etwas Gefälschtes
function M.pruefe(wert)
	return type(wert) == "string" and table.find(M.REIHE, wert) and wert or nil
end

-- Die Stufe mit den meisten Stimmen. Bei Gleichstand gilt die leichtere, ohne Stimmen der Standard
function M.mehrheit(stimmen)
	local beste, meiste = M.STANDARD, 0
	for _, stufe in M.REIHE do
		local n = 0
		for _, s in stimmen do
			n += s == stufe and 1 or 0
		end
		if n > meiste then
			beste, meiste = stufe, n
		end
	end
	return beste
end

local geaendert = setmetatable({}, { __mode = "k" })
local function setze(liste, ziel, werte)
	for k, v in werte do
		if type(v) == "table" and #v == 0 then
			setze(liste, ziel[k], v)
		else
			table.insert(liste, { ziel, k, ziel[k] })
			ziel[k] = v
		end
	end
end
-- Ändert die Zahlen an Ort und Stelle, damit alle Module, die sie schon geladen haben, sie auch sehen.
-- Was eine frühere Stufe geändert hat, wird vorher zurückgestellt.
function M.anwenden(cfg, stufe)
	for _, a in geaendert[cfg] or {} do
		a[1][a[2]] = a[3]
	end
	local liste = {}
	geaendert[cfg] = liste
	setze(liste, cfg, M.WERTE[M.pruefe(stufe) or M.STANDARD])
end

return M
