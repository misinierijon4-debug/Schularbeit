-- Wechsel der App kann InputEnded unterbrechen. Fingerbesitz darf danach keine Aktion blockieren.
local r = require("@lune/roblox")
local Attrappe = require("./attrappe")
local function vorbereiten()
	local w = Attrappe.neu()
	w.objekte["src/client/FindFirstChild"] = function()
		return nil
	end
	local inp = w.dienste.UserInputService
	inp.TouchEnabled, inp.MouseEnabled, inp.KeyboardEnabled = true, false, false
	inp.WindowFocusReleased = w.signal()
	inp.InputChanged = w.signal()
	local p = w.spieler("Kind", 0, 0)
	p.UserId = 1
	p:SetAttribute("Sprache", "fr")
	w.dienste.Players.LocalPlayer = p
	w.neu("PlayerGui", { Name = "PlayerGui" }).Parent = p
	return w, p, inp
end
do
	local w, p, inp = vorbereiten()
	w.ersetze("src/client/Geraeusch", {
		hat = function()
			return false
		end,
		spiele = function() end,
	})
	local rx = w.neu("RemoteEvent", { Name = "Steuerung" })
	local luft
	w.lade("src/client/Luft").neu({
		me = p,
		remote = rx,
		cfg = { Luft = { Vorrat = 4 } },
		touch = true,
		t = function(s)
			return s
		end,
		anzeige = {
			luftknopf = function(f)
				luft = f
			end,
			warne = function() end,
			still = function() end,
		},
	})
	p:SetAttribute("Lauscht", true)
	local f1, f2 = { UserInputType = r.Enum.UserInputType.Touch }, { UserInputType = r.Enum.UserInputType.Touch }
	luft(f1)
	luft(f2)
	inp.InputEnded.feuere(f1)
	assert(
		#w.befehle == 2 and w.befehle[1].wert == true and w.befehle[2].wert == false,
		"Fabrik: zweiter Finger blockiert Loslassen"
	)
	luft(f2)
	inp.WindowFocusReleased.feuere()
	assert(#w.befehle == 4 and w.befehle[4].wert == false, "Fabrik: Fokusverlust lässt Luft anhalten")
end
do
	local w, p, inp = vorbereiten()
	p:SetAttribute("Welt", "Schule")
	local map = w.neu("Model", { Name = "Nachsitzen" })
	map.Parent = w.workspace
	map:SetAttribute("Phase", "Kunst")
	w.neu("RemoteEvent", { Name = "Nachsitzen" }).Parent = w.shared
	local hud = w.lade("src/client/Nachsitzen/Start").start(map)
	hud.Aktion.Activated.feuere()
	hud.MalAuswahl.Zeichnen.Activated.feuere()
	local t = hud.MalTafel
	local feld = t.Zeichenfeld
	feld.werte.AbsoluteSize = r.Vector2.new(300, 200)
	feld.werte.AbsolutePosition = r.Vector2.new(0, 0)
	local f1 = { UserInputType = r.Enum.UserInputType.Touch, Position = r.Vector3.new(20, 20, 0) }
	feld.InputBegan.feuere(f1)
	f1.Position = r.Vector3.new(80, 80, 0)
	inp.InputChanged.feuere(f1)
	inp.WindowFocusReleased.feuere()
	local f2 = { UserInputType = r.Enum.UserInputType.Touch, Position = r.Vector3.new(120, 40, 0) }
	feld.InputBegan.feuere(f2)
	f2.Position = r.Vector3.new(180, 90, 0)
	inp.InputChanged.feuere(f2)
	inp.InputEnded.feuere(f2)
	t.Abgeben.Activated.feuere()
	assert(
		#w.befehle == 1 and #w.befehle[1].name.striche == 2 and not t.Visible,
		"Zeichnen: Fokusverlust verhindert zweiten Strich und Abgabe"
	)
end
print(
	"Handyfokus geprüft: Luft loslassen (auch Mehrfinger), angefangenen Strich beenden ohne ihn zu verlieren, Zeichnung fortsetzen und abgeben."
)
