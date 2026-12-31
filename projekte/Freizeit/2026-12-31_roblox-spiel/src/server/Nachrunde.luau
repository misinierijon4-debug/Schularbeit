-- Nach der Runde wählt jeder für sich: „Nochmal“ oder „Zur Lobby“. Wer nichts wählt, spielt nochmal.
-- Das Fenster dazu zeichnet client/Nachrunde.luau.
local M = {}
local offen, wahl = false, {}

-- Darf es weitergehen? wahlen: je Spieler „Nochmal“, „Lobby“ oder false (noch keine Wahl)
function M.weiter(vergangen, dauer, wahlen)
	if #wahlen == 0 then
		return true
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

local function starten()
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Rundenwahl"
	remote.Parent = game:GetService("ReplicatedStorage")
	remote.OnServerEvent:Connect(function(p, w)
		if not offen or wahl[p] then
			return
		end
		if w == "Nochmal" then
			wahl[p] = w
		elseif w == "Lobby" then
			wahl[p] = w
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
		local wahlen = {}
		for _, p in game:GetService("Players"):GetPlayers() do
			if wahl[p] == "Lobby" and p:GetAttribute("Reise") == "fehler" then
				wahl[p] = "Nochmal" -- der Wechsel ist gescheitert, er spielt einfach mit
			end
			table.insert(wahlen, wahl[p] or false)
		end
		if M.weiter(os.clock() - seit, dauer, wahlen) then
			break
		end
		task.wait(0.2)
	end
	offen = false
end

return M
