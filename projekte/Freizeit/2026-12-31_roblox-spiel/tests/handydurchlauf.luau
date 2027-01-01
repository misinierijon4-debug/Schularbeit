-- In diesem Integrationstest entstehen die Spielerbefehle nur durch echte Touch-HUD-Handler.
local Attrappe = require("./attrappe")
local R = require("@lune/roblox")
local w = Attrappe.neu()
w.objekte["src/client/FindFirstChild"] = function()
	return nil
end
local inp = w.dienste.UserInputService
inp.KeyboardEnabled, inp.MouseEnabled, inp.TouchEnabled = false, false, true
inp.InputChanged = w.signal()
local ich = w.spieler("Solo", 0, 0)
ich.UserId = 14
ich:SetAttribute("Sprache", "fr")
w.dienste.Players.LocalPlayer = ich
local gui = w.neu("PlayerGui", { Name = "PlayerGui" })
gui.Parent = ich
local rx = w.neu("RemoteEvent", { Name = "Nachsitzen" })
rx.Parent = w.shared
local karte = w.neu("Model", { Name = "Nachsitzen" })
local gewonnen
local srv = w.lade("src/server/Nachsitzen/Start").neu({
	karte = karte,
	remote = {
		FireClient = function(_, p, paket)
			if p == ich then
				rx.OnClientEvent.feuere(paket)
			end
		end,
	},
	spielerListe = function()
		return { ich }
	end,
	uhr = function()
		return w.zeit
	end,
	geschafft = function(_, gut)
		gewonnen = gut
	end,
	sammler = function(tag)
		if tag == "Tafel" or tag == "SpielerStart" or tag == "Riegel" then
			return { { Position = R.Vector3.new(0, 3, 0) } }
		end
		return {}
	end,
})
local hud = w.lade("src/client/Nachsitzen/Start").start(karte)
srv.starteRunde()
local gesehen = 0
local function senden()
	gesehen += 1
	assert(gesehen == #w.befehle, "Kein eindeutiger Touch-Befehl")
	local p = w.befehle[gesehen].name
	assert(
		srv.empfange(ich, p),
		"Server lehnte Touch-Befehl ab: " .. p.art .. " in " .. tostring(karte:GetAttribute("Phase"))
	)
end
local function warten(sek)
	w.laufe(sek)
	srv.schritt(0.03)
	w.laufe(0.26)
end
local formen = w.lade("src/shared/Kunststunde/Formen")
local extra = w.lade("src/shared/Nachsitzen/Erkennen")
local function zeichnen(form)
	warten(1.1)
	assert(hud.Aktion.Visible)
	hud.Aktion.Activated.feuere()
	assert(hud.MalAuswahl.Visible)
	hud.MalAuswahl.Zeichnen.Activated.feuere()
	local t = hud.MalTafel
	assert(t.Visible)
	local f = t.Zeichenfeld
	f.werte.AbsoluteSize = R.Vector2.new(300, 200)
	f.werte.AbsolutePosition = R.Vector2.new(10, 20)
	for _, s in (formen.vorlagen[form] or extra.VORLAGEN_EXTRA[form])[1] do
		local finger = { UserInputType = R.Enum.UserInputType.Touch }
		for i, p in s do
			finger.Position = R.Vector3.new(10 + 200 * p[1], 20 + 200 * p[2], 0)
			if i == 1 then
				f.InputBegan.feuere(finger)
			else
				inp.InputChanged.feuere(finger)
			end
		end
		inp.InputEnded.feuere(finger)
	end
	t.Abgeben.Activated.feuere()
	local paket = w.befehle[#w.befehle].name.striche
	assert(extra.erkenne(paket) == form, form .. " ging bei der Übertragung verloren")
	senden()
end
local function neueStunde(phase)
	assert(karte:GetAttribute("Phase") == "Pause")
	warten(41)
	assert(karte:GetAttribute("Phase") == phase, "Erwartete " .. phase)
end
for _, form in { "Sonne", "Tuer", "Strichmann" } do
	zeichnen(form)
end
neueStunde("Mathe")
for _, form in { "Sonne", "Auge", "Schluessel" } do
	zeichnen(form)
end
neueStunde("Musik")
for _ = 1, 3 do
	warten(2)
	hud.Aktion.Activated.feuere()
	senden()
end
neueStunde("Sport")
for _ = 1, 3 do
	zeichnen("Bruecke")
end
warten(1)
hud.Aktion.Activated.feuere()
senden()
assert(karte:GetAttribute("Phase") == "Gesicht")
for _, seite in { "Links", "Rechts" } do
	assert(hud.GesichtEnde.Visible and ich:GetAttribute("GesichtSeite") == seite)
	hud.GesichtEnde.Hoch.Activated.feuere()
	senden()
end
assert(gewonnen and karte:GetAttribute("Phase") == "Ende")
assert(gesehen == 15)
print(
	"Touch ohne Tastatur: 4 Schulstunden + gutes Ende direkt per HUD; 15 akzeptierte Befehle. Simulierte Roblox-Welt."
)

local k = Attrappe.neu()
k.objekte["src/client/FindFirstChild"] = function()
	return nil
end
k.objekte["src/shared/FindFirstChild"] = function()
	return nil
end
local ku = k.dienste.UserInputService
ku.TouchEnabled, ku.MouseEnabled, ku.KeyboardEnabled = true, false, false
local ichK, cousin = k.spieler("Ich", 0, 0), k.spieler("Cousin", 2, 0)
ichK.UserId, cousin.UserId = 22, 24
ichK:SetAttribute("Sprache", "fr")
k.dienste.Players.LocalPlayer = ichK
k.neu("PlayerGui", { Name = "PlayerGui" }).Parent = ichK
local kr = k.neu("RemoteEvent", { Name = "Kirmes" })
kr.Parent = k.shared
local platz = k.neu("Model", { Name = "Kirmes" })
local ks = k.lade("src/server/Kirmes/Start").neu({
	karte = platz,
	remote = {
		FireClient = function(_, p, d)
			if p == ichK then
				kr.OnClientEvent.feuere(d)
			end
		end,
	},
	spielerListe = function()
		return { ichK, cousin }
	end,
	uhr = function()
		return k.zeit
	end,
	geschafft = function() end,
	sammler = function()
		return {}
	end,
})
local kHud = k.lade("src/client/Kirmes/Start").start(platz)
ks.starteEinlass()
ks.starteFinale()
k.laufe(8)
assert(ks.fange(cousin))
ichK.Character.PrimaryPart.CFrame = cousin.Character.PrimaryPart.CFrame * R.CFrame.new(2, 0, 0)
k.laufe(0.35)
assert(kHud.Aktion.Visible and kHud.Aktion.Text == "Retirer le masque (3 s)")
kHud.Aktion.Activated.feuere()
assert(k.befehle[1].name.art == "Befreien" and ks.empfange(ichK, k.befehle[1].name))
k.laufe(2.8)
ks.schritt(0.03)
assert(cousin:GetAttribute("Gefangen"))
k.laufe(0.4)
ks.schritt(0.03)
assert(not cousin:GetAttribute("Gefangen"), "Duo-Rettung aus HUD nicht abgeschlossen")
print("Kirmes: französische Touch-Aktion erreicht den Server; Cousin erst nach drei Sekunden befreit.")
