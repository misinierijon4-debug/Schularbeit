-- Kurbeln am Haupttor: Knopf, drehende Räder, Geräusche und Hinweise. Der Server zählt (server/Kurbeln.luau).
local tags = game:GetService("CollectionService")
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))
local M = {}
function M.neu(k)
	local api = {}
	local me, map = k.me, k.map
	local raeder = {} -- Kurbel → Teile mit ihrer Lage zur Nabe, Winkel, nächstes Klacken
	k.benutzen.Kurbel = function(ding, _, phase)
		if me:GetAttribute("Haelt") == "Kurbel" then
			return ding:GetAttribute("Halter") == me.Name, "Loslassen"
		end
		local dran = phase == "Flucht" and map:GetAttribute("TorStand") ~= nil
		return dran and not me:GetAttribute("Haelt") and not ding:GetAttribute("Halter"), "Kurbeln"
	end
	local function rad(kurbel)
		local e = raeder[kurbel]
		if not e then
			e = { teile = {}, winkel = 0, klack = 0 }
			for _, p in tags:GetTagged("Kurbelrad") do
				if (p.Position - kurbel.Position).Magnitude < 3 then
					e.teile[p] = kurbel.CFrame:ToObjectSpace(p.CFrame)
				end
			end
			raeder[kurbel] = e
		end
		return e
	end
	map:GetAttributeChangedSignal("TorStand"):Connect(function()
		local tor = tags:GetTagged("Ausgang")[1]
		if map:GetAttribute("TorStand") == 0 and tor then
			Geraeusch.spiele("Presse", tor.Position, 1, 1.7, 200)
			Geraeusch.spiele("Hall", tor.Position, 0.9, 1.5, 200)
			k.anzeige.warne(k.t("Das Tor kreischt! Alan hält sich die Ohren zu. Schnell an die Kurbeln!"), 4)
		end
	end)
	me:GetAttributeChangedSignal("Haelt"):Connect(function()
		if me:GetAttribute("Haelt") ~= "Kurbel" or map:GetAttribute("Solo") then
			return
		end
		for _, kurbel in tags:GetTagged("Kurbel") do
			if not kurbel:GetAttribute("Halter") then
				k.anzeige.warne(k.t("An der zweiten Kurbel ist noch Platz: Zu zweit geht es doppelt so schnell!"), 4)
				return
			end
		end
	end)
	function api.schritt(dt)
		for _, kurbel in tags:GetTagged("Kurbel") do
			if not kurbel:GetAttribute("Halter") then
				continue
			end
			local e = rad(kurbel)
			-- Schwer: Es ruckt, statt sich gleichmäßig zu drehen
			e.winkel += dt * (3.4 + 2 * math.sin(e.winkel * 4))
			for p, lage in e.teile do
				p.CFrame = kurbel.CFrame * CFrame.Angles(0, 0, e.winkel) * lage
			end
			e.klack -= dt
			if e.klack <= 0 then
				e.klack = 0.42
				Geraeusch.spiele("Schalter", kurbel.Position, 0.7, 0.5 + 0.1 * math.random(), 90, 2)
			end
		end
	end
	return api
end
return M
