-- Hasans zusätzliche Gelenke: Kiefer, drei Ellbogen, zwei Knie (eines falsch herum), Füße und Frackschöße.
-- Ergänzt die Haltung aus MonsterPosen. Nur Mathematik, damit es ohne Studio testbar ist.
-- Aktiv ist das Modul nur bei Modellen mit dem Attribut Bewegung = "Hasan".
local Hasan = {}

Hasan.GELENKE = {
	"Jaw",
	"Left Elbow",
	"Left Elbow 2",
	"Right Elbow",
	"Left Knee",
	"Right Knee",
	"Left Ankle",
	"Right Ankle",
	"Coat",
}
-- Diese Gelenke springen wie Kopf und Schultern nur elfmal pro Sekunde weiter.
Hasan.RUCKHAFT = { "Jaw", "Left Elbow", "Left Elbow 2", "Right Elbow" }

-- Knochen vom Hüft- zum Knie- und vom Knie- zum Fußgelenk: Länge nach unten und Versatz nach vorn in Studs.
-- Muss zu den Punkten P in figuren/hasan/werkstatt/glieder.py passen.
local BEIN = {
	Left = { ober = 1.62, oberVor = 0.30, unter = 1.56, unterVor = -0.36 },
	Right = { ober = 1.68, oberVor = -0.34, unter = 1.50, unterVor = 0.36 },
}
local BEINLAENGE = 3.18

-- Wie weit ein um `grad` nach vorn geschwungener Knochen nach unten reicht
local function tiefe(laenge: number, vor: number, grad: number): number
	return laenge * math.cos(math.rad(grad)) - vor * math.sin(math.rad(grad))
end

local function zufall(n: number): number
	local s = math.sin(n * 127.1 + 11.7) * 43758.5453
	return s - math.floor(s)
end

-- Holzklappern: Der Kiefer fällt in kurzen Salven auf und zu.
local function klappern(t: number, abstand: number, saat: number): number
	local n = math.floor(t / abstand)
	local s = (t - n * abstand) / 0.55
	if s > 1 or zufall(n + saat) < 0.35 then
		return 0
	end
	return math.abs(math.sin(s * math.pi * 4)) * (1 - 0.5 * s)
end

local function setze(g: any, x: number, y: number, z: number)
	g.x, g.y, g.z = x, y, z
end

function Hasan.ergaenze(p: { [string]: any }, zustand: string, t: number, phase: number, tempo: number)
	for _, name in Hasan.GELENKE do
		p[name] = { x = 0, y = 0, z = 0, hoch = 0 }
	end
	local laufen = math.clamp(tempo / 3, 0, 1)
	local kiefer, schoesse = p.Jaw, p.Coat
	local links, links2, rechts = p["Left Elbow"], p["Left Elbow 2"], p["Right Elbow"]

	-- Nur das Bein, das gerade nach vorn schwingt, knickt ein. Das rechte Knie klappt nach hinten weg.
	local hub = if zustand == "Jagd" or zustand == "Starren" then 58 else 34
	p["Left Knee"].x = -hub * laufen * math.max(0, math.cos(phase)) ^ 1.5
	p["Right Knee"].x = hub * laufen * math.max(0, -math.cos(phase)) ^ 1.5
	local reichweite = 0
	-- Das Standbein hält die lange Sohle flach am Boden, erst hoch im Schwung hängt die Fußspitze nach.
	for seite, bein in BEIN do
		local knie = p[seite .. " Knee"].x
		local huefte = p[seite .. " Hip"].x + p.RootJoint.x
		local neigung = huefte + knie
		reichweite =
			math.max(reichweite, tiefe(bein.ober, bein.oberVor, huefte) + tiefe(bein.unter, bein.unterVor, neigung))
		p[seite .. " Ankle"].x = -neigung * (1 - 0.4 * (knie / hub) ^ 2)
	end
	-- Der Körper steht immer genau auf dem Bein, das tiefer reicht. So sinkt kein Schuh in den Boden.
	if laufen > 0 then
		p.RootJoint.hoch = reichweite - BEINLAENGE
	end
	-- Der Frack hängt beim Stehen nach unten und flattert erst beim Rennen.
	schoesse.x = -p.RootJoint.x * (0.6 - 0.45 * laufen) + 5 * math.sin(phase * 2) * laufen
	schoesse.z = 2.5 * math.sin(t * 1.1) - 3 * math.sin(phase) * laufen

	if zustand == "Jagd" then
		-- Die linke Klaue holt über der Schulter aus und lässt das Gesicht frei, der Kiefer schlägt im Takt der Schritte.
		kiefer.x = -18 - 11 * math.sin(phase * 2)
		setze(p["Left Shoulder"], 122 + 8 * math.sin(phase * 2 + 1), -28, -24)
		links.x = 60 + 6 * math.sin(phase * 2 + 2)
		setze(links2, -78 + 13 * math.sin(phase * 2 + 0.6), 0, 16)
		rechts.x = 52 + 16 * math.sin(phase * 2 + 1)
	elseif zustand == "Fang" then
		-- Beide Hände umfassen das Bild der Jumpscare-Kamera, das Gesicht dazwischen bleibt frei.
		kiefer.x = -33 + 5 * math.sin(t * 61)
		setze(p["Left Shoulder"], 123 + 4 * math.sin(t * 47), -40, -38)
		setze(links, 53 + 4 * math.sin(t * 41), 40, -37)
		setze(links2, -85 + 6 * math.sin(t * 38), -29, 60)
		setze(p["Right Shoulder"], 61 + 4 * math.sin(t * 43), 14, 17)
		setze(rechts, 118 + 5 * math.sin(t * 44), -40, 7)
	elseif zustand == "Horchen" then
		-- lauscht mit offenem Maul, die langen Arme hängen in der falschen Richtung
		kiefer.x = -7 - 9 * klappern(t, 2.6, 4)
		links.x = -22
		links2.x = 58
		rechts.x = 76
	elseif zustand == "Suche" then
		kiefer.x = -4 - 15 * klappern(t, 1.9, 8)
		links.x = 30 + 14 * math.sin(t * 2.1 + 1)
		links2.x = -58 + 20 * math.sin(t * 2.1 + 2)
		rechts.x = 40 + 18 * math.sin(t * 1.6)
	elseif zustand == "Starren" then
		-- der Kiefer sinkt ganz langsam herab, sonst bewegt sich nichts
		kiefer.x = -13 + 13 * math.cos(t * 0.45)
		-- Stürmt er los, zieht er die Krallen an.
		links.x = 46 * laufen
		links2.x = 24 - 50 * laufen
		rechts.x = 34 + 30 * laufen
	elseif zustand == "Benommen" then
		kiefer.x = -17 + 6 * math.sin(t * 2.6)
		links.x = 10 + 8 * math.sin(t * 1.7)
		links2.x = -16 + 10 * math.sin(t * 1.7 + 0.8)
		rechts.x = 88 + 4 * math.sin(t * 6)
	elseif zustand == "Erwachen" then
		kiefer.x = -26 * math.clamp((t - 0.12) / 0.1, 0, 1)
	elseif zustand ~= "Sockel" then
		-- Ruhe und Streife: die Unterarme baumeln lose nach, ab und zu klappert das Holz
		local welle = math.sin(phase - 0.9) * laufen
		kiefer.x = -2 - 13 * klappern(t, 3.7, 2)
		links.x = 12 - 9 * welle + 2 * math.sin(t * 1.3)
		links2.x = -26 - 12 * welle + 3 * math.sin(t * 1.7)
		rechts.x = 26 + 10 * welle + 3 * math.sin(t * 1.5)
	end
	return p
end

return Hasan
