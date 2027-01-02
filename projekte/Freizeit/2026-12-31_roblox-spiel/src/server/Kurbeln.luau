-- Zwei Kurbeln am Haupttor: Nach dem Aufschließen muss das Tor hochgekurbelt werden.
-- Zwei gleichzeitig sind doppelt so schnell. Was geschafft ist, bleibt geschafft: Das Tor rastet ein.
-- Beim Aufschließen kreischt das Tor so laut, dass Alan sich kurz die Ohren zuhält.
local tags = game:GetService("CollectionService")
local players = game:GetService("Players")
local alles = require(game:GetService("ReplicatedStorage").Shared.Config)
local cfg = alles.Duo.Kurbel
local Halten = require(script.Parent.Halten)
local Monster = require(script.Parent.Monster)
local M = {}
local map
local kurbeln = {}
local stand, heben, fertig

local function wert(liste)
	return liste[math.clamp(#players:GetPlayers(), 1, #liste)]
end
local function ende()
	stand, heben, fertig = nil, nil, nil
	for _, k in kurbeln do
		Halten.frei(k)
	end
end
function M.start(d)
	map = d.map
	kurbeln = tags:GetTagged("Kurbel")
	for _, k in kurbeln do
		d.prompt(k, "Kurbel", "Kurbeln", function(p)
			if Halten.was(p) == k then
				Halten.lass(p)
			elseif stand then
				local platz = Vector3.new(k.Position.X, 3, k.Position.Z - 2.4)
				Halten.fasse(p, "Kurbel", k, CFrame.lookAt(platz, platz + Vector3.zAxis))
			end
		end)
	end
end
-- Das Tor ist aufgeschlossen. h(0 bis 1) hebt es sichtbar, f() macht es ganz auf.
-- Liefert false, wenn die Karte keine Kurbeln hat
function M.beginne(h, f)
	if #kurbeln == 0 then
		return false
	end
	if not stand and map:GetAttribute("TorStand") == nil then
		stand, heben, fertig = 0, h, f
		map:SetAttribute("TorStand", 0)
		local schwer = map:GetAttribute("Herausforderung") == "an"
		Monster.betaeube(os.clock() + wert(schwer and alles.Herausforderung.Kurbelpause or cfg.Betaeubung))
	end
	return true
end
function M.schritt(dt)
	if not stand then
		return
	end
	local haende = 0
	for _, k in kurbeln do
		haende += k:GetAttribute("Halter") and 1 or 0
	end
	if haende == 0 then
		return
	end
	local frei = 0
	for _, p in players:GetPlayers() do
		if not p:GetAttribute("Statue") then
			frei += 1
		end
	end
	local dauer = frei == 1 and cfg.Zeit[1] or wert(cfg.Zeit)
	stand = math.min(1, stand + dt * haende / dauer)
	map:SetAttribute("TorStand", math.floor(stand * 100) / 100)
	if stand >= 1 then
		local auf = fertig
		ende()
		auf()
	else
		heben(stand)
	end
end
function M.runde()
	ende()
	map:SetAttribute("TorStand", nil)
end
M.schluss = ende
return M
