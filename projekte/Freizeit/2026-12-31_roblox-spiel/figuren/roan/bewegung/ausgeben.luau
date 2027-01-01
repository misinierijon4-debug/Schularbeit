-- Rechnet die Vorschauszenen aus und schreibt sie als JSON für film.mjs.
-- Start: lune run figuren/roan/bewegung/ausgeben <Zielordner> [Szene …]
local fs = require("@lune/fs")
local process = require("@lune/process")
local r = require("@lune/roblox")
local serde = require("@lune/serde")
local geladen = require("./laden")
local szenen = require("./szenen")
local Posen, Bewegung = geladen.Posen, geladen.Bewegung
local CFrame, Vector3 = r.CFrame, r.Vector3

local FPS = 30
local ordner = process.args[1]
fs.writeDir(ordner)

local function runden(x: number): number
	return math.round(x * 1e5) / 1e5
end

for name, szene in szenen do
	if process.args[2] and not table.find(process.args, name, 2) then
		continue
	end
	local merk = Posen.gedaechtnis()
	local bilder = {}
	local wurzel = szene.start or CFrame.new()
	local strecke, zustand, seit = szene.strecke or 0, nil, 0
	local striche, strichOffen = {}, nil
	local luftstrich = {}
	local zielseite = nil
	for i = 0, math.floor(szene.dauer * FPS + 0.5) - 1 do
		local t = i / FPS
		-- Abschnitt suchen: { ab Sekunde, Zustand, Tempo, weitere Angaben }
		local abschnitt = szene.ablauf[1]
		for _, a in szene.ablauf do
			if t >= a[1] - 1e-6 then
				abschnitt = a
			end
		end
		if abschnitt ~= zustand then
			zustand = abschnitt
			zielseite = nil
		end
		seit = t - abschnitt[1]
		local tempo = abschnitt[3] or 0
		if i > 0 then
			strecke += tempo / FPS
			wurzel *= CFrame.Angles(0, math.rad((abschnitt.lenken or 0) / FPS), 0) * CFrame.new(0, 0, -tempo / FPS)
		end
		local extra = abschnitt.extra and abschnitt.extra(seit, wurzel) or {}
		local eingabe = { zustand = abschnitt[2], seit = seit, strecke = strecke }
		for k, v in extra do
			eingabe[k] = v
		end
		if eingabe.ziel then
			zielseite = zielseite or Posen.zielseite(eingabe.ziel)
			eingabe.zielseite = zielseite
		end
		local v = Posen.schritt(merk, eingabe)
		local w = Posen.loese(v)
		local lagen = {}
		for gelenk, lage in w do
			local werte = { (lage :: any):GetComponents() }
			for k, x in werte do
				werte[k] = runden(x)
			end
			lagen[gelenk] = werte
		end
		local gesicht = Posen.gesicht(
			abschnitt.gesicht or merk.gesicht,
			if abschnitt.gesicht then seit else seit,
			if abschnitt.gesicht then abschnitt.vorher else merk.vorher
		)
		-- Kreidestrich an der Wand: wächst mit der Fingerspitze
		local spitzen = {}
		for _, s in { "L", "R" } do
			local p = wurzel * (w["Zeige3." .. s] * Posen.SPITZE["Zeige3." .. s])
			spitzen[s] = { runden(p.X), runden(p.Y), runden(p.Z) }
		end
		if eingabe.wand and seit >= Bewegung.Uebergang.Wandstrich then
			local p = spitzen[if eingabe.wand.seite > 0 then "R" else "L"]
			if not strichOffen then
				strichOffen = { von = p, bis = p }
				table.insert(striche, strichOffen)
			end
			strichOffen.bis = p
		else
			strichOffen = nil
		end
		if abschnitt[2] == "Fehler" and seit > 0.78 and seit < 0.91 then
			table.insert(luftstrich, spitzen.R)
		end
		local linien = {}
		for _, s in striche do
			table.insert(linien, { s.von, s.bis })
		end
		local x, _, z = wurzel.X, 0, wurzel.Z
		local vorn = (wurzel :: any):VectorToWorldSpace(Vector3.new(0, 0, -1))
		table.insert(bilder, {
			wurzel = { x, z, math.atan2(-vorn.X, -vorn.Z) },
			w = lagen,
			gesicht = gesicht,
			platte = v.platte,
			klappe = v.klappe,
			striche = linien,
			luft = table.clone(luftstrich),
			zustand = abschnitt[2],
			seit = runden(seit),
			schritt = strecke,
		})
	end
	fs.writeFile(
		`{ordner}/{name}.json`,
		serde.encode("json", {
			name = name,
			kamera = szene.kamera,
			puppen = szene.puppen or {},
			waende = szene.waende or {},
			bilder = bilder,
		})
	)
	print(name, #bilder, "Bilder")
end
