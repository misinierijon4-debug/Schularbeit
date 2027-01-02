-- Luft anhalten: Wer drückt und hält, wird nie erwischt. Wer zu früh loslässt oder nichts tut, immer.
-- Läuft mit dem echten Monster.luau, Versteck.luau und Luft.luau in der nachgebauten Welt.
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local Sprache = require("../src/shared/Sprache")
assert(cfg.Luft.Lauschen[2] < cfg.Luft.Vorrat, "Mit voller Luft muss man es immer schaffen")
assert(cfg.Luft.Reaktion < cfg.Luft.Lauschen[1] and cfg.Luft.Reaktion >= 1)

local function versuch(art)
	local welt = require("./attrappe").neu()
	welt.alanVorlage()
	local karte = welt.neu("Model", { Name = "Fabrik" })
	karte.Parent = welt.workspace
	local spinde = {}
	for i, x in { 0, 4 } do
		spinde[i] = welt.neu("Part", { CFrame = r.CFrame.new(x, 3.9, 0) }, { "Versteck" })
		spinde[i].Parent = karte
	end
	local start = welt.neu("Part", { CFrame = r.CFrame.new(0, 3, 50) }, { "MonsterStart" })
	local wege = { start, welt.neu("Part", { CFrame = r.CFrame.new(30, 3, 50) }) }
	welt.blockiert = function(von) -- Sichtstrahl blockiert, der tatsächliche Gang zur Spindtür bleibt frei
		if von.Y > 5 then
			return { Instance = karte, Position = r.Vector3.new(0, 11, 0) }
		end
	end
	local monster, versteck, luft =
		welt.lade("src/server/Monster"), welt.lade("src/server/Versteck"), welt.lade("src/server/Luft")
	local p = welt.spieler("A", 0, 5)
	local gefangen = false
	versteck.enter(p, spinde[1])
	assert(p:GetAttribute("Versteckt"))
	local alan
	welt.task.spawn(function()
		alan = monster.start(start, wege, function()
			return not gefangen
		end, function() end, function(q)
			versteck.exit(q)
			gefangen = true
		end, function()
			return "Strom"
		end, r.Vector3.new(500, 0, 0))
	end)
	monster.laerm(r.Vector3.new(0, 3, 5))
	local seit, dauer
	local fertig = welt.laufe(60, function()
		if p:GetAttribute("Lauscht") then
			if not seit then
				seit = welt.zeit
				assert(
					((alan.PrimaryPart.Position - spinde[1].Position) * r.Vector3.new(1, 0, 1)).Magnitude < 8,
					"Der Knopf kommt erst, wenn er vor dem Spind steht"
				)
			end
			local t = welt.zeit - seit
			if art ~= "nichts" and t > 0.8 and t < 0.84 then
				luft.befehl(p, "Luft", true)
			elseif art == "zu frueh" and t > 2 then
				luft.befehl(p, "Luft", false)
			elseif art == "kurz los" and t > 1.6 and t < 1.64 then
				luft.befehl(p, "Luft", false)
				luft.befehl(p, "Luft", true)
			elseif art == "ablenken" and t > 1 then
				monster.laerm(r.Vector3.new(60, 3, 50))
				art = "abgelenkt"
			elseif art == "welle" and t > 1 then
				alan:Destroy() -- so räumt Regie.luau ihn für die Welle weg
				art = "weggeholt"
			elseif art == "raus" and t > 1 then
				versteck.exit(p)
				return true
			end
		elseif seit then
			dauer = welt.zeit - seit
			return true
		end
		return false
	end)
	assert(fertig and seit, "Alan hat nie am Spind gelauscht")
	assert(not p:GetAttribute("Lauscht"))
	return gefangen, dauer
end
for _ = 1, 25 do
	local gefangen, dauer = versuch("halten")
	assert(not gefangen, "Trotz angehaltener Luft gefangen")
	assert(dauer >= cfg.Luft.Lauschen[1] - 0.1 and dauer < cfg.Luft.Lauschen[2] + 0.3, dauer)
	for _, art in { "nichts", "zu frueh", "kurz los" } do
		assert(versuch(art), art .. ": hätte gehört werden müssen")
	end
end
local gefangen, dauer = versuch("ablenken")
assert(not gefangen and dauer < 1.5, "Ein Geräusch lenkt ihn vom Spind ab")
assert(not versuch("raus"))
gefangen, dauer = versuch("welle")
assert(not gefangen and dauer < 1.5, "Kommt die Welle, endet das Lauschen")

-- Stille: Er bleibt auf der Streife wirklich stehen
local welt = require("./attrappe").neu()
welt.alanVorlage()
local punkte = {}
for i = 1, 4 do
	punkte[i] = welt.neu("Part", { CFrame = r.CFrame.new(i * 40, 3, 0) })
end
local monster = welt.lade("src/server/Monster")
local alan = monster.start(punkte[1], punkte, function()
	return true
end, function() end, function() end, function()
	return "Strom"
end, r.Vector3.new(500, 0, 0))
welt.laufe(5)
monster.lausche(welt.zeit + 5)
welt.laufe(0.3)
local ort = alan.PrimaryPart.Position
assert(alan:GetAttribute("Zustand") == "Horchen")
welt.laufe(4)
assert((alan.PrimaryPart.Position - ort).Magnitude < 0.1, "Er läuft weiter, obwohl er lauscht")
welt.laufe(4)
assert(alan:GetAttribute("Zustand") == "Streife" and (alan.PrimaryPart.Position - ort).Magnitude > 5)

for _, text in { "Halt die Luft an!", "Leertaste halten: Luft anhalten!", "Er geht weiter ...", "Luft" } do
	local _, da = Sprache.franzoesisch(text)
	assert(da, text)
end
print("Luft anhalten: 100 Versuche am Spind, Ablenkung und Stille mit dem echten Monstercode geprüft.")
