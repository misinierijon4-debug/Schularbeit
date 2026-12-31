-- Herzklopfen und Warnring: erst die Rechnung, dann der echte Bildschirm-Code in der nachgebauten Welt.
local r = require("@lune/roblox")
local roblox = require("@lune/luau")
local fs = require("@lune/fs")
local cfg = require("../src/shared/Level/Fabrik")
local W = cfg.Warnung
local V, C = r.Vector3.new, r.CFrame
local Naehe = roblox.load(fs.readFile("src/shared/Naehe.luau"), {
	environment = { Vector3 = r.Vector3, math = math },
	injectGlobals = true,
})()

-- Der Pfeil stimmt für jede Blickrichtung, auch beim Blick nach oben, unten und mit gekippter Kamera
local ich = V(10, 3, -40)
for blick = 0, 345, 15 do
	for _, neigung in { -80, -30, 0, 30, 80 } do
		for _, rollen in { -2, 0, 2 } do
			local kamera = C.new(ich)
				* C.Angles(0, math.rad(blick), 0)
				* C.Angles(math.rad(neigung), 0, 0)
				* C.Angles(0, 0, math.rad(rollen))
			local flach = C.new(ich) * C.Angles(0, math.rad(blick), 0)
			for _, fall in
				{
					{ 0, V(0, 0, -20) },
					{ 90, V(20, 0, 0) },
					{ 180, V(0, 0, 20) },
					{ -90, V(-20, 0, 0) },
					{ 45, V(9, 2, -9) },
				}
			do
				local w = Naehe.winkel(kamera.RightVector, ich, flach * fall[2])
				local fehler = math.abs((w - fall[1] + 180) % 360 - 180)
				assert(fehler < 13, `Blick {blick}/{neigung}: {w} statt {fall[1]}`)
				assert(rollen ~= 0 or fehler < 0.1)
			end
		end
	end
end
assert(Naehe.winkel(V(1, 0, 0), ich, ich) == 0, "Genau übereinander darf nichts abstürzen")

-- Näher heißt stärker, schneller, lauter
local vorRing, vorHerz, vorPause, vorLaut = 0, 0, math.huge, 0
for d = 80, 0, -1 do
	local ring, herz = Naehe.ring(W, ich, ich + V(d, 0, 0)), Naehe.herz(W, ich, ich + V(d, 0, 0))
	local pause, laut = Naehe.schlag(W, herz)
	assert(ring >= vorRing and herz >= vorHerz and pause <= vorPause and laut >= vorLaut)
	assert((ring > 0) == (d < W.Ringweite) and (herz > 0) == (d < W.Herzweite), "Weite stimmt nicht: " .. d)
	assert(herz >= ring, "Erst klopft das Herz, dann kommt der Pfeil")
	vorRing, vorHerz, vorPause, vorLaut = ring, herz, pause, laut
end
assert(vorRing == 1 and vorHerz == 1)
assert(W.Herzweite > cfg.Reichweite + 15, "Das Herz soll klopfen, bevor er einen sehen kann")
assert(W.Ringweite >= cfg.Reichweite, "Der Pfeil soll da sein, sobald er einen sehen kann")
-- Andere Stockwerke: Büros 12 höher, Keller 14 tiefer. Auf Rampe und Treppe gilt er noch als nah
for _, hoch in { 12, 14, -12, -14, -26 } do
	assert(Naehe.ring(W, ich, ich + V(4, hoch, 0)) == 0, "Falscher Alarm durch die Decke")
	local herz = Naehe.herz(W, ich, ich + V(4, hoch, 0))
	assert(herz < 0.4)
end
assert(Naehe.ring(W, ich, ich + V(12, 5, 0)) == Naehe.ring(W, ich, ich + V(12, 0, 0)))

-- Der echte Bildschirm
local welt = require("./attrappe").neu()
local neu = welt.neu
local karte = neu("Model", { Name = "Fabrik" })
karte.DescendantAdded = { Connect = function() end }
karte.Parent = welt.workspace
welt.workspace.Terrain = neu("Terrain")
local kamera = neu("Camera", { CFrame = C.new(0, 4, 0), FieldOfView = 70 })
welt.workspace.CurrentCamera = kamera
for name, wert in { Phase = "Strom", Strom = false, Runde = 1, Solo = true } do
	karte:SetAttribute(name, wert)
end
for _, name in { "Steuerung", "Ereignis", "Duo", "Sprachwahl", "Rundenwahl" } do
	neu("RemoteEvent", { Name = name }).Parent = welt.shared
end
neu("Model", { Name = "Erscheinung" }).Parent = welt.shared
neu("Atmosphere", { Name = "Dunst", Density = 0.4, Haze = 1 }).Parent = welt.dienste.Lighting
neu("SoundGroup", { Name = "ChocoAlan", Volume = 0.5 }).Parent = welt.dienste.SoundService
local a = welt.spieler("A", 0, 0)
local gui = neu("PlayerGui")
gui.Parent = a
a.PlayerGui = gui
a.LocaleId = "de-de"
welt.dienste.Players.LocalPlayer = a
welt.ersetze("src/client/Film", {
	neu = function()
		return {
			laeuft = function()
				return false
			end,
		}
	end,
})
welt.shared:SetAttribute("Betriebsart", "Spiel")
a:SetAttribute("Angekommen", true)
welt.lade("src/client/init.client")
local ring = gui.Bild.Warnring
local herz = welt.dienste.SoundService.Herzschlag
local schlaege
local function laufe(dauer)
	schlaege = 0
	welt.laufe(dauer, function()
		welt.dienste.RunService.RenderStepped.feuere(0.03)
		schlaege += herz.IsPlaying and 1 or 0
		herz.IsPlaying = false
		return false
	end)
end
laufe(3)
assert(not ring.Visible and schlaege == 0, "Ohne Alan bleibt der Bildschirm leer")
local alan = neu("Model", { Name = "ChocoAlan" })
local wurzel = neu("Part", { CFrame = C.new(0, 3, -100), AssemblyLinearVelocity = V(0, 0, 0) })
wurzel.Parent = alan
alan.PrimaryPart = wurzel
alan.Parent = welt.workspace
local function stelle(x, y, z)
	wurzel.CFrame = C.new(x, y, z)
	laufe(5)
end
stelle(0, 3, -100)
assert(not ring.Visible and schlaege == 0)
stelle(0, 3, -50)
assert(not ring.Visible and schlaege >= 3 and herz.Volume >= W.Laut[1], "Das Herz klopft zuerst allein")
local langsam, leise = schlaege, herz.Volume
stelle(0, 3, -12)
assert(ring.Visible and math.abs(ring.Zeiger.Rotation) < 1, "Er steht vorn")
assert(schlaege > langsam * 1.5 and herz.Volume > leise)
local nahKraft = ring.Zeiger.Pfeil.TextTransparency
stelle(28, 3, 0)
assert(ring.Visible and math.abs(ring.Zeiger.Rotation - 90) < 1, "Er steht rechts")
assert(ring.Zeiger.Pfeil.TextTransparency > nahKraft, "Näher heißt kräftiger")
stelle(0, 3, 12)
assert(ring.Visible and math.abs(math.abs(ring.Zeiger.Rotation) - 180) < 1, "Er steht hinten")
stelle(0, 15, 6)
assert(not ring.Visible, "Er ist ein Stockwerk höher")
stelle(-10, 3, 0)
assert(ring.Visible and math.abs(ring.Zeiger.Rotation + 90) < 1)
-- Nie im Spind, als Statue, im Griff, nach der Runde oder über Tresor und Zettel
for _, name in { "Versteckt", "Statue", "Griff" } do
	a:SetAttribute(name, true)
	laufe(1)
	assert(not ring.Visible, name)
	assert(name ~= "Statue" or schlaege == 0, "Eine Statue hat kein Herz")
	a:SetAttribute(name, nil)
	laufe(1)
	assert(ring.Visible, name)
end
for _, name in { "Tresorfeld", "Zettelblatt" } do
	local fenster = gui.Nachtschicht[name]
	assert(fenster, name .. " heißt anders")
	fenster.Visible = true
	welt.dienste.RunService.RenderStepped.feuere(0.03)
	assert(not ring.Visible, name)
	fenster.Visible = false
end
karte:SetAttribute("Phase", "Sieg")
laufe(1)
assert(not ring.Visible and schlaege == 0)
karte:SetAttribute("Phase", "Strom")
laufe(1)
alan:Destroy()
laufe(1)
assert(
	not ring.Visible and schlaege == 0 and not gui.Bild.Puls.Seite.Visible,
	"Alan ist weg, der Bildschirm wieder leer"
)
print("Herz ab " .. W.Herzweite .. " und Pfeil ab " .. W.Ringweite .. " Studs, Richtung stimmt für jeden Blick.")
