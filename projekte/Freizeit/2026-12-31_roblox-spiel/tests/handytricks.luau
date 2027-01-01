-- Ein zweites vorzeitiges Tippen darf Hasan seinen echten zweiten Trick nicht nehmen.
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
local p, freund = w.spieler("Lokal", 0, 0), w.spieler("Freund", 0, 0)
p.UserId, freund.UserId = 11, 22
p:SetAttribute("Sprache", "fr")
w.dienste.Players.LocalPlayer = p
w.neu("PlayerGui", { Name = "PlayerGui" }).Parent = p
local rx = w.neu("RemoteEvent", { Name = "Kirmes" })
rx.Parent = w.shared
local karte = w.neu("Model", { Name = "Kirmes" })
karte.Parent = w.workspace
local srv = w.lade("src/server/Kirmes/Start").neu({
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
	sammler = function()
		return {}
	end,
	saat = 1001,
	erstFahrt = "Budengasse",
})
local regler = w.lade("src/shared/Kirmes/Regeln")
local hud = w.lade("src/client/Kirmes/Start").start(karte)
srv.starteAkt(1)
w.laufe(20)
srv.loeseTauschAus(p.UserId)
w.laufe(1)
assert(srv.empfange(p, { art = "TauschWahl", annehmen = true }))
w.laufe(5)
srv.beendeTausch()
assert(hud.Tricks.Visible and srv.regeln().zustand().tricksUebrig == 2)
-- Server sperrt den ersten Versuch nach einer anderen Aktion für 0,3s.
local ort = regler.FAHRT_NACH_ID.Budengasse.ort
p.Character.PrimaryPart.CFrame = r.CFrame.new(ort[1], ort[2], ort[3])
assert(srv.empfange(p, { art = "FahrtAktion", stoeren = false }))
local knopf = hud.Tricks.LichtAus
knopf.Activated.feuere()
assert(#w.befehle == 1 and not srv.empfange(p, w.befehle[1].name), "Erstes Tippen sollte vom Server gesperrt sein")
assert(hud.Tricks.Visible and srv.regeln().zustand().tricksUebrig == 2)
w.laufe(2)
knopf.Activated.feuere()
assert(#w.befehle == 2 and srv.empfange(p, w.befehle[2].name))
assert(
	hud.Tricks.Visible and srv.regeln().zustand().tricksUebrig == 1,
	"Abgewiesene Aktion hat Trick vom HUD abgezogen."
)
hud.Tricks.Pappfigur.Activated.feuere()
assert(#w.befehle == 2, "Touch während der Sperrzeit soll keinen falschen zweiten Befehl senden.")
w.laufe(regler.DAUER.TrickSperre + 0.3)
hud.Tricks.Pappfigur.Activated.feuere()
assert(#w.befehle == 3 and srv.empfange(p, w.befehle[3].name))
w.laufe(0.3)
assert(srv.regeln().zustand().tricksUebrig == 0 and not hud.Tricks.Visible)
local finger, zweiter = { UserInputType = r.Enum.UserInputType.Touch }, { UserInputType = r.Enum.UserInputType.Touch }
hud.Rennen.InputBegan.feuere(finger)
hud.Rennen.InputBegan.feuere(zweiter)
input.InputEnded.feuere(finger)
assert(p:GetAttribute("KirmesRennt") == false, "Zweiter Kontakt hat den ersten Sprintfinger überschrieben")
hud.Rennen.InputBegan.feuere(finger)
input.WindowFocusReleased.feuere()
assert(p:GetAttribute("KirmesRennt") == false, "Sprint bleibt beim Wechseln der App hängen")
print(
	"Kirmes: abgewiesener Trick verbraucht keinen, Sperrzeit sendet nicht, 2 bestätigte Tricks möglich, mehrfingeriger Sprint und Fokusverlust geprüft."
)
