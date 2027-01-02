-- Was auf einem Handy schiefgeht, sieht hier niemand. Deshalb schickt es die Fehlermeldung, und die letzten 20 bleiben gespeichert.
-- Nur der Text der Meldung und die Version, nichts über den Spieler. Lesen: DataStore „Fehlerberichte“, Schlüssel „letzte“.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local M = { JE_SPIELER = 3 }

function M.start()
	local remote = Instance.new("RemoteEvent")
	remote.Name = "Fehlerbericht"
	remote.Parent = ReplicatedStorage
	local zahl = setmetatable({}, { __mode = "k" })
	remote.OnServerEvent:Connect(function(p, text)
		zahl[p] = (zahl[p] or 0) + 1
		if zahl[p] > M.JE_SPIELER or type(text) ~= "string" or utf8.len(text) == nil then
			return
		end
		text = string.gsub(string.sub(text, 1, 600), p.Name, "Spieler")
		warn("Handy meldet: " .. text)
		pcall(function()
			game:GetService("DataStoreService"):GetDataStore("Fehlerberichte"):UpdateAsync("letzte", function(alt)
				local liste = type(alt) == "table" and alt or {}
				table.insert(liste, 1, { zeit = os.time(), version = game.PlaceVersion, text = text })
				while #liste > 20 do
					table.remove(liste)
				end
				return liste
			end)
		end)
	end)
end

return M
