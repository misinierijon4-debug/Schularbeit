-- Echter Fabrik-Monstercode, kontrollierte Welt und Wege. Der simulierte
-- Humanoid befolgt MoveTo, deshalb erkennt der Test auch den falschen Befehl,
-- der in Studio erst an der Wand hängen bleibt.
local r = require("@lune/roblox")
local Attrappe = require("./attrappe")
local V, C = r.Vector3.new, r.CFrame.new

do
	local w = Attrappe.neu()
	w.alanVorlage()
	local model = w.lager.Monster.ChocoAlan
	local hindernis = w.neu("Part")
	w.blockiert = function(v, d)
		if d.Z < 0 and v.Z > -1.5 and v.Z + d.Z < -1.5 then
			return { Instance = hindernis }
		end
	end
	local m = w.lade("src/server/Monster")
	assert(not m.geradeaus(model, V(0, 3, 0), V(0, 3, -3)), "Kurze Strecke überspringt das Hindernis")
	assert(m.geradeaus(model, V(0, 3, 0), V(0, 3, 3)), "Freie kurze Strecke muss erlaubt bleiben")
end

local function jagd(weit, versteckt)
	local w = Attrappe.neu()
	w.alanVorlage()
	local start = w.neu("Part", { CFrame = C(0, 3, 0) })
	local p = w.spieler("A", 0, -weit)
	p.Character.PrimaryPart.CFrame = C(p.Character.PrimaryPart.Position, p.Character.PrimaryPart.Position - V(0, 0, 1))
	local m = w.lade("src/server/Monster")
	local anfragen = 0
	w.dienste.PathfindingService.CreatePath = function()
		anfragen += 1
		return {
			Status = "kein Weg",
			ComputeAsync = function() end,
			GetWaypoints = function()
				return {}
			end,
			Destroy = function() end,
		}
	end
	local gezogen = false
	local alan = m.start(start, { start }, function()
		return not gezogen
	end, function()
		gezogen = true
	end, function()
		gezogen = true
	end, function()
		return "Strom"
	end, V(100, 3, 0))
	-- Wand liegt zwischen Alan und Spieler; seine hohe Sichtlinie ist frei,
	-- am Knie jedoch steht ein Hindernis.
	local hindernis = w.neu("Part")
	if versteckt then
		w.laufe(0.2)
		assert(p:GetAttribute("Entdeckt"), "Alan muss den Spieler zuerst gesehen haben")
		p.Character.PrimaryPart.CFrame = C(0, 3.9, -weit - 4.5)
		p:SetAttribute("Versteckt", true)
	end
	w.blockiert = function(v, d)
		if v.Y < 5 and d.Z < 0 and v.Z > -1.5 and v.Z + d.Z < -1.5 then
			return { Instance = hindernis }
		end
	end
	w.laufe(if versteckt then 0.5 else 6)
	assert(not gezogen, "Alan greift durch das Hindernis")
	assert(alan.PrimaryPart.Position.Z > -1.5, "Trotz nicht berechenbarem Weg Laufbefehl durch die Wand")
	assert(anfragen > 0, "Aktive Jagd verwirft Hindernis nicht und fordert keinen Umweg an")
end
jagd(8, false)
jagd(3, true)
-- Derselbe Grundriss auf zwei Etagen: nicht den über Alan liegenden
-- Wegpunkt als bereits erreicht markieren.
do
	local w = Attrappe.neu()
	w.alanVorlage()
	local start = w.neu("Part", { CFrame = C(0, 3, 0) })
	local p = w.spieler("B", 0, -8)
	p.Character.PrimaryPart.CFrame = C(0, 15, -8)
	local oben = V(0, 15, 0)
	w.dienste.PathfindingService.CreatePath = function()
		return {
			Status = "ok",
			ComputeAsync = function() end,
			GetWaypoints = function()
				return { { Position = start.Position }, { Position = oben }, { Position = V(0, 15, -8) } }
			end,
			Destroy = function() end,
		}
	end
	local alan = w.lade("src/server/Monster").start(start, { start }, function()
		return true
	end, function() end, function() end, function()
		return "Flucht"
	end, V(100, 3, 0))
	w.laufe(4)
	assert(alan.Humanoid.werte.Laufziel == oben, "Wegpunkt auf anderer Etage übersprungen")
end
print("Alan: kurze Gerade, erfolglose Wegsuche und erreichbare Spindfront statt Fang durch Hindernis geprüft.")
