-- Knöpfe, Hinweise und Geräusche für alles, was man festhält: Kette am Rolltor und Kurbeln am Haupttor.
-- Es ist immer derselbe Knopf „Benutzen“: einmal fassen, noch einmal loslassen.
local tags = game:GetService("CollectionService")
local Geraeusch = require(script.Parent:WaitForChild("Geraeusch"))
local M = {}
function M.neu(k)
	local api = {}
	local me, map, anzeige = k.me, k.map, k.anzeige
	local tor
	local rest = 0

	-- Je Ding: Darf ich es benutzen, und was steht dann auf dem Knopf?
	local REGELN = {
		Kettenzug = function(ding, ort)
			if me:GetAttribute("Haelt") == "Tor" then
				return true, "Loslassen"
			end
			return tor and tor:GetAttribute("Zustand") == "zu" and ort.Z > ding.Position.Z, "Hochhalten"
		end,
		Torhebel = function(ding, ort)
			return tor and tor:GetAttribute("Zustand") ~= "offen" and ort.Z < ding.Position.Z + 1.2, "Umlegen"
		end,
	}
	-- Andere Dateien dürfen eigene Dinge dazutragen
	k.benutzen = REGELN
	local function knoepfe()
		local phase = map:GetAttribute("Phase")
		local wurzel = me.Character and me.Character.PrimaryPart
		local frei = wurzel
			and phase ~= "Sieg"
			and phase ~= "Verloren"
			and not me:GetAttribute("Versteckt")
			and not me:GetAttribute("Statue")
			and not me:GetAttribute("Griff")
		for tag, regel in REGELN do
			for _, ding in tags:GetTagged(tag) do
				local knopf = ding:FindFirstChildOfClass("ProximityPrompt")
				if not knopf then
					continue
				end
				local an, tat = false, knopf.ActionText
				if frei then
					an, tat = regel(ding, wurzel.Position, phase)
				end
				-- Neue Worte erscheinen erst, wenn der Knopf einmal weg war
				if knopf.ActionText ~= tat then
					an = an and not knopf.Enabled
					if an then
						knopf.ActionText = tat
					end
				end
				knopf.Enabled = an == true
			end
		end
	end
	me:GetAttributeChangedSignal("Haelt"):Connect(function()
		if me:GetAttribute("Haelt") == "Tor" then
			anzeige.warne(
				k.t(
					map:GetAttribute("Solo") and "Halt fest, bis die Kette einrastet!"
						or "Halt fest! Jetzt muss schnell jemand durch!"
				),
				4
			)
		end
	end)
	-- Die Karte kann erst nach diesem Skript ankommen, deshalb wird das Tor beim ersten Mal gesucht
	local function suche()
		tor = tags:GetTagged("Hebetor")[1]
		if not tor then
			return
		end
		local alt = tor:GetAttribute("Zustand")
		tor:GetAttributeChangedSignal("Zustand"):Connect(function()
			local jetzt = tor:GetAttribute("Zustand")
			local vorher = alt
			alt = jetzt
			local ort = tor.Position
			local nah = me.Character
				and me.Character.PrimaryPart
				and (me.Character.PrimaryPart.Position - ort).Magnitude < 30
			if jetzt == "gehalten" then
				Geraeusch.spiele("Aufprall", ort, 0.7, 0.55, 90)
				Geraeusch.spiele("Schalter", ort, 0.8, 0.5, 90)
			elseif jetzt == "eingerastet" then
				Geraeusch.spiele("Schalter", ort, 1, 0.8, 90)
				if nah then
					anzeige.warne(k.t("Eingerastet! Schnell durch, es fällt gleich wieder zu!"), 4)
				end
			elseif jetzt == "zu" and vorher ~= "offen" then
				-- Kracht erst, wenn es unten ist
				task.delay(0.4, function()
					Geraeusch.spiele("Hall", ort, 0.8, 0.9, 120)
					Geraeusch.spiele("Aufprall", ort, 1, 0.6, 120)
				end)
			elseif jetzt == "offen" then
				Geraeusch.spiele("Schalter", ort, 1, 0.6, 90)
				Geraeusch.spiele("Aufprall", ort, 0.8, 0.45, 90)
			end
		end)
	end
	function api.schritt(dt)
		rest -= dt
		if rest <= 0 then
			rest = 0.15
			if not tor then
				suche()
			end
			knoepfe()
			-- Die Kette knarrt, solange jemand hält
			if tor and tor:GetAttribute("Zustand") == "gehalten" and os.clock() % 0.9 < 0.15 then
				Geraeusch.spiele("Schalter", tor.Position, 0.35, 0.45 + 0.1 * math.random(), 60, 2)
			end
		end
	end
	-- Mit vollen Händen lässt sich nichts anderes benutzen
	function api.erlaubt()
		return not me:GetAttribute("Haelt")
	end
	return api
end
return M
