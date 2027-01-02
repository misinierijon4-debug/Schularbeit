-- Körperhaltung von Choco-Alan für jeden Zustand. Nur Mathematik, damit es ohne Studio testbar ist.
-- Ergebnis je Gelenk: Drehung in Grad (x = nach vorn/oben, y = seitlich drehen, z = kippen)
-- und beim RootJoint zusätzlich hoch (Studs).
local Posen = {}

export type Gelenk = { x: number, y: number, z: number, hoch: number }
export type Pose = { [string]: Gelenk }

Posen.GELENKE = { "RootJoint", "Neck", "Left Shoulder", "Right Shoulder", "Left Hip", "Right Hip" }
Posen.ZUSTAENDE = { "Ruhe", "Streife", "Horchen", "Suche", "Jagd", "Fang", "Starren", "Sockel", "Erwachen", "Benommen" }

local BEINLAENGE = 3.6
local SCHRITT = {
	Ruhe = 18,
	Streife = 24,
	Horchen = 18,
	Suche = 22,
	Jagd = 38,
	Fang = 30,
	Starren = 38,
	Sockel = 18,
	Erwachen = 18,
	Benommen = 18,
} -- Grad

Posen.FANG_RUMPF = -20
Posen.FANG_KOPF = 20

local function zufall(n: number): number
	local s = math.sin(n * 127.1 + 11.7) * 43758.5453
	return s - math.floor(s)
end

-- Kurzer, harter Ruck: meist 0, zwischendurch für `dauer` Sekunden ein Ausschlag von -1 bis 1.
local function zucken(t: number, abstand: number, dauer: number, saat: number): number
	local fenster = math.floor(t / abstand)
	local start = zufall(fenster + saat) * (abstand - dauer)
	local s = (t - fenster * abstand - start) / dauer
	if s < 0 or s > 1 then
		return 0
	end
	return math.sin(s * math.pi) * (if zufall(fenster + saat + 0.5) < 0.5 then -1 else 1)
end

-- Springt in Stufen von Blickrichtung zu Blickrichtung, statt weich zu drehen.
local function blick(t: number, abstand: number, saat: number): number
	local n = math.floor(t / abstand)
	local s = math.min((t - n * abstand) / 0.12, 1)
	local alt, neu = zufall(n - 1 + saat) * 2 - 1, zufall(n + saat) * 2 - 1
	return alt + (neu - alt) * s
end

-- Wie weit der Schritt beim Zurücklegen von `strecke` weiterläuft, damit die Füße nicht rutschen.
function Posen.schrittphase(zustand: string, strecke: number): number
	return strecke * 2 * math.pi / (4 * BEINLAENGE * math.sin(math.rad(SCHRITT[zustand])))
end

function Posen.berechne(zustand: string, t: number, phase: number, tempo: number): Pose
	local laufen = math.clamp(tempo / 3, 0, 1)
	local welle = math.sin(phase)
	local schwung = SCHRITT[zustand] * laufen * welle
	local atmen = math.sin(t * 1.7)

	local p: Pose = {}
	for _, name in Posen.GELENKE do
		p[name] = { x = 0, y = 0, z = 0, hoch = 0 }
	end
	local rumpf, kopf = p.RootJoint, p.Neck
	local links, rechts = p["Left Shoulder"], p["Right Shoulder"]

	p["Left Hip"].x = schwung
	p["Right Hip"].x = -schwung
	-- Körper sinkt beim großen Schritt ab, damit die Füße am Boden bleiben
	rumpf.hoch = -BEINLAENGE * (1 - math.cos(math.rad(schwung)))

	if zustand == "Jagd" then
		-- vorgebeugt, beide Arme greifen nach vorn, der Kopf bebt
		rumpf.x = -26 * laufen - 8
		rumpf.z = 5 * welle * laufen
		rumpf.y = 6 * welle * laufen
		links.x = 112 + 13 * math.sin(phase * 2 + 1)
		links.z = 6
		rechts.x = 52 + 13 * math.sin(phase * 2)
		kopf.x = 32 + 5 * math.sin(t * 31)
		kopf.z = 9 * math.sin(t * 23) + 22 * zucken(t, 0.9, 0.16, 3)
		kopf.y = 5 * math.sin(t * 19)
	elseif zustand == "Horchen" then
		-- erstarrt; nur der Kopf ruckt und legt sich schief
		rumpf.x = -14
		links.x = 20
		rechts.x = -12
		kopf.y = 48 * blick(t, 1.1, 5)
		kopf.z = 34 * blick(t, 1.1, 9)
		kopf.x = 14
	elseif zustand == "Benommen" then
		-- taumelt auf der Stelle: Oberkörper hängt vor, der Kopf kreist, eine Hand am Schädel
		rumpf.x = -34 + 5 * math.sin(t * 2.2)
		rumpf.z = 12 * math.sin(t * 1.7)
		links.x = 26 + 10 * math.sin(t * 1.7 + 1)
		rechts.x = 128 + 4 * math.sin(t * 6)
		rechts.z = -16
		kopf.x = 14 + 14 * math.sin(t * 2.6)
		kopf.z = 26 * math.cos(t * 2.6)
	elseif zustand == "Starren" then
		-- steht unnatürlich still, Kopf weit zur Seite gekippt, nur ein seltener harter Ruck
		rumpf.x = -6
		links.x = 4
		rechts.x = -40
		kopf.x = 10
		kopf.z = 42 + 26 * zucken(t, 1.7, 0.12, 6)
	elseif zustand == "Sockel" or zustand == "Erwachen" then
		-- Vorspann: das Maskottchen steht fröhlich winkend auf dem Sockel, ganz starr.
		-- Beim Erwachen ist t = 0 der Augenblick, in dem der Kopf herumruckt.
		local ruck = 0
		if zustand == "Erwachen" then
			ruck = math.clamp(t / 0.07, 0, 1)
			kopf.z = 1.5 * zucken(t + 60, 0.8, 0.1, 2) * math.clamp(1 + t, 0, 1) -- winziges Zittern davor
		end
		kopf.x = 4 + 8 * ruck
		kopf.y = -14 + 30 * ruck
		kopf.z += -7 + 47 * ruck + 5 * ruck * math.sin(t * 60) * math.exp(-math.max(t, 0) * 7)
		links.x = 6
		links.z = -8
		rechts.x = 12 - 20 * ruck
		rechts.z = 132 - 34 * ruck
	elseif zustand == "Suche" then
		-- gebückt, Kopf schwenkt ruckartig, Arme tasten
		rumpf.x = -30
		rumpf.y = 14 * math.sin(t * 0.9)
		kopf.y = 58 * blick(t, 0.65, 2)
		kopf.x = 26 + 7 * math.sin(t * 2.3)
		kopf.z = 18 * zucken(t, 1.6, 0.2, 7)
		links.x = 58 + 16 * math.sin(t * 2.1)
		links.y = 12 * math.sin(t * 1.4)
		rechts.x = 12 + 16 * math.sin(t * 2.1 + 2)
		rechts.y = 12 * math.sin(t * 1.4 + 1)
	elseif zustand == "Fang" then
		-- Sprung ins Gesicht: Arme hoch, alles zittert
		rumpf.x = Posen.FANG_RUMPF
		links.x = 118 + 7 * math.sin(t * 47)
		links.z = -14
		rechts.x = 48 + 7 * math.sin(t * 43)
		rechts.z = 14
		kopf.x = Posen.FANG_KOPF + 5 * math.sin(t * 53)
		kopf.z = 9 * math.sin(t * 37)
	else
		-- Ruhe und Streife: schlurft, wankt, Arme baumeln, ab und zu ein Zucken
		rumpf.x = -20 - 4 * laufen + 1.5 * atmen
		rumpf.z = 6 * welle * laufen
		links.x = 22 - 10 * welle * laufen + 2 * atmen
		rechts.x = -24 + 8 * welle * laufen + 2 * atmen
		kopf.x = 20 + 2 * atmen
		kopf.y = 14 * math.sin(t * 0.6) + 28 * zucken(t, 3.1, 0.22, 1)
		kopf.z = 14 - 5 * welle * laufen + 26 * zucken(t, 2.3, 0.18, 4)
	end
	-- Beine hängen am Rumpf: Neigung ausgleichen, damit die Füße unter dem Körper bleiben
	p["Left Hip"].x -= rumpf.x
	p["Right Hip"].x -= rumpf.x
	return p
end

-- Weicher Übergang: `anteil` 0 = bleibt bei a, 1 = ganz b
function Posen.mische(a: Pose, b: Pose, anteil: number): Pose
	local neu: Pose = {}
	for name, g in b do
		local v = a[name]
		neu[name] = {
			x = v.x + (g.x - v.x) * anteil,
			y = v.y + (g.y - v.y) * anteil,
			z = v.z + (g.z - v.z) * anteil,
			hoch = v.hoch + (g.hoch - v.hoch) * anteil,
		}
	end
	return neu
end

return Posen
