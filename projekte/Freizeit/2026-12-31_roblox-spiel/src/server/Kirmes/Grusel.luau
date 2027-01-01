-- Die Grusel-Regie. Immer drei Stufen: erst stimmt etwas nicht, dann ist Hasan zu sehen, dann der Schreck. Danach ist Ruhe.
-- Jede Runde mischt die Schrecken neu. Keiner kommt zweimal, nie kommen alle, und manchmal passiert nach dem Aufbau nichts.
-- Alle erfahren dasselbe im selben Augenblick. Wer Hasan ist, weiß die Regie nicht.
local Zahlen = require(game:GetService("ReplicatedStorage").Shared.Kirmes.Zahlen)
local Stationen = require(script.Parent.Stationen)
local G = Zahlen.GRUSEL
local M = {}

-- o: zufall(a, b), sende(name, daten), frei(): darf jetzt etwas passieren?, auftritt(): zeigt Hasan kurz, ruhe(dauer),
--    eigenes(art): zu zweit die Vorboten, die nur einer erlebt, sonst nil
function M.neu(o)
	local api = {}
	local zufall = o.zufall
	local vorboten = Stationen.mische(G.vorboten, zufall)
	local schrecken = Stationen.mische(G.schrecken, zufall)
	-- So viele Schrecken gibt es höchstens, und an einer Stelle bleibt es beim Aufbau
	local plan = {}
	for i = 1, G.hoechstens do
		plan[i] = schrecken[i]
	end
	table.insert(plan, math.floor(zufall(2, G.hoechstens + 1.999)), "nichts")
	local stufe, warte, nr = 1, zufall(G.beginn[1], G.beginn[2]), 1
	function api.schritt(dt)
		warte -= dt
		if warte > 0 or not plan[nr] or not o.frei(stufe) then
			return
		end
		if stufe == 1 then
			local art = vorboten[(nr - 1) % #vorboten + 1]
			o.sende("Grusel", { stufe = 1, art = art }, o.eigenes and o.eigenes(art))
			stufe, warte = 2, zufall(G.dann[1], G.dann[2])
		elseif stufe == 2 then
			o.auftritt()
			o.sende("Grusel", { stufe = 2, art = "Auftritt" })
			stufe, warte = 3, zufall(G.dann[1], G.dann[2])
		else
			if plan[nr] ~= "nichts" then
				o.sende("Grusel", { stufe = 3, art = plan[nr] })
			end
			o.ruhe(G.ruhe[1])
			nr += 1
			stufe, warte = 1, zufall(G.ruhe[1], G.ruhe[2])
		end
	end
	return api
end

return M
