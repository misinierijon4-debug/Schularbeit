-- Nicht durchklickbar: Ein Spieler, der nur hinläuft und sofort jeden Knopf drückt, gewinnt nie.
-- Auch wer alles zufällig richtig rät, gewinnt ohne Spuren nicht. Start: lune run tests/kirmesspiel/faul [Art]
local process = require("@lune/process")
local Welt = require("./welt")
local Spieler = require("./spieler")
local FAELLE = {
	{ "faul, wirft geradeaus auf die nächste Maske", { faul = 1 } },
	{ "faul, aber mit perfektem Ziel", { faul = 2 } },
	{ "faul, perfektes Ziel, läuft auch zu den Spuren", { faul = 3 } },
	{ "faul, perfektes Ziel und rät immer richtig", { faul = 2, glueck = true } },
	{ "spielt normal, beachtet Hasan aber nie", { blind = true }, true },
}
local nur = tonumber(process.args[1])
for art, fall in FAELLE do
	if nur and nur ~= art then
		continue
	end
	local gewonnen, treffer, klau, zeit = 0, 0, 0, 0
	local LAEUFE = fall[3] and 24 or 8 -- knapper Ausgang braucht mehr Runden
	for saat = 1, LAEUFE do
		local anzahl = fall[3] and 1 or ({ 4, 2, 1 })[saat % 3 + 1]
		local s = Welt.neu({ table.unpack({ "Eins", "Zwei", "Drei", "Vier" }, 1, anzahl) }, { saat = saat * 17 })
		local bots = {}
		for nr, p in s.leute do
			local o = table.clone(fall[2])
			o.nr, o.zufall = nr, Welt.zufall(saat * 50 + nr)
			bots[nr] = Spieler.neu(s, p, o)
		end
		local meiste = 0
		local d = Spieler.spiele(s, bots, 900, function()
			meiste = math.max(meiste, (s.a("Treffer") or 0) / math.max(s.a("Ziel") or 1, 1))
		end)
		for _, g in s.post do
			klau += g.name == "Zugriff" and g.p == s.leute[1] and 1 or 0
		end
		zeit += d.Fahrt / LAEUFE
		treffer += meiste / LAEUFE
		gewonnen += s.a("Gut") and 1 or 0
	end
	print(
		`{fall[1]}: gewinnt {gewonnen} von {LAEUFE}, höchstens {math.round(treffer * 100)} % der Masken, Hasan greift {klau / LAEUFE} Mal zu, Fahrt {math.round(
			zeit
		)} s`
	)
	if fall[3] then
		assert(klau / LAEUFE >= 3 and gewonnen <= LAEUFE / 2, "Hasan muss spürbar eingreifen")
	else
		assert(gewonnen == 0, "Die Nacht lässt sich durchklicken")
	end
end
