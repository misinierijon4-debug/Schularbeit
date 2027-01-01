-- Start: lune run tests/roanposen (alles) oder z. B. lune run tests/roanposen zeigen (nur ein Teil, zum Parallelrechnen)
-- Prüft Roans Haltungen: gültige Zahlen, feste Füße, echte Stille, genaues Zeigen, gemaltes Gesicht.
local r = require("@lune/roblox")
local nur = require("@lune/process").args[1]
local geladen = require("../figuren/roan/bewegung/laden")
local Posen, Bewegung = geladen.Posen, geladen.Bewegung
local Vector3, CFrame = r.Vector3, r.CFrame
local BALLEN = {
	L = Posen.ORT["Zehen.L"] - Vector3.new(0, Posen.ORT["Zehen.L"].Y, 0),
	R = Posen.ORT["Zehen.R"] - Vector3.new(0, Posen.ORT["Zehen.R"].Y, 0),
}
local KOPFHOCH = Posen.ORT.Kopf + Vector3.new(0, 1.55, -0.1)

local function pruefe(lage: any, wo: string)
	for name, c in lage do
		for _, x in { (c :: any):GetComponents() } do
			assert(x == x and math.abs(x) < 50, `{wo}: {name} ist ungültig`)
		end
	end
	for _, s in { "L", "R" } do
		-- Ferse, Ballen und Zehen bleiben über dem Boden
		local f = lage["Fuss." .. s]
		for _, p in { BALLEN[s], Posen.ORT["Fuss." .. s] + Vector3.new(0, -Posen.ORT["Fuss." .. s].Y, 0.15) } do
			assert((f * p).Y > -0.09, `{wo}: Fuß {s} steckt {(f * p).Y} tief im Boden`)
		end
		-- Nichts reißt ab: Hand und Fuß sitzen am Ende des Gliedes
		for _, paar in { { "Hand.", "Unterarm." }, { "Fuss.", "Unterschenkel." } } do
			local o = Posen.ORT[paar[1] .. s]
			assert((lage[paar[1] .. s] * o - lage[paar[2] .. s] * o).Magnitude < 0.01, `{wo}: {paar[1]}{s} reißt ab`)
		end
		-- Hände nie im Boden und nie im Rumpf (Rumpf als Ellipse in Brustachsen)
		for _, finger in Posen.FINGER do
			local p = lage[`{finger}3.{s}`] * Posen.SPITZE[`{finger}3.{s}`]
			assert(p.Y > 0.05, `{wo}: {finger} {s} steckt im Boden`)
		end
		local h = lage.Brust:Inverse() * (lage["Hand." .. s] * Posen.ORT["Hand." .. s])
		if h.Y > 3.9 and h.Y < 6 then
			assert((h.X / 0.48) ^ 2 + ((h.Z - 0.1) / 0.3) ^ 2 > 1, `{wo}: Hand {s} steckt im Körper`)
		end
	end
end

local DT = 1 / 60
local groesster, schlecht = {}, 0
local function teil(name: string): boolean
	return nur == nil or nur == name
end
local TEMPO = { Ruhe = 0, Streife = 6, Wandstrich = 6, Fehler = 0, Wende = 0, Jagd = 14 }
local function tempoFuer(z: string): number
	return TEMPO[z] or 0
end
local function eingabe(z: string, seit: number, strecke: number): any
	return {
		zustand = z,
		seit = seit,
		strecke = strecke,
		ziel = Vector3.new(6, 3, 9),
		wand = { seite = if math.floor(strecke / 40) % 2 == 0 then 1 else -1, abstand = 2 + (strecke % 26) / 10 },
		griff = math.clamp(seit - 1, 0, 1),
		ducken = math.clamp(math.sin(seit), 0, 1),
	}
end
local function gleich(a: any, b: any, wo: string, versatz: Vector3?)
	for name, c in a do
		if name == "Wurzel" then
			continue
		end
		local x, y = { (c :: any):GetComponents() }, { (b[name] :: any):GetComponents() }
		for i in x do
			local soll = y[i] + (if versatz and i == 3 then versatz.Z else 0)
			assert(math.abs(x[i] - soll) < 1e-4, `{wo}: {name} bewegt sich in der Pause`)
		end
	end
end
local function lage(z: string, seit: number, strecke: number?): any
	return Posen.loese(
		Posen.vorgabe({ zustand = z, seit = seit, strecke = strecke or 0, ziel = Vector3.new(-7, 4, 5) })
	)
end

if teil("dauer") then
	------------------------------------------------------------------ Jeder Zustand 60 Sekunden, jeder Übergang
	for _, z in Posen.ZUSTAENDE do
		local strecke = 0
		for bild = 1, 60 * 23 do -- krumme Schritte, damit jede Stelle im Gang einmal drankommt
			strecke += tempoFuer(z) / 23
			pruefe(Posen.loese(Posen.vorgabe(eingabe(z, bild / 23, strecke))), z)
		end
	end
	-- Auf allen vieren im Finale bleibt er unter 5 Studs hoch
	local fin = lage("Finale", 2.6, 0)
	assert((fin.Kopf * KOPFHOCH).Y < 5, `Finale zu hoch: {(fin.Kopf * KOPFHOCH).Y}`)
end

if teil("wechsel") then
	-- Jeder Übergang
	for _, a in Posen.ZUSTAENDE do
		for _, b in Posen.ZUSTAENDE do
			if a ~= b then
				for versuch = 0, 2 do
					local m, strecke = Posen.gedaechtnis(), versuch * 1.7
					for i = 0, 18 do
						strecke += tempoFuer(a) * DT
						Posen.schritt(m, eingabe(a, i * DT, strecke))
					end
					for i = 0, 18 do
						strecke += tempoFuer(b) * DT
						pruefe(Posen.loese(Posen.schritt(m, eingabe(b, i * DT, strecke))), `{a} -> {b} bei {i}`)
					end
				end
			end
		end
	end
end

if teil("fuesse") then
	------------------------------------------------------------------ Füße rutschen nicht, Kopf bleibt unter 8 Studs
	for _, z in { "Streife", "Wandstrich", "Jagd" } do
		local fest = {}
		local rutsch, hoch, boden = 0, 0, 0
		for i = 0, 6000 do
			local strecke = i * 0.011
			local lage = Posen.loese(
				Posen.vorgabe({ zustand = z, seit = 5, strecke = strecke, wand = { seite = 1, abstand = 3.4 } })
			)
			hoch = math.max(hoch, (lage.Kopf * KOPFHOCH).Y)
			for _, s in { "L", "R" } do
				local p = lage["Fuss." .. s] * BALLEN[s] - Vector3.new(0, 0, strecke)
				if p.Y < 0.02 then
					fest[s] = fest[s] or p
					rutsch = math.max(rutsch, ((p - fest[s]) * Vector3.new(1, 0, 1)).Magnitude)
					boden += 1
				else
					fest[s] = nil
				end
			end
		end
		assert(boden > 2000, `{z}: Füße berühren kaum den Boden`)
		assert(rutsch <= 0.15, `{z}: Füße rutschen {rutsch}`)
		assert(hoch < 8, `{z}: Kopf bei {hoch}`)
		table.insert(groesster, `{z} rutscht {math.round(rutsch * 1000) / 1000}, Kopf {math.round(hoch * 100) / 100}`)
	end
end

if teil("still") then
	------------------------------------------------------------------ Still ist still
	gleich(lage("Ruhe", 1), lage("Ruhe", 9), "Ruhe")
	gleich(lage("Wende", 0.61), lage("Wende", 0.89), "Wende: 0,3 Sekunden Stille")
	do -- solange er den Rahmen hält, bleibt die Hand starr. Das Buch wandert dabei schon weg
		local a, b = lage("Wende", 0.16), lage("Wende", 0.23)
		gleich(
			{ Hand = a["Hand.R"], Finger = a["Zeige3.R"], Kopf = a.Kopf },
			{ Hand = b["Hand.R"], Finger = b["Zeige3.R"], Kopf = b.Kopf },
			"Wende: Griff"
		)
	end
	gleich(lage("Fehler", 0.25), lage("Fehler", 0.39), "Fehler: zeigt")
	gleich(lage("Fehler", 1.03), lage("Fehler", 30), "Fehler: Ende")
	-- Halt vor jedem Schritt: gegenüber dem Boden bewegt sich nichts, auch wenn die Wurzel weiterläuft
	local g = Bewegung.Schritt.Streife
	for n = 0, 9 do
		local a, b = (n + g.pause * 0.6) * g.laenge, (n + g.pause * 0.98) * g.laenge
		gleich(lage("Streife", 5, b), lage("Streife", 5, a), "Halt im Gang", Vector3.new(0, 0, b - a))
	end
end

if teil("zeigen") then
	------------------------------------------------------------------ Zeigen: höchstens 5 Grad daneben, in 16 Richtungen, nah und fern
	for i = 0, 15 do
		for _, weit in { 5, 12, 40 } do
			for _, hoch in { 1, 3, 6 } do
				local w = math.rad(i * 22.5)
				local ziel = Vector3.new(math.sin(w) * weit, hoch, -math.cos(w) * weit)
				for _, t in { 0.3, 0.6, 1.1, 5 } do
					local l = Posen.loese(Posen.vorgabe({ zustand = "Fehler", seit = t, strecke = 0, ziel = ziel }))
					local a, b = l["Zeige3.R"] * Posen.ORT["Zeige3.R"], l["Zeige3.R"] * Posen.SPITZE["Zeige3.R"]
					local fehler = math.deg(math.acos(math.clamp((b - a).Unit:Dot((ziel - a).Unit), -1, 1)))
					schlecht = math.max(schlecht, fehler)
					assert(
						fehler <= 5,
						`Finger zeigt {fehler} Grad daneben (Richtung {i}, {weit} weit, {hoch} hoch, {t} s)`
					)
				end
				for t = 0, 1.2, 0.02 do
					pruefe(
						Posen.loese(Posen.vorgabe({ zustand = "Fehler", seit = t, strecke = 0, ziel = ziel })),
						`Fehler Richtung {i} bei {t}`
					)
				end
			end
		end
	end
end

if teil("wand") then
	------------------------------------------------------------------ Kreide an der Wand: Die Spitze liegt auf der Wand, in gleicher Höhe
	for _, seite in { 1, -1 } do
		for abstand = Bewegung.Wand.nah, Bewegung.Wand.weit, 0.1 do
			for i = 0, 60 do
				local l = Posen.loese(Posen.vorgabe({
					zustand = "Wandstrich",
					seit = 5,
					strecke = i * 0.11,
					wand = { seite = seite, abstand = abstand },
				}))
				local s = if seite > 0 then "R" else "L"
				local p = l["Zeige3." .. s] * Posen.SPITZE["Zeige3." .. s]
				assert(
					math.abs(p.X - seite * abstand) < 0.05 and math.abs(p.Y - Bewegung.Wand.hoehe) < 0.08,
					`Strich verlässt die Wand: {p} statt {abstand}`
				)
			end
		end
	end
end

if teil("gesicht") then
	------------------------------------------------------------------ Gesicht: 12 Bilder pro Sekunde, nach 0,5 s fertig, dazwischen gewischt
	local ARTEN = { "laecheln", "strich", "runde_augen", "verwischt", "leer" }
	for _, von in ARTEN do
		for _, nach in ARTEN do
			if von ~= nach then
				local wechsel, alt, gewischt = 0, nil, false
				for i = 0, 300 do
					local f = Posen.gesicht(nach, i / 300, von)
					local s = ""
					for _, feld in Posen.FELDER do
						assert(f[feld], `{von} -> {nach}: {feld} fehlt`)
						s ..= f[feld] .. " "
					end
					gewischt = gewischt or string.find(s, "wisch") ~= nil
					if s ~= alt then
						wechsel += 1
						alt = s
					end
				end
				assert(wechsel <= 7 and gewischt, `{von} -> {nach}: {wechsel} Bilder`)
				local fertig, ruhe = Posen.gesicht(nach, 0.5, von), Posen.gesicht(nach, 9)
				for _, feld in Posen.FELDER do
					assert(fertig[feld] == ruhe[feld], `{von} -> {nach}: {feld} ist nicht fertig`)
				end
			end
		end
	end
end

-- Gleiche Eingabe, gleiches Ergebnis
gleich(
	Posen.loese(Posen.vorgabe(eingabe("Jagd", 3, 17))),
	Posen.loese(Posen.vorgabe(eingabe("Jagd", 3, 17))),
	"Jagd rein"
)
assert(CFrame and Posen.berechne(eingabe("Ruhe", 0, 0)).Wurzel, "berechne fehlt")
local anfang = os.clock()
for i = 1, 2000 do
	Posen.berechne(eingabe("Jagd", i / 60, i / 4))
end
print(
	`Roan: {table.concat(groesster, " · ")} · zeigt höchstens {math.round(schlecht * 10) / 10}° daneben · {math.round(
		(os.clock() - anfang) / 2000 * 1e5
	) / 100} ms je Haltung in Lune`
)
