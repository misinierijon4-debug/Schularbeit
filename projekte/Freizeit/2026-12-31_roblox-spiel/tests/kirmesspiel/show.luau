-- Die ganze Show: drei Akte, jeder mit Tausch und Anklage, dann das Ende. Zu zweit ist der Maßstab.
-- Start: lune run tests/kirmesspiel/show [Spielerzahl, 0 = faul] [nur dieser Akt]
local args = require("@lune/process").args
local Welt = require("./welt")
local Spieler = require("./spieler")
local NAMEN = { "Eins", "Zwei", "Drei", "Vier" }
local anzahl, akt = tonumber(args[1]) or 2, args[2]
local faul = anzahl == 0
local LAEUFE = akt and 8 or 4
local function minuten(t)
	return string.format("%d:%02d", t // 60, t % 60)
end
local gute, chips, summe, je = 0, 0, 0, {}
for saat = 1, LAEUFE do
	local n = faul and ({ 1, 2, 4, 2 })[(saat - 1) % 4 + 1] or anzahl
	local s = Welt.neu({ table.unpack(NAMEN, 1, n) }, { saat = saat * 13 + n, akte = akt and { akt } or "alle" })
	local bots = {}
	for nr, p in s.leute do
		bots[nr] = Spieler.neu(s, p, {
			nr = nr,
			zufall = Welt.zufall(saat * 70 + nr),
			ueberspringt = true,
			faul = faul and 2 or nil,
			glueck = faul and saat % 2 == 0,
		})
	end
	local seit, vorher, hoch, war = {}, nil, 0, 0
	local d = Spieler.spiele(s, bots, 3000, function(phase)
		local jetzt = `{s.a("Ort")} {phase}`
		if jetzt ~= vorher then
			if vorher then
				je[vorher] = (je[vorher] or 0) + (s.welt.zeit - seit[vorher]) / LAEUFE
			end
			vorher = jetzt
			seit[jetzt] = s.welt.zeit
			if phase == "Zelt" then
				je[s.a("Ort") .. " fertig"] = (je[s.a("Ort") .. " fertig"] or 0) + (s.a("Fertig") and 1 or 0)
			end
		end
		assert(s.a("Akt") >= war and s.a("Chips") >= hoch and s.a("Chips") <= s.a("Akt"), "Chips oder Akt springen")
		war, hoch = s.a("Akt"), s.a("Chips")
	end)
	s.laufe(1)
	assert(#s.geschafft == 1 and s.geschafft[1] == s.a("Gut"), "Genau eine Meldung am Ende")
	assert(s.a("Gut") == (s.a("Chips") >= math.min(2, s.a("Akte"))))
	local urteile, filme = 0, 0
	for _, g in s.post do
		if g.p == s.leute[1] then
			if g.name == "Urteil" then
				urteile += 1
				je[g.daten.art] = (je[g.daten.art] or 0) + 1
			end
			filme += g.name == "Film" and g.daten.nr >= 5 and 1 or 0
		end
	end
	assert(urteile == (akt and 1 or 3) and filme == 1, `Je Akt ein Urteil, ein Schlussfilm: {urteile} {filme}`)
	gute += s.a("Gut") and 1 or 0
	chips += s.a("Chips")
	summe += d.alles / LAEUFE
end
print(
	`{faul and "Faul" or anzahl .. " Spieler"}{akt and ", nur " .. akt or ""}: {minuten(summe)}, gutes Ende {gute} von {LAEUFE}, Chips {chips}`
)
for _, name in { "Budengasse", "Geisterbahn", "Spiegelkabinett" } do
	if je[name .. " Fahrt"] then
		print(
			`   {name}: Weg {minuten(je[name .. " Einlass"] or 0)}, Fahrt {minuten(je[name .. " Fahrt"])}, geschafft {je[name .. " fertig"]}, Zelt {minuten(
				je[name .. " Zelt"]
			)}, Anklage {minuten(je[name .. " Anklage"])}`
		)
	end
end
print(`   Anklage richtig {je.richtig or 0}, geraten {je.geraten or 0}, falsch {je.falsch or 0}`)
if faul then
	assert(gute == 0, "Die Show lässt sich durchklicken")
else
	assert(gute >= LAEUFE / 2, "Mit normalem Spiel muss man gewinnen können")
end
