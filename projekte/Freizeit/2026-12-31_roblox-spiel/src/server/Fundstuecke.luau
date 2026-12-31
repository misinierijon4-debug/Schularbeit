-- Legt Gegenstände auf zufällige Marken und legt nach, wenn jemand einen mitnimmt.
-- Es zählen alle Marken mit dem Tag, die es gerade gibt, auch aus später gebauten Räumen.
local tags = game:GetService("CollectionService")
local players = game:GetService("Players")
local M = {}
-- d: marke, tag, name, tat, zahlen (Anzahl, Nachschub), baue(lage) -> Teil, nimm(p) -> ob es geklappt hat
-- u: map und prompt aus der Runde
function M.neu(d, u)
	local s = { runde = 0, belegt = {} }
	local function freieMarke(fern)
		local frei, weit = {}, {}
		for _, marke in tags:GetTagged(d.marke) do
			if s.belegt[marke] then
				continue
			end
			table.insert(frei, marke)
			local nah = false
			for _, p in players:GetPlayers() do
				local wurzel = p.Character and p.Character.PrimaryPart
				nah = nah or wurzel ~= nil and (wurzel.Position - marke.Position).Magnitude < 40
			end
			if not nah then
				table.insert(weit, marke)
			end
		end
		-- Nachschub taucht nicht vor den Augen der Spieler auf
		local liste = fern and #weit > 0 and weit or frei
		return liste[1] and liste[math.random(#liste)]
	end
	local function lege(fern)
		local marke = freieMarke(fern)
		if not marke then
			return
		end
		local ding = d.baue(CFrame.new(marke.Position) * CFrame.Angles(0, math.random() * 6.28, 0))
		ding.Anchored = true
		ding.CanCollide = false
		ding:AddTag(d.tag)
		ding.Parent = u.map
		s.belegt[marke] = ding
		u.prompt(ding, d.name, d.tat, function(p, knopf)
			if s.belegt[marke] ~= ding or not d.nimm(p) then
				return
			end
			knopf.Enabled = false
			s.belegt[marke] = nil
			ding:Destroy()
			local runde = s.runde
			task.delay(d.zahlen.Nachschub, function()
				if runde == s.runde then
					lege(true)
				end
			end)
		end)
	end
	function s.neueRunde()
		s.runde += 1
		for _, ding in s.belegt do
			ding:Destroy()
		end
		table.clear(s.belegt)
		for _ = 1, d.zahlen.Anzahl do
			lege(false)
		end
	end
	return s
end
return M
