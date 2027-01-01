-- Prüfsuite für Nacht 3 „Roans Nachsitzen“ (Etappe 1: alle 15 Schulräume + Kreidewelt + 3D-Bauteile).
-- Prüft Teilezahl, Lichter, Verankerung, alle alten & neuen Marken, 3D-Bauteile, Texte, Dichtigkeit,
-- Treppenwinkel, Erreichbarkeit für Spieler (3×5,5) und Roan (4×8) sowie Rundwege ohne Sackgassen.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local g = require("../gelaende")
local level = require("../../src/shared/Level/Nachsitzen")
local texte = require("../../src/shared/Level/NachsitzenTexte")
local V = r.Vector3.new

local map = r.deserializeModel(fs.readFile("karte/Nachsitzen.rbxm"))[1]
assert(map and map.Name == "Nachsitzen", "Model Nachsitzen fehlt in karte/Nachsitzen.rbxm")

local fehler = {}
local function pruefe(ok, text)
	if not ok then
		table.insert(fehler, text)
	end
end

-- 1. Alle 16 Bereiche (15 Schulräume + Kreidewelt) direkt unter Nachsitzen
local raumSet = {}
for _, name in level.Raeume do
	local m = map:FindFirstChild(name)
	pruefe(m ~= nil and m:IsA("Model"), `Raum-Model fehlt: {name}`)
	raumSet[name] = true
end
for _, kind in map:GetChildren() do
	pruefe(raumSet[kind.Name], `Unerwartetes Kind direkt unter Nachsitzen: {kind.Name}`)
end

-- 2. Teile, Lichter, Skripte, Verankerung, Zierteile, Texte, Treppenwinkel, Dreht-Modelle, 3D-Bauteile
local teile, lichter, schattenLichter = 0, 0, 0
local marken = {}
local bauteile = {}
local tuerModelle = 0
local uhrGefunden = false
local notausgangTeile = 0

local function raumNameVon(inst)
	local a = inst
	while a and a.Parent ~= map do
		a = a.Parent
	end
	return a and a.Name or "?"
end

for _, inst in map:GetDescendants() do
	pruefe(not inst:IsA("LuaSourceContainer"), `Verbotenes Skript in der Karte: {inst:GetFullName()}`)
	local bt = inst:GetAttribute("Bauteil")
	if bt then
		bauteile[bt] = (bauteile[bt] or 0) + 1
	end
	if inst:IsA("Light") then
		lichter += 1
		if inst.Shadows then
			schattenLichter += 1
		end
	elseif inst:IsA("Model") and inst:GetAttribute("Dreht") then
		pruefe(inst.PrimaryPart ~= nil, `Dreht-Model ohne Drehpunkt (PrimaryPart): {inst:GetFullName()}`)
		if inst.Name == "Tür" then
			tuerModelle += 1
		elseif inst.Name == "Uhrzeiger" then
			uhrGefunden = true
		elseif inst.Name == "NotausgangLinks" or inst.Name == "NotausgangRechts" then
			notausgangTeile += 1
		end
	elseif inst:IsA("TextLabel") then
		local txt = inst.Text
		pruefe(texte[txt] ~= nil, `Schildtext fehlt in NachsitzenTexte.luau: "{txt}" ({inst:GetFullName()})`)
	elseif inst:IsA("BasePart") then
		teile += 1
		pruefe(inst.Anchored, `Nicht verankert: {inst:GetFullName()}`)
		if not inst.CanCollide then
			pruefe(not inst.CanTouch, `Zierteil hat CanTouch an: {inst:GetFullName()}`)
			pruefe(not inst.CanQuery, `Zierteil hat CanQuery an: {inst:GetFullName()}`)
		end
		if inst:IsA("WedgePart") and inst.CanCollide then
			local winkel = math.deg(math.atan2(inst.Size.Y, inst.Size.Z))
			pruefe(
				winkel <= level.Grenzen.TreppeWinkelMax,
				`Treppe zu steil ({string.format("%.1f", winkel)}° > {level.Grenzen.TreppeWinkelMax}°): {inst:GetFullName()}`
			)
		end
		for _, tag in inst:GetTags() do
			marken[tag] = marken[tag] or {}
			table.insert(marken[tag], { inst.CFrame.Position, raumNameVon(inst), inst })
		end
	end
end

pruefe(teile <= level.Grenzen.TeileMax, `Zu viele Teile: {teile} > {level.Grenzen.TeileMax}`)
pruefe(lichter <= level.Grenzen.LichterMax, `Zu viele Lichter: {lichter} > {level.Grenzen.LichterMax}`)
pruefe(
	schattenLichter <= level.Grenzen.SchattenLichterMax,
	`Zu viele Schattenlichter: {schattenLichter} > {level.Grenzen.SchattenLichterMax}`
)
pruefe(uhrGefunden, "Bewegliches Model Uhrzeiger (Dreht) fehlt")
pruefe(notausgangTeile == 2, `Notausgang braucht 2 bewegliche Flügel, gefunden: {notausgangTeile}`)
pruefe(tuerModelle >= 16, `Zu wenige bewegliche Tür-Models (Dreht): {tuerModelle}`)

-- Alle 15 3D-Bauteile aus Schulteile.glb müssen in der Karte verbaut sein!
local SOLL_3D = {
	"Schulbaum",
	"Schulranzen",
	"Schultisch",
	"Schulstuhl",
	"Kreidefigur",
	"Schulskelett",
	"Laborglas",
	"Schulklavier",
	"Staffelei",
	"Heftberg",
	"Schulmikrofon",
	"Fluruhr",
	"Schulspind",
	"Schulvitrine",
	"Kletterseil",
}
for _, name in SOLL_3D do
	pruefe((bauteile[name] or 0) >= 1, `3D-Bauteil {name} wird in der Karte nicht verwendet`)
end

-- 3. Alle alten UND neuen Marken aus plan-nachsitzen.md prüfen
local EXAKT = {
	SpielerStart = 4,
	MonsterStart = 2,
	Versteck = 12,
	Heftplatz = 18,
	Abgabe = 1,
	Tafel = 8,
	Lautsprecher = 14,
	Lampenplatz = 4,
	Zettelplatz = 6,
	Riegel = 2,
	Sperre = 1,
	Maltuer = 8,
	Kreideort = 12,
	Bodenfeld = 36,
	Szene = 9,
}
for tag, soll in EXAKT do
	local ist = #(marken[tag] or {})
	pruefe(ist == soll, `Marke {tag}: {ist} statt {soll}`)
end
local MINDEST = {
	MonsterWeg = 28,
	Sitz = 40,
	Fluchtpfeil = 20,
}
for tag, soll in MINDEST do
	local ist = #(marken[tag] or {})
	pruefe(ist >= soll, `Marke {tag}: nur {ist} statt mindestens {soll}`)
end

-- Raum- und Attribut-Prüfungen
for _, v in marken.SpielerStart or {} do
	pruefe(v[2] == "Klassenzimmer 1a", `SpielerStart liegt in {v[2]} statt Klassenzimmer 1a`)
end
for _, v in marken.Lampenplatz or {} do
	pruefe(v[2] == "Klassenzimmer 1a", `Lampenplatz liegt in {v[2]} statt Klassenzimmer 1a`)
end
for _, v in marken.Abgabe or {} do
	pruefe(v[2] == "Lehrerzimmer", `Abgabe liegt in {v[2]} statt Lehrerzimmer`)
end
local msRaeume = {}
for _, v in marken.MonsterStart or {} do
	msRaeume[v[2]] = true
end
pruefe(msRaeume["Direktorat"] and msRaeume["Turnhalle"], "MonsterStart muss in Direktorat und Turnhalle liegen")

-- Bodenfeld: alle 36 in der Turnhalle
for _, v in marken.Bodenfeld or {} do
	pruefe(v[2] == "Turnhalle", `Bodenfeld liegt in {v[2]} statt Turnhalle`)
end

-- Kreideort: alle 12 in der Kreidewelt (Y ~ -117, 2 je Abschnitt 1..6)
local abschnitte = {}
for _, v in marken.Kreideort or {} do
	pruefe(v[2] == "Kreidewelt", `Kreideort liegt in {v[2]} statt Kreidewelt`)
	local ab = v[3]:GetAttribute("Abschnitt")
	pruefe(ab ~= nil and ab >= 1 and ab <= 6, `Kreideort ohne gültigen Abschnitt: {tostring(ab)}`)
	if ab then
		abschnitte[ab] = (abschnitte[ab] or 0) + 1
	end
end
for i = 1, 6 do
	pruefe((abschnitte[i] or 0) == 2, `Kreidewelt Abschnitt {i}: {abschnitte[i] or 0} statt 2 Kreideort-Marken`)
end

-- Szene: alle 9 Namen aus Nachsitzen.Szenen
local szeneGefunden = {}
for _, v in marken.Szene or {} do
	local n = v[3]:GetAttribute("Name")
	pruefe(n ~= nil and n ~= "", `Szene ohne Attribut Name in {v[2]}`)
	if n then
		szeneGefunden[n] = true
	end
end
for _, n in level.Szenen do
	pruefe(szeneGefunden[n], `Szene-Kameramarke fehlt: {n}`)
end

-- Heftplatz (= Kreidestücke): mindestens einer in jedem Raum außer Fluren, Treppen und Kreidewelt
local heftProRaum = {}
for _, v in marken.Heftplatz or {} do
	local attr = v[3]:GetAttribute("Raum")
	pruefe(attr == v[2], `Heftplatz in {v[2]} hat falsches Attribut Raum={tostring(attr)}`)
	heftProRaum[v[2]] = (heftProRaum[v[2]] or 0) + 1
end
local OHNE_HEFT = {
	["Flur unten"] = true,
	["Flur oben"] = true,
	["Treppenhaus West"] = true,
	["Treppenhaus Ost"] = true,
	Kreidewelt = true,
}
for _, name in level.Raeume do
	if not OHNE_HEFT[name] then
		pruefe((heftProRaum[name] or 0) >= 1, `Heftplatz fehlt im Raum {name}`)
	end
end

for _, v in marken.Tafel or {} do
	pruefe(v[3]:GetAttribute("Raum") == v[2], `Tafel in {v[2]} ohne passendes Attribut Raum`)
end

local feldProRaum = {}
for _, v in marken.Raumfeld or {} do
	local rAttr = v[3]:GetAttribute("Raum")
	pruefe(rAttr == v[2], `Raumfeld in {v[2]} hat falsches Attribut Raum={tostring(rAttr)}`)
	feldProRaum[v[2]] = (feldProRaum[v[2]] or 0) + 1
	if level.Flure[v[2]] then
		pruefe(v[3]:GetAttribute("Flur") == true, `Raumfeld in {v[2]} braucht Flur = true`)
	else
		pruefe(v[3]:GetAttribute("Flur") == nil, `Raumfeld in {v[2]} darf kein Flur = true haben`)
	end
end
for _, name in level.Raeume do
	pruefe((feldProRaum[name] or 0) >= 1, `Raumfeld fehlt in {name}`)
end

-- Sitz in jedem Schulraum (außer Kreidewelt) und alle <= 30 Studs in beiden Fluren
local sitzProRaum = {}
for _, v in marken.Sitz or {} do
	sitzProRaum[v[2]] = (sitzProRaum[v[2]] or 0) + 1
end
for _, name in level.Raeume do
	if name ~= "Kreidewelt" then
		pruefe((sitzProRaum[name] or 0) >= 1, `Kein Sitz im Raum {name}`)
	end
end
for _, flurName in { "Flur unten", "Flur oben" } do
	local yFlur = flurName == "Flur unten" and 0 or 18
	local sitze = {}
	for _, v in marken.Sitz or {} do
		if v[2] == flurName then
			table.insert(sitze, v[1])
		end
	end
	for _, pt in { { -27, -27 }, { -27, 0 }, { -27, 27 }, { 0, 27 }, { 27, 27 }, { 27, 0 }, { 27, -27 }, { 0, -27 } } do
		local minD = math.huge
		for _, s in sitze do
			local d = (V(pt[1], yFlur, pt[2]) - V(s.X, yFlur, s.Z)).Magnitude
			if d < minD then
				minD = d
			end
		end
		pruefe(
			minD <= level.Grenzen.SitzAbstandFlur,
			`{flurName} bei {pt[1]}/{pt[2]}: nächster Sitz ist {string.format("%.1f", minD)} Studs weit (> 30)`
		)
	end
end

-- 4. Dichtigkeit der Schulhülle (ohne Löcher)
local alleTeile = g.teile(map)
local dichtTeile = table.clone(alleTeile)
table.insert(dichtTeile, {
	teil = map.Innenhof,
	keil = false,
	x = 0,
	y = 32,
	z = 0,
	halb = { 20.5, 0.5, 20.5 },
	achsen = { V(1, 0, 0), V(0, 1, 0), V(0, 0, 1) },
	wx = 20.5,
	wy = 0.5,
	wz = 20.5,
})
local loch, luft = g.leck(dichtTeile, V(-48, 6, 17), V(-64, -2, -92), V(64, 34, 64))
pruefe(not loch, `Loch in der Schulhülle: {loch}`)

-- 5. Erreichbarkeit zu Fuß: Spieler (3×5,5) und Roan (4×8) in der Schule + Spieler in der Kreidewelt
local startPos = marken.SpielerStart[1][1]
local startBoden = V(startPos.X, 0, startPos.Z)
local spaltenSpieler = g.spalten(alleTeile, 1.49)
local spieler = g.laufen(spaltenSpieler, startBoden, 5.5)
local spaltenRoan = g.spalten(alleTeile, 1.99)
local roan = g.laufen(spaltenRoan, startBoden, 8.0)

-- Kreidewelt-Begehbarkeit: Alle 12 Kreideorte zu Fuß im 2D-Gang erreichbar!
local kreideStart = marken.Kreideort[1][1]
local kreideLauf = g.laufen(spaltenSpieler, V(kreideStart.X, -120, 0), 5.5)
for _, v in marken.Kreideort or {} do
	local p = v[1]
	pruefe(
		kreideLauf.bei(p.X, p.Z, -120, 2.5) ~= nil,
		`Kreideort bei {p.X}/{p.Y}/{p.Z} in der Kreidewelt nicht zu Fuß erreichbar`
	)
end

local function stoert(lauf, x, z)
	local p = lauf.imWeg[g.key(math.round(x), math.round(z))]
	return p and `{p.Parent.Name}.{p.Name}` or "nichts gefunden"
end
local function bodenHoehe(raumName, posY)
	if posY >= 17 then
		return 18
	elseif raumName:sub(1, 10) == "Treppenhau" and posY >= 7 then
		return 9
	end
	return 0
end
local function inReichweite(lauf, pos, weit, yZiel, raumName)
	local y = yZiel or bodenHoehe(raumName or "", pos.Y)
	for dx = -weit, weit do
		for dz = -weit, weit do
			if lauf.bei(pos.X + dx, pos.Z + dz, y, 2.5) ~= nil then
				return true
			end
		end
	end
	return false
end

for _, tag in { "SpielerStart", "MonsterStart", "MonsterWeg", "Fluchtpfeil", "Sperre" } do
	for _, v in marken[tag] or {} do
		local p = v[1]
		pruefe(
			inReichweite(spieler, p, 1, nil, v[2]),
			`Spieler erreicht {tag} in {v[2]} bei {p.X}/{p.Y}/{p.Z} nicht (im Weg: {stoert(spieler, p.X, p.Z)})`
		)
	end
end
for _, tag in { "Heftplatz", "Abgabe", "Lampenplatz", "Zettelplatz", "Riegel", "Tafel", "Maltuer", "Bodenfeld" } do
	for _, v in marken[tag] or {} do
		local p = v[1]
		pruefe(
			inReichweite(spieler, p, 4, nil, v[2]),
			`Spieler erreicht {tag} in {v[2]} bei {p.X}/{p.Y}/{p.Z} nicht in Griffweite`
		)
	end
end
for _, v in marken.Sitz or {} do
	local p = v[1]
	pruefe(inReichweite(spieler, p, 3, nil, v[2]), `Spieler erreicht Sitz in {v[2]} bei {p.X}/{p.Y}/{p.Z} nicht`)
end
for _, v in marken.Versteck or {} do
	local p = v[3]
	local vorn = p.CFrame.Position + p.CFrame.LookVector * 3.8
	local y = p.CFrame.Position.Y >= 17 and 18 or 0
	pruefe(
		inReichweite(spieler, vorn, 1, y, v[2]),
		`Spieler erreicht Versteck {p.Name} in {v[2]} (vor {vorn.X}/{y}/{vorn.Z}) nicht`
	)
	pruefe(
		inReichweite(roan, vorn, 1, y, v[2]),
		`Roan erreicht Versteck {p.Name} in {v[2]} (vor {vorn.X}/{y}/{vorn.Z}) nicht (im Weg: {stoert(
			roan,
			vorn.X,
			vorn.Z
		)})`
	)
end
for _, tag in { "SpielerStart", "MonsterStart", "MonsterWeg" } do
	for _, v in marken[tag] or {} do
		local p = v[1]
		pruefe(
			inReichweite(roan, p, 1, nil, v[2]),
			`Roan erreicht {tag} in {v[2]} bei {p.X}/{p.Y}/{p.Z} nicht (im Weg: {stoert(roan, p.X, p.Z)})`
		)
	end
end

-- Boden & Decke überall drinnen (Innenhof offen bis zum Himmel)
local nackt, proben = g.huelle(alleTeile, spieler.gesehen, function(x, z)
	return not (x >= -20 and x <= 20 and z >= -20 and z <= 20)
end)
pruefe(proben > 40000, `Nur {proben} Stellen auf Decke und Boden geprüft`)
for i = 1, math.min(#nackt, 10) do
	pruefe(false, `Fehlende Decke/Boden bei {nackt[i]} ({#nackt} Stellen)`)
end

-- 6. Rundwege ohne Sackgasse (alle 26 Innentüren)
local TUEREN = {
	{ -34, 0, 7, "z" },
	{ -34, 0, 27, "z" },
	{ -34, 0, -27, "z" },
	{ -34, 0, -7, "z" },
	{ 34, 0, 7, "z" },
	{ 34, 0, 27, "z" },
	{ 34, 0, -27, "z" },
	{ 34, 0, -7, "z" },
	{ -22, 0, -34, "x" },
	{ 22, 0, -34, "x" },
	{ -10, 0, 34, "x" },
	{ 10, 0, 34, "x" },
	{ 0, 0, -20, "x" },
	{ 0, 0, 20, "x" },
	{ -27, 0, 34, "x" },
	{ 27, 0, 34, "x" },
	{ -27, 18, 34, "x" },
	{ 27, 18, 34, "x" },
	{ -34, 18, 7, "z" },
	{ -34, 18, 27, "z" },
	{ -34, 18, -27, "z" },
	{ -34, 18, -7, "z" },
	{ 34, 18, -24, "z" },
	{ 34, 18, 24, "z" },
	{ -10, 18, 34, "x" },
	{ 10, 18, 34, "x" },
}
for _, t in TUEREN do
	pruefe(roan.bei(t[1], t[3], t[2]), `Durchgang {t[1]}/{t[2]}/{t[3]} für Roan versperrt: {stoert(roan, t[1], t[3])}`)
	local quer = t[4] == "z"
	local a, c = quer and 1 or 5, quer and 5 or 1
	local weg = g.laufen(spaltenRoan, startBoden, 8.0, { t[1] - a, t[1] + a, t[3] - c, t[3] + c, t[2] })
	for _, v in marken.MonsterWeg or {} do
		local p = v[1]
		local y = bodenHoehe(v[2], p.Y)
		pruefe(
			weg.bei(p.X, p.Z, y, 2.5),
			`Sackgasse: ohne Tür {t[1]}/{t[2]}/{t[3]} ist {v[2]} ({p.X}/{y}/{p.Z}) abgeschnitten`
		)
	end
end

for i = 1, math.min(#fehler, 40) do
	print("FEHLER:", fehler[i])
end
assert(#fehler == 0, `{#fehler} Fehler in Roans Nachsitzen`)
print(
	`Nachsitzen OK: {teile} Teile, {lichter} Lichter ({schattenLichter} Schatten), {#map:GetChildren()} Bereiche, 15/15 3D-Bauteile, {luft} Studs³ dicht, {#TUEREN} Türen ohne Sackgasse, Kreidewelt begehbar, {proben} Decke/Boden-Proben.`
)
