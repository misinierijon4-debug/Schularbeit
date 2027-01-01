-- Startbarriere in der nachgebauten Uhr: nicht nur Serverseite, sondern echte Nacht-HUDs melden sich.
local Attrappe = require("./attrappe")
local r = require("@lune/roblox")

local function pruefe(nacht, fr)
	local welt = Attrappe.neu()
	welt.objekte["src/client/FindFirstChild"] = function()
		return nil
	end
	welt.dienste.UserInputService.InputChanged = welt.signal()
	local me, freund = welt.spieler("Langsam", 0, 0), welt.spieler("AuchDa", 0, 0)
	me.UserId, freund.UserId = 31, 32
	welt.dienste.Players.LocalPlayer = me
	me:SetAttribute("Sprache", fr and "fr" or "de")
	me:SetAttribute("Welt", "Schule")
	local playerGui = welt.neu("PlayerGui", { Name = "PlayerGui" })
	playerGui.Parent = me
	local map = welt.neu("Model", { Name = nacht })
	map.Parent = welt.workspace
	map:SetAttribute("Phase", nacht == "Kirmes" and "Einlass" or "Kunst")
	map:SetAttribute("WarteAufHandy", true)
	local remote = welt.neu("RemoteEvent", { Name = nacht })
	remote.Parent = welt.shared
	local empfaenger = { me, freund }
	local modul = welt.lade("src/shared/HandyStart")
	local startTor = modul.neu(function()
		return empfaenger
	end, function()
		return welt.zeit
	end, welt.task.wait)
	local gestartet, bereit
	welt.task.spawn(function()
		bereit = startTor.warte()
		gestartet = welt.zeit
		map:SetAttribute("WarteAufHandy", false)
		-- Dasselbe Attributprotokoll wie beim echten Server.
		map:SetAttribute(nacht == "Kirmes" and "FilmRunde" or "FilmName", nacht == "Kirmes" and 1 or "Intro")
		map:SetAttribute("FilmDauer", 8)
		map:SetAttribute("FilmStart", gestartet)
	end)
	welt.laufe(9)
	assert(not gestartet, nacht .. " hat das Intro ohne langsamen Client schon angefangen")
	local hud = welt.lade("src/client/" .. nacht .. "/Start").start(map)
	local kino = playerGui[nacht .. "Kino"]
	assert(me:GetAttribute("FilmLaeuft") and not hud.Enabled and kino.Enabled and not kino.Ueberspringen.Visible)
	welt.laufe(1)
	assert(#welt.befehle == 0, "Ohne tatsächlich vorhandene Kamera wird Bereitschaft angenommen")
	local kam = welt.neu("Camera", { CameraType = r.Enum.CameraType.Custom, CFrame = r.CFrame.new() })
	welt.workspace.CurrentCamera = kam
	welt.laufe(1.2)
	assert(
		#welt.befehle >= 2 and welt.befehle[1].name.art == "HandyBereit",
		"Verlorenes erstes RemoteEvent wird nicht erneut gemeldet"
	)
	assert(startTor.melden(me) and not gestartet)
	assert(not startTor.melden({ UserId = 9999 }), "Fremder Teilnehmer meldet sich")
	welt.laufe(2)
	assert(not gestartet, "Ein einziges Gerät startet die Gruppe")
	startTor.melden(freund)
	welt.laufe(0.3)
	assert(bereit and gestartet > 12 and gestartet < modul.WARTEZEIT)
	assert(kino.Ueberspringen.Visible, "Skip-Knopf fehlt im echten Intro")
	welt.dienste.RunService.RenderStepped.feuere()
	assert(me:GetAttribute("FilmLaeuft") and not hud.Enabled and kam.CameraType == r.Enum.CameraType.Scriptable)
	welt.laufe(7.0)
	welt.dienste.RunService.RenderStepped.feuere()
	assert(me:GetAttribute("FilmLaeuft"), "Spät verbundenes Gerät bekam keinen vollständigen Intro")
	welt.laufe(1.3)
	welt.dienste.RunService.RenderStepped.feuere()
	assert(not me:GetAttribute("FilmLaeuft") and hud.Enabled and kam.CameraType == r.Enum.CameraType.Custom)
	assert(not startTor.melden(me), "Nach Beginn darf die alte Bereitschaft das Intro nicht neu starten")
end

pruefe("Kirmes", false)
pruefe("Nachsitzen", true)
local zeit = 0
local modul = require("../src/shared/HandyStart")
local a, b = {}, {}
local tor = modul.neu(function()
	return { a, b }
end, function()
	return zeit
end, function(dt)
	zeit += dt
end)
assert(tor.melden(a))
assert(
	not tor.warte() and zeit >= modul.WARTEZEIT and zeit < modul.WARTEZEIT + 0.1,
	"Nie bereit: Start muss begrenzt bleiben"
)
assert(not tor.melden(b))
-- Ein verlassener Spieler muss nicht bis zum Timeout blockieren.
zeit = 0
local liste = { a, b }
tor = modul.neu(function()
	return liste
end, function()
	return zeit
end, function(dt)
	zeit += dt
	if zeit >= 4 then
		liste = { a }
	end
end)
tor.melden(a)
assert(tor.warte() and zeit >= 4 and zeit < 4.3)
-- Reconnect während der Startbarriere: gleiche UserId, neue Player-Instanz;
-- das Bereitschaftspaket der früheren Verbindung darf nicht für sie zählen.
zeit = 0
local alter, neuer = { UserId = 23 }, { UserId = 23 }
local zweiter = { UserId = 24 }
liste = { alter, zweiter }
tor = modul.neu(function()
	return liste
end, function()
	return zeit
end, function(dt)
	zeit += dt
	if zeit >= 2 and liste[1] == alter then
		liste = { neuer, zweiter }
		assert(not tor.melden(alter), "Spätes Paket der getrennten Verbindung")
	elseif zeit >= 5 then
		assert(tor.melden(neuer))
	end
	if zeit >= 3 then
		assert(tor.melden(zweiter))
	end
end)
assert(tor.melden(alter))
assert(tor.warte() and zeit >= 5 and zeit < 5.3, "Reconnect muss mit dem neuen Handy-HUD bereit melden")
print(
	"Intro-Start: 2 reale HUDs, 9s später Join + verzögerte Kamera, verlorenes Paket, 8s Film, nicht bereite/ausgestiegene Mitspieler und keine Wiederholung geprüft."
)
