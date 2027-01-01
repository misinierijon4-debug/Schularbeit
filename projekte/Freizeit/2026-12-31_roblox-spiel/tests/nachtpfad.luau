-- Echter Bewegungsalgorithmus mit einem geometrischen Testboden und bekannten Wegen.
local r = require("@lune/roblox")
local N = require("../src/server/Nachtpfad")
local V = r.Vector3.new
local start, ziel = V(0, 3, 0), V(8, 3, 0)
local t = 0
local jobs, wegAnzahl = {}, 0
local function spaeter(f)
	table.insert(jobs, f)
end
local function rechnen()
	for _, f in jobs do
		f()
	end
	table.clear(jobs)
end
local function sperre(a, b)
	-- Die Wand bei X=4 endet bei Z=3. Der mögliche Umweg läuft bei Z=5.
	if a.X == b.X then
		return true
	end
	local k = (4 - a.X) / (b.X - a.X)
	return k < 0 or k > 1 or a:Lerp(b, k).Z > 3
end
local weg = N.neu(sperre, function(p)
	return V(p.X, 3, p.Z)
end, function(a, b)
	wegAnzahl += 1
	return { a, V(0, 3, 5), V(8, 3, 5), b }
end, function()
	return t
end, spaeter)
assert(not weg.sicht(V(3.5, 3, 0), V(4.5, 3, 0)), "Kein Fang durch die Mauer")
local p = start
local umweg = false
for _ = 1, 50 do
	local neu = weg.laufen(p, ziel, 1)
	assert(sperre(p, neu), "Durch die Mauer gelaufen")
	umweg = umweg or neu.Z > 3
	p = neu
	rechnen()
	t += 0.2
end
assert(umweg and (p - ziel).Magnitude < 0.01 and wegAnzahl <= 3, "Kein sicherer Umweg bis zum Spieler")
local ohneBoden = N.neu(function()
	return true
end, function(p)
	return if p.X >= 2 and p.X <= 5 then nil else p
end, function()
	return {}
end, function()
	return t
end, spaeter)
assert(ohneBoden.laufen(start, ziel, 8) == start, "Abgrund übersprungen")
rechnen()
assert(ohneBoden.laufen(start, ziel, 8) == start, "Direktweg trotz fehlendem Pfad")
weg.leeren()
assert(weg.laufen(start, ziel, 1) == start)
weg.leeren()
rechnen()
assert(weg.laufen(start, ziel, 1) == start, "Verspäteter Pfad aus alter Welt")
assert(weg.laufen(start, V(1, 3, 0), 0.4).X >= 0.39)
print("Nachtpfad: Sichtfang, Mauerumweg, Abgrund, veraltete Anfrage und freie Gerade geprüft.")

-- Ein hängender Roblox-Wegdienst darf nicht die Jagd bis zum Rundenende
-- einfrieren. Nach der Frist wird eine neue Anfrage gestartet, die alte
-- Antwort kann auch bei extrem später Rückgabe keinen Kurs überschreiben.
local queue, berechnet = {}, 0
local uhr = 0
local wieder = N.neu(sperre, function(p)
	return V(p.X, 3, p.Z)
end, function(a, b)
	berechnet += 1
	if berechnet == 1 then
		return { a, V(0, 3, 5), V(8, 3, 5), b }
	end
	return { a, V(0, 3, -5), V(8, 3, -5), b }
end, function()
	return uhr
end, function(f)
	table.insert(queue, f)
end)
assert(wieder.laufen(start, ziel, 1) == start and #queue == 1)
uhr = 6
assert(wieder.laufen(start, ziel, 1) == start and #queue == 2, "Hängender Pfad wird nie ersetzt")
queue[2]() -- zweite Berechnung kommt als erstes zurück
queue[1]() -- viel zu spät; alter Kurs darf nicht gelten
assert(wieder.laufen(start, ziel, 1).Z > 0.5, "Verspäteter Kurs überschreibt neue Berechnung")
print("Nachtpfad: Hängende Weganfrage erholt sich; verspätete Antwort bleibt unwirksam.")
