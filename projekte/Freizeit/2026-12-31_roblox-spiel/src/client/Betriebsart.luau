-- Der Server sagt mit dem Attribut „Betriebsart“, ob hier die Lobby oder das Spiel läuft.
local shared = game:GetService("ReplicatedStorage")
local M = {}

function M.bisSpiel()
	while shared:GetAttribute("Betriebsart") ~= "Spiel" do
		task.wait(0.1)
	end
end

-- Läuft die Lobby, zeigt sie sie. Kehrt zurück, sobald das Spiel dran ist.
function M.start()
	local me = game:GetService("Players").LocalPlayer
	require(script.Parent:WaitForChild("Reisebild")).start(me)
	while not shared:GetAttribute("Betriebsart") do
		task.wait(0.05)
	end
	-- Der Server hat gelesen, ob eine Sprache mitgebracht wurde
	local seit = os.clock()
	while not me:GetAttribute("Angekommen") and os.clock() - seit < 6 do
		task.wait(0.05)
	end
	if shared:GetAttribute("Betriebsart") == "Lobby" then
		require(script.Parent:WaitForChild("Lobby")).zeigen(me, M.bisSpiel)
	end
end

return M
