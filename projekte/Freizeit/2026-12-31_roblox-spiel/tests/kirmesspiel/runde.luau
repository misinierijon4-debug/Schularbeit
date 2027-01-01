-- Ganze Runden mit 1 bis 4 Testspielern, von der Ankunft bis zum Ende. Misst die Dauer. Start: lune run tests/kirmesspiel/runde [Spielerzahl]
local process = require("@lune/process")
local Welt = require("./welt")
local Spieler = require("./spieler")
local NAMEN = { "Eins", "Zwei", "Drei", "Vier" }
local WIE_OFT = 8
-- plan-kirmes.md: 12 bis 15 Minuten = Einlass 1 + drei Akte + Finale rund 2. Ein Akt dauert also 3 bis 4 Minuten,
-- Einlass und ein Akt zusammen 4 bis 5 Minuten (ohne Vorspann und Schlussfilm)
local PLAN = { 4 * 60, 5 * 60 }

local function minuten(t)
	return string.format("%d:%02d", t // 60, t % 60)
end
local nur = tonumber(process.args[1])
for _, anzahl in nur and { nur } or { 1, 2, 3, 4 } do
	local summe, kern, gute, arten, teile = 0, 0, 0, {}, {}
	local wenig, viel = math.huge, 0
	for saat = 1, WIE_OFT do
		local s = Welt.neu({ table.unpack(NAMEN, 1, anzahl) }, { saat = saat * 31 + anzahl })
		local bots = {}
		for nr, p in s.leute do
			bots[nr] = Spieler.neu(s, p, { nr = nr, neugierig = nr == anzahl, zufall = Welt.zufall(saat * 100 + nr) })
		end
		local letzte = {}
		local d = Spieler.spiele(s, bots, 900, function(phase)
			for _, name in { "Treffer", "Ziel", "Chips", "Gut" } do
				letzte[name] = s.a(name)
			end
			assert(phase ~= "Fahrt" or s.a("Treffer") <= s.a("Ziel"))
		end)
		s.laufe(1)
		assert(#s.geschafft == 1 and s.geschafft[1] == s.a("Gut"), "Genau eine Meldung am Ende")
		for _, g in s.post do
			if g.name == "Urteil" and g.p == s.leute[1] then
				arten[g.daten.art] = (arten[g.daten.art] or 0) + 1
			end
		end
		gute += s.a("Gut") and 1 or 0
		summe += d.alles
		local k = d.alles - d.Ankunft - d.Urteil
		kern += k
		wenig, viel = math.min(wenig, k), math.max(viel, k)
		for name, t in d do
			teile[name] = (teile[name] or 0) + t / WIE_OFT
		end
	end
	print(
		`{anzahl} Spieler: im Schnitt {minuten(summe / WIE_OFT)} mit Filmen, {minuten(kern / WIE_OFT)} ohne Vorspann und Schluss ({minuten(
			wenig
		)} bis {minuten(viel)}), Plan {minuten(PLAN[1])} bis {minuten(PLAN[2])}`
	)
	local zeile = {}
	for _, name in { "Ankunft", "Einlass", "Fahrt", "Zelt", "Anklage", "Urteil" } do
		table.insert(zeile, `{name} {minuten(teile[name])}`)
	end
	print("   " .. table.concat(zeile, ", "))
	print(
		`   gutes Ende {gute} von {WIE_OFT}, Anklage: richtig {arten.richtig or 0}, nur geraten {arten.geraten or 0}, falsch {arten.falsch or 0}`
	)
	assert(gute >= 2, "Mit normalem Spiel muss man gewinnen können")
	assert(wenig > 100, "Zu schnell vorbei")
end
