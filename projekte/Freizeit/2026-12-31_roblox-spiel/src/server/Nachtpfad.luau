-- Gemeinsame, serverseitige Beine für die beiden Jagden ohne Humanoid.
local M = {}
local function vor(von, ziel, maxWeg)
	local d = ziel - von
	return if d.Magnitude > maxWeg and d.Magnitude > 0 then von + d.Unit * maxWeg else ziel
end
-- Freie Testwelt der deterministischen Spielregeltests, in echten Karten wird immer fuer() eingespritzt.
M.freiesFeld = {
	laufen = vor,
	sicht = function()
		return true
	end,
}

-- Pfadberechnung darf den Spieltick nicht anhalten. Eine alte Berechnung darf weder nach
-- Weltwechsel noch nach einer Zieländerung einen neuen Kurs überschreiben.
function M.neu(frei, boden, berechne, uhr, spaeter)
	local route, index, auftrag, geplant, zielort = {}, 1, 0, false, nil
	local ab, frist = 0, 0
	local letzterOrt
	local function leer()
		auftrag += 1
		route, index, geplant, zielort, letzterOrt, ab, frist = {}, 1, false, nil, nil, 0, 0
	end
	local function pruefeSchritt(a, b)
		if not frei(a, b) then
			return nil
		end
		local n = math.max(1, math.ceil((b - a).Magnitude / 1.25))
		local letzter = a
		for i = 1, n do
			local ort = boden(a:Lerp(b, i / n))
			if not ort or math.abs(ort.Y - letzter.Y) > 2.1 or not frei(letzter, ort) then
				return nil
			end
			letzter = ort
		end
		return letzter
	end
	local function laufen(von, ziel, maxWeg)
		if maxWeg <= 0 then
			return von
		end
		local jetzt = uhr()
		if letzterOrt and (von - letzterOrt).Magnitude > 14 then
			leer()
		end
		letzterOrt = von
		-- Eine alte, hängende Engine-Anfrage blockiert nicht die gesamte Jagd.
		-- Die Generationsnummer schützt auch bei verspäteter Rückgabe.
		if geplant and jetzt >= frist then
			leer()
		end
		if math.abs(ziel.Y - von.Y) < 2.5 and frei(von, ziel) then
			local schritt = pruefeSchritt(von, vor(von, ziel, maxWeg))
			if schritt then
				if geplant or #route > 0 then
					leer()
				end
				return schritt
			end
		end
		if zielort and (ziel - zielort).Magnitude > 12 then
			leer()
		end
		if not geplant and jetzt >= ab and (#route == 0 or index > #route or (ziel - zielort).Magnitude > 4) then
			geplant, zielort = true, ziel
			ab, frist = jetzt + 1, jetzt + 5
			local id = auftrag
			spaeter(function()
				local ok, neu = pcall(berechne, von, ziel)
				if id ~= auftrag then
					return
				end
				geplant, frist = false, 0
				if ok and neu and #neu > 1 then
					route, index = neu, 2
				else
					route, index = {}, 1
				end
			end)
		end
		while route[index] and (route[index] - von).Magnitude < 1.0 do
			index += 1
		end
		local punkt = route[index]
		if punkt then
			local schritt = pruefeSchritt(von, vor(von, punkt, maxWeg))
			if schritt then
				return schritt
			end
			route, index = {}, 1 -- geschlossene Tür/verschobenes Hindernis: neu planen
		end
		return von -- kein geprüfter Weg; niemals durch eine Wand als Ersatz
	end
	return { laufen = laufen, sicht = frei, leeren = leer }
end

function M.fuer(karte)
	local pfade = game:GetService("PathfindingService")
	local filter = RaycastParams.new()
	filter.FilterType = Enum.RaycastFilterType.Include
	filter.FilterDescendantsInstances = { karte }
	filter.RespectCanCollide = true
	local function frei(a, b)
		local d = b - a
		if d.Magnitude < 0.01 then
			return true
		end
		return not workspace:Spherecast(a, 0.75, d, filter)
	end
	local function boden(ort)
		local treffer = workspace:Raycast(ort + Vector3.new(0, 1.2, 0), Vector3.new(0, -5.8, 0), filter)
		if treffer and treffer.Normal.Y >= 0.6 then
			return treffer.Position + Vector3.new(0, 3, 0)
		end
		return nil
	end
	local function berechne(a, b)
		local pfad = pfade:CreatePath({ AgentRadius = 2, AgentHeight = 8, AgentCanJump = false, WaypointSpacing = 4 })
		local ok, liste = pcall(function()
			pfad:ComputeAsync(a, b)
			local neu = {}
			if pfad.Status == Enum.PathStatus.Success then
				for _, w in pfad:GetWaypoints() do
					-- Roblox liefert einen räumlichen Wegpunkt, keine garantierte Bodenhöhe.
					-- Auf dieselbe Wurzelhöhe wie alle echten Kartenmarken bringen.
					local pos = boden(w.Position)
					if not pos then
						return {}
					end
					table.insert(neu, pos)
				end
			end
			return neu
		end)
		pfad:Destroy()
		return if ok then liste else {}
	end
	return M.neu(frei, boden, berechne, os.clock, task.spawn)
end
return M
