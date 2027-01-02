-- Alter Flügel und Keller: dicht, alles erreichbar, Alan kommt überall hin außer in die Lüftungen.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local g = require("./gelaende")
local V = r.Vector3.new
local map = r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik
local fehler = {}
local function pruefe(ok, text)
	if not ok then
		table.insert(fehler, text)
	end
end
local RAEUME = {
	Museum = { spinde = 2, wege = 5 },
	Treppenhaus = { spinde = 2, wege = 4 },
	["Büro"] = { spinde = 2, wege = 4 },
	Packhalle = { spinde = 3, wege = 5 },
	Labor = { spinde = 2, wege = 5 },
	Keller = { spinde = 4, wege = 6 },
}

-- Teile und Marken zählen
local marken, anzahl = {}, 0
for name in RAEUME do
	local raum = map:FindFirstChild(name)
	assert(raum and raum:GetAttribute("Anbau"), name .. " fehlt")
end
for _, raum in map:GetChildren() do
	for _, p in raum:GetDescendants() do
		if p:IsA("BasePart") then
			anzahl += raum:GetAttribute("Anbau") and 1 or 0
			pruefe(p.Anchored, p.Name .. " ist nicht verankert")
			for _, tag in p:GetTags() do
				marken[tag] = marken[tag] or {}
				table.insert(marken[tag], { p.CFrame.Position, raum.Name, p })
			end
		end
	end
end
pruefe(anzahl <= 4000, `{anzahl} zusätzliche Teile sind zu viele fürs Handy`)
for tag, zahl in { DosenPlatz = 27, BatteriePlatz = 18, ZettelPlatz = 8, WellenRohr = 4, Lueftung = 3 } do
	pruefe(#(marken[tag] or {}) == zahl, `{tag}: {#(marken[tag] or {})} statt {zahl}`)
end
for name, soll in RAEUME do
	for tag, zahl in { Versteck = soll.spinde, MonsterWeg = soll.wege } do
		local ist = 0
		for _, v in marken[tag] do
			ist += v[2] == name and 1 or 0
		end
		pruefe(ist >= zahl, `{name}: nur {ist} mal {tag}`)
	end
end

local ohne = { Verriegelt = true, Riegel = true }
local alle, offen = g.teile(map), g.teile(map, ohne)
local loch, luft = g.leck(alle, V(-60, 8, 10), V(-236, -18, -145), V(85, 44, 52))
pruefe(not loch, `Loch in der Hülle: {loch}`)

-- Spieler wie im Wegtest (3 breit, 5,5 hoch), Alan mit Radius 2 und 9 Höhe
local start = marken.SpielerStart[1][1]
local spieler = g.laufen(g.spalten(offen, 1.49), V(start.X, 0, start.Z), 5.5)
local tor = V(0, 0, 21)
local fuerAlan = g.spalten(offen, 1.99)
local alan = g.laufen(fuerAlan, tor, 9)
-- Wo Alan mit seinem echten Körper gerade noch durchpassen würde
local duenn = g.laufen(g.spalten(offen, 1), tor, 8)
local function stoert(gelaende, x, z)
	local p = gelaende.imWeg[g.key(math.round(x), math.round(z))]
	return p and `{p.Parent.Name}.{p.Name}` or "nichts gefunden"
end
local ZU_FUSS = {
	"SpielerStart",
	"SicherungPlatz",
	"ZutatPlatz",
	"DosenPlatz",
	"BatteriePlatz",
	"ZettelPlatz",
	"WellenRohr",
	"MonsterWeg",
	"Lueftung",
}
for _, tag in ZU_FUSS do
	for _, v in marken[tag] do
		local p = v[1]
		local ok = false
		-- Zettel und Zutaten dürfen auf Tischen liegen: In Reichweite davor stehen genügt
		local weit = (tag == "ZettelPlatz" or tag == "ZutatPlatz") and 4 or 0
		for dx = -weit, weit do
			for dz = -weit, weit do
				ok = ok or spieler.bei(p.X + dx, p.Z + dz, p.Y - 2.6, 3.5) ~= nil
			end
		end
		pruefe(ok, `{tag} in {v[2]} bei {p.X}/{p.Y}/{p.Z} unerreichbar, im Weg: {stoert(spieler, p.X, p.Z)}`)
	end
end
for _, tag in { "MonsterWeg", "MonsterStart", "Versteck" } do
	for _, v in marken[tag] do
		local p = v[1] + V(0, 0, tag == "Versteck" and 4.5 or 0)
		local y = v[1].Y - (tag == "Versteck" and 3.9 or 3)
		pruefe(
			alan.bei(p.X, p.Z, y),
			`Alan kommt in {v[2]} nicht nach {p.X}/{y}/{p.Z}, im Weg: {stoert(alan, p.X, p.Z)}`
		)
		pruefe(spieler.bei(p.X, p.Z, y), `Spieler kommen in {v[2]} nicht nach {p.X}/{y}/{p.Z}`)
	end
end
for _, v in marken.Lueftung do
	local p = v[1]
	pruefe(not alan.bei(p.X, p.Z, p.Y - 3, 4), `Alan passt in die Lüftung bei {p.X}/{p.Z}`)
	pruefe(not duenn.bei(p.X, p.Z, p.Y - 3, 4), `Alans Körper passt in die Lüftung bei {p.X}/{p.Z}`)
end

-- Überall drinnen Decke und Boden, sonst holt das Sicherheitsnetz in Runde.luau die Spieler zurück.
-- Der Vorplatz hinter dem Haupttor (z > 29) ist draußen und davon ausgenommen
local nackt, proben = g.huelle(alle, spieler.gesehen, function(_, z)
	return z <= 29
end)
pruefe(proben > 100000, `Nur {proben} Stellen auf Decke und Boden geprüft`)
for i = 1, math.min(#nackt, 10) do
	pruefe(false, `Sicherheitsnetz würde auslösen bei {nackt[i]} ({#nackt} Stellen)`)
end

-- Rundwege: Wird eine Tür zugesperrt, bleibt jeder neue Raum für Alan trotzdem erreichbar
local TUEREN = {
	{ -30, 0, 18, "z" },
	{ -80, 0, 18, "z" },
	{ -88, 12, 6, "x" },
	{ -100, 12, -20, "x" },
	{ -150, 0, -20, "x" },
	{ -120, 0, -90, "x" },
	{ -80, 0, -105, "z" },
	{ -160, 0, -55, "z" },
	{ -160, 0, -125, "z" },
}
for _, t in TUEREN do
	pruefe(alan.bei(t[1], t[3], t[2]), `Durchgang {t[1]}/{t[3]} ist versperrt: {stoert(alan, t[1], t[3])}`)
	local quer = t[4] == "z"
	local a, c = quer and 1 or 5, quer and 5 or 1
	local weg = g.laufen(fuerAlan, tor, 9, { t[1] - a, t[1] + a, t[3] - c, t[3] + c, t[2] })
	for _, v in marken.MonsterWeg do
		local p = v[1]
		pruefe(weg.bei(p.X, p.Z, p.Y - 3), `Sackgasse: ohne Tür {t[1]}/{t[3]} ist {v[2]} {p.X}/{p.Z} abgeschnitten`)
	end
end

-- Nichts Großes, durch das man hindurchläuft
local LUFT = { Pfuetze = true, Guss = true, Schutt = true, Bodenplatte = true }
for name in RAEUME do
	for _, p in map[name]:GetDescendants() do
		if not p:IsA("BasePart") or p.CanCollide or p.Transparency >= 0.9 then
			continue
		end
		if LUFT[p.Parent.Name] or p:FindFirstChildOfClass("SpecialMesh") then
			continue
		end
		local c, s = p.CFrame, p.Size / 2
		local function weite(f)
			return math.abs(c.XVector[f]) * s.X + math.abs(c.YVector[f]) * s.Y + math.abs(c.ZVector[f]) * s.Z
		end
		local wx, wy, wz = weite("X"), weite("Y"), weite("Z")
		if math.min(wx, wz) * 2 <= 0.55 or wy <= 0.5 then
			continue
		end
		local boden = spieler.bei(c.Position.X, c.Position.Z, c.Position.Y - wy, 4)
		if boden and c.Position.Y - wy < boden + 5 and c.Position.Y + wy > boden + 1.3 then
			pruefe(false, `{name}.{p.Name} bei {c.Position.X}/{c.Position.Z}: man läuft hindurch`)
		end
	end
end
for i = 1, math.min(#fehler, 40) do
	print(fehler[i])
end
assert(#fehler == 0, `{#fehler} Fehler im Anbau`)
print(
	`Anbau: {anzahl} Teile, {luft} Studs³ Innenraum dicht, {#TUEREN} Türen ohne Sackgasse, 3 Lüftungen nur für Spieler, {proben} Mal Decke und Boden.`
)
