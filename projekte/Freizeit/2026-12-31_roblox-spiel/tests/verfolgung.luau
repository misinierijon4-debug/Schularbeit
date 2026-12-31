-- Verfolgung mit dem echten Monster.luau in einem langen freien Gang:
-- Wer entdeckt wird, bekommt zuerst die Warnung, dann einen Vorsprung, und kann rennend entkommen.
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local function jagd(abstand, rennt, phase)
	local welt = require("./attrappe").neu()
	welt.alanVorlage()
	local start = welt.neu("Part", { CFrame = r.CFrame.new(0, 3, 0) })
	local monster = welt.lade("src/server/Monster")
	local p = welt.spieler("A", 0, -abstand)
	local wurzel = p.Character.PrimaryPart
	-- Er sieht Alan nicht an, sonst bliebe der stehen
	wurzel.CFrame = r.CFrame.new(wurzel.Position, wurzel.Position - r.Vector3.zAxis)
	local gewarnt, gefangen, losgelaufen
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
		return gefangen ~= nil
	end)
	return gewarnt, gefangen, losgelaufen, (alan.PrimaryPart.Position - wurzel.Position).Magnitude
end
local knapp = math.huge
for _ = 1, 20 do
	for _, abstand in { 4, 12, 25, 40 } do
		local gewarnt, gefangen, los = jagd(abstand, false, "Strom")
		assert(gewarnt, "Entdeckt, aber nicht gewarnt")
		assert(gefangen, "Wer stehen bleibt, wird gefangen")
		assert(gefangen - gewarnt >= cfg.Schrecksekunde - 0.05, `Nur {gefangen - gewarnt} s zwischen Warnung und Fang`)
		assert(abstand < 6 or los - gewarnt >= cfg.Schrecksekunde - 0.05, "Er läuft vor Ablauf der Schrecksekunde los")
	end
	for phase in cfg.Tempo do
		local alarm = phase == "Flucht" or phase == "Tor"
		for _, abstand in { 12, 25, 40 } do
			if not alarm or abstand > 20 then
				local gewarnt, gefangen, _, rest = jagd(abstand, true, phase)
				assert(gewarnt and not gefangen, `Rennen hilft nicht: {phase}, {abstand} Studs`)
				if not alarm then
					knapp = math.min(knapp, rest)
				end
			end
		end
	end
end
assert(cfg.Anschleichen < cfg.Rennen, "Beim Wegsehen darf er nicht schneller sein als ein rennender Spieler")
print(
	`Verfolgung: immer erst Warnung, dann {cfg.Schrecksekunde} s Vorsprung. Nach 12 s Flucht noch {math.floor(knapp)} Studs weg.`
)
