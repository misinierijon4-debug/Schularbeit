-- Client + Server der dokumentierten Kreidewelt: eine freiwillige Reise auf dem Handy.
local Attrappe = require("./attrappe")
local r = require("@lune/roblox")
local w = Attrappe.neu()
w.objekte["src/client/FindFirstChild"] = function()
	return nil
end
local input = w.dienste.UserInputService
input.TouchEnabled, input.MouseEnabled, input.KeyboardEnabled = true, false, false
input.InputChanged = w.signal()
input.WindowFocusReleased = w.signal()
local p, freund = w.spieler("Ich", 0, 0), w.spieler("Freund", 0, 0)
p.UserId, freund.UserId = 12, 14
p:SetAttribute("Sprache", "fr")
w.dienste.Players.LocalPlayer = p
w.neu("PlayerGui", { Name = "PlayerGui" }).Parent = p
local rx = w.neu("RemoteEvent", { Name = "Nachsitzen" })
rx.Parent = w.shared
local karte = w.neu("Model", { Name = "Nachsitzen" })
karte.Parent = w.workspace
local function marke(tag, ort, attr)
	local m = w.neu("Part", { Name = tag, Position = ort }, { tag })
	m.Parent = karte
	for k, v in attr or {} do
		m:SetAttribute(k, v)
	end
	return m
end
local tafel = marke("Tafel", r.Vector3.new(0, 3, 0), { Raum = "Klassenzimmer 1a" })
local tuer = marke("Maltuer", r.Vector3.new(6, 4, 0), { Raum = "Klassenzimmer 1a" })
-- Das Blickfeld der realen Maltür zeigt von der Wand in das Zimmer.
tuer.CFrame = r.CFrame.lookAt(tuer.Position, r.Vector3.new(0, 4, 0))
local andere = marke("Maltuer", r.Vector3.new(30, 4, 0), { Raum = "Anderes Zimmer" })
local start = marke("SpielerStart", r.Vector3.new(0, 0, 0))
local eingang = marke("Kreideort", r.Vector3.new(-68, -117, 0), { Abschnitt = 1, Platz = 1 })
local mitte = marke("Kreideort", r.Vector3.new(0, -117, 0), { Abschnitt = 3, Platz = 1 })
local ausgang = marke("Kreideort", r.Vector3.new(69, -117, 0), { Abschnitt = 6, Platz = 2 })
local srv = w.lade("src/server/Nachsitzen/Start").neu({
	karte = karte,
	remote = {
		FireClient = function(_, wer, d)
			if wer == p then
				rx.OnClientEvent.feuere(d)
			end
		end,
	},
	spielerListe = function()
		return { p, freund }
	end,
	uhr = function()
		return w.zeit
	end,
	geschafft = function() end,
	sammler = function(tag)
		return ({
			Tafel = { tafel },
			Maltuer = { tuer, andere },
			SpielerStart = { start },
			Kreideort = { eingang, mitte, ausgang },
		})[tag] or {}
	end,
})
local kamera = w.neu("Camera", { CameraType = r.Enum.CameraType.Custom, CFrame = r.CFrame.new() })
w.workspace.CurrentCamera = kamera
srv.starteRunde()
local hud = w.lade("src/client/Nachsitzen/Start").start(karte)
local function warten(sek)
	w.laufe(sek or 0.6)
	w.dienste.RunService.RenderStepped.feuere()
end
warten()
assert(hud.WeltAktion.Visible and hud.WeltAktion.Text == "Dessine d'abord une porte")
hud.WeltAktion.Activated.feuere()
assert(#w.befehle == 0 and hud.Meldung.Text == "Dessine une porte au tableau.")
-- Der echte Tür-Knopfdruck malt eine Tür. Nur die Marke im richtigen Raum öffnet sich.
hud.Aktion.Activated.feuere()
hud.MalAuswahl.Tuer.Activated.feuere()
assert(srv.empfange(p, w.befehle[1].name))
assert(tuer:GetAttribute("KreideTuerOffen") == true and andere:GetAttribute("KreideTuerOffen") ~= true)
warten(1.2)
p.Character.PrimaryPart.CFrame = r.CFrame.new(9, 3, 0) -- hinter der dünnen Wand
warten()
assert(not hud.WeltAktion.Visible, "Maltür öffnet von der Rückseite")
hud.WeltAktion.Activated.feuere()
assert(#w.befehle == 1)
p.Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, 0)
warten()
assert(hud.WeltAktion.Text == "Dans le monde de craie")
hud.WeltAktion.Activated.feuere()
assert(w.befehle[2].name.welt == "Kreide" and srv.empfange(p, w.befehle[2].name))
warten()
assert(p:GetAttribute("Welt") == "Kreide" and (p.Character.PrimaryPart.Position - eingang.Position).Magnitude < 12)
assert(kamera.CameraType == r.Enum.CameraType.Scriptable and not hud.Aktion.Visible)
assert(hud.WeltAktion.Text == "Retour à l'école")
p.Character.PrimaryPart.CFrame = r.CFrame.new(mitte.Position)
warten()
assert(not hud.WeltAktion.Visible, "Eine beliebige Kreidemarke ist keine Tür")
hud.WeltAktion.Activated.feuere()
assert(#w.befehle == 2)
-- Der Mitspieler baut an der Tafel eine Brücke, der Besucher schiebt das Ding am Ende hinaus.
local formen = w.lade("src/shared/Kunststunde/Formen")
assert(srv.empfange(freund, { art = "Malen", striche = formen.vorlagen.Bruecke[1] }))
assert(karte:GetAttribute("KreideBruecke") == true)
p.Character.PrimaryPart.CFrame = r.CFrame.new(ausgang.Position)
warten()
assert(hud.WeltAktion.Text == "Fais sortir l'objet")
hud.WeltAktion.Activated.feuere()
assert(w.befehle[3].name.art == "SchiebeDing" and srv.empfange(p, w.befehle[3].name))
warten()
assert(karte:GetAttribute("KreideDingDraussen") == true and hud.WeltAktion.Text == "Retour à l'école")
hud.WeltAktion.Activated.feuere()
assert(w.befehle[4].name.welt == "Schule" and srv.empfange(p, w.befehle[4].name))
warten()
assert(p:GetAttribute("Welt") == "Schule" and kamera.CameraType == r.Enum.CameraType.Custom)
-- Gefangen mitten in einer Zeichnung: alte Vorlage verschwindet, kein Durchmarsch aus der Rettungsmechanik.
hud.Aktion.Activated.feuere()
assert(hud.MalAuswahl.Visible)
assert(srv.fange(p))
warten()
assert(not hud.MalAuswahl.Visible and not hud.MalTafel.Visible and not hud.Aktion.Visible)
p.Character.PrimaryPart.CFrame = r.CFrame.new(ausgang.Position)
warten()
assert(not hud.WeltAktion.Visible)
hud.WeltAktion.Activated.feuere()
assert(#w.befehle == 4)
print(
	"Kreidewelt: echte FR-Touch-Tür, Brücke mit Freund, Ding hinausschieben, Rückkehr, Kamera & kein Umgehen der Rettung."
)
