-- Lichtschalter: schaltet alle Lampen im Raum. Im Dunkeln versteckt man sich besser,
-- Roans Steuerung liest dafür später das Attribut „Dunkel“ am Raum. Eine Pause verhindert Flackern.
local Regeln = require(game:GetService("ReplicatedStorage").Shared.Schule.Regeln)
local Laerm = require(script.Parent.Laerm)
local Z = Regeln.Zahlen
local M = {}
local raeume = {}

local function schalte(r, dunkel)
	r.wechsel = workspace:GetServerTimeNow()
	r.raum:SetAttribute("Dunkel", dunkel)
	for _, v in r.lampen do
		-- Kaputte Lampen bleiben beim Anschalten kaputt
		if dunkel then
			v.an, v.stoff = v.licht.Enabled, v.roehre.Material
		end
		v.licht.Enabled = not dunkel and v.an
		v.roehre.Material = dunkel and Enum.Material.SmoothPlastic or v.stoff
	end
	for _, k in r.knoepfe do
		k.ActionText = dunkel and "Licht an" or "Licht aus"
	end
end
function M.start(d, dinge)
	raeume = {}
	for _, ding in dinge.Licht or {} do
		local name = ding:GetAttribute("Raum")
		local r = raeume[name]
		if not r then
			r = { raum = d.map:FindFirstChild(name), lampen = {}, knoepfe = {}, wechsel = -100 }
			for _, l in r.raum:GetDescendants() do
				if l:HasTag("Lampe") then
					table.insert(r.lampen, { licht = l, roehre = l.Parent })
				end
			end
			raeume[name] = r
		end
		table.insert(
			r.knoepfe,
			d.prompt(ding, "Lichtschalter", "Licht aus", function()
				if workspace:GetServerTimeNow() - r.wechsel >= Z.Licht.Pause then
					schalte(r, not r.raum:GetAttribute("Dunkel"))
					Laerm.laerm(ding.Position, Z.Laerm.Licht)
				end
			end)
		)
	end
end
function M.runde()
	for _, r in raeume do
		if r.raum:GetAttribute("Dunkel") then
			schalte(r, false)
		end
	end
end
return M
