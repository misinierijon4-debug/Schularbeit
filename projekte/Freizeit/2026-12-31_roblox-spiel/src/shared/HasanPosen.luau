-- Hasans Bewegungen. Nur Mathematik, damit es ohne Studio testbar ist: gleiche Eingabe, gleiches Ergebnis.
-- Oben `ergaenze`: die alten Grundbewegungen auf Basis von MonsterPosen, solange Figur.luau ihn bewegt.
-- Darunter `haltung` und `gelenke`: die eigenen Bewegungen aus animation-hasan.md, benutzt von client/Monster/Hasan.
local Bewegung = if script
	then require(script.Parent:WaitForChild("Level"):WaitForChild("HasanBewegung"))
	else require("./Level/HasanBewegung")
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

----------------------------------------------------------------------------------------------------
-- Die Marionette. Eine Haltung beschreibt, wo die Fäden ziehen: Hals, Rumpf, Kopf, Füße und Arme, gemessen ab dem
-- Boden unter der Figur (x rechts, y oben, -z vorn). `gelenke` rechnet daraus die Drehung jedes Motor6D aus.
-- Die Füße sind das Ziel, nicht das Ergebnis. Deshalb können sie nicht rutschen.

type Dreh = { x: number, y: number, z: number, w: number }
type Fuss = { ort: vector, nick: number, gier: number }
export type Haltung = {
	hals: vector,
	rumpf: Dreh,
	kopf: Dreh,
	kiefer: number,
	schoesse: Dreh,
	fussL: Fuss,
	fussR: Fuss,
	schulterL: Dreh,
	ellbogenL: Dreh,
	ellbogenL2: Dreh,
	schulterR: Dreh,
	ellbogenR: Dreh,
}

local V = vector.create
local SCHLAG, FADEN = Bewegung.SCHLAG, Bewegung.FADEN
local X = V(1, 0, 0)

-- Gelenkpunkte wie in figuren/hasan/werkstatt/glieder.py, umgerechnet auf die Achsen von Roblox
local WURZEL, HALS = V(0, 3.55, 0), V(0, 6.12, -0.12)
local HALS_AB_WURZEL = HALS - WURZEL
local KNOECHEL = 0.42 -- Höhe über der Sohle
local BALLEN, FERSE = V(0, -KNOECHEL, -0.85), V(0, -KNOECHEL, 0.2)
local BEINE = {
	L = { huefte = V(-0.28, 3.6, 0), a = V(-0.14, -1.62, -0.3), b = V(0, -1.56, 0.36), knie = -1 },
	R = { huefte = V(0.28, 3.6, 0), a = V(0.14, -1.68, 0.34), b = V(0, -1.5, -0.36), knie = 1 },
}
local SCHULTER_L, SCHULTER_R = V(-0.78, 5.62, 0.06), V(0.78, 5.62, 0.06)
local ARM_L = { a = V(-0.36, -1.42, 0.3), b = V(0.02, -1.22, -0.4) } -- bis Ellbogen, bis zum zweiten Ellbogen
local ARM_R = { a = V(0.36, -1.72, 0.26) }
Hasan.GREIFPUNKT = {
	HandL = V(-0.06, -1.35, 0.1), -- ab dem zweiten Ellbogen bis zur Handfläche
	SpitzeL = V(-0.06, -2.35, 0.3),
	HandR = V(0.02, -2.15, -0.1), -- ab dem Ellbogen
	SpitzeR = V(0.02, -2.85, -0.15),
}

local function mal(a: Dreh, b: Dreh): Dreh
	return {
		x = a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y,
		y = a.w * b.y - a.x * b.z + a.y * b.w + a.z * b.x,
		z = a.w * b.z + a.x * b.y - a.y * b.x + a.z * b.w,
		w = a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z,
	}
end

local function um(achse: vector, grad: number): Dreh
	local h = math.rad(grad) / 2
	local s = math.sin(h)
	return { x = achse.x * s, y = achse.y * s, z = achse.z * s, w = math.cos(h) }
end

-- Wie CFrame.Angles, nur in Grad: x = nach vorn/oben, y = links herum drehen, z = kippen
local function dreh(x: number, y: number, z: number): Dreh
	return mal(mal(um(X, x), um(V(0, 1, 0), y)), um(V(0, 0, 1), z))
end

local function zurueck(a: Dreh): Dreh
	return { x = -a.x, y = -a.y, z = -a.z, w = a.w }
end

local function wende(a: Dreh, v: vector): vector
	local u = V(a.x, a.y, a.z)
	local t = vector.cross(u, v) * 2
	return v + t * a.w + vector.cross(u, t)
end

local function mischeDreh(a: Dreh, b: Dreh, s: number): Dreh
	local sb = if a.x * b.x + a.y * b.y + a.z * b.z + a.w * b.w < 0 then -s else s
	local sa = 1 - s
	local x, y, z, w = a.x * sa + b.x * sb, a.y * sa + b.y * sb, a.z * sa + b.z * sb, a.w * sa + b.w * sb
	local n = math.sqrt(x * x + y * y + z * z + w * w)
	return { x = x / n, y = y / n, z = z / n, w = w / n }
end

-- Dreht `von` genau auf `nach` und dabei die X-Achse so gut es geht auf `achse`
local function richte(von: vector, nach: vector, achse: vector): Dreh
	local e1, f1 = vector.normalize(von), vector.normalize(nach)
	local e2 = vector.normalize(X - e1 * vector.dot(X, e1))
	local f2 = vector.normalize(achse - f1 * vector.dot(achse, f1))
	local e3, f3 = vector.cross(e1, e2), vector.cross(f1, f2)
	-- Drehmatrix F * E^T
	local m00 = f1.x * e1.x + f2.x * e2.x + f3.x * e3.x
	local m01 = f1.x * e1.y + f2.x * e2.y + f3.x * e3.y
	local m02 = f1.x * e1.z + f2.x * e2.z + f3.x * e3.z
	local m10 = f1.y * e1.x + f2.y * e2.x + f3.y * e3.x
	local m11 = f1.y * e1.y + f2.y * e2.y + f3.y * e3.y
	local m12 = f1.y * e1.z + f2.y * e2.z + f3.y * e3.z
	local m20 = f1.z * e1.x + f2.z * e2.x + f3.z * e3.x
	local m21 = f1.z * e1.y + f2.z * e2.y + f3.z * e3.y
	local m22 = f1.z * e1.z + f2.z * e2.z + f3.z * e3.z
	local spur = m00 + m11 + m22
	if spur > 0 then
		local s = math.sqrt(spur + 1) * 2
		return { x = (m21 - m12) / s, y = (m02 - m20) / s, z = (m10 - m01) / s, w = s / 4 }
	elseif m00 > m11 and m00 > m22 then
		local s = math.sqrt(1 + m00 - m11 - m22) * 2
		return { x = s / 4, y = (m01 + m10) / s, z = (m02 + m20) / s, w = (m21 - m12) / s }
	elseif m11 > m22 then
		local s = math.sqrt(1 + m11 - m00 - m22) * 2
		return { x = (m01 + m10) / s, y = s / 4, z = (m12 + m21) / s, w = (m02 - m20) / s }
	end
	local s = math.sqrt(1 + m22 - m00 - m11) * 2
	return { x = (m02 + m20) / s, y = (m12 + m21) / s, z = s / 4, w = (m10 - m01) / s }
end

-- Zwei Knochen a und b, die zusammen den Punkt `ziel` erreichen. Das mittlere Gelenk ist ein Scharnier um X.
-- seite = 1 oder -1 sagt, in welche Richtung es knickt, `achse` ist die Richtung des Scharniers.
local function zweiKnochen(a: vector, b: vector, ziel: vector, achse: vector, seite: number): (Dreh, Dreh)
	local p, q = a.y * b.y + a.z * b.z, a.z * b.y - a.y * b.z
	local k = (vector.dot(ziel, ziel) - vector.dot(a, a) - vector.dot(b, b)) / 2 - a.x * b.x
	local winkel = math.atan2(q, p) + seite * math.acos(math.clamp(k / math.sqrt(p * p + q * q), -1, 1))
	local knick = um(X, math.deg(winkel))
	return richte(a + wende(knick, b), ziel, achse), knick
end

-- Eine Feder, die auf den Schlag losschnellt, etwas überschießt und einrastet. `t` in Sekunden seit dem Schlag.
local function rasten(t: number, schnell: number): number
	if t <= 0 then
		return 0
	end
	return 1 - math.exp(-20 * schnell * t) * math.cos(25 * schnell * t)
end

-- Ein losgelassener Faden: 1 beim Loslassen, dann fällt das Glied und pendelt im Takt aus.
local function pendeln(t: number): number
	if t <= 0 then
		return 1
	end
	return math.exp(-3.2 * t) * math.cos(t * 2 * math.pi / (2 * SCHLAG))
end

-- Geht zu den angegebenen Zeiten mit einem Ruck zum nächsten Wert
local function folge(t: number, stufen: { { number } }, spalte: number, schnell: number?): number
	local wert = stufen[1][spalte]
	for i = 2, #stufen do
		if t <= stufen[i][1] then
			break
		end
		wert += (stufen[i][spalte] - stufen[i - 1][spalte]) * rasten(t - stufen[i][1], schnell or 1)
	end
	return wert
end

-- Dasselbe als endlose Schleife, ein Wert je Schlag. `phase` in Schlägen, `schlag` in Sekunden.
local function reigen(phase: number, werte: { number }, schlag: number): number
	local n = math.floor(phase)
	local a, b = werte[(n - 1) % #werte + 1], werte[n % #werte + 1]
	return a + (b - a) * rasten((phase - n) * schlag, SCHLAG / schlag)
end

local function weich(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local function halsUeber(huefte: vector, rumpf: Dreh): vector
	return huefte + wende(rumpf, HALS_AB_WURZEL)
end

-- Erst das Handgelenk, dann der Ellbogen, dann die Schulter, jedes etwas später.
-- `arm(t)` liefert Schulter, Ellbogen und links den zweiten Ellbogen.
local function faden(arm: (number) -> (Dreh, Dreh, Dreh?), verzug: number): (Dreh, Dreh, Dreh)
	local schulter = arm(-2 * verzug)
	local _, ellbogen = arm(-verzug)
	local _, _, ellbogen2 = arm(0)
	return schulter, ellbogen, ellbogen2 or ellbogen
end

-- Arme, die nach einem Punkt greifen. `ziel` gemessen ab dem Boden, `achse` ist das Scharnier des Ellbogens.
local function greifeR(h: any, ziel: vector, achse: vector, punkt: vector): (Dreh, Dreh)
	local r = zurueck(h.rumpf)
	return zweiKnochen(ARM_R.a, punkt, wende(r, ziel - h.hals) + HALS - SCHULTER_R, wende(r, achse), 1)
end

local function greifeL(h: any, ziel: vector, achse: vector, punkt: vector, knick2: number): (Dreh, Dreh, Dreh)
	local r = zurueck(h.rumpf)
	local zweiter = um(X, knick2)
	local schulter, ellbogen = zweiKnochen(
		ARM_L.a,
		ARM_L.b + wende(zweiter, punkt),
		wende(r, ziel - h.hals) + HALS - SCHULTER_L,
		wende(r, achse),
		1
	)
	return schulter, ellbogen, zweiter
end

-- Ein Schritt im Takt. `u` = Schläge seit dem Aufsetzen, steht `stand` Schläge, kommt nach `dauer` Schlägen wieder auf.
-- Im Stand bleibt der Fuß auf seinem Fleck, während die Figur `weite` Studs je Schlag darüber hinweggeht.
local function schritt(u: number, s: any, kurve: number): Fuss
	local vor, seite, hoch, nick
	if u < s.stand then
		vor, seite, hoch = s.vor - u * s.weite, s.seite, 0
		local ab = math.clamp((u / s.stand - 0.55) / 0.45, 0, 1)
		nick = s.aufsetzen * (1 - weich(u / 0.16)) - 32 * ab * ab
	else
		local w = (u - s.stand) / (s.dauer - s.stand)
		-- Erst abheben, dann nach vorn, und vor dem Aufsetzen steht er schon still über seinem neuen Fleck
		local weg = weich((w - 0.1) / 0.82)
		vor = (s.vor - u * s.weite) * (1 - weg) + (s.vorNeu + (s.dauer - u) * s.weite) * weg
		seite = s.seite * (1 - weg) + s.seiteNeu * weg
		hoch = s.hub * math.sin(math.pi * w ^ 0.8) ^ 0.7
		-- Die Fußspitze hängt erst herunter und streckt sich dann zum Aufsetzen
		nick = -32 * (1 - weich(w * 1.6)) + s.haengen * math.sin(math.pi * w) + s.aufsetzenNeu * weich(w * 2 - 1)
	end
	-- In der Kurve liegt der Fußabdruck auf einem Bogen um den Mittelpunkt der Kurve
	local winkel = vor * kurve
	local r = if math.abs(kurve) > 1e-4 then 1 / kurve else 0
	local ort = if r == 0
		then V(seite, hoch, -vor)
		else V(-r + (seite + r) * math.cos(winkel), hoch, -(seite + r) * math.sin(winkel))
	return { ort = ort, nick = nick, gier = math.deg(winkel) + (s.gier or 0) }
end

local function kopfRuhig(kippen: number): Dreh
	return dreh(0, 0, kippen)
end

local bauen: { [string]: (number, number, number) -> Haltung } = {}

-- Wie lang eine Schleife in Studs je Schlag ist. Im üblichen Tempo bleibt der Takt gleich und der Schritt wird länger.
local function jeSchlag(zustand: string, tempo: number): number
	local bereich = Bewegung.TEMPO[zustand]
	local schlag = if zustand == "Jagd" then Bewegung.JAGDSCHLAG else SCHLAG
	return math.clamp(tempo, bereich[1], bereich[2]) * schlag
end

-- So viele Schläge geht der Takt weiter, wenn die Figur `strecke` Studs zurücklegt
function Hasan.schlaege(zustand: string, strecke: number, tempo: number): number
	return if Bewegung.TEMPO[zustand] then strecke / jeSchlag(zustand, tempo) else 0
end

-- Streife: Walzer mit einem unsichtbaren Partner. Lang, kurz, kurz. Der Hals gleitet wie an einer Schiene,
-- Rumpf und Hüfte hängen darunter und schlagen auf jeden Schlag zur anderen Seite aus.
local LANG = { 0.52, 0.36, 0.3 } -- wie weit vorn der Fuß aufsetzt, in Schlagweiten
local SPUR = { 0.3, 0.78, 0.34 } -- Walzerkasten: vor, zur Seite, schließen
local AUFSETZEN = { -14, -26, -26 }
local STAND = 0.74

function bauen.Streife(phase: number, tempo: number, kurve: number): Haltung
	local weite = jeSchlag("Streife", tempo)
	local function fuss(versatz: number, links: number): Fuss
		local n = math.floor((phase - versatz) / 2) * 2 + versatz
		local i, j = n % 3 + 1, (n + 2) % 3 + 1
		return schritt(phase - n, {
			stand = STAND,
			dauer = 2,
			weite = weite,
			vor = LANG[i] * weite,
			vorNeu = LANG[j] * weite,
			seite = SPUR[i] * links,
			seiteNeu = SPUR[j] * links,
			hub = if j == 1 then 1.15 else 0.4,
			haengen = if j == 1 then 10 else -30,
			aufsetzen = AUFSETZEN[i],
			aufsetzenNeu = AUFSETZEN[j],
			gier = -links * 8,
		}, kurve)
	end
	local h = {
		rumpf = dreh(
			reigen(phase, { -20, -11, -15 }, SCHLAG),
			reigen(phase, { -24, -8, -14, 24, 8, 14 }, SCHLAG),
			reigen(phase, { -11, 6, -3, 11, -6, 3 }, SCHLAG)
		),
		hals = V(0, 5.38, -0.42),
		kopf = kopfRuhig(-7),
		kiefer = -9 * math.exp(-7 * (phase % 3)) * math.min(1, (phase % 3) * 12),
		fussL = fuss(0, -1),
		fussR = fuss(1, 1),
	} :: any
	h.schoesse =
		dreh(12 + reigen(phase - 0.25, { 8, -5, 2 }, SCHLAG), 0, reigen(phase - 0.25, { 9, -4, 2, -9, 4, -2 }, SCHLAG))

	-- Rechts hält er den Partner im Arm und führt. In jedem vierten Takt lässt er ihn unter dem Arm hindurchdrehen.
	h.schulterR, h.ellbogenR = faden(function(t)
		local p = phase + t / SCHLAG
		local takt = if p < 0 then 0 else p % 12
		local hoch = if takt < 9 then 0 else rasten((takt - 9) * SCHLAG, 0.6)
		if takt < 1.5 and p >= 12 then
			hoch = 1 - rasten(takt * SCHLAG, 0.6)
		end
		local kreis = (takt - 9) / 3 * 2 * math.pi
		local halten = V(
			reigen(p, { 0.2, 0.5, 0.35, 0.75, 0.45, 0.6 }, SCHLAG),
			reigen(p, { 3.95, 4.3, 4.15 }, SCHLAG),
			reigen(p, { -2.15, -1.9, -2 }, SCHLAG)
		)
		local oben = V(1.75 + 0.35 * math.cos(kreis), 7, -1.2 - 0.35 * math.sin(kreis))
		return greifeR(h, halten + (oben - halten) * hoch, V(0.35, 1 - 0.6 * hoch, 0.5 * hoch), Hasan.GREIFPUNKT.HandR)
	end, FADEN)

	-- Links hält er die Hand des Partners zur Seite, jede Eins reißt den Arm am Faden hoch. In jedem dritten Takt
	-- lässt der Faden los: Der Arm fällt tot herunter, pendelt aus und wird auf die nächste Eins wieder hochgerissen.
	h.schulterL, h.ellbogenL, h.ellbogenL2 = faden(function(t)
		local p = phase + t / SCHLAG
		local takt = p % 12
		local zug = 1
		if takt >= 6 and takt < 9 then
			zug = pendeln((takt - 6) * SCHLAG)
		elseif takt >= 9 then
			zug = rasten((takt - 9) * SCHLAG, 0.8)
		end
		local ruck = reigen(p, { 12, -4, 2 }, SCHLAG)
		local seite = math.max(zug, 0)
		return dreh(6 + 22 * zug, 0, -14 - (60 + ruck) * seite), um(X, 26 + 10 * zug), um(X, -34 - 8 * zug - ruck)
	end, FADEN)
	return h
end

-- Jagd: Galopp wie ein Karussellpferd an der Stange, eine lange Welle je Takt. Beide Arme greifen zugleich.
function bauen.Jagd(phase: number, tempo: number, kurve: number): Haltung
	local schlag = Bewegung.JAGDSCHLAG
	local weite = jeSchlag("Jagd", tempo)
	local welle = math.cos((phase - 2.3) * 2 * math.pi / 3)
	local steigen = -math.sin((phase - 2.3) * 2 * math.pi / 3)
	local function fuss(versatz: number, links: number, hub: number, haengen: number): Fuss
		local vor = 0.5 * weite
		return schritt((phase - versatz) % 3, {
			stand = 0.9,
			dauer = 3,
			weite = weite,
			vor = vor,
			vorNeu = vor,
			seite = 0.3 * links,
			seiteNeu = 0.3 * links,
			hub = hub,
			haengen = haengen,
			aufsetzen = -12,
			aufsetzenNeu = -12,
		}, kurve)
	end
	local h = {
		rumpf = dreh(-36 + 9 * steigen, 0, 3 * welle),
		hals = V(0, 4.92 + 0.28 * welle, -1),
		kopf = kopfRuhig(-7),
		kiefer = -4 - 27 * rasten((phase % 3) * schlag, 2) * (1 - weich((phase % 3 - 0.7) / 0.8)),
		fussL = fuss(0.75, -1, 1.55, -10),
		fussR = fuss(0, 1, 1.2, -25),
	} :: any
	h.schoesse = dreh(-12 - 16 * steigen, 0, 4 * math.sin(phase * 2 * math.pi / 3))

	-- Auf die Eins schießen beide Hände nach vorn, danach zieht er sich an der Luft heran.
	local function griff(t: number): number
		local p = (phase + t / schlag) % 3
		return rasten(p * schlag, 1.2) * (1 - weich((p - 1.1) / 1.5))
	end
	h.schulterR, h.ellbogenR = faden(function(t)
		local g = griff(t)
		return dreh(88 + 40 * g, 0, 16 - 10 * g), um(X, 104 - 82 * g)
	end, FADEN / 2)
	h.schulterL, h.ellbogenL, h.ellbogenL2 = faden(function(t)
		local g = griff(t)
		return dreh(84 + 40 * g, 0, -18 + 10 * g), um(X, 92 - 64 * g), um(X, -46 + 30 * g)
	end, FADEN / 2)
	return h
end

-- Aufrecht an den Fäden, Füße im Kratzfuß. Gemeinsame Grundlage für alles, was auf der Stelle passiert.
local function fussFest(x: number, z: number, nick: number?, gier: number?): Fuss
	return { ort = V(x, 0, z), nick = nick or 0, gier = gier or 0 }
end

-- Verbeugung: Auf die Eins fliegt die Hand an die Krempe und ein Fuß gleitet zurück, auf die Zwei klappt er nach vorn.
-- Das Gesicht bleibt oben. Auf die nächste Eins schnellt er hoch, und ab da rennt er.
function bauen.Verbeugung(t: number): Haltung
	local hoch = 3 * SCHLAG
	local rumpf = dreh(
		folge(t, { { -9, -8 }, { 0, -24 }, { SCHLAG, -72 }, { 2 * SCHLAG, -80 }, { hoch, 9 } }, 2),
		folge(t, { { -9, 0 }, { 0, -12 }, { SCHLAG, 8 }, { hoch, 0 } }, 2),
		folge(t, { { -9, 0 }, { 0, 5 }, { SCHLAG, -4 }, { hoch, 0 } }, 2)
	)
	local huefte = V(
		0,
		folge(t, { { -9, 3.3 }, { SCHLAG, 3.15 }, { 2 * SCHLAG, 3.05 }, { hoch, 3.5 } }, 2),
		folge(t, { { -9, 0.1 }, { SCHLAG, 0.55 }, { hoch, 0.3 } }, 2)
	)
	local zug = math.clamp(t / 0.3, 0, 1)
	local weg = weich((zug - 0.15) / 0.7)
	-- Kurz vor dem Ende reißen ihn die Fäden vom Boden, aus dem Sprung heraus galoppiert er los
	local sprung = 0.42 * weich((t - hoch - 0.03) / 0.11)
	local h = {
		rumpf = rumpf,
		hals = halsUeber(huefte, rumpf),
		kopf = dreh(
			folge(t, { { -9, 0 }, { SCHLAG, 8 }, { 2 * SCHLAG, 4 }, { hoch, 0 } }, 2),
			0,
			folge(t, { { -9, -7 }, { 0, 6 }, { SCHLAG, 14 }, { 2 * SCHLAG, 19 }, { hoch, -7 } }, 2)
		),
		kiefer = folge(t, { { -9, 0 }, { 2 * SCHLAG, -7 }, { hoch, -32 } }, 2),
		schoesse = dreh(
			folge(t, { { -9, 6 }, { 0, 14 }, { SCHLAG + 0.06, 52 }, { hoch + 0.06, -22 } }, 2),
			0,
			folge(t, { { -9, 0 }, { 0.06, -8 }, { SCHLAG + 0.06, 4 }, { hoch, 0 } }, 2)
		),
		fussL = { ort = V(-0.34, sprung, -0.05), nick = -60 * sprung, gier = 10 },
		fussR = {
			ort = V(0.34 + 0.16 * weg, sprung + 0.35 * math.sin(math.pi * zug) ^ 0.7, 0.05 + 0.95 * weg),
			nick = -30 * weg,
			gier = -22 * weg,
		},
	} :: any

	local function empor(t2: number): number
		return rasten(t2 - hoch, 0.9)
	end
	h.schulterR, h.ellbogenR = faden(function(ab)
		local g = rasten(t + ab, 0.75)
		local krempe = h.hals + wende(h.kopf, V(0.98 + 1.6 * math.max(0, 1 - g), 1.42, -0.72))
		local unten = h.hals + V(1.5, -3.2, -0.3)
		local hut = { greifeR(h, unten + (krempe - unten) * g, V(0.4, 0.15, 1), Hasan.GREIFPUNKT.SpitzeR) }
		local auf = empor(t + ab)
		return mischeDreh(hut[1], dreh(20, 0, 118), auf), mischeDreh(hut[2], um(X, 48), auf)
	end, FADEN)
	h.schulterL, h.ellbogenL, h.ellbogenL2 = faden(function(ab)
		local weit = rasten(t + ab - SCHLAG, 0.8)
		local auf = empor(t + ab)
		local lose = pendeln(math.max(t + ab, 0)) * 10
		return mischeDreh(dreh(8 + lose - 30 * weit, 0, -12 - 74 * weit), dreh(20, 0, -118), auf),
			um(X, 14 + 26 * weit + 20 * auf),
			um(X, -20 - 44 * weit + 20 * auf)
	end, FADEN)
	return h
end

-- Enttarnt: Hasan steckt zusammengeklappt in der Kopie. Auf die Eins schießt ein Arm heraus, die Beine heben ihn in drei
-- Rasten auf volle Größe, zuletzt klappt der Kiefer auf. Die linke Klaue schirmt das leuchtende Auge ab.
function bauen.Enttarnt(t: number): Haltung
	local eins = Bewegung.TAUSCH
	local s = t - eins
	local halb = SCHLAG / 2
	local rumpf = dreh(
		folge(s, { { -9, -84 }, { halb, -62 }, { SCHLAG, -34 }, { 1.5 * SCHLAG, 7 } }, 2),
		folge(s, { { -9, 0 }, { halb, 24 }, { SCHLAG, -18 }, { 1.5 * SCHLAG, 0 } }, 2),
		folge(s, { { -9, 0 }, { halb, -9 }, { SCHLAG, 9 }, { 1.5 * SCHLAG, -3 } }, 2)
	)
	local huefte = V(
		0,
		folge(s, { { -9, 1.75 }, { halb, 2.35 }, { SCHLAG, 2.95 }, { 1.5 * SCHLAG, 3.42 } }, 2),
		folge(s, { { -9, 0.95 }, { halb, 0.85 }, { SCHLAG, 0.5 }, { 1.5 * SCHLAG, 0.05 } }, 2)
	)
	local h = {
		rumpf = rumpf,
		hals = halsUeber(huefte, rumpf),
		kopf = dreh(
			folge(s, { { -9, -42 }, { halb, -30 }, { SCHLAG, -12 }, { 1.5 * SCHLAG, -4 } }, 2),
			folge(s, { { -9, 30 }, { SCHLAG, -24 }, { 1.5 * SCHLAG, 0 } }, 2),
			folge(s, { { -9, 20 }, { halb, -16 }, { SCHLAG, 20 }, { 1.5 * SCHLAG, -12 } }, 2)
		),
		kiefer = folge(s, { { -9, 0 }, { 2 * SCHLAG, -36 } }, 2, 1.4),
		schoesse = dreh(
			folge(s, { { -9, 2 }, { halb, 12 }, { SCHLAG, 14 }, { 1.5 * SCHLAG, -6 } }, 2),
			0,
			folge(s, { { -9, 0 }, { halb, 10 }, { SCHLAG, -8 }, { 1.5 * SCHLAG, 0 } }, 2)
		),
		fussL = fussFest(-0.48, -0.15, 0, 14),
		fussR = fussFest(0.48, 0.25, 0, -14),
	} :: any

	h.schulterR, h.ellbogenR = faden(function(ab)
		local hoch = rasten(s + ab + FADEN, 1.3)
		local fallen = s + ab - 1.5 * SCHLAG
		local innen = V(1.5, 1.9, -2.9)
		local oben = h.hals + V(2.2, 2.5, -0.5)
		local ziel = innen + (oben - innen) * hoch
		if fallen > 0 then
			ziel = oben + (V(3.4, 1.3, -0.6) - oben) * (1 - pendeln(fallen))
		end
		return greifeR(h, ziel, V(0.5, 0.1, 0.8), Hasan.GREIFPUNKT.HandR)
	end, if s > 1.2 * SCHLAG then FADEN / 4 else FADEN / 3) -- so schnell, dass er sonst Boden und Kopf streift
	h.schulterL, h.ellbogenL, h.ellbogenL2 = faden(function(ab)
		local g = rasten(s + ab - SCHLAG, 0.8)
		local innen = V(-2.8, 2.25 + 0.8 * rasten(s + ab - halb + FADEN, 1), -1.9)
		local auge = h.hals + wende(h.kopf, V(-0.75, 0.5, -1.35))
		return greifeL(h, innen + (auge - innen) * g, V(0.8, 0, -0.6), Hasan.GREIFPUNKT.HandL, -30 - 10 * g)
	end, FADEN)
	return h
end

-- Hilfsfunktion für stehende Haltungen an den Fäden (ruhige Basis ohne Fußrutschen)
local function stehend(
	rumpf: Dreh,
	huefte: vector,
	kopf: Dreh,
	kiefer: number,
	schoesse: Dreh,
	armR: { Dreh },
	armL: { Dreh },
	fussL: Fuss?,
	fussR: Fuss?
): Haltung
	return {
		rumpf = rumpf,
		hals = halsUeber(huefte, rumpf),
		kopf = kopf,
		kiefer = kiefer,
		schoesse = schoesse,
		schulterR = armR[1],
		ellbogenR = armR[2],
		schulterL = armL[1],
		ellbogenL = armL[2],
		ellbogenL2 = armL[3],
		fussL = fussL or fussFest(-0.38, -0.05, 0, 8),
		fussR = fussR or fussFest(0.38, 0.08, 0, -10),
	}
end

-- Ruhe (Schleife 5 s): Steht schief an den Fäden. Auf jede vierte Eins klappt ein Gelenk weg und fängt sich wieder.
function bauen.Ruhe(zeit: number): Haltung
	local t = zeit % 5
	local takt = (t / SCHLAG) % 12
	local fall = if takt >= 9 and takt < 10.6 then pendeln((takt - 9) * SCHLAG) else 1
	local schief = 5 + 3 * math.sin(t * 2 * math.pi / 5)
	return stehend(
		dreh(-12, 6 * math.sin(t * 1.2), schief),
		V(0, 3.35, 0.08),
		dreh(0, 0, -9),
		-3 * (1 - fall),
		dreh(8, 0, schief * 0.6),
		{ dreh(10 * fall, 0, 12 + 8 * fall), um(X, 24 * fall) },
		{ dreh(6 + 18 * fall, 0, -14 - 16 * fall), um(X, 22), um(X, -28 * fall) }
	)
end

-- Horchen (Schleife 4 s): Hält mitten im Schritt an, ein Bein in der Luft. Nur der Kopf dreht sich in drei Rucken.
function bauen.Horchen(zeit: number): Haltung
	local t = zeit % 4
	local ruck = folge(t, { { -1, -28 }, { SCHLAG, 26 }, { 3 * SCHLAG, -18 }, { 5 * SCHLAG, 8 } }, 2)
	return stehend(
		dreh(-16, -8, 6),
		V(0, 3.32, 0.05),
		dreh(-4, ruck, -10),
		-14,
		dreh(10, 0, 5),
		{ dreh(24, 0, 26), um(X, 42) },
		{ dreh(16, 0, -28), um(X, 34), um(X, -38) },
		fussFest(-0.38, -0.08, 0, 8),
		{ ort = V(0.42, 0.55, -0.45), nick = -18, gier = -12 }
	)
end

-- Suche (Schleife 6 s): Schaut hinter jede Bude wie hinter einen Vorhang: langer Hals, eine Hand schiebt Luft weg.
function bauen.Suche(zeit: number): Haltung
	local t = zeit % 6
	local w = math.sin(t * 2 * math.pi / 6)
	local schieb = rasten((t % 3), 0.9)
	return stehend(
		dreh(-24, 26 * w, -6 * w),
		V(0, 3.25, -0.15),
		dreh(6, 18 * w, -8),
		-6,
		dreh(14, 0, -8 * w),
		{ dreh(52, 24 * schieb, 28), um(X, 36 - 18 * schieb) },
		{ dreh(14, 0, -22), um(X, 26), um(X, -24) }
	)
end

-- Umziehen (2,4 s): Wickelt sich kurz in den Frack ein und setzt die neue Maske im Takt auf.
function bauen.Umziehen(t: number): Haltung
	local zu = weich(t / 0.8) * (1 - weich((t - 1.5) / 0.7))
	return stehend(
		dreh(-18 - 22 * zu, 25 * zu, 0),
		V(0, 3.35 - 0.35 * zu, 0.15 * zu),
		dreh(-14 * zu, 0, -7 + 14 * zu),
		-12 * zu,
		dreh(18 + 38 * zu, 0, 12 * zu),
		{ dreh(72 * zu + 14, -46 * zu, 18), um(X, 74 * zu + 20) },
		{ dreh(68 * zu + 12, 42 * zu, -18), um(X, 62 * zu + 18), um(X, -34) }
	)
end

-- Verkleidet (Schleife): Computer-Kopie mit ruhigem Kopf und subtilen Marionetten-Fehlern beim Gehen.
function bauen.Verkleidet(phase: number, tempo: number, kurve: number): Haltung
	local h = bauen.Streife(phase, tempo, kurve)
	h.rumpf = mischeDreh(h.rumpf, dreh(-6, 0, 0), 0.65)
	h.kopf = kopfRuhig(0) -- Kopf absolut starr (Signatur 2 Fehler)
	h.kiefer = 0
	return h
end

-- Zucken (1,0 s): Warnung vor dem Zuschnappen – bleibt stehen, Kopf kippt zur Seite, Maske drückt durch.
function bauen.Zucken(t: number): Haltung
	local k = rasten(t, 1.4)
	return stehend(
		dreh(-10 - 12 * k, 0, 6 * k),
		V(0, 3.34, 0.05),
		dreh(8 * k, 0, 34 * k),
		-22 * k,
		dreh(8, 0, 4 * k),
		{ dreh(28 * k + 8, 0, 18), um(X, 34) },
		{ dreh(24 * k + 8, 0, -18), um(X, 28), um(X, -32) }
	)
end

-- Benommen (4,0 s): Alle Fäden hängen durch. Sackt zusammen, sucht am Boden das Gesicht, setzt es schief auf.
function bauen.Benommen(t: number): Haltung
	local tief = weich(t / 0.5) * (1 - weich((t - 2.6) / 1.1))
	local such = math.sin(t * 4.5) * tief
	return stehend(
		dreh(-14 - 58 * tief, 14 * such, 8 * such),
		V(0, 3.35 - 1.15 * tief, 0.45 * tief),
		dreh(-28 * tief, 12 * such, 22 * tief - 12),
		-18 * tief,
		dreh(26 * tief + 6, 0, 0),
		{ dreh(42 * tief, 0, 14), um(X, 24 + 44 * tief) },
		{ dreh(38 * tief, 0, -14), um(X, 20 + 38 * tief), um(X, -18) },
		fussFest(-0.46, -0.1, 0, 14),
		fussFest(0.46, 0.15, 0, -14)
	)
end

-- Verschwinden (1,2 s): Zieht den Frack wie einen Vorhang vor sich zu und dreht sich auf der Ferse.
function bauen.Verschwinden(t: number): Haltung
	local s = weich(t / 1.1)
	return stehend(
		dreh(-10 - 16 * s, 165 * s, 0),
		V(0, 3.38, 0),
		dreh(0, 140 * s, -6),
		0,
		dreh(24 + 44 * s, 0, 18 * s),
		{ dreh(64 * s + 12, -32 * s, 32), um(X, 58 * s + 16) },
		{ dreh(64 * s + 12, 32 * s, -32), um(X, 46 * s + 14), um(X, -28) }
	)
end

-- Pappfigur (Standbild): Völlig starr, nach 6 Sekunden ruckt nur minimal der Kopf/das Auge.
function bauen.Pappfigur(zeit: number): Haltung
	local auge = if zeit >= 6 then 6 * weich((zeit - 6) / 0.35) else 0
	return stehend(
		dreh(-4, 0, 0),
		V(0, 3.4, 0),
		dreh(0, auge, -4),
		0,
		dreh(4, 0, 0),
		{ dreh(8, 0, 10), um(X, 16) },
		{ dreh(8, 0, -10), um(X, 14), um(X, -14) }
	)
end

-- Fang (2,2 s): Kopf schief (0–0,5), Hände rahmen Bild ein (0,5–0,9), Maske vors Bild (0,9–1,5), Klatsch 1-2-3 (1,5–2,2).
function bauen.Fang(t: number): Haltung
	local rahmen = weich((t - 0.5) / 0.35)
	local maske = weich((t - 0.9) / 0.5)
	local klatsch = if t >= 1.5 then math.abs(math.sin((t - 1.5) / 0.28 * math.pi)) else 0
	return stehend(
		dreh(-12 - 18 * rahmen, 0, 4 * (1 - rahmen)),
		V(0, 3.32, -0.25 * rahmen),
		dreh(4, 0, 18 * (1 - maske) - 6),
		-8 - 22 * klatsch,
		dreh(10, 0, 0),
		{ dreh(95 * rahmen + 12, -26 * klatsch - 14 * maske, 24 - 18 * klatsch), um(X, 34 + 30 * klatsch) },
		{
			dreh(95 * rahmen + 12, 26 * klatsch + 14 * maske, -24 + 18 * klatsch),
			um(X, 30 + 26 * klatsch),
			um(X, -20),
		}
	)
end

-- Herablassen (5,0 s): Kommt an unsichtbaren Fäden aus dem Karusselldach, erst Füße, zuletzt ruckt der Kopf gerade.
function bauen.Herablassen(t: number): Haltung
	local landen = weich(t / 3.2)
	local kopfRuck = rasten(t - 4.0, 1.2)
	local hoch = (1 - landen) * 1.4
	return stehend(
		dreh(-16 * (1 - landen) - 8, 0, 10 * (1 - landen)),
		V(0, 3.38 + hoch * 0.4, 0),
		dreh(-24 * (1 - kopfRuck), 0, 18 * (1 - kopfRuck) - 6),
		0,
		dreh(22 * (1 - landen) + 6, 0, 0),
		{ dreh(18 + 46 * (1 - landen), 0, 22), um(X, 24) },
		{ dreh(18 + 46 * (1 - landen), 0, -22), um(X, 22), um(X, -24) },
		{ ort = V(-0.36, hoch * 0.5, 0), nick = -25 * (1 - landen), gier = 8 },
		{ ort = V(0.36, hoch * 0.45, 0.08), nick = -25 * (1 - landen), gier = -8 }
	)
end

-- MaskeAnbieten (3,0 s): Hält eine Maske nach vorn hin und dreht sie langsam um.
function bauen.MaskeAnbieten(t: number): Haltung
	local vor = weich(t / 0.8)
	local drehen = weich((t - 1.0) / 1.4)
	return stehend(
		dreh(-14 * vor - 6, -8 * vor, 0),
		V(0, 3.35, 0),
		dreh(-4, 0, 12 * vor),
		-4,
		dreh(8, 0, 0),
		{ dreh(76 * vor + 10, -14 * drehen, 12), um(X, 28 + 18 * drehen) },
		{ dreh(14, 0, -16), um(X, 22), um(X, -22) }
	)
end

-- Winken (Schleife): Nur die Hand winkt im Walzertakt.
function bauen.Winken(zeit: number): Haltung
	local schlag = (zeit / SCHLAG) % 3
	local wink = math.sin(schlag * 2 * math.pi / 3) * 24
	return stehend(
		dreh(-8, 0, 0),
		V(0, 3.38, 0),
		dreh(0, 0, -8),
		-4,
		dreh(6, 0, 0),
		{ dreh(118, 0, 26 + wink), um(X, 34) },
		{ dreh(10, 0, -12), um(X, 20), um(X, -18) }
	)
end

-- Beifall (3,0 s): Klatscht langsam auf jede Eins.
function bauen.Beifall(t: number): Haltung
	local p = (t / (3 * SCHLAG)) % 1
	local zusammen = math.exp(-14 * p)
	return stehend(
		dreh(-10, 0, 0),
		V(0, 3.36, 0),
		dreh(2, 0, -6),
		-6 * zusammen,
		dreh(8, 0, 0),
		{ dreh(64, -26 * zusammen - 8, 12 - 10 * zusammen), um(X, 54) },
		{ dreh(64, 26 * zusammen + 8, -12 + 10 * zusammen), um(X, 46), um(X, -22) }
	)
end

-- ZweitesGesicht (4,0 s): Kopf dreht sich halb herum bis das Gesicht am Hinterkopf vorn ist.
function bauen.ZweitesGesicht(t: number): Haltung
	local umkehr = weich((t - 0.5) / 2.6)
	return stehend(
		dreh(-14, 0, 0),
		V(0, 3.36, 0),
		dreh(0, 180 * umkehr, -4 * (1 - umkehr)),
		-16 * umkehr,
		dreh(10, 0, 0),
		{ dreh(18 + 20 * umkehr, 0, 16), um(X, 28) },
		{ dreh(18 + 20 * umkehr, 0, -16), um(X, 24), um(X, -26) }
	)
end

-- MaskeAbnehmen (6,0 s): Gutes Ende – die Schultern sinken, zum ersten Mal hängt kein Faden mehr.
function bauen.MaskeAbnehmen(t: number): Haltung
	local griff = weich(t / 1.4) * (1 - weich((t - 2.6) / 1.6))
	local los = weich((t - 2.8) / 2.4)
	return stehend(
		dreh(-8 - 10 * los, 0, 0),
		V(0, 3.38 - 0.14 * los, 0),
		dreh(-12 * los, 0, 0),
		0,
		dreh(4, 0, 0),
		{ dreh(98 * griff + 6 * (1 - griff), -16 * griff, 12), um(X, 68 * griff + 10) },
		{ dreh(94 * griff + 6 * (1 - griff), 16 * griff, -12), um(X, 60 * griff + 10), um(X, -12) }
	)
end

-- Was Hasan in diesem Augenblick tut. `zeit` in Sekunden seit Beginn des Zustands, `phase` in Schlägen (siehe schlaege),
-- `tempo` in Studs je Sekunde, `kurve` in Radiant je Stud (positiv = links herum). Unbekannter Zustand = Streife.
function Hasan.haltung(zustand: string, zeit: number, phase: number, tempo: number, kurve: number?): Haltung
	if Bewegung.DAUER[zustand] then
		return bauen[zustand](math.clamp(zeit, 0, Bewegung.DAUER[zustand]), tempo, 0)
	elseif Bewegung.TEMPO[zustand] then
		return bauen[zustand](phase, tempo, math.clamp(kurve or 0, -0.2, 0.2))
	elseif bauen[zustand] then
		return bauen[zustand](zeit, tempo, 0)
	end
	return bauen.Streife(phase, tempo, math.clamp(kurve or 0, -0.2, 0.2))
end

local function mischeFuss(a: Fuss, b: Fuss, s: number, von: number, bis: number): Fuss
	local lauf = math.clamp((s - von) / (bis - von), 0, 1)
	local w = weich((lauf - 0.2) / 0.6)
	local d = b.ort - a.ort
	-- Ein Fuß wechselt seinen Platz nie schleifend, sondern in einem kleinen Bogen
	local bogen = math.min(0.45, vector.magnitude(V(d.x, 0, d.z)) * 0.8) * math.sin(math.pi * lauf) ^ 0.7
	return {
		ort = a.ort + d * w + V(0, bogen, 0),
		nick = a.nick + (b.nick - a.nick) * w,
		gier = a.gier + (b.gier - a.gier) * w,
	}
end

-- Übergang von einer Haltung in die andere. Gemischt wird, wo die Fäden ziehen, die Gelenke folgen daraus.
function Hasan.uebergang(a: Haltung, b: Haltung, anteil: number): Haltung
	local s = weich(anteil)
	local h = {
		hals = a.hals + (b.hals - a.hals) * s,
		kiefer = a.kiefer + (b.kiefer - a.kiefer) * s,
		fussL = mischeFuss(a.fussL, b.fussL, anteil, 0, 0.75),
		fussR = mischeFuss(a.fussR, b.fussR, anteil, 0.25, 1),
	} :: any
	for _, name in { "rumpf", "kopf", "schoesse", "schulterL", "ellbogenL", "ellbogenL2", "schulterR", "ellbogenR" } do
		h[name] = mischeDreh((a :: any)[name], (b :: any)[name], s)
	end
	return h
end

export type Gelenkstand = { dreh: Dreh, ort: vector }

local NULL = V(0, 0, 0)

-- Rechnet eine Haltung in die 15 Gelenke um: Motor6D.Transform = CFrame.new(ort, dreh)
function Hasan.gelenke(h: Haltung): { [string]: Gelenkstand }
	local rumpfZurueck = zurueck(h.rumpf)
	local versatz = h.hals - WURZEL - wende(h.rumpf, HALS_AB_WURZEL)
	local function nur(d: Dreh): Gelenkstand
		return { dreh = d, ort = NULL }
	end
	local g = {
		RootJoint = { dreh = h.rumpf, ort = versatz },
		Neck = nur(mal(rumpfZurueck, h.kopf)),
		Jaw = nur(um(X, math.min(h.kiefer, 0))),
		Coat = nur(h.schoesse),
		["Left Shoulder"] = nur(h.schulterL),
		["Left Elbow"] = nur(h.ellbogenL),
		["Left Elbow 2"] = nur(h.ellbogenL2),
		["Right Shoulder"] = nur(h.schulterR),
		["Right Elbow"] = nur(h.ellbogenR),
	}
	for seite, bein in BEINE do
		local fuss: Fuss = if seite == "L" then h.fussL else h.fussR
		local gier = um(V(0, 1, 0), fuss.gier)
		local sohle = mal(gier, um(X, fuss.nick))
		-- Gekippt wird um den Ballen (Ferse hoch) oder um die Ferse (Spitze hoch), nie durch den Boden
		local punkt = if fuss.nick < 0 then BALLEN else FERSE
		local knoechel = fuss.ort + V(0, KNOECHEL, 0) + wende(gier, punkt) - wende(sohle, punkt)
		local huefte = WURZEL + versatz + wende(h.rumpf, bein.huefte - WURZEL)
		local oben, knie = zweiKnochen(
			bein.a,
			bein.b,
			wende(rumpfZurueck, knoechel - huefte),
			wende(mal(rumpfZurueck, gier), X),
			bein.knie
		)
		local name = if seite == "L" then "Left " else "Right "
		g[name .. "Hip"] = nur(oben)
		g[name .. "Knee"] = nur(knie)
		g[name .. "Ankle"] = nur(mal(zurueck(mal(mal(h.rumpf, oben), knie)), sohle))
	end
	return g
end

return Hasan
