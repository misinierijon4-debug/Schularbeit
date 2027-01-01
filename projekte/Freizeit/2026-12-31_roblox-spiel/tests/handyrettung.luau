-- Die kooperative Kreide-Rettung aus dem tatsächlichen Handy-HUD: auch ohne Tastatur erreichbar.
local Attrappe = require("./attrappe")
local r = require("@lune/roblox")
local w = Attrappe.neu()
w.objekte["src/client/FindFirstChild"] = function()
	return nil
end
local inp = w.dienste.UserInputService
inp.KeyboardEnabled, inp.MouseEnabled, inp.TouchEnabled = false, false, true
inp.InputChanged = w.signal()
local ich, freund = w.spieler("Ich", 30, 0), w.spieler("Freund", 0, 0)
ich.UserId, freund.UserId = 12, 14
ich:SetAttribute("Sprache", "fr")
w.dienste.Players.LocalPlayer = ich
w.neu("PlayerGui", { Name = "PlayerGui" }).Parent = ich
local rx = w.neu("RemoteEvent", { Name = "Nachsitzen" })
rx.Parent = w.shared
local karte = w.neu("Model", { Name = "Nachsitzen" })
karte.Parent = w.workspace
local tafel = w.neu("Part", { Name = "Tafel", Position = r.Vector3.new(0, 3, 0) }, { "Tafel" })
tafel.Parent = karte
local falsch = w.neu("Part", { Name = "AndereTafel", Position = r.Vector3.new(30, 3, 0) }, { "Tafel" })
falsch.Parent = w.workspace
local srv = w.lade("src/server/Nachsitzen/Start").neu({
	karte = karte,
	remote = {
		FireClient = function(_, p, d)
			if p == ich then
				rx.OnClientEvent.feuere(d)
			end
		end,
	},
	spielerListe = function()
		return { ich, freund }
	end,
	uhr = function()
		return w.zeit
	end,
	geschafft = function() end,
	sammler = function(tag)
		return tag == "Tafel" and { tafel } or {}
	end,
})
local hud = w.lade("src/client/Nachsitzen/Start").start(karte)
-- Benutzer ist ohne Rettungsaktion, bevor ein anderer Spieler gefangen wird.
assert(not hud.Rettung.Visible)
assert(srv.fange(freund), "Kein Gefangener zum Rettungstest")
w.laufe(0.25)
assert(hud.Rettung.Visible and hud.Rettung.Text == "Au tableau")
hud.Rettung.Activated.feuere()
assert(
	#w.befehle == 0 and hud.Meldung.Text == "Rapproche-toi du tableau.",
	"Entfernte Tafel darf keine Rettung auslösen."
)
ich.Character.PrimaryPart.CFrame = r.CFrame.new(2, 3, 0)
w.laufe(0.25)
assert(hud.Rettung.Text == "Libère ton ami (3 s)")
hud.Rettung.Activated.feuere()
hud.Rettung.Activated.feuere()
assert(#w.befehle == 1)
local cmd = w.befehle[1].name
assert(cmd.art == "Freiwischen" and cmd.zielId == 14 and srv.empfange(ich, cmd))
w.laufe(0.25)
assert(hud.Rettung.Text == "Reste au tableau !")
w.laufe(2.4)
srv.schritt(0.03)
assert(freund:GetAttribute("Gefangen"))
w.laufe(0.6)
srv.schritt(0.03)
w.laufe(0.25)
assert(not freund:GetAttribute("Gefangen") and not hud.Rettung.Visible)
freund:SetAttribute("Gefangen", true)
w.laufe(0.25)
hud.Aktion.Activated.feuere()
w.laufe(0.25)
assert(hud.MalAuswahl.Visible and not hud.Rettung.Visible)
hud.Rettung.Activated.feuere()
assert(#w.befehle == 1, "Rettung unter Malfläche löst aus")
hud.MalAuswahl.Zu.Activated.feuere()
karte:SetAttribute("Phase", "Gesicht")
w.laufe(0.25)
assert(not hud.Rettung.Visible, "Rettung bleibt im Gesichtsfinale")
print(
	"Nachsitzen: echte FR-Touch-Rettung erkennt Tafelnähe, sendet einmal, befreit den Freund und räumt den Knopf ab."
)
