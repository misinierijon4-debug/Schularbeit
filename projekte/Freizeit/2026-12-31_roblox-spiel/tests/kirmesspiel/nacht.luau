-- Die Nacht so, wie das fertige Spiel sie starten würde: server/Nacht/Kirmes.luau und client/Nacht/Kirmes.luau, dazu
-- „Zur Lobby“. Nur Reise, Speicher, Ankunft und die 3D-Teile sind Ersatz. Start: lune run tests/kirmesspiel/nacht
local Welt = require("./welt")
math.randomseed(318)
local gespeichert, gewartet, geladen, reisen = {}, 0, 0, {}
local fabrik = {}
local s = Welt.neu({ "Mika" }, {
	saat = 2,
	handy = true,
	sprache = "fr",
	nacht = function(s)
		local w = s.welt
		w.ersetze("src/server/Ankunft", {
			warte = function()
				gewartet += 1
			end,
		})
		w.ersetze("src/server/Ausstattung", {
			laden = function(karte)
				assert(karte == s.karte)
				geladen += 1
			end,
		})
		w.ersetze("src/server/Speicher", {
			geschafft = function(p, nacht, gut)
				table.insert(gespeichert, { p, nacht, gut })
			end,
			sichere = function()
				return true
			end,
		})
		w.ersetze("src/server/Reise", {
			unterwegs = function()
				return false
			end,
			schicke = function(leute, ziel)
				table.insert(reisen, { leute[1], ziel })
			end,
		})
		-- Die Skripte der Fabrik, die ausgehen müssen
		for _, name in { "Klang", "Musik" } do
			fabrik[name] = w.neu("LocalScript", { Name = name, Enabled = true })
			w.objekte["src/client/" .. name] = fabrik[name]
		end
		fabrik.Monster = {
			Enabled = true,
			WaitForChild = function(_, name)
				return function()
					return "src/client/Monster/" .. name
				end
			end,
		}
		w.objekte["src/client/Monster"] = fabrik.Monster
		w.neu("Atmosphere", { Name = "Dunst" }).Parent = w.dienste.Lighting
		w.lade("src/server/Nacht/Kirmes").start(s.karte)
	end,
})
assert(gewartet == 1 and geladen == 1)
for name, skript in fabrik do
	assert(skript.Enabled == false, name .. " läuft weiter")
end
-- Dasselbe Licht wie im eigenen Ort
local baum = require("@lune/serde").decode("json", require("@lune/fs").readFile("kirmes.project.json")).tree.Lighting
local licht = s.welt.lade("src/client/Nacht/Kirmes")
local function gleich(a, b, name)
	if type(b) == "table" then
		for i, teil in { a.R, a.G, a.B } do
			assert(math.abs(teil - b[i]) < 0.003, name)
		end
	else
		assert(a == b, name)
	end
end
for name, wert in licht.LICHT do
	gleich(wert, baum["$properties"][name], name)
end
for name, wert in licht.DUNST do
	gleich(wert, baum.Dunst["$properties"][name], name)
end
local me = s.leute[1]
assert(s.laufe(3, function()
	return s.a("Phase") == "Ankunft"
end))
s.runde = { netz = s.welt.lade("src/server/Kirmes/Netz").neu(s.karte) }
s.start()
-- Ein Testspieler spielt die Nacht, bis sie vorbei ist
local bot = require("./spieler").neu(s, me, "gut", Welt.zufall(4))
local vor = s.welt.zeit
assert(
	s.laufe(540, function()
		if s.welt.zeit > vor then
			bot.schritt(s.welt.zeit - vor)
		end
		vor = s.welt.zeit
		return s.a("Phase") == "Ende"
	end),
	"Runde endet nicht"
)
s.laufe(3.5)
assert(#gespeichert == 1 and gespeichert[1][1] == me and gespeichert[1][2] == "Kirmes", "Genau einmal gespeichert")
assert(gespeichert[1][3] == s.a("Gut"))
-- Am Ende liegen „Zur Lobby“ und „Noch einmal“ übereinander, ohne sich zu berühren
local gui = s.h.gui
assert(gui.Heimweg.Lobby.Visible and gui.Nacht.Nochmal.Visible)
s.h.groesse(844, 390)
local oben, unten, zahl = gui.Heimweg.Lobby, gui.Nacht.Nochmal, gui.Nacht.Satz
assert(oben.AbsolutePosition.Y + oben.AbsoluteSize.Y <= unten.AbsolutePosition.Y)
assert(zahl.AbsolutePosition.Y + zahl.AbsoluteSize.Y <= oben.AbsolutePosition.Y, "Die Worte liegen auf „Zur Lobby“")
if require("@lune/process").args[1] then
	require("./bild").speichere(s, require("@lune/process").args[1] .. "/nacht-fr-1-EndeLobby.json")
end
local Players = s.welt.dienste.Players
Players.kinder = {}
me.Parent = Players -- der Server schickt nur heim, wer wirklich da ist
s.welt.shared.Heimweg.OnServerEvent.feuere(me)
assert(#reisen == 1 and reisen[1][2] == "Lobby")
print("Nacht 2 über die Startmodule des fertigen Spiels: Ankunft, Licht, Runde, ein Eintrag im Speicher, Heimweg.")
