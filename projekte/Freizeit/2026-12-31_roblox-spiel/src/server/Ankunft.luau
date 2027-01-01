-- Begrüßt jeden, der auf dem Server ankommt: liest die mitgebrachte Sprache und wartet im Spiel auf die Gruppe.
-- Der Erste einer Gruppe bringt auch die Nacht mit. Danach ändert sie niemand mehr: Alle spielen dieselbe.
-- Attribut „Angekommen“ am Spieler heißt: Die Daten sind gelesen, der Client darf nach der Sprache sehen.
local Reisedaten = require(script.Parent.Reisedaten)
local M = {}
local soll, seit = 1, nil
local wartet = false
local nacht, beiNacht

local function zeigeGruppe()
	local shared = game:GetService("ReplicatedStorage")
	shared:SetAttribute("GruppeDa", #game:GetService("Players"):GetPlayers())
	shared:SetAttribute("GruppeSoll", soll)
end

local function begruesse(p)
	local ok, daten = pcall(function()
		return p:GetJoinData().TeleportData
	end)
	local sprache, anzahl, mitgebracht = Reisedaten.lesen(ok and daten or nil, p.UserId)
	if sprache and not p:GetAttribute("Sprache") then
		p:SetAttribute("Sprache", sprache)
	end
	soll = math.max(soll, anzahl)
	if wartet and not nacht then
		nacht = mitgebracht
		if beiNacht then
			beiNacht(nacht) -- die Karte steht, bevor die Figur erscheint
		end
	end
	seit = seit or os.clock()
	if wartet then
		p:SetAttribute("Reise", "wartet")
		zeigeGruppe()
	end
	p:SetAttribute("Angekommen", true)
end

function M.start()
	local players = game:GetService("Players")
	players.PlayerAdded:Connect(begruesse)
	for _, p in players:GetPlayers() do
		begruesse(p)
	end
end

-- Ab jetzt sehen alle das ruhige Wartebild statt der leeren Karte.
-- feststehend: Nacht, die schon gewählt ist (nur in Studio). gewaehlt(nacht) läuft genau einmal, sobald sie feststeht.
function M.halten(feststehend, gewaehlt)
	wartet = true
	nacht, beiNacht = feststehend, gewaehlt
	if nacht and beiNacht then
		beiNacht(nacht)
	end
	soll, seit = 1, nil
	for _, p in game:GetService("Players"):GetPlayers() do
		begruesse(p)
	end
end

-- Wartet, bis feststeht, welche Nacht hier läuft
function M.nacht()
	while not nacht do
		task.wait(0.05)
	end
	return nacht
end

-- Wartet auf die ganze Gruppe, höchstens 25 Sekunden ab dem Ersten. Kehrt zurück, sobald es losgehen darf.
function M.warte()
	local players = game:GetService("Players")
	local gezeigt = -1
	while true do
		local da = #players:GetPlayers()
		if da == 0 then
			seit = nil -- alle wieder weg: Der Nächste bekommt die volle Wartezeit
		else
			seit = seit or os.clock()
		end
		if da ~= gezeigt then
			gezeigt = da
			zeigeGruppe()
		end
		if Reisedaten.bereit(seit, os.clock(), da, soll) then
			break
		end
		task.wait(0.2)
	end
	-- Der Vorspann deckt das Bild gleich selbst ab, erst dann verschwindet das Wartebild
	task.delay(1.2, function()
		wartet = false
		for _, p in players:GetPlayers() do
			if p:GetAttribute("Reise") == "wartet" then
				p:SetAttribute("Reise", nil)
			end
		end
	end)
end

return M
