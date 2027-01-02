-- Prüft die Karte „Hasans Kirmes“ (Etappe 1):
-- Teilezahl, Lichter, Verankerung, keine Skripte, alle Räume, Drehteile, Marken,
-- Erreichbarkeit zu Fuß (Spieler 3 breit / 5,5 hoch; Monster 4 breit / 8 hoch),
-- Rundwege (keine Sackgassen ohne Versteck), Sichtschutz der Umziehplätze vom Ring,
-- Umzäunung dicht und Laufzeit quer durch die Karte <= 15 Sekunden.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local g = require("../gelaende")
local daten = require("../../src/shared/Level/Kirmes")
local V = r.Vector3.new

local map = r.deserializeModel(fs.readFile("karte/Kirmes.rbxm"))[1]
local fehler = {}
local function pruefe(ok, text)
	if not ok then
		table.insert(fehler, text)
	end
end

-- 1. Räume prüfen
for name in daten.Raeume do
	local raum = map:FindFirstChild(name)
	pruefe(raum ~= nil and raum:IsA("Model"), `Raum-Model fehlt: {name}`)
end

-- 2. Teile, Lichter, Skripte, Marken und Drehteile einsammeln
local teileZahl, lichterZahl, schattenZahl = 0, 0, 0
local marken = {}
local drehteile = {}
local raumTeile = {}

for _, desc in map:GetDescendants() do
	if desc:IsA("LuaSourceContainer") then
		pruefe(false, `Verbotenes Skript in der Karte: {desc:GetFullName()}`)
	end
	if desc:IsA("Model") and desc:GetAttribute("Dreht") == true then
		drehteile[desc.Name] = desc
		pruefe(desc.PrimaryPart ~= nil, `Drehteil {desc.Name} hat keinen Drehpunkt (PrimaryPart)`)
	end
	if desc:IsA("Light") then
		lichterZahl += 1
		if desc.Shadows then
			schattenZahl += 1
		end
	end
	if desc:IsA("BasePart") then
		teileZahl += 1
		pruefe(desc.Anchored, `Nicht verankert: {desc:GetFullName()}`)
		local raum = desc
		while raum.Parent ~= map and raum.Parent ~= nil do
			raum = raum.Parent
		end
		if raum and raum.Parent == map then
			raumTeile[raum.Name] = (raumTeile[raum.Name] or 0) + 1
		end
		for _, tag in desc:GetTags() do
			marken[tag] = marken[tag] or {}
			table.insert(marken[tag], { pos = desc.CFrame.Position, raum = raum and raum.Name or "", teil = desc })
		end
	end
end

pruefe(teileZahl <= daten.Limits.TeileMax, `Zu viele Teile: {teileZahl} > {daten.Limits.TeileMax}`)
pruefe(lichterZahl <= daten.Limits.LichterMax, `Zu viele Lichter: {lichterZahl} > {daten.Limits.LichterMax}`)
pruefe(
	schattenZahl <= daten.Limits.SchattenLichterMax,
	`Zu viele Schatten-Lichter: {schattenZahl} > {daten.Limits.SchattenLichterMax}`
)

for _, dtName in daten.Drehteile do
	pruefe(drehteile[dtName] ~= nil, `Drehteil fehlt: {dtName}`)
end

-- 3. Marken-Anzahl und Attribute prüfen
local exakt = {
	SpielerStart = daten.Marken.SpielerStart,
	MonsterStart = daten.Marken.MonsterStart,
	Versteck = daten.Marken.Versteck,
	Chipplatz = daten.Marken.Chipplatz,
	Umziehplatz = daten.Marken.Umziehplatz,
	Pappfigur = daten.Marken.Pappfigur,
	Maskenplatz = daten.Marken.Maskenplatz,
	Lampenplatz = daten.Marken.Lampenplatz,
	Zettelplatz = daten.Marken.Zettelplatz,
	Anklageplatz = daten.Marken.Anklageplatz,
	Logenplatz = daten.Marken.Logenplatz,
	Besucherweg = daten.Marken.Besucherweg,
	Szene = daten.Marken.Szene,
}
for tag, soll in exakt do
	local ist = #(marken[tag] or {})
	pruefe(ist == soll, `{tag}: {ist} statt {soll}`)
end
pruefe(
	#(marken.MonsterWeg or {}) >= daten.Marken.MonsterWegMin,
	`MonsterWeg: {#(marken.MonsterWeg or {})} < {daten.Marken.MonsterWegMin}`
)
pruefe(
	#(marken.Fluchtpfeil or {}) >= daten.Marken.FluchtpfeilMin,
	`Fluchtpfeil: {#(marken.Fluchtpfeil or {})} < {daten.Marken.FluchtpfeilMin}`
)

-- Chipplätze müssen 5 verschiedene Attraktionen haben
local chipSeen = {}
for _, v in marken.Chipplatz or {} do
	local attr = v.teil:GetAttribute("Attraktion")
	pruefe(attr ~= nil and attr ~= "", `Chipplatz in {v.raum} ohne Attribut Attraktion`)
	if attr then
		pruefe(not chipSeen[attr], `Doppelte Attraktion bei Chipplatz: {attr}`)
		chipSeen[attr] = true
	end
end
for _, attr in daten.Attraktionen do
	pruefe(chipSeen[attr], `Chipplatz für Attraktion fehlt: {attr}`)
end

-- Pappfiguren müssen Nr 1..16 haben
local pappSeen = {}
for _, v in marken.Pappfigur or {} do
	local nr = v.teil:GetAttribute("Nr")
	pruefe(type(nr) == "number" and nr >= 1 and nr <= 16, `Pappfigur mit ungültiger Nr: {tostring(nr)}`)
	if nr then
		pruefe(not pappSeen[nr], `Doppelte Pappfigur-Nr: {nr}`)
		pappSeen[nr] = true
	end
end

-- 4. Begehbarkeit zu Fuß (Spieler 3 breit / 5,5 hoch; Monster 4 breit / 8 hoch)
local fest = g.teile(map)
local spSpieler = g.spalten(fest, 1.49)
local spMonster = g.spalten(fest, 1.99)
local startPos = marken.SpielerStart and marken.SpielerStart[1].pos or V(-6, 3, 58)
local spieler = g.laufen(spSpieler, V(startPos.X, 0, startPos.Z), 5.5)
local monster = g.laufen(spMonster, V(startPos.X, 0, startPos.Z), 8.0)

local function stoert(gelaende, x, z)
	local p = gelaende.imWeg[g.key(math.round(x), math.round(z))]
	return p and `{p.Parent.Name}.{p.Name}` or "nichts gefunden"
end

local function erreichbarInNaehe(laeufer, p, radius, bodenSpiel)
	local rMax = radius or 0
	for dx = -rMax, rMax do
		for dz = -rMax, rMax do
			local h = laeufer.bei(p.X + dx, p.Z + dz, p.Y - 3, bodenSpiel or 3.5)
			if h then
				return h
			end
		end
	end
	return nil
end

-- Was man in der Nacht erreichen muss: Bälle, Korb, Fahrgeschäfte und Tor
local J = require("../attrappe").neu().lade("src/shared/Kirmes/Jagd")
local Baelle = require("@lune/fs").readFile("src/server/Kirmes/Baelle.luau")
local orte = { Korb = J.KORB.ort, Tor = J.FLUCHT.tor }
for name, f in J.FAHRTEN do
	orte[name] = f.ort
end
for x, z in string.gmatch(string.match(Baelle, "PLAETZE = (%b{})"), "{ (%-?%d+), (%-?%d+) }") do
	orte[`Ball {x}/{z}`] = { tonumber(x), tonumber(z) }
end
for name, ort in orte do
	pruefe(erreichbarInNaehe(spieler, V(ort[1], 3, ort[2]), 5, 1) ~= nil, "Unerreichbar: " .. name)
end

for _, tag in
	{
		"SpielerStart",
		"MonsterStart",
		"MonsterWeg",
		"Versteck",
		"Chipplatz",
		"Umziehplatz",
		"Pappfigur",
		"Maskenplatz",
		"Lampenplatz",
		"Zettelplatz",
		"Fluchtpfeil",
		"Anklageplatz",
		"Besucherweg",
	}
do
	for _, v in marken[tag] or {} do
		-- Verstecke/Lampen/Zettel/Pappfiguren dürfen knapp vor dem Spieler liegen
		local nah = (tag == "Versteck" or tag == "Lampenplatz" or tag == "Zettelplatz" or tag == "Pappfigur") and 4 or 1
		local ok = erreichbarInNaehe(spieler, v.pos, nah, 4.5)
		pruefe(
			ok ~= nil,
			`Spieler erreicht {tag} in {v.raum} ({v.pos.X}/{v.pos.Y}/{v.pos.Z}) nicht; im Weg: {stoert(
				spieler,
				v.pos.X,
				v.pos.Z
			)}`
		)
	end
end

for _, tag in { "MonsterStart", "MonsterWeg", "Umziehplatz", "Maskenplatz" } do
	for _, v in marken[tag] or {} do
		local ok = erreichbarInNaehe(monster, v.pos, tag == "Maskenplatz" and 2 or 1, 4.0)
		pruefe(
			ok ~= nil,
			`Monster erreicht {tag} in {v.raum} ({v.pos.X}/{v.pos.Y}/{v.pos.Z}) nicht; im Weg: {stoert(
				monster,
				v.pos.X,
				v.pos.Z
			)}`
		)
	end
end

-- 5. Keine Lücke im Außenzaun: Spieler darf nicht hinter X +-90 oder Z +-80 entkommen
for k in spieler.gesehen do
	local x = math.round(k / 1000)
	local z = k - x * 1000
	if math.abs(x) > 90 or math.abs(z) > 80 then
		pruefe(false, `Spieler kann aus dem Zaun entkommen bei {x}/{z}`)
		break
	end
end

-- 6. Rundweg-Prüfung: Wenn der Haupteingang eines geschlossenen Gebäudes versperrt ist,
-- muss das Innere trotzdem über den zweiten Ausgang erreichbar bleiben.
local ZUGAENGE = {
	{ name = "Geisterbahn Nord", zu = { -45, -43, -25, -15, 0 }, ziel = V(-52, 3, -20) },
	{ name = "Spiegelkabinett Nord", zu = { 43, 45, -29, -19, 0 }, ziel = V(54, 3, -24) },
	{ name = "Autoscooter Ost-Nord", zu = { -31, -29, 32, 44, 0 }, ziel = V(-38, 3, 38) },
	{ name = "Zirkuszelt Sued", zu = { 52, 64, -47, -45, 0 }, ziel = V(58, 3, -50) },
}
for _, zg in ZUGAENGE do
	local weg = g.laufen(spMonster, V(0, 0, 24), 8.0, zg.zu)
	pruefe(
		erreichbarInNaehe(weg, zg.ziel, 2, 4.0) ~= nil,
		`Sackgasse: Wenn {zg.name} blockiert ist, ist {zg.ziel.X}/{zg.ziel.Z} abgeschnitten`
	)
end

-- 7. Sichtschutz-Prüfung: Kein Umziehplatz darf direkt vom Karussell-Ring (Radius 22..26) sichtbar sein
local function trifftWand(p1, p2)
	local d = p2 - p1
	local len = d.Magnitude
	local schritte = math.ceil(len * 2)
	for i = 1, schritte - 1 do
		local t = i / schritte
		local q = p1 + d * t
		for _, teil in fest do
			-- Nur Wände/Buden über Boden und unter Decke zählen als Sichtschutz
			if teil.wy >= 4.0 and teil.y - teil.wy <= 4.0 and teil.y + teil.wy >= 4.0 then
				local lo, hi = g.schnitt(teil, q.X, q.Z, 0)
				if lo and q.Y >= lo and q.Y <= hi then
					return true
				end
			end
		end
	end
	return false
end

local ringPunkte = {}
for i = 0, 15 do
	local a = i * (2 * math.pi / 16)
	table.insert(ringPunkte, V(math.sin(a) * 23, 4.5, math.cos(a) * 23))
end
for _, u in marken.Umziehplatz or {} do
	local uPos = V(u.pos.X, 4.5, u.pos.Z)
	for _, rp in ringPunkte do
		if not trifftWand(rp, uPos) then
			pruefe(
				false,
				`Umziehplatz in {u.raum} ({u.pos.X}/{u.pos.Z}) ist vom Ringpunkt ({math.round(rp.X)}/{math.round(rp.Z)}) einsehbar!`
			)
			break
		end
	end
end

-- 8. Laufzeit quer durch die Karte <= 15 Sekunden
local querBreite = daten.Grenzen.Ost - daten.Grenzen.West
local querTiefe = daten.Grenzen.Sued - daten.Grenzen.Nord
local sekBreite = querBreite / daten.Tempo.Rennen
local sekTiefe = querTiefe / daten.Tempo.Rennen
pruefe(
	math.max(sekBreite, sekTiefe) <= daten.Tempo.MaxDurchquerungSek,
	`Karte zu groß: {math.max(sekBreite, sekTiefe)} s > {daten.Tempo.MaxDurchquerungSek} s`
)

-- 9. 3D-Teile: jede Gruppe mit Bauteil hat einen Platz, kennt ihr Maß und enthält nur, was der Tausch verträgt
local masse = require("../../karte/kirmes/masse")
local dreiecke, stellen = 0, 0
for _, v in map:GetDescendants() do
	local name = v:GetAttribute("Bauteil")
	if name then
		stellen += 1
		local m = masse[name]
		pruefe(m ~= nil, `Bauteil {name} steht nicht in masse.luau`)
		pruefe(string.match(name, "^%a+$") ~= nil, `Bauteil {name}: nur Buchstaben erlaubt`)
		if m then
			pruefe(m.dreiecke <= 20000, `{name}: {m.dreiecke} Dreiecke`)
			dreiecke += m.dreiecke
		end
		if v:IsA("Model") then
			local platz = v:FindFirstChild("Platz")
			pruefe(platz ~= nil and not platz.CanCollide, `{name}: Platz fehlt oder stößt an`)
			for _, p in v:GetChildren() do
				pruefe(p:IsA("BasePart"), `{name}: {p.Name} würde den Tausch stören`)
				pruefe(#p:GetTags() == 0, `{name}: Marke {p.Name} ginge beim Tausch verloren`)
			end
		end
	end
end
pruefe(dreiecke < 600000, `Zu viele Dreiecke: {dreiecke}`)
print(`{stellen} Stellen mit 3D-Teilen, zusammen {dreiecke} Dreiecke`)

for i = 1, math.min(#fehler, 40) do
	print("FEHLER:", fehler[i])
end
assert(#fehler == 0, `{#fehler} Fehler in der Kirmes-Karte`)

print(
	string.format(
		"Kirmes OK: %d Teile (Ziel %d, Max %d), %d Lichter (%d mit Schatten), %d MonsterWeg, %d Fluchtpfeile, alle 10 Räume & Marken zu Fuß erreichbar, alle 8 Umziehplätze vom Ring verdeckt. Laufzeit Ost-West %.1f s, Nord-Süd %.1f s.",
		teileZahl,
		daten.Limits.TeileZiel,
		daten.Limits.TeileMax,
		lichterZahl,
		schattenZahl,
		#(marken.MonsterWeg or {}),
		#(marken.Fluchtpfeil or {}),
		sekBreite,
		sekTiefe
	)
)
for name, n in raumTeile do
	print(string.format("  - %s: %d Teile", name, n))
end
