-- Der Server sagt mit dem Attribut „Betriebsart“, ob hier die Lobby, das Spiel (die Fabrik) oder eine andere Nacht läuft.
local shared = game:GetService("ReplicatedStorage")
local M = {}

function M.bisSpiel()
	while shared:GetAttribute("Betriebsart") ~= "Spiel" do
		task.wait(0.1)
	end
end

-- Wartet, bis die Lobby vorbei ist (kommt nur in Studio vor)
local function bisNacht()
	while shared:GetAttribute("Betriebsart") == "Lobby" do
		task.wait(0.1)
	end
end

-- Läuft die Lobby, zeigt sie sie. Kehrt zurück, sobald eine Nacht dran ist.
-- Ergebnis: nil für die Fabrik, sonst der Name des Moduls in client/Nacht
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
		require(script.Parent:WaitForChild("Lobby")).zeigen(me, bisNacht)
	end
	if shared:GetAttribute("Betriebsart") == "Nacht" then
		local naechte = require(shared:WaitForChild("Shared"):WaitForChild("Naechte"))
		local frist = os.clock() + 12
		local gewarnt = false
		while true do
			local nacht = naechte.finde(shared:GetAttribute("Nacht"))
			if nacht and nacht.offen and nacht.schluessel ~= naechte.STANDARD then
				return nacht.start
			end
			-- Beide Attribute werden separat repliziert. Nie voreilig zu Nacht/Fabrik wechseln
			-- (dieses Modul existiert nicht). Bei einer langsamen Verbindung bleibt die Wahl wiederholbar.
			if not gewarnt and os.clock() >= frist then
				gewarnt = true
				warn("Warte auf den Nachtschlüssel vom Server")
			end
			task.wait(gewarnt and 0.25 or 0.05)
		end
	end
	return nil
end

return M
