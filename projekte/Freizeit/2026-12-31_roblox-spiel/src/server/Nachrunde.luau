-- Nach der Runde wählt jeder für sich: „Nochmal“ oder „Zur Lobby“. Wer nichts wählt, spielt nochmal.
-- Haben alle schon einmal gewonnen, gibt es dazu die „Herausforderung“. Sie gilt für die nächste Runde, aber nur,
-- wenn alle sie wählen, die dann noch da sind. Eine andere oder keine Wahl heißt: normale Nacht.
-- Das Fenster dazu zeichnet client/Nachrunde.luau.
local Speicher = require(script.Parent.Speicher)
local players = game:GetService("Players")
local lager = game:GetService("ReplicatedStorage")
local M = {}
local offen, wahl = false, {}
local speichert = {} -- ein Heimweg kann noch auf die letzten Speicherdaten warten

-- Darf es weitergehen? wahlen: je Spieler „Nochmal“, „Lobby“ oder false (noch keine Wahl)
function M.weiter(vergangen, dauer, wahlen, wartetReise)
	if #wahlen == 0 then
		return true
	elseif wartetReise then
		-- Reise beendet sich selbst nach höchstens GRENZE Sekunden. Erst danach
		-- darf die neue Runde einen verbliebenen Spieler wieder mitzählen.
		return false
	end
	local gehtNoch = false
	for _, w in wahlen do
		if not w and vergangen < dauer then
			return false
		end
		gehtNoch = gehtNoch or w == "Lobby"
	end
	-- Wer zur Lobby will, soll weg sein, bevor die neue Runde die Spieler zählt. Aber nicht ewig.
	return not gehtNoch or vergangen >= dauer + 8
end

local function frei()
	local liste = players:GetPlayers()
	for _, p in liste do
		if not Speicher.hatSieg(p) then
			return false
		end
	end
	return #liste > 0
end
local function stimmen()
	local ja, alle = 0, 0
	for _, p in players:GetPlayers() do
		alle += 1
		ja += wahl[p] == "Herausforderung" and 1 or 0
	end
	return ja, alle
end
-- Für die Runde, die jetzt beginnt: „an“, „nein“ (nicht alle wollten) oder nil (niemand wollte)
function M.ergebnis()
	local ja, alle = stimmen()
	return ja > 0 and (ja == alle and "an" or "nein") or nil
end
function M.dafuer(p)
	return wahl[p] == "Herausforderung"
end

local function starten()
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Rundenwahl"
	remote.Parent = lager
	remote.OnServerEvent:Connect(function(p, w)
		if not offen or wahl[p] then
			return
		end
		if w == "Nochmal" or w == "Herausforderung" and frei() then
			wahl[p] = w
		elseif w == "Lobby" then
			wahl[p] = w
			speichert[p] = true
			Speicher.sichere(p, 3) -- die Lobby soll schon den neuen Stand finden
			speichert[p] = nil
			require(script.Parent.Reise).schicke({ p }, "Lobby")
		end
	end)
	return remote
end

local remote
-- Ersetzt die Pause zwischen zwei Runden
function M.warten(dauer)
	remote = remote or starten()
	table.clear(wahl)
	offen = true
	local seit = os.clock()
	while true do
		local wahlen, wartetReise = {}, false
		for _, p in players:GetPlayers() do
			if wahl[p] == "Lobby" then
				if not speichert[p] and p:GetAttribute("Reise") == "fehler" then
					wahl[p] = "Nochmal" -- erst nach dem tatsächlichen Ende der Reise
				elseif speichert[p] or require(script.Parent.Reise).unterwegs(p) then
					wartetReise = true
				end
			end
			table.insert(wahlen, wahl[p] or false)
		end
		lager:SetAttribute("Herausforderung", frei())
		lager:SetAttribute("Stimmen", (stimmen()))
		if M.weiter(os.clock() - seit, dauer, wahlen, wartetReise) then
			break
		end
		task.wait(0.2)
	end
	offen = false
	lager:SetAttribute("Herausforderung", false)
end

return M
