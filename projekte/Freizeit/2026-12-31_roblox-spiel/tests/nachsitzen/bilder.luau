-- Stellt Augenblicke aus Nacht 3 für Bilder zusammen, mit der ganzen Karte. Kein Test, läuft nicht in pruefen.sh.
-- Start: lune run tests/nachsitzen/bilder <Ordner>, danach karte/ansicht.py <name>.json <name>.png $(cat <name>.auge) und karte/kunststunde/bildschirm.py
local process = require("@lune/process")
local r = require("@lune/roblox")
local Welt = require("./welt")
local ordner = process.args[1]
local V = r.Vector3.new
local s = Welt.neu({ "Eins", "Zwei" }, { handy = true, voll = true })
s.client()
local p, q, map = s.leute[1], s.leute[2], s.map
local kamera = s.welt.workspace.CurrentCamera
local function bild(name)
	s.ausgeben(`{ordner}/{name}.json`)
	s.h.speichere(`{ordner}/{name}.schirm.json`)
end
local function schau(ziel)
	kamera.CameraType = r.Enum.CameraType.Custom
	kamera.CFrame = r.CFrame.lookAt(s.ort(p) + V(0, 1.6, 0), ziel)
end
s.laufe(43)
bild("film")
s.remote.OnServerEvent.feuere(p, "Weiter")
s.remote.OnServerEvent.feuere(q, "Weiter")
s.warteAuf("Stunde", 3)
s.setze(p, V(-46, 3.2, 13), V(0, 0, 1))
schau(V(-52, 5, 31))
s.laufe(1)
bild("kunst")
-- Direkt in den Flur, ohne die Stunde zu spielen
map:SetAttribute("Phase", "Mathe")
local mathe = s.spiel.mathe
s.setze(p, V(-26, 21.2, 20), V(0, 0, -1))
s.setze(q, V(26, 21.2, 20), V(0, 0, -1))
mathe.start()
local function laufe(t)
	s.laufe(t, function()
		mathe.schritt()
	end)
end
laufe(1)
for nr = 1, 8 do
	if s.bildfalsch(nr) then
		local cf = s.Weg.TAFELN[nr]
		s.setze(p, s.Weg.davor(nr) + cf.LookVector * -1 + V(0, 3.2, 0), -cf.LookVector)
		schau(cf.Position)
		laufe(0.1)
		bild("rolltafel")
	end
end
-- Roan kommt den Flur entlang
local R = map
mathe.an = false
R:SetAttribute("RVon", V(-28, 18, -25))
R:SetAttribute("RNach", V(-28, 18, 25))
R:SetAttribute("RTempo", 5.5)
R:SetAttribute("RZustand", "Streife")
R:SetAttribute("RSeit", s.welt.zeit - 4)
R:SetAttribute("RZustandSeit", s.welt.zeit - 4)
s.setze(p, V(-27, 21.2, 14), V(0, 0, -1))
schau(V(-28, 22, -5))
s.laufe(1)
bild("roan")
R:SetAttribute("RTempo", 13.4)
R:SetAttribute("RZustand", "Jagd")
R:SetAttribute("Gejagt", "Eins")
R:SetAttribute("RZustandSeit", s.welt.zeit)
R:SetAttribute("RSeit", s.welt.zeit - 1)
s.laufe(0.9)
bild("jagd")
R:SetAttribute("Gejagt", nil)
mathe.an = true
-- Strafe in der Kreidewelt
mathe.roan.schritt = function() end
p:SetAttribute("Straft", true)
p:SetAttribute("Welt", "Kreide")
s.laufe(1, function()
	-- Die Kunststunde auf dem Server läuft hier noch und holte ihn sonst zurück
	s.setze(p, V(15, s.Kunst.Kreidewelt.Y + 3, 0), V(1, 0, 0))
end)
s.setze(p, V(15, s.Kunst.Kreidewelt.Y + 3, 0), V(1, 0, 0))
bild("strafe")
