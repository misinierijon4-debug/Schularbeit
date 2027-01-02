-- Ganze Runden mit Testspielern: Wie lange dauert eine Runde, wie oft fängt Hasan jemanden, und ist es irgendwann langweilig?
-- Start: lune run tests/kirmesspiel/jagd <Spieler> [Art] [Läufe] [laut|echt|-] [erste Saat] [Fahrgeschäft, das fehlt]
local args = require("@lune/process").args
local Welt = require("./welt")
local Spieler = require("./spieler")
local zahl, art = tonumber(args[1]) or 2, args[2] or "gut"
local laeufe, laut = tonumber(args[3]) or 1, args[4] == "laut"
local erste = tonumber(args[5]) or 1 -- so lassen sich Läufe auf mehrere Kerne verteilen
local summe = { dauer = 0, gut = 0, fang = 0, stille = 0 }
for saat = erste, erste + laeufe - 1 do
	math.randomseed(saat * 97 + zahl)
	local s =
		Welt.neu(table.move({ "A", "B", "C", "D" }, 1, zahl, 1, {}), { ersatz = args[4] ~= "echt", fehlt = args[6] })
	for i, p in s.leute do
		p.UserId = i
	end
	s.start()
	local z = Welt.zufall(saat)
	local bots = {}
	for i, p in s.leute do
		bots[i] = Spieler.neu(s, p, art, z)
	end
	local beginn, vor, gelesen = s.welt.zeit, s.welt.zeit, 0
	local zaehler, zuletzt, stille, stilleBei, arten = {}, s.welt.zeit, 0, 0, {}
	local modus
	local ok = s.laufe(900, function()
		local t = s.welt.zeit
		local dt = t - vor
		vor = t
		if dt > 0 then
			for _, b in bots do
				b.schritt(dt)
			end
		end
		local h = s.runde.runde().hasan
		-- Ersatzfahrten sind stumm: Sind alle unterwegs, zählt das nicht als Stille
		if args[4] ~= "echt" then
			local draussen = s.a("Phase") == "Finale"
			for _, p in s.leute do
				draussen = draussen or (p:GetAttribute("Fahrt") or "") == ""
			end
			if not draussen or s.a("Phase") == "Finale" then
				zuletzt = t
			end
		end
		if laut and h.modus() ~= modus then
			modus = h.modus()
			print(string.format("%5.1f  Hasan %s bei %.0f,%.0f", t - beginn, modus, h.ort.X, h.ort.Z))
		end
		while gelesen < #s.post do
			gelesen += 1
			local g = s.post[gelesen]
			if g.p == s.leute[1] and g.zeit >= beginn then
				local was = g.name == "Ton" and g.daten.name
					or g.name == "Karte" and "Karte:" .. g.daten.art
					or g.name == "Ansage" and "Ansage:" .. g.daten.satz
					or g.name
				if was ~= "Aufprall" and was ~= "Flug" then
					if g.zeit - zuletzt > stille then
						stille, stilleBei = g.zeit - zuletzt, g.zeit - beginn
					end
					zuletzt = g.zeit
				end
				zaehler[was] = (zaehler[was] or 0) + 1
				if laut then
					print(string.format("%5.1f  %s %s", g.zeit - beginn, was, g.daten.wer or ""))
				end
			end
		end
		return s.a("Phase") == "Ende"
	end)
	local dauer = s.welt.zeit - beginn
	local liste = {}
	for k, n in zaehler do
		table.insert(liste, k .. "=" .. n)
	end
	table.sort(liste)
	print(
		string.format(
			"Lauf %d: %s nach %.0f s (Flucht ab %.0f), gefangen %d, längste Stille %.0f s (bis %.0f)",
			saat,
			ok and (s.a("Gut") and "GEWONNEN" or "verloren") or "HÄNGT",
			dauer,
			(s.a("FluchtSeit") or beginn) - beginn,
			zaehler.Fang or 0,
			stille,
			stilleBei
		)
	)
	print("   " .. table.concat(liste, " "))
	summe.dauer += dauer
	summe.gut += s.a("Gut") and 1 or 0
	summe.fang += zaehler.Fang or 0
	summe.stille = math.max(summe.stille, stille)
	assert(ok or art == "kreis", "Die Runde endet nicht")
	assert(stille < 22, "Zu lange passiert nichts")
end
print(
	string.format(
		"%d Spieler, %s: im Schnitt %.0f s, gewonnen %d/%d, gefangen %.1f je Runde, Stille höchstens %.0f s",
		zahl,
		art,
		summe.dauer / laeufe,
		summe.gut,
		laeufe,
		summe.fang / laeufe,
		summe.stille
	)
)
