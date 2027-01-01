-- Begrüßt jeden, der auf dem Server ankommt: liest die mitgebrachte Sprache und wartet im Spiel auf die Gruppe.
-- Attribut „Angekommen“ am Spieler heißt: Die Daten sind gelesen, der Client darf nach der Sprache sehen.
local Reisedaten = require(script.Parent.Reisedaten)
local stufen = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Schwierigkeit"))
local M = {}
local soll, seit = 1, nil
local stufe -- gewählte Schwierigkeit: Die erste gültige gilt für alle, damit Nachzügler nichts ändern
local wartet = false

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
	stufe = stufe or stufen.pruefe(mitgebracht)
	if sprache and not p:GetAttribute("Sprache") then
		p:SetAttribute("Sprache", sprache)
	end
	soll = math.max(soll, anzahl)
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

-- nil, wenn niemand eine mitgebracht hat
function M.stufe()
	return stufe
end

-- Ab jetzt sehen alle das ruhige Wartebild statt der leeren Fabrik
function M.halten()
	wartet = true
	soll, seit = 1, nil
	for _, p in game:GetService("Players"):GetPlayers() do
		begruesse(p)
	end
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
