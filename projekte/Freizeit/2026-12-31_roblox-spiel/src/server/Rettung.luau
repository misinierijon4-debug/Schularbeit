-- Der Server vergibt für jeden Fang eine eindeutige Nummer. Alte Eingaben,
-- auch aus der vorigen Runde, können dadurch keine neue Statue befreien.
local players = game:GetService("Players")
local cfg = require(game:GetService("ReplicatedStorage").Shared.Config)
local rufe = require(script.Parent.Rufe)
local M = {}
local folge = 0

function M.neu(p)
	folge += 1
	p:SetAttribute("Rettung", 0)
	p:SetAttribute("Geklopft", false)
	p:SetAttribute("FangId", folge)
end

function M.ende(p)
	p:SetAttribute("FangId", nil)
	p:SetAttribute("Geklopft", nil)
	p:SetAttribute("Rettung", 0)
end

function M.klopfen(p, id)
	if
		not id
		or id ~= p:GetAttribute("FangId")
		or p:GetAttribute("Geklopft")
		or not p:GetAttribute("Statue")
		or not p.Character
		or not p.Character.PrimaryPart
	then
		return
	end
	for _, q in players:GetPlayers() do
		-- Auch ein versteckter Freund kann gleich wieder herauskommen.
		if q ~= p and not q:GetAttribute("Statue") then
			p:SetAttribute("Geklopft", true)
			p:SetAttribute("Rettung", math.max(cfg.Klopfen, p:GetAttribute("Rettung")))
			rufe.hilfe(p)
			return
		end
	end
end

function M.schritt(p, dt, helfer)
	local stand = p:GetAttribute("Rettung")
	if helfer then
		-- Ein Zeitanteil pro Statue, unabhängig von Zahl oder Wechsel der Helfer.
		stand = math.min(cfg.Rettung, stand + dt)
	elseif stand >= cfg.Rettung / 2 then
		stand = cfg.Rettung / 2
	else
		stand = p:GetAttribute("Geklopft") and cfg.Klopfen or 0
	end
	p:SetAttribute("Rettung", stand)
	return helfer and stand >= cfg.Rettung
end
return M
