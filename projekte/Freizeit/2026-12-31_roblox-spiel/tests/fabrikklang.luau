-- Der echte Ton-Client: Lobby, andere Nacht, Fabrik, Film und Ausfall eines Tonpakets.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local r = require("@lune/roblox")
local welt = require("./attrappe").neu()
local neu, w, rs = welt.neu, welt.workspace, welt.shared
local ss, tick = welt.dienste.SoundService, welt.dienste.RunService.Heartbeat
local p = welt.spieler("A", 0, 0)
welt.dienste.Players.LocalPlayer = p
w.ChildAdded, ss.ChildAdded = welt.signal(), welt.signal()
local wechsel = rs:GetAttributeChangedSignal("Betriebsart")
function wechsel.Wait()
	coroutine.yield()
end
local module = {
	Toene = require("../src/shared/Toene"),
	ToeneZeiten = require("../src/shared/ToeneZeiten"),
	MonsterPosen = {
		ZUSTAENDE = { "Streife" },
		schrittphase = function()
			return 0
		end,
	},
	Geraeusch = {
		hat = function()
			return false
		end,
	},
}
local spiel = luau.load(fs.readFile("src/client/Klang.client.luau"), {
	environment = {
		game = {
			GetService = function(_, name)
				return welt.dienste[name]
			end,
		},
		workspace = w,
		Instance = {
			new = function(klasse)
				return neu(klasse, { IsLoaded = false, IsPlaying = false })
			end,
		},
		script = { Parent = rs.Shared },
		require = function(pfad)
			return module[(pfad():match("[^/]+$"))]
		end,
		NumberRange = r.NumberRange,
		Enum = r.Enum,
		Random = {
			new = function()
				return {
					NextNumber = function(_, a, b)
						return (a + b) / 2
					end,
					NextInteger = function(_, a)
						return a
					end,
				}
			end,
		},
		os = {
			clock = function()
				return welt.zeit
			end,
		},
		task = welt.task,
	},
})
-- Kein neues Audio in der Lobby oder solange „Betriebsart“ noch repliziert wird.
local f = coroutine.create(spiel)
local function starten()
	assert(coroutine.resume(f))
end
local function takt()
	welt.zeit += 0.6
	tick.feuere(0.6)
end
starten()
for _, art in { "Lobby", "Nacht" } do
	rs:SetAttribute("Betriebsart", art)
	starten()
	takt()
	assert(not ss:FindFirstChild("AlanFabriknacht"), art .. ": irrtümliches Fabrikgeräusch")
end
rs:SetAttribute("Betriebsart", "Spiel")
starten()
takt()
local bett = assert(ss:FindFirstChild("AlanFabriknacht"))
assert(not bett.IsPlaying, "Ohne aktive Fabrik darf das Bett nicht laufen")
local fabrik = neu("Model", { Name = "Fabrik" })
fabrik.Parent = w
fabrik:SetAttribute("Phase", "Strom")
local tropfen = neu("Part", nil, { "Tropfen" })
tropfen.Parent = fabrik
local fremd = neu("Part", nil, { "Tropfen" })
fremd.Parent = rs
local roan = neu("Model", { Name = "Roan" })
roan.PrimaryPart = neu("Part")
roan.PrimaryPart.Parent = roan
roan.Parent = w
roan:SetAttribute("Zustand", "Streife")
takt()
assert(bett.IsPlaying and tropfen.AlanTropfen.IsPlaying)
assert(not fremd:FindFirstChild("AlanTropfen") and not roan.PrimaryPart:FindFirstChild("AlanAtem"))
p:SetAttribute("Statue", false)
assert(not ss.AlanBefreit.IsPlaying, "Spawn ist keine Befreiung")
local film = neu("Model", { Name = "Film" })
film.Parent = w
takt()
takt()
takt()
takt()
assert(not bett.IsPlaying and not tropfen.AlanTropfen.IsPlaying, "Film hat eigene Tonspur")
film:Destroy()
takt()
assert(bett.IsPlaying)
p:SetAttribute("Reise", "start")
takt()
takt()
takt()
takt()
assert(not bett.IsPlaying)
p:SetAttribute("Reise", "fehler")
takt()
assert(bett.IsPlaying)
fabrik.Parent = rs
takt()
takt()
takt()
takt()
assert(not bett.IsPlaying and not tropfen:FindFirstChild("AlanTropfen"), "Ehemalige Karte muss leise bleiben")

-- Derselbe Client mit zunächst nicht genehmigtem Tonpaket: eingebaute Signale bleiben hörbar.
local api = welt.lade("src/client/Ton").neu(fabrik, p)
local alan = neu("Model")
local root = neu("Part", { AssemblyLinearVelocity = r.Vector3.new(4, 0, 0) })
root.Parent = alan
alan.PrimaryPart = root
local herz = neu("Sound", { Name = "Herzschlag", IsLoaded = false })
herz.Parent = ss
local schritt = neu("Sound", { Name = "AlanSchritt1", IsLoaded = false })
schritt.Parent = root
api.update(10, "Normal", alan, 1, true)
assert(ss.Puls.IsPlaying and root.Schritte.IsPlaying, "Vor dem Laden müssen beide Warnungen hörbar bleiben")
ss.Puls:Stop()
herz.IsLoaded = true
schritt.IsLoaded = true
api.update(14, "Normal", alan, 1, true)
assert(not ss.Puls.IsPlaying and not root.Schritte.IsPlaying, "Geladene Aufnahmen nicht doppelt spielen")
schritt:Destroy()
herz:Destroy()
api.update(16, "Normal", alan, 1, true)
assert(ss.Puls.IsPlaying and root.Schritte.IsPlaying, "Ohne Aufnahme wieder auf integrierte Geräusche zurückfallen")
print(
	"Fabrikton: Lobby/andere Nacht still, Film und Reise still, nur aktive Fabrik, keine Befreiung beim Spawn, hörbare Ersatzsignale."
)
