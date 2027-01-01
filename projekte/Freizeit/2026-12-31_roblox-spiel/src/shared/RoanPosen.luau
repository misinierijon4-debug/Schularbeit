-- Roans Haltung für jeden Zustand. Nur Mathematik, ohne Zugriff auf die Welt: gleiche Eingabe, gleiches Ergebnis.
-- Roan steht vollkommen still oder bewegt sich genau. Kein Atmen, kein Wackeln, kein Zufall.
-- Weg: vorgabe() sagt, wo Füße, Hände und Rumpf hin sollen. loese() rechnet daraus alle Gelenke aus.
-- Ergebnis je Gelenk: Drehung (und Verschiebung) gegenüber dem Elterngelenk in Roans eigenen Achsen.
local Bewegung = require(script.Parent:WaitForChild("Level"):WaitForChild("RoanBewegung"))

local Posen = {}
Posen.ZUSTAENDE = {
	"Ruhe",
	"Streife",
	"Wandstrich",
	"Horchen",
	"Suche",
	"Durchsage",
	"Fehler",
	"Wende",
	"Jagd",
	"Benommen",
	"Beruhigen",
	"Fang",
	"Finale",
	"Malen",
	"Wegwischen",
	"Rotstift",
	"Seitenwechsel",
	"Seile",
	"OhneGesicht",
	"Feierabend",
}

local V, C = Vector3.new, CFrame.new
local NULL, EINS = Vector3.zero, CFrame.identity
local rad, sin, cos, min, max, floor, clamp = math.rad, math.sin, math.cos, math.min, math.max, math.floor, math.clamp

export type Eingabe = {
	zustand: string,
	seit: number, -- Sekunden in diesem Zustand
	strecke: number, -- zurückgelegter Weg in Studs
	ziel: Vector3?, -- Spieler, aus Roans Sicht (Roan steht im Ursprung und schaut nach -Z)
	wand: { seite: number, abstand: number }?, -- seite 1 = rechts, -1 = links
	griff: number?, -- 0 bis 1: Arme schießen in der Jagd nach vorn
	ducken: number?, -- 0 bis 1: gerader Rumpf kippt unter einer Tür nach vorn
	zielseite: number?, -- hält beim Zeigen fest, über welche Schulter er zeigt
}

------------------------------------------------------------------ Skelett
local ORT: { [string]: Vector3 } = {}
local ELTERN: { [string]: string } = {}
Posen.GELENKE = {}
for _, z in Bewegung.Skelett do
	ORT[z[1]] = V(z[3], z[4], z[5])
	ELTERN[z[1]] = z[2]
	table.insert(Posen.GELENKE, z[1])
end
local SPITZE = {}
for name, p in Bewegung.Spitzen do
	SPITZE[name] = V(p[1], p[2], p[3])
end
Posen.ORT, Posen.ELTERN, Posen.SPITZE = ORT, ELTERN, SPITZE

local function grad(x: number, y: number?, z: number?): CFrame
	return CFrame.Angles(rad(x), rad(y or 0), rad(z or 0))
end
local function weich(a: number, b: number, t: number): number
	local s = clamp((t - a) / (b - a), 0, 1)
	return s * s * (3 - 2 * s)
end
-- Schnell los, harter Stopp: wie ein Zeiger, der weiterspringt
local function ruck(a: number, b: number, t: number): number
	local s = clamp((t - a) / (b - a), 0, 1)
	return 1 - (1 - s) ^ 2.2
end
local function misch(a: any, b: any, u: number): any
	return a + (b - a) * u
end
local function senkrecht(v: Vector3, achse: Vector3): Vector3
	return (v - achse * v:Dot(achse)).Unit
end
-- Drehung mit x als erster Achse und h ungefähr als zweiter
local function rahmen(x: Vector3, h: Vector3): CFrame
	local y = senkrecht(h, x)
	return CFrame.fromMatrix(NULL, x, y, x:Cross(y))
end

-- Arme und Beine: Längen und Ruherichtungen
local GLIED = {}
for _, g in { { "Oberarm", "Unterarm", "Hand" }, { "Oberschenkel", "Unterschenkel", "Fuss" } } do
	for _, s in { "L", "R" } do
		local a, b, c = ORT[`{g[1]}.{s}`], ORT[`{g[2]}.{s}`], ORT[`{g[3]}.{s}`]
		local h = (b - a).Unit:Cross((c - b).Unit).Unit
		GLIED[`{g[1]}.{s}`] = {
			oben = (b - a).Magnitude,
			unten = (c - b).Magnitude,
			r1 = rahmen((b - a).Unit, h):Inverse(),
			r2 = rahmen((c - b).Unit, h):Inverse(),
		}
	end
end
Posen.ARMLAENGE = GLIED["Oberarm.R"].oben + GLIED["Oberarm.R"].unten

-- Hände: d zeigt zu den Fingern, b ist der Handrücken, t die Daumenseite
local SEITE = { L = -1, R = 1 }
local HAND = {}
for s, v in SEITE do
	local d = (ORT["Hand." .. s] - ORT["Unterarm." .. s]).Unit
	local b = senkrecht(V(v * 0.35, 0, -1), d)
	local t = d:Cross(b)
	if t.X * v > 0 then
		t = -t
	end
	HAND[s] =
		{ d = d, b = b, t = t, ruhe = rahmen(d, b):Inverse(), achse = d:Cross(-b), vz = math.sign(d:Cross(t):Dot(b)) }
end

------------------------------------------------------------------ Fingerhaltungen: Beugung der drei Glieder und Spreizung
local FINGER = { "Daumen", "Zeige", "Mittel", "Ring", "Klein" }
Posen.FINGER = FINGER
local BUCHGRIFF = { { -16, -2, 6, 34 }, { 10, 74, 52, 2 }, { 12, 76, 54, 0 }, { 14, 76, 52, 0 }, { 16, 72, 48, -2 } }
-- Der Zeigefinger ist hier genau gerade: Er zeigt in die Richtung der Hand
local ZEIGEN =
	{ { 34, 30, 22, -24 }, { -5.7, -10.3, -10.3, -9.7 }, { 62, 78, 50, 0 }, { 66, 78, 50, 2 }, { 66, 74, 48, 6 } }
local HAKEN = { { 6, 24, 20, -4 }, { 8, 46, 34, 0 }, { 10, 48, 34, 0 }, { 64, 78, 50, 2 }, { 66, 74, 48, 6 } }
local KLAUE =
	{ { -10, 14, 14, 14 }, { -16, 24, 20, 12 }, { -12, 24, 22, 3 }, { -12, 26, 22, -8 }, { -16, 26, 22, -15 } }
local UMGRIFF = { { 20, 22, 16, 4 }, { 34, 58, 44, 2 }, { 36, 60, 46, 0 }, { 38, 60, 46, 0 }, { 40, 56, 42, -3 } }

------------------------------------------------------------------ Vorgaben
-- Arme und Buch stehen in Brust-Achsen: So kann man zwei Haltungen mischen, ohne dass eine Hand in den Körper gerät.
local function arm(ort: Vector3, pol: Vector3, finger: Vector3, ruecken: Vector3, haltung: any): any
	return { ort = ort, pol = pol.Unit, dreh = rahmen(finger.Unit, ruecken), finger = haltung }
end
local function buch(mitte: Vector3, breit: Vector3, hoch: Vector3): CFrame
	local y = hoch.Unit
	local x = senkrecht(breit, y)
	return CFrame.fromMatrix(mitte, -x, x:Cross(y), y)
end

local BUCH_ARM = buch(V(-0.803, 4.444, -0.231), V(0.77, 0.38, 0.52), V(0.36, 0.93, 0.05))
local ARM_BUCH = arm(V(-1.13, 4.16, 0.06), V(-0.8, -0.95, 0.45), V(0.75, 0.01, 0.55), V(-0.55, 0, -0.83), BUCHGRIFF)
do -- wie im Modell: Hand unter dem Buch, Finger um die Kante
	local m, y = V(-0.803, 4.444, -0.231), V(0.36, 0.93, 0.05).Unit
	local z = senkrecht(V(0.55, 0, 0.83), y)
	local x = y:Cross(z)
	local b = Bewegung.Mass
	BUCH_ARM = CFrame.fromMatrix(m, -x, z, y)
	ARM_BUCH = arm(
		m - z * 0.07 * b - y * 0.06 * b - x * 0.165 * b,
		V(-0.8, -0.95, 0.45),
		x * 0.93 - y * 0.36,
		-z + x * 0.1,
		BUCHGRIFF
	)
end
local BUCH_RUECKEN = buch(V(0, 4.62, 0.44), V(1, 0.08, 0), V(-0.08, 1, 0.05))
local RUECKEN_R = arm(V(0.72, 4.3, 0.62), V(0.9, -0.1, 0.55), V(-0.9, 0.3, 0.12), V(0.1, 0.15, 1), UMGRIFF)
local RUECKEN_L = arm(V(-0.72, 4.42, 0.64), V(-0.9, -0.1, 0.55), V(0.9, 0.2, 0.1), V(-0.1, 0.15, 1), UMGRIFF)
Posen.BUCH_RUECKEN = BUCH_RUECKEN

local SOHLE = ORT["Fuss.L"].Y
local BALLEN = ORT["Zehen.L"] - ORT["Fuss.L"]
-- Fuß: Ort des Ballens am Boden, Ferse um `kipp` Grad angehoben (negativ: Zehen hoch), `hoch` über dem Boden
local function fuss(seite: number, x: number, z: number, hoch: number, kipp: number): any
	local ferse = max(kipp, 0)
	local ballen = V(0, hoch, z + BALLEN.Z)
	local ort = ballen
		+ CFrame.Angles(-rad(ferse), 0, 0):VectorToWorldSpace(V(0, -BALLEN.Y, -BALLEN.Z))
		+ V(0, SOHLE + BALLEN.Y, 0)
	if kipp < 0 then -- Zehen hoch: dreht um die Ferse
		ort += V(0, 0.33 * (1 - cos(rad(kipp))) + 0.16 * sin(-rad(kipp)) * 0, 0)
	end
	return { ort = V(x * seite, ort.Y, ort.Z), kipp = -kipp, dreh = -6 * seite, zeh = ferse }
end

local function stehen(): any
	return {
		huefte = V(0, -0.015, 0),
		huefteR = EINS,
		wirbel = grad(2),
		brust = grad(3),
		hals = EINS,
		kopf = grad(-2),
		schulterL = EINS,
		schulterR = EINS,
		fussL = fuss(-1, 0.27, 0.12, 0, 0),
		fussR = fuss(1, 0.27, 0.02, 0, 0),
		armL = ARM_BUCH,
		armR = RUECKEN_R,
		buch = BUCH_ARM,
		platte = 0,
		klappe = 0,
		schossL = EINS,
		schossR = EINS,
		glocke = EINS,
		krawatte = EINS,
	}
end

-- Rumpf bis zur Brust: gebraucht, um Ziele im Raum in Brust-Achsen umzurechnen
local function um(ort: Vector3, r: CFrame, versatz: Vector3?): CFrame
	return C(ort + (versatz or NULL)) * r * C(-ort)
end
local function brustlage(v: any): CFrame
	return um(ORT.Huefte, v.huefteR, v.huefte) * um(ORT.Wirbel1, v.wirbel) * um(ORT.Brust, v.brust)
end

-- Arm so stellen, dass die Spitze des Zeigefingers genau an `spitze` liegt und der Finger nach `richtung` zeigt (im Raum)
local KNOECHEL, FINGERLAENGE = {}, {}
for s in SEITE do
	KNOECHEL[s] = HAND[s].ruhe * (ORT["Zeige1." .. s] - ORT["Hand." .. s])
	FINGERLAENGE[s] = (ORT["Zeige2." .. s] - ORT["Zeige1." .. s]).Magnitude
		+ (ORT["Zeige3." .. s] - ORT["Zeige2." .. s]).Magnitude
		+ (SPITZE["Zeige3." .. s] - ORT["Zeige3." .. s]).Magnitude
end
Posen.FINGERLAENGE = FINGERLAENGE.R
local function spitzeAn(v: any, s: string, spitze: Vector3, richtung: Vector3, ruecken: Vector3, pol: Vector3): any
	local lage = rahmen(richtung.Unit, ruecken)
	local hand = spitze - richtung.Unit * FINGERLAENGE[s] - lage * KNOECHEL[s]
	local b = brustlage(v):Inverse()
	return { ort = b * hand, pol = b:VectorToWorldSpace(pol).Unit, dreh = b.Rotation * lage, finger = ZEIGEN }
end

------------------------------------------------------------------ Gang: ein Schritt, ein Halt, ein Schritt
-- Liefert den Stand des Körpers gegenüber dem Mittelpunkt, beide Füße, Schrittnummer und Stelle im Schritt.
-- Im Halt steht alles still, auch gegenüber dem Boden.
local BEINLAENGE = GLIED["Oberschenkel.R"].oben + GLIED["Oberschenkel.R"].unten
local KOPFBLICK = { 0, 0, 26, 26, 0, 0, -30, -30 }
local function gang(v: any, strecke: number)
	local g = Bewegung.Schritt.Streife
	local q = strecke / g.laenge
	local n = floor(q)
	local u = q - n
	local s = clamp((u - g.pause) / (1 - g.pause), 0, 1)
	local weg = clamp(s * 1.06 - 0.03 * (1 - cos(s * math.pi)), 0, 1) -- gleichmäßig, harter Stopp
	local mitte = (u - weg - g.pause / 2) * g.laenge -- die Figur läuft gleichmäßig weiter, der Körper hält an
	local standZ = mitte - (0.5 - weg) * g.laenge -- vorderer Fuß steht, der Körper geht über ihn hinweg
	-- Zirkel: Das Standbein ist immer ganz gestreckt, der Körper steigt darüber hinweg. Der freie Fuß schwingt
	-- in einem flachen Bogen außen herum und setzt hart auf.
	local vor = weich(0, 0.94, s)
	local hebt = sin(math.pi * clamp(s / 0.94, 0, 1))
	local schwungZ = mitte - (-0.5 + 2 * vor - weg) * g.laenge
	local stand = { standZ, 0, 30 * weich(0.5, 1, s), 0 }
	local schwung = {
		schwungZ,
		g.hoch * hebt,
		30 * (1 - weich(0, 0.35, s)) - 14 * weich(0.4, 0.7, s) * (1 - weich(0.88, 0.96, s)),
		g.bogen * hebt,
	}
	local rechtsSchwingt = n % 2 == 0
	local l, r = if rechtsSchwingt then stand else schwung, if rechtsSchwingt then schwung else stand
	v.fussL = fuss(-1, g.spur + l[4], l[1], l[2], l[3])
	v.fussR = fuss(1, g.spur + r[4], r[1], r[2], r[3])
	local steht, vz = if rechtsSchwingt then v.fussL else v.fussR, if rechtsSchwingt then -1 else 1
	local huefte = ORT["Oberschenkel.R"]
	local hoehe = steht.ort.Y
		+ math.sqrt(
			(BEINLAENGE * 0.9985) ^ 2 - (steht.ort.Z - mitte - huefte.Z) ^ 2 - (steht.ort.X - vz * huefte.X) ^ 2
		)
	v.huefte = V(0, min(hoehe - huefte.Y, -0.03), mitte)
	-- Der Kopf springt nur, während der Körper hält
	local i = n % #KOPFBLICK
	local alt, neu = KOPFBLICK[(i - 1) % #KOPFBLICK + 1], KOPFBLICK[i + 1]
	return n, u, misch(alt, neu, ruck(0.02, g.pause * 0.55, u)), mitte
end

------------------------------------------------------------------ Zeigen: genau auf den Schuldigen, auch nach hinten
-- Winkel zum Ziel: 0 = vorn, 90 = rechts, -90 = links. Der rechte Arm reicht von leicht links über rechts bis ganz nach hinten.
-- Für den Rest dreht sich der Oberkörper, die Füße bleiben stehen.
function Posen.zielseite(ziel: Vector3): number
	return if math.deg(math.atan2(ziel.X, -ziel.Z)) >= -95 then 1 else -1
end
local function zielwinkel(ziel: Vector3, seite: number): number
	local a = math.deg(math.atan2(ziel.X, -ziel.Z))
	if seite < 0 and a < 0 then
		a += 360
	end
	return a
end

local function zeigen(v: any, t: number, ziel: Vector3, seite: number)
	local a = zielwinkel(ziel, seite)
	local dreh = if a < 0 then a else max(a - 175, 0)
	dreh = clamp(dreh, -95, 95)
	local hoch = ruck(0.1, 0.24, t)
	local rumpf = -dreh * hoch
	v.huefteR = grad(0, rumpf * 0.25)
	v.wirbel = grad(2, rumpf * 0.35)
	v.brust = grad(3, rumpf * 0.4)
	-- Kopf: drei Sprünge wie ein Uhrzeiger, erst nachdem der Arm schon zeigt
	local rest = (a + 180) % 360 - 180 - dreh
	if a > 180 then
		rest = a - dreh
		rest = if rest > 180 then rest - 360 else rest
	end
	rest = clamp(rest, -135, 135)
	local sprung = (ruck(0.4, 0.44, t) + ruck(0.52, 0.56, t) + ruck(0.64, 0.68, t)) / 3
	v.kopf = grad(-2, -rest * 0.85 * sprung)
	v.hals = grad(0, -rest * 0.15 * sprung)
	-- Arm: über die Seite hoch, nie durch den Körper
	local b = brustlage(v)
	local schulter = b * ORT["Oberarm.R"]
	local richtung = (ziel - schulter).Unit
	local knoechel = schulter + richtung * (Posen.ARMLAENGE + 0.3)
	for _ = 1, 3 do -- der Finger selbst zielt, nicht nur der Arm
		richtung = (ziel - knoechel).Unit
		local lage = rahmen(richtung, V(0, 1, 0))
		knoechel = schulter
			+ (knoechel - lage * KNOECHEL.R - schulter).Unit * (Posen.ARMLAENGE * 0.992)
			+ lage * KNOECHEL.R
	end
	-- Der Finger malt einen Strich in die Luft und kommt genau zurück
	local quer = richtung:Cross(V(0, 1, 0)).Unit
	local hebe = weich(0.72, 0.79, t) - 2 * weich(0.8, 0.88, t) + weich(0.94, 1.02, t)
	local zielrichtung = (richtung + (V(0, 0.34, 0) + quer * 0.22) * hebe).Unit
	v.armR = spitzeAn(v, "R", knoechel + zielrichtung * FINGERLAENGE.R, zielrichtung, V(0, 1, 0), V(0.5, -1, 0.2))
	if hoch < 1 then
		local von, nach = RUECKEN_R, v.armR
		local zwischen = V(2.2, 4.9, 0.5)
		local p = von.ort * (1 - hoch) ^ 2 + zwischen * 2 * hoch * (1 - hoch) + nach.ort * hoch ^ 2
		v.armR = {
			ort = p,
			pol = von.pol:Lerp(nach.pol, hoch).Unit,
			dreh = von.dreh:Lerp(nach.dreh, hoch),
			finger = if hoch > 0.35 then ZEIGEN else UMGRIFF,
		}
	end
end

------------------------------------------------------------------ Wende: zwei Finger an den Rahmen, die Platte kippt
-- Die Finger haken sich außen um die rechte Leiste, kurz unter der Ecke. Davor und dahinter dreht sich die Platte.
local RAHMEN_GRIFF = (function()
	local finger, ruecken, h = V(-0.9, 0.44, 0).Unit, V(0.1, 0.2, -1), HAND.R
	local lage, p = EINS, KNOECHEL.R
	for k = 1, 3 do -- Kette des Zeigefingers in Handachsen
		local a = ORT[`Zeige{k}.R`]
		local b = if k < 3 then ORT[`Zeige{k + 1}.R`] else SPITZE["Zeige3.R"]
		local r = CFrame.fromAxisAngle(h.achse, rad(HAKEN[2][k]))
		lage *= if k == 1 then CFrame.fromAxisAngle(h.b, rad(h.vz * HAKEN[2][4])) * r else r
		p += h.ruhe:VectorToWorldSpace(lage * (b - a))
	end
	return arm(V(0.63, 7.66, -0.66) - rahmen(finger, ruecken) * p, V(0.8, -0.7, 0.2), finger, ruecken, HAKEN)
end)()
local function wende(v: any, t: number)
	local hin = ruck(0.02, 0.15, t)
	local weg = ruck(0.5, 0.6, t)
	local zug = ruck(0.28, 0.34, t) -- die Finger reißen nach unten
	local von = RUECKEN_R
	local ab = if t < 0.45 then hin else 1 - weg
	local griff = table.clone(RAHMEN_GRIFF)
	griff.ort += V(0.05, -0.4, 0) * zug
	local p = von.ort * (1 - ab) ^ 2 + V(2.5, 5.2, 0.35) * 2 * ab * (1 - ab) + griff.ort * ab ^ 2
	v.armR = {
		ort = p,
		pol = von.pol:Lerp(griff.pol, ab).Unit,
		dreh = von.dreh:Lerp(griff.dreh, ab),
		finger = Posen.mischeFinger(von.finger, griff.finger, ab),
	}
	v.klappe = -112 * (ruck(0.24, 0.3, t) - weich(0.52, 0.56, t))
	local s = clamp((t - 0.3) / 0.22, 0, 1)
	v.platte = 180 * s ^ 1.7 -- wird schneller und rastet hart ein
	v.kopf = grad(-2 - 5 * (ruck(0.52, 0.54, t) - ruck(0.56, 0.6, t)))
	-- Das Buch wandert schon hinter den Rücken: In der Jagd sind beide Hände dort
	local nach = weich(0.12, 0.5, t)
	v.armL = Posen.mischeArm(ARM_BUCH, RUECKEN_L, nach, V(-1.9, 4.5, 0.6))
	local a, b = BUCH_ARM, BUCH_RUECKEN
	local bogen = a.Position * (1 - nach) ^ 2 + V(-1.35, 4.5, 0.55) * 2 * nach * (1 - nach) + b.Position * nach ^ 2
	v.buch = C(bogen) * a.Rotation:Lerp(b.Rotation, nach)
end

------------------------------------------------------------------ Jagd: oben ein Brett, unten rasende Beine
local SCHWUNG = { -- freier Fuß: Anteil, z (hinten +), Höhe der Ferse, Kippung
	{ 0, 1.75, 0, 52 },
	{ 0.16, 2.35, 0.75, 74 },
	{ 0.4, 1.0, 1.55, 62 },
	{ 0.62, -1.2, 1.35, 20 },
	{ 0.82, -2.5, 0.75, -8 },
	{ 0.94, -2.3, 0.16, -4 },
	{ 1, -1.75, 0, 0 },
}
local function kurvenwert(q: number, spalte: number): number
	local i = 1
	while i < #SCHWUNG - 1 and q > SCHWUNG[i + 1][1] do
		i += 1
	end
	local a, b = SCHWUNG[i], SCHWUNG[i + 1]
	local vor, nach = SCHWUNG[max(i - 1, 1)], SCHWUNG[min(i + 2, #SCHWUNG)]
	local d = b[1] - a[1]
	local u = (q - a[1]) / d
	local ma = (b[spalte] - vor[spalte]) / (b[1] - vor[1]) * d
	local mb = (nach[spalte] - a[spalte]) / (nach[1] - a[1]) * d
	local u2, u3 = u * u, u * u * u
	return (2 * u3 - 3 * u2 + 1) * a[spalte] + (u3 - 2 * u2 + u) * ma + (3 * u2 - 2 * u3) * b[spalte] + (u3 - u2) * mb
end
local function rennfuss(seite: number, strecke: number): (any, number)
	local g = Bewegung.Schritt.Jagd
	local ganz = 2 * g.laenge
	local p = (strecke + (if seite > 0 then g.laenge else 0)) % ganz
	if p < g.stand then
		local z = -g.stand / 2 + p
		return fuss(seite, g.spur, z, 0, 52 * weich(0.45, 1, p / g.stand)), z
	end
	local q = (p - g.stand) / (ganz - g.stand)
	local z = kurvenwert(q, 2)
	return fuss(seite, g.spur, z, max(kurvenwert(q, 3), 0), kurvenwert(q, 4)), z
end

local function jagd(v: any, e: Eingabe)
	local zl, zr
	v.fussL, zl = rennfuss(-1, e.strecke)
	v.fussR, zr = rennfuss(1, e.strecke)
	local ducken, griff = e.ducken or 0, e.griff or 0
	v.huefte = V(0, -Bewegung.Schritt.Jagd.tief - 0.25 * ducken, 0.35 * ducken)
	v.huefteR = grad(-58 * ducken)
	v.wirbel, v.brust = EINS, EINS
	v.kopf = grad(50 * ducken)
	v.platte = 180
	v.armL, v.armR, v.buch = RUECKEN_L, RUECKEN_R, BUCH_RUECKEN
	v.schossL = grad(-10 * clamp(-zl, 0, 2) + 14 * clamp(zl, 0, 2))
	v.schossR = grad(-10 * clamp(-zr, 0, 2) + 14 * clamp(zr, 0, 2))
	if griff > 0 then
		local r = arm(V(0.95, 5.75, -2.55), V(0.9, -0.35, 0.1), V(-0.06, -0.12, -1), V(0.15, 1, -0.1), KLAUE)
		local l = arm(V(-0.95, 5.45, -2.45), V(-0.9, -0.35, 0.1), V(0.06, -0.05, -1), V(-0.15, 1, -0.1), KLAUE)
		v.armR = Posen.mischeArm(RUECKEN_R, r, griff, V(2.3, 4.7, 0))
		v.armL = Posen.mischeArm(RUECKEN_L, l, griff, V(-2.3, 4.7, 0))
	end
end

------------------------------------------------------------------ Mischen
function Posen.mischeFinger(a: any, b: any, u: number): any
	if a == b or u <= 0 then
		return a
	elseif u >= 1 then
		return b
	end
	local neu = {}
	for i, f in a do
		local g = b[i]
		neu[i] = { misch(f[1], g[1], u), misch(f[2], g[2], u), misch(f[3], g[3], u), misch(f[4], g[4], u) }
	end
	return neu
end

-- `ueber`: Die Hand nimmt einen Bogen über diesen Punkt, damit sie nicht durch den Körper fährt
function Posen.mischeArm(a: any, b: any, u: number, ueber: Vector3?): any
	return {
		ort = if ueber then a.ort * (1 - u) ^ 2 + ueber * 2 * u * (1 - u) + b.ort * u ^ 2 else a.ort:Lerp(b.ort, u),
		pol = (a.pol:Lerp(b.pol, u) + V(0, 0.001, 0)).Unit,
		dreh = a.dreh:Lerp(b.dreh, u),
		finger = Posen.mischeFinger(a.finger, b.finger, u),
	}
end

-- Liegt der Weg einer Hand quer durch den Rumpf, geht sie außen herum
local function umweg(a: Vector3, b: Vector3, vz: number): Vector3?
	local hinten, vorn = max(a.Z, b.Z), min(a.Z, b.Z)
	if hinten > 0.3 and vorn < 0.3 and (a - b).Magnitude > 0.8 then
		return V(vz * 2.1, (a.Y + b.Y) / 2, 0.3)
	end
	return nil
end

-- Übergang zwischen zwei Vorgaben. Füße rutschen dabei nicht, sie machen einen kleinen Schritt.
function Posen.mische(a: any, b: any, anteil: number): any
	local u = clamp(anteil, 0, 1)
	if u <= 0 then
		return a
	elseif u >= 1 then
		return b
	end
	local neu: any = {}
	for name, wert in b do
		local alt = a[name]
		if name == "fussL" or name == "fussR" then
			local weit = ((wert.ort - alt.ort) * V(1, 0, 1)).Magnitude
			local hoch = min(weit * 0.5, 0.35) * sin(u * math.pi)
			neu[name] = {
				ort = alt.ort:Lerp(wert.ort, u) + V(0, hoch, 0),
				kipp = misch(alt.kipp, wert.kipp, u),
				dreh = misch(alt.dreh, wert.dreh, u),
				zeh = misch(alt.zeh, wert.zeh, u),
			}
		elseif name == "armL" or name == "armR" then
			neu[name] = Posen.mischeArm(alt, wert, u, umweg(alt.ort, wert.ort, if name == "armL" then -1 else 1))
		elseif type(wert) == "number" then
			neu[name] = misch(alt, wert, u)
		else
			neu[name] = alt:Lerp(wert, u)
		end
	end
	return neu
end

------------------------------------------------------------------ Gelenke ausrechnen
local function glied(lage: any, oben: string, unten: string, ziel: Vector3, pol: Vector3)
	local g = GLIED[oben]
	local a = lage[ELTERN[oben]] * ORT[oben]
	local zu = ziel - a
	local d = clamp(zu.Magnitude, math.abs(g.oben - g.unten) + 0.04, (g.oben + g.unten) * 0.9995)
	local zd = zu.Unit
	local pv = senkrecht(pol, zd)
	local ca = (g.oben ^ 2 + d ^ 2 - g.unten ^ 2) / (2 * g.oben * d)
	local e = a + (zd * ca + pv * math.sqrt(max(0, 1 - ca * ca))) * g.oben
	local c = a + zd * d
	local h = pv:Cross(zd)
	local r1 = rahmen((e - a).Unit, h) * g.r1
	local r2 = rahmen((c - e).Unit, h) * g.r2
	lage[oben] = C(a) * r1 * C(-ORT[oben])
	lage[unten] = C(e) * r2 * C(-ORT[unten])
	return c
end

local PLATTENACHSE = ORT.Platte
-- Gibt die Lage aller Gelenke im Raum zurück (verschiebt Ruhehaltung nach Haltung)
function Posen.loese(v: any): { [string]: CFrame }
	local w: { [string]: CFrame } = { Wurzel = EINS }
	w.Huefte = um(ORT.Huefte, v.huefteR, v.huefte)
	w.Wirbel1 = w.Huefte * um(ORT.Wirbel1, v.wirbel)
	w.Brust = w.Wirbel1 * um(ORT.Brust, v.brust)
	w.Hals = w.Brust * um(ORT.Hals, v.hals)
	w.Kopf = w.Hals * um(ORT.Kopf, v.kopf)
	w.Platte = w.Kopf * um(PLATTENACHSE, grad(v.platte))
	w.Klappe = w.Kopf * um(ORT.Klappe, grad(0, v.klappe))
	w.Krawatte1 = w.Brust * um(ORT.Krawatte1, v.krawatte)
	w.Krawatte2 = w.Krawatte1
	w.Glocke = w.Huefte * um(ORT.Glocke, v.glocke)
	w["Schoss.L"] = w.Huefte * um(ORT["Schoss.L"], v.schossL)
	w["Schoss.R"] = w.Huefte * um(ORT["Schoss.R"], v.schossR)
	w["Schulter.L"] = w.Brust * um(ORT["Schulter.L"], v.schulterL)
	w["Schulter.R"] = w.Brust * um(ORT["Schulter.R"], v.schulterR)
	for s, vz in SEITE do
		local f = if vz < 0 then v.fussL else v.fussR
		local c = glied(w, "Oberschenkel." .. s, "Unterschenkel." .. s, f.ort, V(vz * 0.12, 0.15, -1))
		local r = grad(0, f.dreh) * grad(f.kipp)
		w["Fuss." .. s] = C(c) * r * C(-ORT["Fuss." .. s])
		w["Zehen." .. s] = w["Fuss." .. s] * um(ORT["Zehen." .. s], grad(f.zeh))

		local a = if vz < 0 then v.armL else v.armR
		local b = w.Brust
		c = glied(w, "Oberarm." .. s, "Unterarm." .. s, b * a.ort, b:VectorToWorldSpace(a.pol))
		local h = HAND[s]
		w["Hand." .. s] = C(c) * b.Rotation * a.dreh * h.ruhe * C(-ORT["Hand." .. s])
		for i, name in FINGER do
			local g = a.finger[i]
			local eltern = "Hand." .. s
			for k = 1, 3 do
				local gelenk = name .. k .. "." .. s
				local dreh = CFrame.fromAxisAngle(h.achse, rad(g[k]))
				if k == 1 then
					dreh = CFrame.fromAxisAngle(h.b, rad(h.vz * g[4])) * dreh
				end
				w[gelenk] = w[eltern] * um(ORT[gelenk], dreh)
				eltern = gelenk
			end
		end
	end
	w.Buch = w.Brust * v.buch
	return w
end

-- Aus der Lage im Raum die Drehung je Gelenk gegenüber dem Elterngelenk
function Posen.gelenke(w: { [string]: CFrame }): { [string]: CFrame }
	local pose = {}
	for name, lage in w do
		local e = ELTERN[name]
		pose[name] = if e == "" then lage else w[e]:Inverse() * lage
	end
	return pose
end

------------------------------------------------------------------ Gesicht: wird gewischt und gemalt, nie verformt
Posen.FELDER = { "AugeL", "AugeR", "BraueL", "BraueR", "Nase", "Mund1", "Mund2", "Mund3", "Mund4" }
local L, ST, RA, W = "laecheln", "strich", "runde_augen", "wisch"
local FERTIG = {
	laecheln = { AugeL = L, AugeR = L, BraueL = L, BraueR = L, Nase = L, Mund1 = L, Mund2 = L, Mund3 = L, Mund4 = L },
	strich = {
		AugeL = ST,
		AugeR = ST,
		BraueL = ST,
		BraueR = ST,
		Nase = L,
		Mund1 = ST,
		Mund2 = ST,
		Mund3 = ST,
		Mund4 = ST,
	},
	runde_augen = {
		AugeL = RA,
		AugeR = RA,
		BraueL = RA,
		BraueR = RA,
		Nase = L,
		Mund1 = ST,
		Mund2 = ST,
		Mund3 = ST,
		Mund4 = ST,
	},
	-- ein Streifen vom rechten Auge bis zum linken Mundwinkel
	verwischt = { AugeL = L, AugeR = W, BraueL = L, BraueR = W, Nase = W, Mund1 = L, Mund2 = L, Mund3 = W, Mund4 = W },
	leer = { AugeL = W, AugeR = W, BraueL = W, BraueR = W, Nase = W, Mund1 = W, Mund2 = W, Mund3 = W, Mund4 = W },
}
-- Was in welchem Bild dran ist: zwei Bilder wischen, vier Bilder malen
local WISCHEN = {
	laecheln = { { "AugeL", "AugeR", "Mund2", "Mund3" }, { "BraueL", "BraueR", "Nase", "Mund1", "Mund4" } },
	strich = { { "Mund2", "Mund3" }, { "Mund1", "Mund4", "AugeL", "AugeR", "BraueL", "BraueR" } },
	runde_augen = { { "AugeL", "AugeR", "BraueL", "BraueR" }, { "Nase", "Mund1", "Mund2", "Mund3", "Mund4" } },
	verwischt = { { "AugeR", "BraueR" }, { "Nase", "Mund3", "Mund4" } },
	leer = { { "AugeR", "BraueR", "Nase" }, { "AugeL", "BraueL", "Mund1", "Mund2", "Mund3", "Mund4" } },
}
local MALEN = {
	laecheln = { { "AugeR", "BraueR", "Nase" }, { "AugeL", "BraueL" }, { "Mund1", "Mund2" }, { "Mund3", "Mund4" } },
	strich = { { "AugeR", "BraueR", "AugeL", "BraueL", "Mund1" }, { "Mund2" }, { "Mund3" }, { "Mund4" } },
	runde_augen = { { "AugeR", "Nase" }, { "BraueR" }, { "AugeL" }, { "BraueL", "Mund1", "Mund2", "Mund3", "Mund4" } },
	verwischt = { {}, {}, {}, { "AugeL", "BraueL", "Mund1", "Mund2" } },
	leer = { {}, {}, {}, {} },
}
function Posen.gesicht(art: string, seit: number, vorher: string?): { [string]: string }
	local ende = FERTIG[art]
	local bild = floor(seit * Bewegung.Gesicht.bilder + 1e-6)
	if not vorher or vorher == art or bild >= 6 or not FERTIG[vorher] then
		return ende
	end
	local f = table.clone(FERTIG[vorher])
	for i = 1, min(bild + 1, 2) do
		for _, feld in WISCHEN[art][i] do
			f[feld] = W
		end
	end
	for i = 1, bild - 1 do
		for _, feld in MALEN[art][i] do
			f[feld] = ende[feld]
		end
	end
	return f
end
Posen.GESICHT = {
	Fehler = "runde_augen",
	Durchsage = "strich",
	Benommen = "verwischt",
	OhneGesicht = "leer",
} -- alle anderen Zustände: Lächeln

------------------------------------------------------------------ Alle Zustände
function Posen.vorgabe(e: Eingabe): any
	local v = stehen()
	local z, t = e.zustand, e.seit
	if z == "Jagd" then
		jagd(v, e)
	elseif z == "Fehler" then
		local ziel = e.ziel or V(0, 4, -20)
		zeigen(v, t, ziel, e.zielseite or Posen.zielseite(ziel))
	elseif z == "Wende" then
		wende(v, t)
	elseif z == "Horchen" then
		-- Hebt einen Finger („Psst“), Kopf kippt genau 90° zur Seite und bleibt starr
		local k = ruck(0.05, 0.25, t)
		v.kopf = grad(0, 0, 90 * k)
		local ziel = arm(V(0.62, 5.75, -1.35), V(0.8, -0.6, 0.2), V(0, 1, 0), V(0, 0, -1), ZEIGEN)
		v.armR = Posen.mischeArm(RUECKEN_R, ziel, k, V(1.9, 4.9, 0.2))
	elseif z == "Suche" then
		-- Bückt sich im 2-Sekunden-Takt unter die Tische und hakt im Klassenbuch ab
		local zyklus = t % 2
		local tief = weich(0.1, 0.55, zyklus) * (1 - weich(1.15, 1.55, zyklus))
		local haken = weich(1.45, 1.65, zyklus) * (1 - weich(1.78, 1.95, zyklus))
		v.huefte = V(0, -0.65 * tief, 0.25 * tief)
		v.huefteR = grad(-42 * tief)
		v.kopf = grad(26 * tief, 18 * sin(t * math.pi / 3))
		local ziel = arm(V(0.55, 4.65 - 0.5 * tief, -1.25), V(0.8, -0.5, 0.2), V(-0.4, -0.5, -0.7), V(0, 1, 0), ZEIGEN)
		v.armR = Posen.mischeArm(RUECKEN_R, ziel, haken, V(1.8, 4.6, 0.2))
	elseif z == "Durchsage" then
		-- Hebt die Schulglocke, läutet einmal, danach starr – nur der Kopf folgt in diskreten Sprüngen
		local heb = ruck(0.08, 0.35, t)
		local laeut = if t >= 0.55 and t <= 1.1 then sin((t - 0.55) * 28) * 18 else 0
		local sprung = floor(t / 0.8) % 3 - 1
		v.kopf = grad(-4, sprung * 18)
		local glockeArm =
			arm(V(1.05, 5.85, -1.3 + 0.15 * sin(laeut)), V(0.9, -0.4, 0.1), V(0, 0.2, -1), V(1, 0, 0), UMGRIFF)
		v.armR = Posen.mischeArm(RUECKEN_R, glockeArm, heb, V(2.0, 4.8, 0.2))
	elseif z == "Benommen" then
		-- Wischt sich mit dem Ärmel das Gesicht ab und malt es blind neu
		local wisch = weich(0.2, 0.6, t) * (1 - weich(1.6, 2.0, t))
		local mal = weich(2.1, 2.4, t) * (1 - weich(3.4, 3.8, t))
		local quer = sin(t * 9) * 0.45 * wisch
		v.kopf = grad(-10 * wisch, 12 * sin(t * 3) * (wisch + mal), 14 * wisch)
		local hand = arm(
			V(0.68 + quer, 6.25, -1.45),
			V(0.9, -0.5, 0.2),
			V(-0.3, 0.4, -0.85),
			V(0, 1, 0),
			if mal > 0.2 then ZEIGEN else KLAUE
		)
		v.armR = Posen.mischeArm(RUECKEN_R, hand, max(wisch, mal), V(2.1, 5.1, 0.1))
	elseif z == "Beruhigen" then
		-- Tafel dreht zurück von 180° aufs Lächeln, rechte Hand richtet die Krawatte
		local s = weich(0.25, 0.85, t)
		v.platte = 180 * (1 - s)
		local krawatte = weich(0.6, 0.95, t) * (1 - weich(1.2, 1.45, t))
		local hand = arm(V(0.65, 5.45, -1.25), V(0.85, -0.5, 0.2), V(-0.6, -0.2, -0.7), V(0, 1, 0), UMGRIFF)
		v.armR = Posen.mischeArm(RUECKEN_R, hand, krawatte, V(1.9, 4.9, 0.2))
	elseif z == "Fang" then
		-- Beugt sich lächelnd vor (0–0,6), malt Rahmen + Strichmännchen (0,6–1,6), Kopf schief (1,6–2,1), Häkchen (2,1–2,4)
		local vor = weich(0, 0.5, t) * (1 - weich(1.6, 2.0, t) * 0.5)
		local malt = weich(0.55, 0.75, t)
		local kipp = weich(1.6, 1.9, t)
		v.huefte = V(0, -0.35 * vor, -0.2 * vor)
		v.huefteR = grad(-18 * vor)
		v.kopf = grad(12 * vor, 0, 18 * kipp)
		local mx = 0.85 + 0.45 * sin((t - 0.6) * 6)
		local my = 5.4 + 0.45 * cos((t - 0.6) * 5)
		local hand = arm(V(mx, my, -2.05), V(0.9, -0.4, 0.1), V(0, 0, -1), V(0, 1, 0), ZEIGEN)
		v.armR = Posen.mischeArm(RUECKEN_R, hand, malt, V(2.1, 4.9, 0.1))
	elseif z == "Finale" then
		-- Tafel dreht sich schnell (max 3 Wechsel/s), dann tief nach vorn auf alle Viere (Kopf unter 5 Studs, Hände über Boden)
		local tief = weich(1.4, 2.2, t)
		local wechsel = if t < 1.8 then floor(t * 3) % 2 * 180 else 180
		v.platte = wechsel
		v.huefte = V(0, -1.75 * tief, 0.25 * tief)
		v.huefteR = grad(-78 * tief)
		v.kopf = grad(56 * tief)
		v.armL = Posen.mischeArm(
			RUECKEN_L,
			arm(V(-1.15, 5.25, -1.25), V(-0.85, 0.2, 0.3), V(0, 0.9, -0.4), V(0, 0.4, 0.9), KLAUE),
			tief,
			V(-2.0, 4.8, -0.2)
		)
		v.armR = Posen.mischeArm(
			RUECKEN_R,
			arm(V(1.15, 5.25, -1.25), V(0.85, 0.2, 0.3), V(0, 0.9, -0.4), V(0, 0.4, 0.9), KLAUE),
			tief,
			V(2.0, 4.8, -0.2)
		)
	elseif z == "Malen" then
		-- Malt ruhig mit dem ganzen Arm an der Tafel, Kopf schaut zur Seite (zu den Spielern)
		v.kopf = grad(-2, -32)
		local mx = 0.95 + 0.55 * sin(t * 2.2)
		local my = 5.35 + 0.45 * cos(t * 1.7)
		v.armR = arm(V(mx, my, -2.1), V(0.9, -0.5, 0.1), V(0, 0, -1), V(0, 1, 0), ZEIGEN)
	elseif z == "Wegwischen" then
		-- Hand flach an die Tafel, 0,8 s Warnpause, dann ein langer Strich quer durch
		local hin = ruck(0, 0.2, t)
		local wisch = weich(0.8, 1.55, t)
		local hand = arm(V(1.35 - 1.9 * wisch, 5.5, -2.05), V(0.9, -0.4, 0.2), V(-0.2, 0.2, -0.95), V(0, 1, 0), KLAUE)
		v.armR = Posen.mischeArm(RUECKEN_R, hand, hin, V(2.1, 4.9, 0.1))
	elseif z == "Rotstift" then
		-- Rote Kreide hinter dem Ohr holen, zwei schnelle Striche, einmal tippen
		local ohr = weich(0, 0.3, t) * (1 - weich(0.35, 0.55, t))
		local strich = weich(0.4, 0.55, t)
		local ort = if ohr > 0.3
			then V(1.15, 6.25, -0.75)
			else V(0.9 + 0.4 * sin(t * 12), 5.45 + 0.25 * cos(t * 10), -2.0)
		local hand = arm(ort, V(0.9, -0.4, 0.1), V(0, 0, -1), V(0, 1, 0), ZEIGEN)
		v.armR = Posen.mischeArm(RUECKEN_R, hand, max(ohr, strich), V(2.1, 5.1, 0.1))
	elseif z == "Seitenwechsel" then
		-- Lehnt sich gerade gegen die Tafel und flacht ab
		local k = weich(0.1, 0.9, t)
		v.huefte = V(0, 0, -0.35 * k)
		v.huefteR = grad(-12 * k)
		v.armR = Posen.mischeArm(
			RUECKEN_R,
			arm(V(1.1, 5.3, -1.9), V(0.9, -0.4, 0.1), V(0, 0.1, -1), V(0, 1, 0), KLAUE),
			k,
			V(2.1, 4.8, 0.1)
		)
	elseif z == "Seile" then
		-- Hängt an den Turnhallen-Seilen (Arme hoch) und lässt sich lautlos herab
		local oben = 1 - weich(1.5, 4.4, t)
		v.huefte = V(0, 0.45 * oben, 0)
		v.armR = arm(V(0.95, 7.15, -1.05), V(0.8, -0.3, 0.2), V(0, 1, 0), V(0, 0, -1), UMGRIFF)
		v.armL = arm(V(-0.95, 7.15, -1.05), V(-0.8, -0.3, 0.2), V(0, 1, 0), V(0, 0, -1), UMGRIFF)
		v.buch = BUCH_RUECKEN
	elseif z == "OhneGesicht" then
		-- Steht still und leicht gebeugt, Gesicht leer – wartet auf die Zeichnung der Spieler
		v.huefte = V(0, -0.25, 0.1)
		v.huefteR = grad(-14)
		v.kopf = grad(8)
	elseif z == "Feierabend" then
		-- Gutes Ende: richtet Krawatte, legt Hand an Schloss, winkt ein einziges Mal
		local wink = weich(4.4, 4.9, t) * (1 - weich(5.9, 6.6, t))
		local schwenk = sin(t * 6) * 0.25 * wink
		local hand = arm(V(1.35 + schwenk, 6.55, -1.1), V(0.9, -0.4, 0.1), V(0, 1, 0), V(0, 0, -1), KLAUE)
		v.armR = Posen.mischeArm(RUECKEN_R, hand, wink, V(2.1, 5.1, 0.1))
	elseif z ~= "Ruhe" then -- Streife, Wandstrich und alles Unbekannte
		local _, _, blick, mitte = gang(v, e.strecke)
		v.kopf = grad(-2, -blick)
		local wand = e.wand
		if z == "Wandstrich" and wand and wand.abstand <= Bewegung.Wand.weit then
			local s = if wand.seite > 0 then "R" else "L"
			local ab = max(wand.abstand, Bewegung.Wand.nah)
			local ort = V(wand.seite * ab, Bewegung.Wand.hoehe, mitte - 1.25)
			-- Finger schleift leicht nach hinten, der Ellbogen hängt
			local arm_ =
				spitzeAn(v, s, ort, V(wand.seite * 0.93, 0.05, 0.3), V(0, 1, -0.2), V(wand.seite * 0.1, -1, 0.35))
			if s == "R" then
				v.armR = arm_
			else
				v.armL = arm_
				v.armR, v.buch = RUECKEN_R, BUCH_RUECKEN
			end
			v.kopf = grad(-2) -- schaut stur geradeaus
		end
	end
	return v
end

-- Merkt sich die letzte Haltung und mischt beim Wechsel des Zustands. Je Figur ein Gedächtnis.
function Posen.gedaechtnis(): any
	return { zustand = "", alt = nil, letzte = nil, altStrecke = 0, gesicht = "laecheln", vorher = nil }
end
function Posen.schritt(m: any, e: Eingabe): any
	if e.zustand ~= m.zustand then
		m.zustand, m.alt, m.altStrecke = e.zustand, m.letzte, e.strecke
		local neu = Posen.GESICHT[e.zustand] or "laecheln"
		m.gesicht, m.vorher = neu, m.gesicht
	end
	local v = Posen.vorgabe(e)
	local dauer = Bewegung.Uebergang[e.zustand] or 0.2
	if m.alt and e.seit < dauer then
		local alt = table.clone(m.alt)
		local zurueck = V(0, 0, e.strecke - m.altStrecke) -- der Boden läuft unter ihm weiter
		for _, name in { "fussL", "fussR" } do
			alt[name] = table.clone(alt[name])
			alt[name].ort += zurueck
		end
		v = Posen.mische(alt, v, ruck(0, dauer, e.seit))
	end
	m.letzte = v
	return v
end

function Posen.berechne(e: Eingabe): { [string]: CFrame }
	return Posen.gelenke(Posen.loese(Posen.vorgabe(e)))
end

return Posen
