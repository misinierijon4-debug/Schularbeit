-- Prüfsuite für Level 3 „Roans Nachsitzen“ (Etappe 1: Karte).
-- Prüft Teilezahl, Lichter, Verankerung, Marken, Texte, Dichtigkeit, Treppenwinkel,
-- Erreichbarkeit für Spieler (3×5,5) und Roan (4×8) sowie Rundwege ohne Sackgassen.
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

-- 1. Alle 15 Räume als direkte Models unter Nachsitzen
local raumSet = {}
for _, name in level.Raeume do
	local m = map:FindFirstChild(name)
	pruefe(m ~= nil and m:IsA("Model"), `Raum-Model fehlt: {name}`)
	raumSet[name] = true
end
for _, kind in map:GetChildren() do
	pruefe(raumSet[kind.Name], `Unerwartetes Kind direkt unter Nachsitzen: {kind.Name}`)
end

-- 2. Teile, Lichter, Skripte, Verankerung, Zierteile, Texte, Treppenwinkel, Dreht-Modelle
local teile, lichter, schattenLichter = 0, 0, 0
local marken = {}
local drehtModelle = 0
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
	if inst:IsA("Light") then
		lichter += 1
		if inst.Shadows then
			schattenLichter += 1
		end
	elseif inst:IsA("Model") and inst:GetAttribute("Dreht") then
		drehtModelle += 1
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

-- 3. Exakte und Mindest-Markenzahlen aus plan-nachsitzen.md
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

-- Raum-Zuordnungen der Marken prüfen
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

-- Heftplatz: mindestens einer in jedem Raum außer Fluren und Treppen, alle mit Attribut Raum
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
}
for _, name in level.Raeume do
	if not OHNE_HEFT[name] then
		pruefe((heftProRaum[name] or 0) >= 1, `Heftplatz fehlt im Raum {name}`)
	end
end

-- Tafel: Attribut Raum prüfen
for _, v in marken.Tafel or {} do
	pruefe(v[3]:GetAttribute("Raum") == v[2], `Tafel in {v[2]} ohne passendes Attribut Raum`)
end

-- Raumfeld: jeder Raum mindestens eines mit Attribut Raum; Flure zusätzlich Flur = true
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

-- Sitz in jedem Raum und alle <= 30 Studs in beiden Fluren
local sitzProRaum = {}
for _, v in marken.Sitz or {} do
	sitzProRaum[v[2]] = (sitzProRaum[v[2]] or 0) + 1
end
for _, name in level.Raeume do
	pruefe((sitzProRaum[name] or 0) >= 1, `Kein Sitz im Raum {name}`)
end
for _, flurName in { "Flur unten", "Flur oben" } do
	local yFlur = flurName == "Flur unten" and 0 or 18
	local sitze = {}
	for _, v in marken.Sitz or {} do
		if v[2] == flurName then
			table.insert(sitze, v[1])
		end
	end
	local probepunkte = {
		{ -27, -27 },
		{ -27, 0 },
		{ -27, 27 },
		{ 0, 27 },
		{ 27, 27 },
		{ 27, 0 },
		{ 27, -27 },
		{ 0, -27 },
	}
	for _, pt in probepunkte do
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

-- 4. Dichtigkeit (Hülle ohne Löcher; offener Innenhof wird für den Lufttest oben bei Y=32 vorübergehend abgedeckt)
local alleTeile = g.teile(map)
local dichtTeile = table.clone(alleTeile)
-- Temporärer Deckel nur über den offenen Innenhof (X -20..20, Z -20..20, Y 31.5..32.5)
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

-- 5. Erreichbarkeit zu Fuß: Spieler (Breite 3 -> Radius 1.49, Höhe 5.5) und Roan (Breite 4 -> Radius 1.99, Höhe 8.0)
local startPos = marken.SpielerStart[1][1]
local startBoden = V(startPos.X, 0, startPos.Z)
local spaltenSpieler = g.spalten(alleTeile, 1.49)
local spieler = g.laufen(spaltenSpieler, startBoden, 5.5)
local spaltenRoan = g.spalten(alleTeile, 1.99)
local roan = g.laufen(spaltenRoan, startBoden, 8.0)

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
for _, tag in { "Heftplatz", "Abgabe", "Lampenplatz", "Zettelplatz", "Riegel", "Tafel" } do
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

-- Verstecke: Vorderseite (LookVector * 3.8) muss für Spieler UND Roan erreichbar sein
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

-- Roan erreicht alle MonsterStart, MonsterWeg und SpielerStart (auf beiden Stockwerken!)
for _, tag in { "SpielerStart", "MonsterStart", "MonsterWeg" } do
	for _, v in marken[tag] or {} do
		local p = v[1]
		pruefe(
			inReichweite(roan, p, 1, nil, v[2]),
			`Roan erreicht {tag} in {v[2]} bei {p.X}/{p.Y}/{p.Z} nicht (im Weg: {stoert(roan, p.X, p.Z)})`
		)
	end
end

-- Boden & Decke überall drinnen (Innenhof ist absichtlich offen bis zum Himmel)
local nackt, proben = g.huelle(alleTeile, spieler.gesehen, function(x, z)
	return not (x >= -20 and x <= 20 and z >= -20 and z <= 20)
end)
pruefe(proben > 40000, `Nur {proben} Stellen auf Decke und Boden geprüft`)
for i = 1, math.min(#nackt, 10) do
	pruefe(false, `Fehlende Decke/Boden bei {nackt[i]} ({#nackt} Stellen)`)
end

-- 6. Rundwege ohne Sackgasse: Jede Innentür einzeln sperren -> Roan erreicht trotzdem alle MonsterWeg!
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

-- 7. Nichts Großes, durch das man einfach hindurchläuft
local ERLAUBT_DURCH = {
	Raumfeld = true,
	Sperre = true,
	["Türblatt"] = true,
	["Türglas"] = true,
	Sitz = true,
	Lehne = true,
	Bank = true,
	Schmutz = true,
	Kreide = true,
	Plakat = true,
	Tafel = true,
	Tafelrahmen = true,
	["Tür"] = true,
	Gardine = true,
	Seil = true,
	Ast = true,
	Kabel = true,
	Fensterrahmen = true,
	Sprosse = true,
	Fensterbank = true,
	Verkleidung = true,
	Leiste = true,
	Zarge = true,
	Brett = true,
}
for _, raum in map:GetChildren() do
	for _, p in raum:GetDescendants() do
		if not p:IsA("BasePart") or p.CanCollide or p.Transparency >= 0.9 then
			continue
		end
		if ERLAUBT_DURCH[p.Name] or p:FindFirstChildOfClass("SpecialMesh") then
			continue
		end
		local c, s = p.CFrame, p.Size / 2
		local function weite(f)
			return math.abs(c.XVector[f]) * s.X + math.abs(c.YVector[f]) * s.Y + math.abs(c.ZVector[f]) * s.Z
		end
		local wx, wy, wz = weite("X"), weite("Y"), weite("Z")
		if math.min(wx, wz) * 2 <= 0.6 or wy <= 0.6 then
			continue
		end
		local boden = spieler.bei(c.Position.X, c.Position.Z, c.Position.Y - wy, 3)
		if boden and c.Position.Y - wy < boden + 4.8 and c.Position.Y + wy > boden + 1.5 then
			pruefe(false, `{raum.Name}.{p.Name} bei {c.Position.X}/{c.Position.Z}: großes Teil ohne Kollision im Weg`)
		end
	end
end

for i = 1, math.min(#fehler, 40) do
	print("FEHLER:", fehler[i])
end
assert(#fehler == 0, `{#fehler} Fehler in Roans Nachsitzen`)
print(
	`Nachsitzen OK: {teile} Teile, {lichter} Lichter ({schattenLichter} Schatten), {#map:GetChildren()} Räume, {luft} Studs³ dicht, {#TUEREN} Türen ohne Sackgasse, {proben} Decke/Boden-Proben.`
)
