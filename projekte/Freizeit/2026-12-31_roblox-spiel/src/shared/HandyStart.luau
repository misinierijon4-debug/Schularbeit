-- Gemeinsame Startbarriere nur für den ersten Nachtfilm. Die Uhr und Teilnehmerliste
-- liefert der Server: Ein Client kann weder die Frist verlängern noch die Runde starten.
local M = { WARTEZEIT = 18 }

function M.neu(spielerListe, uhr, pause)
	local bereit = {}
	local offen = true
	local function melden(p)
		if not offen then
			return false
		end
		for _, teilnehmer in spielerListe() do
			if teilnehmer == p then
				bereit[p] = true
				return true
			end
		end
		return false
	end
	local function warte()
		local ende = uhr() + M.WARTEZEIT
		local fertig = false
		while uhr() < ende do
			local liste = spielerListe()
			fertig = #liste > 0
			for _, p in liste do
				if not bereit[p] then
					fertig = false
					break
				end
			end
			if fertig then
				break
			end
			pause(math.min(0.2, ende - uhr()))
		end
		offen = false
		return fertig
	end
	return { melden = melden, warte = warte }
end

-- Erst nach Aufbau des HUD (alle Film-/Netzverbindungen) melden. Ein früh gesendetes
-- RemoteEvent könnte den Server-Listener verfehlen. Deshalb kurz wiederholen, bis
-- dafür die serverseitige Startbarriere geschlossen oder das Intro angekommen ist.
function M.meldeHandy(karte, gui, me, remote, kamera, uhr, pause)
	local ende = uhr() + M.WARTEZEIT + 2
	while gui.Parent and not karte:GetAttribute("FilmStart") and uhr() < ende do
		if
			karte:GetAttribute("WarteAufHandy") == true
			and kamera()
			and me.Character
			and me.Character:FindFirstChild("HumanoidRootPart")
		then
			remote:FireServer({ art = "HandyBereit" })
		end
		if karte:GetAttribute("WarteAufHandy") == false then
			break
		end
		pause(0.35)
	end
end

return M
