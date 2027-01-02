local process = require("@lune/process")
local r = require("@lune/roblox")
local sprache, ordner = process.args[1], process.args[2]
local s = require("./welt").neu({ "A", "B" }, { handy = true, sprache = sprache })
local p = s.leute[1]
local gui = s.h.gui.Kirmes
local V = r.Vector3.new
local function bild(name)
	s.h.pruefeKnoepfe(gui)
	if ordner then
		require("./bild").speichere(s, ordner .. "/" .. sprache .. name .. ".json")
	end
end
local kamera = s.welt.workspace.CurrentCamera
local function schau(pos, hin)
	s.setze(p, pos, hin)
	kamera.CFrame = p.Character.PrimaryPart.CFrame * r.CFrame.new(0, 1.5, 0)
end
local finger = { UserInputType = r.Enum.UserInputType.Touch }
local function los()
	s.welt.dienste.UserInputService.InputEnded.feuere(finger)
end
s.laufe(1.2)
assert(s.a("Phase") == "Ankunft" and not gui.Aktion.Visible and s.welt.workspace.KirmesFilm, "Film fehlt")
s.start()
s.laufe(0.2)
assert(not s.welt.workspace.KirmesFilm, "Film liegt über der Runde")
schau(V(0, 3, 52), V(0, 0, -1))
s.laufe(2)
assert(not gui.Aktion.Visible and gui.Lampe.Visible and gui.Satz.Text == "")
bild("Ankunft")
gui.Lampe.Activated.feuere()
s.laufe(0.3)
assert(not p:GetAttribute("Lampe") and not gui.Lampe.Form3.Visible)
gui.Lampe.Activated.feuere()
s.laufe(9.1)
assert(gui.Satz.Text == "")
s.laufe(0.6)
assert(gui.Satz.Text == (sprache == "fr" and "Lance le carrousel." or "Dreh das Karussell an."))
s.laufe(1.8)
schau(V(0, 3, 20), V(0, 0, -1))
s.laufe(0.3)
assert(gui.Aktion.Visible and gui.Aktion.Text == (sprache == "fr" and "Maintiens · Tourner" or "Halten · Kurbeln"))
local vorher = s.karte.Karussell.KarussellScheibe.Pferd_1.Platz.Position
gui.Aktion.InputBegan.feuere(finger)
s.laufe(1.2)
assert(s.a("Stand") > 0 and (vorher - s.karte.Karussell.KarussellScheibe.Pferd_1.Platz.Position).Magnitude > 2)
assert(gui.Satz.Text == "")
bild("Kurbel")
los()
s.laufe(0.3)
assert(not s.a("Kurbelt"))
schau(V(0, 3, 20), V(0, 0, -1))
s.setze(s.leute[2], V(0, 3, 17.9), V(0, 0, 1))
local gefangen = s.laufe(55, function()
	if s.welt.zeit - s.a("Beginn") < 45 then
		assert(gui.Satz.Text == "")
	end
	return p:GetAttribute("Gefangen")
end)
assert(gefangen)
s.laufe(1)
assert(gui.Aktion.Visible and not gui.Lampe.Visible and gui.Aktion.Text == (sprache == "fr" and "Sonner" or "Glocke"))
bild("Maske")
gui.Aktion.InputBegan.feuere(finger)
s.laufe(0.25)
los()
assert(s.laufe(14, function()
	return s.a("Phase") == "Ende"
end))
s.laufe(3.2)
bild("Ende")
assert(gui.Nochmal.Visible and not gui.Aktion.Visible and gui.Satz.Text ~= "")
gui.Nochmal.Activated.feuere()
s.laufe(0.8)
assert(s.a("Phase") == "Ankunft" and s.a("Runde") == 2 and not gui.Nochmal.Visible)
print("Handy: Intro, Licht, Halten und Loslassen, Maske, Glocke, Ende, Neustart", sprache)
