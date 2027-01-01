-- Bewegt Türen und Spindtüren auf dem eigenen Handy. Der Server sagt nur „offen seit …“, den Rest rechnet jeder selbst.
-- So läuft es überall gleich und kostet kein Netz.
local Regeln = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Schule.Regeln)
local Z = Regeln.Zahlen
local M = {}

function M.neu(dinge)
	local liste = {}
	local function dazu(ding, leise, knall)
		local d = {
			ding = ding,
			grund = ding:GetAttribute("Offen"),
			leise = leise,
			knall = knall,
			fluegel = {},
			still = true,
		}
		for _, m in ding.Parent:GetChildren() do
			if m:GetAttribute("Dreht") then
				table.insert(d.fluegel, { model = m, lage = m:GetPivot(), winkel = m:GetAttribute("Winkel") })
			end
		end
		ding:GetAttributeChangedSignal("Seit"):Connect(function()
			d.still = false
		end)
		d.still = ding:GetAttribute("Seit") == nil
		-- Der Stellung aus der Karte muss man glauben können, auch wenn man später dazukommt
		if ding:GetAttribute("Grund") ~= nil then
			d.grund = ding:GetAttribute("Grund")
		end
		table.insert(liste, d)
	end
	for _, ding in dinge.Tuer or {} do
		dazu(ding, Z.Tuer.Leise, Z.Tuer.Knall)
	end
	for _, ding in dinge.Spind or {} do
		dazu(ding, Z.Spind.Auf, Z.Spind.Knall)
	end
	local o = {}
	function o.schritt(jetzt)
		for _, d in liste do
			if not d.still then
				local knall = d.ding:GetAttribute("Knall") == true
				local seit, dauer = d.ding:GetAttribute("Seit"), knall and d.knall or d.leise
				local anteil = Regeln.drehung(d.grund, d.ding:GetAttribute("Offen"), seit, jetzt, dauer, knall)
				-- Klopfen von innen: drei kurze Stöße, kein Blitz
				local klopf = d.ding:GetAttribute("Klopfen")
				local ruck = 0
				if klopf and jetzt - klopf < 2.4 and jetzt - klopf > 0.7 then
					ruck = math.max(0, math.sin((jetzt - klopf - 0.7) * 11.5)) ^ 6 * 0.045
				end
				for _, f in d.fluegel do
					local w = f.winkel * anteil
					f.model:PivotTo(f.lage * CFrame.Angles(0, w - ruck * math.sign(f.winkel) * -1, 0))
				end
				if jetzt - seit > dauer and (not klopf or jetzt - klopf > 2.5) then
					d.still = true
				end
			end
		end
	end
	return o
end
return M
