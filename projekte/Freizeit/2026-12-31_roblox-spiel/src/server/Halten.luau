-- Festhalten: Wer eine Kette oder Kurbel hält, steht fest und kann sich nur umsehen.
-- Loslassen geht jederzeit: noch einmal antippen oder losrennen.
local M = {}
local haelt = {}

-- was: Name für den Bildschirm. lage: wo man steht. los(p): wird beim Loslassen gerufen
function M.fasse(p, was, ding, lage, los)
	if haelt[p] or ding:GetAttribute("Halter") then
		return false
	end
	local figur = p.Character
	haelt[p] = { ding = ding, figur = figur, los = los }
	ding:SetAttribute("Halter", p.Name)
	figur:PivotTo(lage)
	figur.PrimaryPart.Anchored = true
	p:SetAttribute("Haelt", was)
	-- Sonst schaltet der Druck auf „Rennen“ nur auf Gehen um, statt loszulassen
	p:SetAttribute("Tempo", "Schritt")
	p:SetAttribute("Rennwunsch", false)
	return true
end
function M.lass(p)
	local e = haelt[p]
	if not e then
		return
	end
	haelt[p] = nil
	e.ding:SetAttribute("Halter", nil)
	p:SetAttribute("Haelt", nil)
	-- Statuen und Leute im Spind bleiben verankert
	local wurzel = e.figur.PrimaryPart
	if wurzel and not p:GetAttribute("Statue") and not p:GetAttribute("Versteckt") then
		wurzel.Anchored = false
	end
	if e.los then
		e.los(p)
	end
end
-- Wer hält dieses Ding gerade? Er darf loslassen
function M.frei(ding)
	for p, e in table.clone(haelt) do
		if e.ding == ding then
			M.lass(p)
		end
	end
end
function M.was(p)
	return haelt[p] and haelt[p].ding
end
function M.schritt()
	for p, e in haelt do
		-- Neue Figur, versteckt oder umgefallen: Der Griff ist weg
		local mensch = e.figur:FindFirstChildOfClass("Humanoid")
		if p.Character ~= e.figur or p:GetAttribute("Versteckt") or not mensch or mensch.Health <= 0 then
			M.lass(p)
		end
	end
end
function M.schluss()
	for p in table.clone(haelt) do
		M.lass(p)
	end
end
-- Panik: Wer losrennt, lässt los. Der Befehl selbst geht normal weiter
function M.befehl(p, name)
	if name == "Rennen" then
		M.lass(p)
	end
	return false
end
M.runde, M.zurueck, M.gefangen, M.weg = M.schluss, M.lass, M.lass, M.lass
return M
