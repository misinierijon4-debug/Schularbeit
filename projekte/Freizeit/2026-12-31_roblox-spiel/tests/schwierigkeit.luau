-- Die drei Stufen: Leicht ist unverändert, jede weitere ist wirklich schwerer, und alle bleiben fair.
-- Gejagt wird mit dem echten Monster.luau. Start: lune run tests/schwierigkeit
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik") :: any
local stufen = require("../src/shared/Schwierigkeit")
local Sprache = require("../src/shared/Sprache")
local V = r.Vector3.new

local function kopie(x)
	if type(x) ~= "table" then
		return x
	end
	local neu = {}
	for k, v in x do
		neu[k] = kopie(v)
	end
	return neu
end
local function gleich(a, b)
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	for k, v in a do
		if not gleich(v, b[k]) then
			return false
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
end

-- Jede genannte Zahl gibt es im Level wirklich, sonst wäre sie ein Tippfehler ohne Wirkung
local function bekannt(werte, ziel, wo)
	for k, v in werte do
		assert(ziel[k] ~= nil and type(ziel[k]) == type(v), `{wo}.{k} gibt es nicht`)
		if type(v) == "table" then
			bekannt(v, ziel[k], `{wo}.{k}`)
		end
	end
end
local original = kopie(cfg)
local dosen = cfg.Dosen
local stand = {}
for _, stufe in stufen.REIHE do
	bekannt(stufen.WERTE[stufe], original, stufe)
	stufen.anwenden(cfg, stufe)
	assert(cfg.Dosen == dosen, "Schon geladene Module müssen die neuen Zahlen sehen")
	stand[stufe] = kopie(cfg)
	assert(Sprache.franzoesisch(stufe) and select(2, Sprache.franzoesisch(stufe)))
end
assert(gleich(stand.Leicht, original), "Leicht ist das Spiel von vorher")
for _, unsinn in { "Albtraum", 5, {}, false } do
	stufen.anwenden(cfg, "Schwer")
	stufen.anwenden(cfg, unsinn)
	assert(gleich(cfg, original), "Nach einem falschen Wert gilt Leicht, ohne Reste")
end
for i = 2, #stufen.REIHE do
	local a, b = stand[stufen.REIHE[i - 1]], stand[stufen.REIHE[i]]
	for _, k in { "Reichweite", "Hoeren", "HoerenGehen", "Gedaechtnis", "Naehe" } do
		assert(b[k] > a[k], k)
	end
	for _, k in { "Schrecksekunde", "SchreckAlarm", "Rohrpause", "Abzug", "Ausdauer", "Ruhe", "Starren" } do
		assert(b[k] < a[k], k)
	end
	for phase, v in b.Tempo do
		assert(v[1] > a.Tempo[phase][1] and v[2] > a.Tempo[phase][2], phase)
	end
end
for name, c in stand do
	assert(c.Warnung.Ringweite >= c.Reichweite, name .. ": Der Pfeil soll da sein, sobald er einen sehen kann")
	assert(c.Warnung.Herzweite > c.Reichweite + 15, name .. ": Erst klopft das Herz")
	assert(c.Luft.Reaktion >= 1 and c.Schrecksekunde >= 1.5 and c.SchreckAlarm >= 1, name)
end

-- Abstimmung
local m = stufen.mehrheit
assert(m({}) == "Leicht" and m({ "Schwer" }) == "Schwer")
assert(m({ "Schwer", "Mittel" }) == "Mittel", "Bei Gleichstand gilt die leichtere")
assert(m({ "Schwer", "Schwer", "Leicht" }) == "Schwer" and m({ "Quatsch", 4 }) == "Leicht")
do
	local welt = require("./attrappe").neu()
	local wahl = welt.lade("src/server/Stufenwahl")
	wahl.start()
	local sende = welt.shared.Stufenwahl.OnServerEvent.feuere
	local a, b = welt.spieler("A", 0, 0), welt.spieler("B", 5, 0)
	sende(a, "Schwer")
	assert(a:GetAttribute("Stufe") == nil, "Abstimmen kann man nur im Aufzug")
	a:SetAttribute("Portal", 1)
	sende(a, "Albtraum")
	sende(a, { "Schwer" })
	assert(a:GetAttribute("Stufe") == nil)
	sende(a, "Schwer")
	assert(wahl.fuer({ a, b }) == "Schwer", "Wer nicht abstimmt, zählt nicht mit")
	wahl.gilt("Schwer")
	assert(welt.shared:GetAttribute("Schwierigkeit") == "Schwer")
	assert(welt.lade("src/shared/Config").Leben == stufen.WERTE.Schwer.Leben)
	wahl.gilt(nil)
	assert(welt.shared:GetAttribute("Schwierigkeit") == "Leicht")
end

-- Jagd im langen freien Gang, wie in tests/verfolgung.luau
local function jagd(stufe, abstand, rennt, phase, anzahl)
	local c = stand[stufe]
	local welt = require("./attrappe").neu()
	welt.lade("src/shared/Schwierigkeit").anwenden(welt.lade("src/shared/Config"), stufe)
	welt.alanVorlage()
	local start = welt.neu("Part", { CFrame = r.CFrame.new(0, 3, 0) })
	local monster = welt.lade("src/server/Monster")
	monster.anpassen(anzahl)
	local p = welt.spieler("A", 0, -abstand)
	local wurzel = p.Character.PrimaryPart
	wurzel.CFrame = r.CFrame.new(wurzel.Position, wurzel.Position - r.Vector3.zAxis)
	local gewarnt, gefangen
	local alan = monster.start(start, { start }, function()
		return not gefangen
	end, function()
		gefangen = welt.zeit
	end, function() end, function()
		return phase
	end, V(500, 0, 0))
	local kraft = c.Ausdauer
	welt.laufe(12, function()
		gewarnt = gewarnt or p:GetAttribute("Entdeckt")
		if rennt and gewarnt and welt.zeit > gewarnt + 0.5 then
			local tempo = kraft > 0 and c.Rennen or c.Schritt
			kraft -= (phase == "Flucht" or phase == "Tor") and 0.015 or 0.03
			wurzel.CFrame += V(0, 0, -tempo * 0.03)
			wurzel.AssemblyLinearVelocity = V(0, 0, -tempo)
		end
		return gefangen ~= nil
	end)
	return gewarnt, gefangen, (alan.PrimaryPart.Position - wurzel.Position).Magnitude
end
local rest = {}
for _, stufe in stufen.REIHE do
	local c = stand[stufe]
	rest[stufe] = math.huge
	for _, abstand in { 4, 25, c.Reichweite - 1 } do
		local gewarnt, gefangen = jagd(stufe, abstand, false, "Strom", 1)
		assert(gewarnt and gefangen and gefangen - gewarnt >= c.Schrecksekunde - 0.05, `{stufe}: ohne Vorwarnung`)
	end
	for phase in c.Tempo do
		for anzahl = 1, 4 do
			for _, abstand in { 5, 16, c.Reichweite - 1 } do
				local gewarnt, gefangen, weg = jagd(stufe, abstand, true, phase, anzahl)
				assert(gewarnt and not gefangen and weg > 50, `{stufe}, {phase}, {anzahl} Spieler, {abstand}: {weg}`)
				rest[stufe] = math.min(rest[stufe], weg)
			end
		end
	end
end
assert(rest.Leicht > rest.Mittel and rest.Mittel > rest.Schwer)
print(
	`Schwierigkeit: Leicht unverändert, nach 12 s Rennen mindestens {math.floor(rest.Leicht)}, {math.floor(rest.Mittel)} und {math.floor(
		rest.Schwer
	)} Studs Vorsprung, immer mit Vorwarnung.`
)
