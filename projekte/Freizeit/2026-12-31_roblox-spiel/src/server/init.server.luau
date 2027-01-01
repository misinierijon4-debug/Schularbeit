-- Der öffentliche Server ist die Lobby, jede Gruppe spielt auf ihrem eigenen Server (Betriebsart.luau).
-- Welche Nacht und Schwierigkeit dort laufen, bringt die Gruppe mit (Ankunft.luau). Alle Nächte stehen in shared/Naechte.luau.
local Betriebsart = require(script.Betriebsart)
local Ankunft = require(script.Ankunft)
local Karten = require(script.Karten)
local Stufenwahl = require(script.Stufenwahl)
local Naechte = require(game:GetService("ReplicatedStorage").Shared.Naechte)
local art = Betriebsart.jetzt()
Betriebsart.setze(art == "Lobby" and art or nil) -- sonst erst, wenn die Nacht feststeht
require(script.Sprachwahl).start()
Ankunft.start()
require(script.Speicher).start(art == "Lobby")
local gewaehlt, stufe -- nur in Studio schon bekannt
if art == "Lobby" then
	require(script.Heft).start()
	Stufenwahl.start()
	-- Kehrt nur in Studio zurück, wenn eine Gruppe losfährt
	gewaehlt, stufe = require(script.Lobby).start(game:GetService("RunService"):IsStudio())
else
	-- Auf privaten Spielservern wird die Lobby nie gebraucht – sofort entfernen, damit niemand bei Z=800 spawnt
	local hof = workspace:FindFirstChild("Lobby")
	if hof then
		hof:Destroy()
	end
	-- Fast immer ist es die Fabrik. Sie lädt schon, während die Gruppe noch unterwegs ist
	require(script.Nacht.Fabrik).vorladen(workspace:WaitForChild("Fabrik"))
end
-- Ab hier: eine Nacht
local karte
Ankunft.halten(gewaehlt, function(schluessel)
	local nacht = Naechte.pruefe(schluessel)
	-- Auch auf einem reservierten Server kann die Figur schon auf dem Hof erschienen sein.
	karte = Karten.hole(nacht, true)
	Betriebsart.setzeNacht(nacht)
end)
local restHof = workspace:FindFirstChild("Lobby")
if restHof then
	restHof:Destroy()
end
local nacht = Naechte.pruefe(Ankunft.nacht())
require(script.Nacht[nacht.start]).start(karte, stufe)
