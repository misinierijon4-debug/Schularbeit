-- Was als Nächstes dran ist. Server und Handy rechnen mit derselben Datei.
-- z: Sonne, Tuer, Bruecke, Mann (gibt es das gerade / gab es das schon), Besucht, GriffBei, GriffOrt, RoanFrei, Allein, Drin
local M = {}

-- Die Form, die man gerade braucht. Für sie liegt an der Tafel immer genug Kreide.
function M.wunsch(z)
	if not z.Sonne then
		return "Sonne"
	elseif z.GriffOrt == "Kreidewelt" then
		if not z.Besucht then
			return not z.Tuer and "Tuer" or nil
		elseif not z.Bruecke then
			return "Bruecke"
		end
		return not z.Tuer and not z.Drin and "Tuer" or nil
	elseif z.GriffOrt == "Zimmer" and not z.RoanFrei and not z.Mann then
		return "Strichmann"
	end
	return nil
end

-- Der Satz dazu, für jeden Spieler seiner. ich: Kreide (steht in der Kreidewelt), Griff (trägt ihn)
function M.satz(z, ich)
	local w = M.wunsch(z)
	if z.Wischt then
		return "Roan wischt!"
	elseif ich.Griff then
		if ich.Kreide then
			return "Bring den Türgriff zurück durch die Tafel."
		end
		return w == "Strichmann" and "Roan steht vor der Tür. Mal ein Strichmännchen!"
			or "Schnell, zur hinteren Tür!"
	elseif ich.Kreide then
		if z.GriffOrt ~= "Kreidewelt" or z.GriffBei then
			return nil
		elseif not z.Bruecke then
			return z.Allein and "Da fehlt eine Brücke. Mal sie draußen an die Tafel."
				or "Da fehlt eine Brücke. Dein Freund kann sie malen."
		end
		return "Hol den Türgriff."
	elseif w == "Sonne" then
		return "Geh an die Tafel und mal eine Sonne."
	elseif w == "Tuer" then
		return "Mal eine Tür an die Tafel."
	elseif w == "Bruecke" then
		return "Mal eine Brücke an die Tafel."
	elseif z.GriffOrt == "Zimmer" then
		if not z.GriffBei then
			return "Nimm den Türgriff."
		end
		return w == "Strichmann" and "Roan steht vor der Tür. Mal ein Strichmännchen!"
			or "Schnell, zur hinteren Tür!"
	elseif z.Tuer and not z.Drin then
		return "Geh durch die gemalte Tür."
	end
	return nil
end

-- Liest den Stand aus den Attributen der Karte
function M.lies(map, jetzt)
	local z = {}
	for _, name in
		{ "Sonne", "Tuer", "Bruecke", "Mann", "Besucht", "GriffBei", "GriffOrt", "RoanFrei", "Allein", "Drin" }
	do
		z[name] = map:GetAttribute(name)
	end
	local wisch = map:GetAttribute("WischSeit")
	z.Wischt = wisch ~= nil and jetzt - wisch < 2.8
	return z
end

return M
