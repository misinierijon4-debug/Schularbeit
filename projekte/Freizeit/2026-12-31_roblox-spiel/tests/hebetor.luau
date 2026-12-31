-- Das schwere Rolltor: zu zweit schnell, allein langsamer, niemand wird eingesperrt.
-- Zuerst die Karte, dann die Regeln mit dem echten Server-Code.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local g = require("./gelaende")
local cfg = require("../src/shared/Level/Fabrik").Duo.Tor
local V = r.Vector3.new
local map = r.deserializePlace(fs.readFile("spiel.rbxlx")).Workspace.Fabrik
local stelle = {}
for _, p in map:GetDescendants() do
	for _, tag in p:GetTags() do
		stelle[tag] = stelle[tag] or p
	end
end
local platz, start = stelle.Kammerplatz.CFrame.Position, stelle.SpielerStart.CFrame.Position
local function wege(ohne, radius, hoehe)
	return g.laufen(g.spalten(g.teile(map, ohne), radius), V(start.X, 0, start.Z), hoehe)
end
local OFFEN = { Verriegelt = true, Riegel = true, Hebetor = true }
assert(wege(OFFEN, 1.49, 5.5).bei(platz.X, platz.Z, 0), "Spieler kommen nicht zur Sicherung in der Kammer")
assert(wege(OFFEN, 1.99, 9).bei(platz.X, platz.Z, 0), "Alan kommt nicht in die offene Kammer")
assert(
	not wege({ Verriegelt = true, Riegel = true }, 1, 5.5).bei(platz.X, platz.Z, 0),
	"Es gibt einen zweiten Weg hinein"
)
assert(cfg.Hoehe > 5.5 and cfg.Hoehe < 8, "Gehalten passen Spieler durch, Alan nicht")

local function neueWelt(anzahl)
	local welt = require("./attrappe").neu()
	local karte = welt.neu("Model", { Name = "Fabrik" })
	karte.Parent = welt.workspace
	for _, tag in { "Hebetor", "Kettenzug", "Torhebel", "Kammer" } do
		local p = stelle[tag]
		welt.neu("Part", { Name = tag, CFrame = p.CFrame, Size = p.Size }, { tag }).Parent = karte
	end
	local hebetor, halten, monster =
		welt.lade("src/server/Hebetor"), welt.lade("src/server/Halten"), welt.lade("src/server/Monster")
	local s = { welt = welt, laerm = 0, tor = karte.Hebetor, halten = halten, hebetor = hebetor, karte = karte }
	monster.laerm = function()
		s.laerm += 1
	end
	local knoepfe = {}
	hebetor.start({
		map = karte,
		prompt = function(teil, _, _, fn)
			knoepfe[teil.Name] = fn
		end,
	})
	hebetor.runde()
	s.knopf = knoepfe
	s.leute = {}
	for i = 1, anzahl do
		s.leute[i] = welt.spieler("S" .. i, -104.6 - i, 10)
	end
	local alan = welt.neu("Model", { Name = "ChocoAlan" })
	alan.PrimaryPart = welt.neu("Part", { CFrame = r.CFrame.new(-112, 3, 50) })
	alan.Parent = welt.workspace
	welt.task.spawn(function()
		while true do
			welt.task.wait(0.15)
			halten.schritt(0.15)
			hebetor.schritt(0.15, alan)
		end
	end)
	function s.stand()
		return s.tor:GetAttribute("Zustand")
	end
	function s.stelle(p, x, z)
		p.Character.PrimaryPart.CFrame = r.CFrame.new(x, 3, z)
	end
	return s
end

-- Zu zweit: Einer hält, der andere geht hinein und legt den Hebel um
local s = neueWelt(2)
local a, b = s.leute[1], s.leute[2]
local unten = s.tor.Position.Y
s.knopf.Kettenzug(a)
assert(s.stand() == "gehalten" and a:GetAttribute("Haelt") == "Tor" and a.Character.PrimaryPart.Anchored)
s.knopf.Kettenzug(b)
assert(not b:GetAttribute("Haelt"), "Es kann nur einer halten")
s.welt.laufe(cfg.Quietschen + 0.5)
assert(s.laerm == 1 and s.tor.Position.Y - unten == cfg.Hoehe, "Beim Halten hört Alan die Kette")
s.stelle(b, -104.6, 3)
s.knopf.Torhebel(b)
assert(s.stand() == "offen" and not a:GetAttribute("Haelt") and not a.Character.PrimaryPart.Anchored)
assert(s.tor.Position.Y - unten > 9, "Offen ist Platz für Alan")
s.welt.laufe(60)
assert(s.stand() == "offen")
s.hebetor.runde()
assert(s.stand() == "zu" and math.abs(s.tor.Position.Y - unten) < 0.01)

-- Loslassen, losrennen, gefangen werden, gehen: Das Tor fällt, der andere kommt trotzdem heraus
for name, los in
	{
		loslassen = function(w)
			w.knopf.Kettenzug(w.leute[1])
		end,
		rennen = function(w)
			assert(w.halten.befehl(w.leute[1], "Rennen") == false, "Rennen selbst muss weiter funktionieren")
		end,
		gefangen = function(w)
			w.halten.gefangen(w.leute[1])
		end,
		verlassen = function(w)
			w.halten.weg(w.leute[1])
		end,
		verschwunden = function(w)
			w.leute[1].Character = nil
		end,
	}
do
	local w = neueWelt(2)
	w.knopf.Kettenzug(w.leute[1])
	w.stelle(w.leute[2], -110, 6) -- genau darunter
	los(w)
	w.welt.laufe(3)
	assert(w.stand() == "faellt", name .. ": Es darf nicht auf jemanden fallen")
	w.stelle(w.leute[2], -110, 0)
	w.welt.laufe(0.5)
	assert(w.stand() == "zu" and not w.karte.Kettenzug:GetAttribute("Halter"), name)
	w.stelle(w.leute[2], -104.6, 3)
	w.knopf.Torhebel(w.leute[2])
	assert(w.stand() == "offen", name .. ": Von innen geht es immer auf")
end

-- Allein: halten, bis es einrastet, dann reicht die Zeit bis zum Hebel
s = neueWelt(1)
a = s.leute[1]
s.knopf.Torhebel(a)
assert(s.stand() == "zu", "Der Hebel geht nicht durch die Wand")
s.knopf.Kettenzug(a)
local begonnen = s.welt.zeit
assert(s.welt.laufe(30, function()
	return s.stand() == "eingerastet"
end))
local gewartet = s.welt.zeit - begonnen
assert(not a:GetAttribute("Haelt") and not a.Character.PrimaryPart.Anchored)
s.welt.laufe(24 / 7) -- selbst schleichend sind es keine 24 Studs bis zum Hebel
s.stelle(a, -104.6, 3)
assert(s.stand() == "eingerastet")
s.knopf.Torhebel(a)
assert(s.stand() == "offen")
-- Zu langsam: Es fällt zu, und man kann es noch einmal versuchen
s = neueWelt(1)
a = s.leute[1]
s.knopf.Kettenzug(a)
s.welt.laufe(cfg.Einrasten + cfg.Offenzeit + 2)
assert(s.stand() == "zu")
s.knopf.Kettenzug(a)
assert(s.stand() == "gehalten")
-- Drinnen eingeschlossen und untätig: Das Tor springt von selbst auf
s.halten.lass(a)
s.stelle(a, -112, -9)
s.welt.laufe(cfg.Zuflucht - 1)
assert(s.stand() == "zu")
s.welt.laufe(2)
assert(s.stand() == "offen", "Hinter dem Tor darf man nicht ewig sitzen")
print(
	`Rolltor: zu zweit sofort durch, allein nach {math.floor(gewartet)} Sekunden, 5 Mal losgelassen, niemand eingesperrt.`
)
