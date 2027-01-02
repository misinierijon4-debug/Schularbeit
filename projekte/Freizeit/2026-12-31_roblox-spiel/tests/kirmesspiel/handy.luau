-- Eine ganze Nacht mit dem echten Handy-Teil: Film, Jagd, Karte, Wurfbude, Gefangen, Flucht, Ende und zweite Runde.
-- Spielt Testspieler gegen Hasan und sieht in jedem Bild nach, ob Kamera, Knöpfe und Hasan stimmen.
-- Start: lune run tests/kirmesspiel/handy <de|fr> [Ordner für Bilder]
local args = require("@lune/process").args
local r = require("@lune/roblox")
local Welt = require("./welt")
local Spieler = require("./spieler")
local V = r.Vector3.new
local sprache, ordner = args[1] or "de", args[2]
math.randomseed(11)
local s = Welt.neu({ "A", "B" }, { handy = true, sprache = sprache })
local a, b = s.leute[1], s.leute[2]
a.UserId, b.UserId = 1, 2
local kamera = s.welt.workspace.CurrentCamera
s.laufe(1.2)
assert(s.a("Phase") == "Ankunft" and s.welt.workspace.KirmesFilm, "Film fehlt")
s.start()
s.laufe(0.2)
assert(not s.welt.workspace.KirmesFilm, "Film liegt über der Runde")
local z = Welt.zufall(3)
local bots = { Spieler.neu(s, a, "gut", z), Spieler.neu(s, b, "gut", z) }
local gesehen, vor = {}, s.welt.zeit
local hasan = s.welt.workspace.Hasan
local figuren = {}
for _, f in s.runde.figuren do
	figuren[f.nr] = f.teil
end
local weg = 0
local function bild(name)
	if gesehen[name] then
		return
	end
	gesehen[name] = s.welt.zeit
	for _, gui in s.h.gui:GetChildren() do
		if gui.ClassName == "ScreenGui" then
			s.h.pruefeKnoepfe(gui)
			if ordner and gui.Name ~= "Nachtblick" then
				require("./bild").speichere(s, `{ordner}/{sprache}{name}.json`)
			end
		end
	end
end
local fertig = s.laufe(540, function()
	local t = s.welt.zeit
	if t > vor then
		for _, bot in bots do
			bot.schritt(t - vor)
		end
	end
	vor = t
	local phase = s.a("Phase")
	if phase == "Ende" then
		return true
	end
	-- Was man sieht, passt zu dem, was der Server sagt
	local lage = hasan:GetAttribute("Lage")
	local fehler = (hasan.PrimaryPart.Position - lage.Position).Magnitude
	weg = fehler > 4 and weg + 1 or 0
	assert(weg < 12, "Hasan steht auf dem Handy woanders")
	local subjekt = kamera.CameraSubject
	if kamera.CameraType == r.Enum.CameraType.Scriptable then
		bild("Fang")
	elseif a:GetAttribute("Gefangen") then
		local f = figuren[a:GetAttribute("Figur")]
		if subjekt and subjekt.Name == "Fremdblick" then
			assert((subjekt.Position - f.Position).Magnitude < 7, "Auge nicht an der Pappfigur")
			bild("Gefangen")
		end
	elseif a:GetAttribute("Versteckt") then
		bild("Versteck")
	else
		if gesehen.Gefangen and subjekt and not a:GetAttribute("Draussen") then
			gesehen.frei = gesehen.frei or t
		end
		if a:GetAttribute("Karte") then
			bild("Karte")
		elseif a:GetAttribute("AmStand") then
			bild("Bude")
		elseif phase == "Flucht" then
			bild(s.a("TorSeit") and "Tor" or "Flucht")
		end
	end
	return false
end)
assert(fertig, "Runde endet nicht")
s.laufe(3.4)
assert(kamera.CameraType ~= r.Enum.CameraType.Scriptable, "Kamera hängt")
assert(not kamera.CameraSubject or kamera.CameraSubject.Name ~= "Fremdblick", "Auge hängt")
assert(hasan:GetAttribute("Da") and hasan:GetAttribute("Zustand") == "Beifall", "Kein Abschied")
bild("Ende")
for _, name in { "Fang", "Gefangen", "Karte", "Bude", "Flucht", "Tor", "frei" } do
	assert(gesehen[name], "Nicht vorgekommen: " .. name)
end
s.sage(b, "Nochmal")
s.laufe(0.8)
assert(s.a("Phase") == "Ankunft" and s.a("Runde") == 2 and s.a("TorSeit") == nil)
s.start()
s.laufe(3)
assert(s.a("Phase") == "Nacht" and not a:GetAttribute("Draussen"))
print(`Handy: ganze Nacht, alle Ansichten in Ordnung, zweite Runde läuft ({sprache})`)
