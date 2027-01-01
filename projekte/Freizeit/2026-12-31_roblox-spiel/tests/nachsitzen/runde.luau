-- Nacht 3 von der Ankunft bis zum Ende: zu zweit (das ist der Maßstab), allein und zu viert mit normalem Tempo, dazu faule und achtlose Spieler.
-- Misst die Spielzeit und vergleicht sie mit dem Plan. Start: lune run tests/nachsitzen/runde
local process = require("@lune/process")
local Welt = require("./welt")
local Spieler = require("./spieler")
local NAMEN = { "Eins", "Zwei", "Drei", "Vier" }

-- Spielt bis zum Ende oder bis die Zeit um ist
local function spiele(anzahl, art, hoechstens, saat)
	local s = Welt.neu({ table.unpack(NAMEN, 1, anzahl) }, { saat = saat })
	local leute = {}
	for i, p in s.leute do
		leute[i] = Spieler.neu(s, p, art)
	end
	local zeiten, phase, seit, meiste, verluste, letzter = {}, "Ankunft", 0, 0, 0, 0
	local folge, art0, ab, gong = {}, nil, 0, nil
	local schrecken = {}
	local kiste = false
	s.laufe(hoechstens, function()
		local jetzt = not s.a("Gong") and s.a("Aufgabe") or nil
		if jetzt ~= art0 then
			if art0 then
				table.insert(folge, string.format("%s %d", art0, s.welt.zeit - ab))
			end
			art0, ab = jetzt, s.welt.zeit
		end
		if s.a("SchreckArt") ~= gong then
			gong = s.a("SchreckArt")
			table.insert(schrecken, gong)
		end
		kiste = kiste or s.leute[1]:GetAttribute("Schwamm") == true
		local neu = s.a("Phase")
		if neu ~= phase then
			zeiten[phase] = (zeiten[phase] or 0) + s.welt.zeit - seit
			phase, seit = neu, s.welt.zeit
		end
		for _, b in leute do
			b.schritt()
		end
		local n = s.a("Richtig") or 0
		verluste += n < letzter and 1 or 0
		letzter = n
		meiste = math.max(meiste, n)
		return phase == "Ende"
	end)
	zeiten[phase] = (zeiten[phase] or 0) + s.welt.zeit - seit
	local fang, gemalt, fehler, rettungen = 0, 0, 0, 0
	for _, b in leute do
		fang += b.fang
		gemalt += b.gemalt
		fehler += b.fehler
		rettungen += b.rettungen
	end
	return {
		s = s,
		folge = folge,
		schrecken = schrecken,
		kiste = kiste,
		ende = phase == "Ende",
		phase = phase,
		zeit = s.welt.zeit,
		zeiten = zeiten,
		richtig = letzter,
		meiste = meiste,
		verluste = verluste,
		fang = fang,
		gemalt = gemalt,
		fehler = fehler,
		rettungen = rettungen,
	}
end
local function kurz(e)
	local z = e.zeiten
	return string.format(
		"Ankunft %d s, Kunst %d s, Film %d s, Pause %d s, Mathe %d s, zusammen %.1f min. Erwischt %d, befreit %d, Aufgaben verloren %d. Kiste: %s. Schreck: %s. Sekunden je Aufgabe: %s",
		z.Ankunft or 0,
		z.Stunde or 0,
		z.Film or 0,
		z.Pause or 0,
		z.Mathe or 0,
		e.zeit / 60,
		e.fang,
		e.rettungen,
		e.verluste,
		e.kiste and "ja" or "nein",
		table.concat(e.schrecken, " "),
		table.concat(e.folge, ", ")
	)
end

local PRUEFE = {
	gut = function(anzahl, saat)
		local e = spiele(anzahl, "gut", 1200, saat * 31)
		print(`{anzahl} Spieler, Saat {saat}: {kurz(e)}`)
		assert(e.ende, `{anzahl} Spieler kommen nicht ans Ende: {e.phase}, {e.richtig} Runden`)
	end,
	faul = function(anzahl, saat)
		local e = spiele(anzahl, "faul", 900, saat * 17)
		print(
			`Faul, {anzahl} Spieler, Saat {saat}: {e.phase}, höchstens {e.meiste} Runden. {kurz(e)}, {e.fehler} Mal falsch gemalt`
		)
		assert(not e.ende, "Wer nur alles sofort drückt, darf nicht gewinnen")
		assert(e.fang > 0 and e.fehler > 0)
	end,
	achtlos = function(anzahl, saat)
		local e = spiele(anzahl, "achtlos", 900, saat * 13)
		print(`Achtlos, Saat {saat}: {kurz(e)}, {e.phase}`)
		assert(e.fang > 0 and e.verluste > 0, "Wer Roan ignoriert, muss etwas verlieren")
	end,
}
-- Mit „gut 4 2“ läuft nur ein Fall, sonst die Auswahl für pruefen.sh
local art, anzahl, saat = process.args[1], process.args[2], process.args[3]
if art then
	PRUEFE[art](tonumber(anzahl), tonumber(saat))
else
	for _, v in
		{ { "gut", 2, 1 }, { "gut", 1, 1 }, { "gut", 4, 1 }, { "faul", 1, 1 }, { "faul", 2, 1 }, { "achtlos", 2, 1 } }
	do
		PRUEFE[v[1]](v[2], v[3])
	end
end
