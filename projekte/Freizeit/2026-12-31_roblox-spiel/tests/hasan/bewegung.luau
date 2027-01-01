-- Start: lune run tests/hasan/bewegung
-- Hasans eigene Bewegungen: gültige Zahlen, ruhiger Kopf, Füße rutschen nicht, der Takt stimmt, schnell genug fürs Handy.
local Hasan = require("../../src/shared/HasanPosen")
local Bewegung = require("../../src/shared/Level/HasanBewegung")

local V = vector.create
local DT = 1 / 60
local ALLE = {
	"Ruhe",
	"Streife",
	"Horchen",
	"Suche",
	"Umziehen",
	"Verkleidet",
	"Zucken",
	"Enttarnt",
	"Benommen",
	"Verbeugung",
	"Jagd",
	"Verschwinden",
	"Pappfigur",
	"Fang",
	"Herablassen",
	"MaskeAnbieten",
	"Winken",
	"Beifall",
	"ZweitesGesicht",
	"MaskeAbnehmen",
}
local TEMPO = { Streife = { 5, 7, 8.5, 10 }, Jagd = { 12, 15, 18 }, Verkleidet = { 6, 8 } }

local function gueltig(haltung, wo)
	for name, g in Hasan.gelenke(haltung) do
		local d, o = g.dreh, g.ort
		local laenge = d.x * d.x + d.y * d.y + d.z * d.z + d.w * d.w
		assert(math.abs(laenge - 1) < 1e-3, `{wo}: {name} ist keine gültige Drehung`)
		assert(vector.magnitude(o) < 4, `{wo}: {name} reißt ab`)
		assert(name == "RootJoint" or vector.magnitude(o) == 0, `{wo}: {name} ist aus dem Gelenk gerutscht`)
	end
end

-- Jede Bewegung und jeder Übergang 60 Sekunden lang
for _, von in ALLE do
	for _, nach in ALLE do
		local tv, tn = (TEMPO[von] or { 0 })[1], (TEMPO[nach] or { 0 })[1]
		for versuch = 0, 12 do
			local a = Hasan.haltung(von, versuch * 0.1, versuch * 0.37, tv, 0.05)
			for i = 0, 10 do
				local b = Hasan.haltung(nach, i * 0.02, i * 0.1, tn, 0)
				gueltig(Hasan.uebergang(a, b, i / 10), `{von} -> {nach}`)
			end
		end
	end
	for _, tempo in TEMPO[von] or { 0 } do
		local phase, dauer = 0, Bewegung.DAUER[von] or 2
		for bild = 0, 60 * 60 do
			phase += Hasan.schlaege(von, tempo * DT, tempo)
			gueltig(Hasan.haltung(von, (bild * DT) % dauer, phase, tempo, 0.1 * math.sin(bild / 200)), von)
		end
	end
end
gueltig(Hasan.haltung("GibtEsNicht", 1, 2, 7), "unbekannt")
assert(
	Hasan.haltung("GibtEsNicht", 1, 2, 7).hals == Hasan.haltung("Streife", 1, 2, 7).hals,
	"unbekannter Zustand ist nicht Streife"
)

-- Gleiche Eingabe, gleiches Ergebnis
assert(Hasan.haltung("Jagd", 3, 7.3, 15).fussL.ort == Hasan.haltung("Jagd", 3, 7.3, 15).fussL.ort, "nicht rein")

-- Füße: Was am Boden steht, bleibt auf seinem Fleck. Der Hals bleibt beim Gehen auf einer Höhe.
for _, zustand in { "Streife", "Jagd" } do
	for _, tempo in TEMPO[zustand] do
		for _, kurve in { 0, 0.1, -0.1 } do
			local phase, blick, ort = 0, 0, V(0, 0, 0)
			local stand, luft, tiefster, hoechster = {}, 0, math.huge, -math.huge
			for _ = 1, 60 * 20 do
				local ds = tempo * DT
				phase += Hasan.schlaege(zustand, ds, tempo)
				blick += kurve * ds / 2
				ort += V(-math.sin(blick), 0, -math.cos(blick)) * ds
				blick += kurve * ds / 2
				local h = Hasan.haltung(zustand, 0, phase, tempo, kurve)
				tiefster, hoechster = math.min(tiefster, h.hals.y), math.max(hoechster, h.hals.y)
				local oben = 0
				for name, fuss in { L = h.fussL, R = h.fussR } do
					local p = fuss.ort
					assert(p.y >= 0, `{zustand}: Fuß im Boden`)
					if p.y == 0 then
						local c, s = math.cos(blick), math.sin(blick)
						local welt = ort + V(p.x * c + p.z * s, 0, -p.x * s + p.z * c)
						stand[name] = stand[name] or welt
						local weg = vector.magnitude(welt - stand[name])
						assert(weg < 0.15, `{zustand} {tempo} Kurve {kurve}: Fuß {name} rutscht {weg}`)
					else
						stand[name] = nil
						oben += 1
					end
				end
				luft += if oben == 2 then 1 else 0
			end
			local welle = hoechster - tiefster
			assert(zustand ~= "Streife" or welle <= 0.1, `der Kopf schwankt {welle}`)
			assert(zustand ~= "Jagd" or (welle > 0.3 and welle <= 0.6), `die Welle im Galopp ist {welle}`)
			assert(zustand ~= "Jagd" or luft > 60, "ein Galopp braucht einen Sprung")
		end
	end
end

-- Takt: Im üblichen Tempo dauert ein Schlag 0,42 Sekunden, in der Jagd halb so lang
for _, v in { { "Streife", 7, 0.42 }, { "Streife", 9, 0.42 }, { "Jagd", 12, 0.21 }, { "Jagd", 15, 0.21 } } do
	local schlag = 1 / Hasan.schlaege(v[1], v[2], v[2])
	assert(math.abs(schlag - v[3]) < 1e-6, `{v[1]}: ein Schlag dauert {schlag}`)
end

-- Jede große Bewegung beginnt höchstens 0,05 Sekunden neben der Eins
local function beginn(zustand, ab, bis, wert)
	local start, ziel = wert(Hasan.haltung(zustand, ab, 0, 0)), nil
	for t = ab, bis, 0.005 do
		ziel = wert(Hasan.haltung(zustand, t, 0, 0))
		if math.abs(ziel - start) > 0.08 then
			return t
		end
	end
	error(zustand .. " bewegt sich nicht")
end
local hals = function(h)
	return h.hals.y
end
local hoch = beginn("Verbeugung", 1.2, 1.4, hals)
assert(math.abs(hoch - 3 * Bewegung.SCHLAG) <= 0.05, `aus der Verbeugung schnellt er bei {hoch} hoch`)
local arm = beginn("Enttarnt", 0, 0.5, function(h)
	return h.ellbogenR.x * 10
end)
assert(math.abs(arm - Bewegung.TAUSCH) <= 0.05, `der Arm schießt erst bei {arm} heraus`)
assert(Hasan.haltung("Verbeugung", 1.1, 0, 0).hals.y < 4.5, "keine tiefe Verbeugung")
assert(Bewegung.KONFETTI + Bewegung.STAUB <= 40, "zu viele Partikel")

-- Rechenzeit: höchstens 0,5 Millisekunden je Bild
local seit = os.clock()
for i = 1, 5000 do
	Hasan.gelenke(Hasan.haltung("Streife", i, i * 0.1, 7))
end
local ms = (os.clock() - seit) / 5000 * 1000
assert(ms < 0.5, `eine Haltung kostet {ms} ms`)
print(string.format("Hasans Bewegungen: ok, %.3f ms je Haltung", ms))
