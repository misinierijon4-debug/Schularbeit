-- Merkt sich die gewählte Sprache jedes Spielers (Attribut "Sprache": "de" oder "fr").
-- Wer noch nie gewählt hat, bekommt das Attribut "SpracheOffen" und wird vom Client gefragt.
local Players = game:GetService("Players")
local M = {}

function M.start()
	local wahl = Instance.new("RemoteEvent")
	wahl.Name = "Sprachwahl"
	wahl.Parent = game:GetService("ReplicatedStorage")

	local ok, speicher = pcall(function()
		return game:GetService("DataStoreService"):GetDataStore("Sprache")
	end)
	local geaendert = {}
	local function sichern(p)
		if ok and geaendert[p] then
			geaendert[p] = nil
			local gespeichert, fehler =
				pcall(speicher.SetAsync, speicher, tostring(p.UserId), p:GetAttribute("Sprache"))
			if not gespeichert then
				warn("Sprache nicht gespeichert: " .. tostring(fehler))
			end
		end
	end
	local function dazu(p)
		local geladen, wert = false, nil
		if ok then
			geladen, wert = pcall(speicher.GetAsync, speicher, tostring(p.UserId))
		end
		if p:GetAttribute("Sprache") then
			return -- inzwischen selbst gewählt
		end
		if geladen and (wert == "de" or wert == "fr") then
			p:SetAttribute("Sprache", wert)
		else
			p:SetAttribute("SpracheOffen", true)
		end
	end
	wahl.OnServerEvent:Connect(function(p, sprache)
		if (sprache == "de" or sprache == "fr") and p:GetAttribute("Sprache") ~= sprache then
			p:SetAttribute("Sprache", sprache)
			geaendert[p] = true
		end
	end)
	Players.PlayerAdded:Connect(dazu)
	for _, p in Players:GetPlayers() do
		task.spawn(dazu, p)
	end
	Players.PlayerRemoving:Connect(sichern)
	game:BindToClose(function()
		for _, p in Players:GetPlayers() do
			sichern(p)
		end
	end)
end

return M
