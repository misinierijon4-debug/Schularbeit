-- Revisionsschutz: Vorlagen, Taschenlampe, Rennen, Tafel-Prompt und die Intro-Kamerafahrt aus Revision 24.
local w = require("./attrappe").neu()
local r = require("@lune/roblox")
w.objekte["src/client/FindFirstChild"] = function()
	return nil
end
local input = w.dienste.UserInputService
input.TouchEnabled, input.MouseEnabled, input.KeyboardEnabled = true, false, false
input.InputChanged = w.signal()
local me = w.spieler("Kind", 0, 0)
me.UserId = 61
me:SetAttribute("Sprache", "fr")
me:SetAttribute("Welt", "Schule")
w.dienste.Players.LocalPlayer = me
local gui = w.neu("PlayerGui", { Name = "PlayerGui" })
gui.Parent = me
local rx = w.neu("RemoteEvent", { Name = "Nachsitzen" })
rx.Parent = w.shared
local schule = w.neu("Model", { Name = "Nachsitzen" })
schule:SetAttribute("Phase", "Kunst")
local cam = w.neu("Camera", { CameraType = r.Enum.CameraType.Custom, CFrame = r.CFrame.new(2, 3, 4) })
w.workspace.CurrentCamera = cam
local hud = w.lade("src/client/Nachsitzen/Start").start(schule)
local erkennen = w.lade("src/shared/Nachsitzen/Erkennen")

for n, form in { "Sonne", "Tuer", "Strichmann", "Bruecke", "Leiter", "Schluessel", "Auge" } do
	rx.OnClientEvent.feuere({ art = "TafelOeffnen" })
	assert(hud.MalAuswahl.Visible and not hud.MalTafel.Visible)
	hud.MalAuswahl[form].Activated.feuere()
	local paket = w.befehle[n].name
	local ok, anzahl = erkennen.pruefeStriche(paket.striche)
	assert(ok and anzahl <= 64 and not paket.pflicht and erkennen.erkenne(paket.striche) == form, "Vorlage: " .. form)
end
hud.Lampe.Activated.feuere()
assert(me:GetAttribute("SchuleLampeAn") == false)
hud.Lampe.Activated.feuere()
assert(me:GetAttribute("SchuleLampeAn") == true)
local finger = { UserInputType = r.Enum.UserInputType.Touch }
hud.Rennen.InputBegan.feuere(finger)
assert(me:GetAttribute("SchuleRennt") == true)
input.InputEnded.feuere({})
assert(me:GetAttribute("SchuleRennt") == true, "Zweiter Finger stoppt das Rennen")
input.InputEnded.feuere(finger)
assert(me:GetAttribute("SchuleRennt") == false)

schule:SetAttribute("FilmName", "Intro")
schule:SetAttribute("FilmStart", w.zeit)
schule:SetAttribute("FilmDauer", 8)
w.laufe(0.1)
w.dienste.RunService.RenderStepped.feuere()
assert(me:GetAttribute("FilmLaeuft") and not hud.Enabled)
assert(cam.CameraType == r.Enum.CameraType.Scriptable and gui.NachsitzenKino.Enabled)
gui.NachsitzenKino.Ueberspringen.Activated.feuere()
assert(not me:GetAttribute("FilmLaeuft") and hud.Enabled and cam.CameraType == r.Enum.CameraType.Custom)
schule:SetAttribute("FilmName", "Kunst")
schule:SetAttribute("FilmDauer", 4)
schule:SetAttribute("FilmStart", w.zeit)
w.laufe(0.1)
w.dienste.RunService.RenderStepped.feuere()
assert(me:GetAttribute("FilmLaeuft"))
w.laufe(4.2)
w.dienste.RunService.RenderStepped.feuere()
assert(not me:GetAttribute("FilmLaeuft") and hud.Enabled and cam.CameraType == r.Enum.CameraType.Custom)
print(
	"Revision24: 7 schnelle Vorlagen, Tafel-Prompt, 2-Finger-Rennknopf, Lampe, Intro-Skip und natürliche Filmkamera-Freigabe geprüft."
)
