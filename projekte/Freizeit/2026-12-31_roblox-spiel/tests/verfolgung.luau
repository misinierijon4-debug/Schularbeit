-- Verfolgung mit dem echten Monster.luau in einem langen freien Gang:
-- Wer entdeckt wird, bekommt zuerst die Warnung, dann einen Vorsprung, und kann rennend entkommen.
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local Gruppe = require("../src/shared/Gruppe")
local function jagd(abstand, rennt, phase, anzahl)
	local welt = require("./attrappe").neu()
	welt.alanVorlage()
	local start = welt.neu("Part", { CFrame = r.CFrame.new(0, 3, 0) })
	local monster = welt.lade("src/server/Monster")
	monster.anpassen(anzahl)
	local p = welt.spieler("A", 0, -abstand)
	local wurzel = p.Character.PrimaryPart
	-- Er sieht Alan nicht an, sonst bliebe der stehen
	wurzel.CFrame = r.CFrame.new(wurzel.Position, wurzel.Position - r.Vector3.zAxis)
	local gewarnt, gefangen, losgelaufen
	local eng = math.huge
	local alan = monster.start(start, { start }, function()
		return not gefangen
	end, function()
		gefangen = welt.zeit
	end, function() end, function()
		return phase
	end, r.Vector3.new(500, 0, 0))
	local kraft = cfg.Ausdauer
	welt.laufe(12, function()
		gewarnt = gewarnt or p:GetAttribute("Entdeckt")
		if alan.PrimaryPart.Position.Magnitude > 3.1 then
			losgelaufen = losgelaufen or welt.zeit
		end
		-- Der Spieler braucht eine halbe Sekunde, dann rennt er, bis die Kraft leer ist
		if rennt and gewarnt and welt.zeit > gewarnt + 0.5 then
			local tempo = kraft > 0 and cfg.Rennen or cfg.Schritt
			kraft -= (phase == "Flucht" or phase == "Tor") and 0.015 or 0.03 -- wie in Runde.luau
			wurzel.CFrame += r.Vector3.new(0, 0, -tempo * 0.03)
			wurzel.AssemblyLinearVelocity = r.Vector3.new(0, 0, -tempo)
		end
		eng = math.min(eng, (alan.PrimaryPart.Position - wurzel.Position).Magnitude)
		return gefangen ~= nil
	end)
	local rest = (alan.PrimaryPart.Position - wurzel.Position).Magnitude
	return gewarnt, gefangen, losgelaufen, rest, eng, alan:GetAttribute("Zustand")
end
local FERN = cfg.Reichweite - 1
for _ = 1, 12 do
	for _, abstand in { 4, 12, 25, FERN } do
		local gewarnt, gefangen, los = jagd(abstand, false, "Strom", 1)
		assert(gewarnt, "Entdeckt, aber nicht gewarnt")
		assert(gefangen, "Wer stehen bleibt, wird gefangen")
		assert(gefangen - gewarnt >= cfg.Schrecksekunde - 0.05, `Nur {gefangen - gewarnt} s zwischen Warnung und Fang`)
		assert(abstand < 6 or los - gewarnt >= cfg.Schrecksekunde - 0.05, "Er läuft vor Ablauf der Schrecksekunde los")
	end
end
assert(cfg.Schrecksekunde >= 2.5 and cfg.SchreckAlarm >= 1)
-- Jede Phase, 1 bis 4 Spieler, auch wenn er ganz plötzlich um die Ecke kommt: Rennen rettet, und zwar klar
local knapp, engste = math.huge, math.huge
for phase in cfg.Tempo do
	for anzahl = 1, 4 do
		for _, abstand in { 5, 9, 16, 25, FERN } do
			for _ = 1, 3 do
				local gewarnt, gefangen, _, rest, eng, zustand = jagd(abstand, true, phase, anzahl)
				local wo = `{phase}, {anzahl} Spieler, {abstand} Studs`
				assert(gewarnt and not gefangen, `Rennen hilft nicht: {wo}`)
				assert(rest > 80, `Nach 12 Sekunden nur {rest} Studs Vorsprung: {wo}`)
				if phase ~= "Flucht" and phase ~= "Tor" then
					assert(zustand ~= "Jagd", `Er jagt weiter, obwohl man längst weg ist: {wo}`)
					assert(eng > math.min(abstand, 9) - 1, `Er kommt auf {eng} Studs heran: {wo}`)
				end
				knapp, engste = math.min(knapp, rest), math.min(engste, eng)
			end
		end
		local tempo = Gruppe.fuer(cfg, anzahl).Tempo[phase]
		assert(tempo[2] <= 0.62 * cfg.Rennen, `Alan ist in {phase} zu schnell`)
		assert(tempo[2] <= cfg.Schritt * 1.2, "Außer Atem darf er nicht gleich aufholen")
	end
end
assert(cfg.Tempo.Strom[2] < cfg.Schritt, "Am Anfang entkommt man ihm sogar im Gehen")
assert(cfg.Anschleichen < cfg.Schritt, "Beim Wegsehen darf er nicht schneller sein als ein gehender Spieler")
print(
	`Verfolgung: immer erst Warnung, dann {cfg.Schrecksekunde} s Vorsprung. Nach 12 s Flucht mindestens {math.floor(
		knapp
	)} Studs weg.`
)
