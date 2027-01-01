-- Trefferquote beim Malen (plan-nachsitzen.md): je Form 20 krakelige Zeichnungen, mindestens 90 Prozent erkannt,
-- höchstens 3 Prozent verwechselt. Dazu 300 weitere je Form. Start: lune run tests/kunststunde/erkennen
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local process = require("@lune/process")
local lade = require("./laden").lade
local krakel = require("./krakel")
local Erkennen, Stift, Formen, Zahlen = lade("Erkennen"), lade("Stift"), lade("Formen"), lade("Zahlen")

local function reise(striche)
	local paket = Stift.packe(striche, 800, 400)
	local punkte = 0
	for _, s in paket do
		punkte += #s / 2
	end
	assert(punkte <= Zahlen.Malen.Punkte and #paket <= Zahlen.Malen.Striche)
	return assert(Stift.pruefe(paket))
end

local bogen = {}
local langsam = 0
local function messe(von, bis, merken)
	local alle, falsch = 0, 0
	for _, art in Formen.ARTEN do
		local treffer, verwechselt, wer = 0, 0, {}
		for i = von, bis do
			local roh = krakel.male(art, i)
			local seit = os.clock()
			local ist, werte = Erkennen.erkenne(reise(roh))
			langsam = math.max(langsam, os.clock() - seit)
			if ist == art then
				treffer += 1
			elseif ist then
				verwechselt += 1
				wer[ist] = (wer[ist] or 0) + 1
			end
			if merken then
				table.insert(bogen, { art = art, ist = ist or "", striche = roh, wert = werte[art] })
			end
		end
		local n = bis - von + 1
		alle += n
		falsch += verwechselt
		local quote = treffer / n
		print(
			string.format(
				"%-11s %4d von %4d erkannt (%.1f %%), %d verwechselt",
				art,
				treffer,
				n,
				quote * 100,
				verwechselt
			)
		)
		for w, zahl in wer do
			print("   verwechselt mit", w, zahl)
		end
		assert(quote >= 0.9, art .. ": zu selten erkannt")
		assert(verwechselt / n <= 0.03, art .. ": zu oft verwechselt")
	end
	return alle, falsch
end
messe(1, 20, true)
if process.args[1] then
	fs.writeFile(process.args[1], serde.encode("json", bogen))
end
messe(21, 170)
messe(5001, 5150) -- beim Einstellen nie angesehen

-- Größe, Lage, Reihenfolge und Richtung sind egal
for _, art in Formen.ARTEN do
	local klein = {}
	for i = #Formen.sauber[art], 1, -1 do
		local s, neu = Formen.sauber[art][i], {}
		for k = #s, 1, -1 do
			table.insert(neu, { 700 + s[k][1] * 90, 250 + s[k][2] * 90 })
		end
		table.insert(klein, neu)
	end
	assert(Erkennen.erkenne(reise(klein)) == art, art .. " klein und rückwärts")
end

-- Nachfahren: Auch sehr wackelig reicht, aber nicht irgendetwas
local nach = 0
for _, art in Formen.ARTEN do
	for i = 1, 50 do
		local roh = krakel.male(art, 1000 + i)
		if Erkennen.erkenne(reise(roh), art) == art then
			nach += 1
		end
	end
end
assert(nach >= 198, `Nachfahren klappt nur {nach} von 200 Mal`)

local durch = 0
for i = 1, 160 do
	if Erkennen.erkenne(reise(krakel.unfug(i))) then
		durch += 1
	end
end
print(
	`Unfug: {durch} von 160 als Form durchgegangen. Nachfahren: {nach} von 200. Längste Rechnung {math.ceil(
		langsam * 1000
	)} ms.`
)
-- Ein Zickzack darf als Brücke durchgehen (ein Achtel vom Unfug). Lieber großzügig, es kostet nur etwas Kreide
assert(durch <= 24, "Zu viel Unfug wird erkannt")
