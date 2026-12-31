-- Ohne Studio testbare Übergänge. Nur der Server ruft sie nach einer Näheprüfung auf.
local M = {}
function M.neu(config)
	return { phase = "Ankommen", anzahl = 0, eingesetzt = 0, vorrat = {}, config = config }
end
function M.aktiv(s)
	return s.phase ~= "Sieg" and s.phase ~= "Verloren"
end
function M.aktion(s, action, value)
	if not M.aktiv(s) then
		return false
	end
	local p = s.phase
	if action == "Verloren" then
		s.phase = "Verloren"
	elseif p == "Ankommen" and action == "Wecken" then
		s.phase = "Strom"
	elseif (p == "Ankommen" or p == "Strom") and action == "Finden" and s.anzahl < s.config.Ziel then
		s.anzahl += 1
		s.phase = "Strom"
	elseif p == "Strom" and action == "Einsetzen" and s.eingesetzt < s.anzahl then
		s.eingesetzt += 1
		if s.eingesetzt == s.config.Ziel then
			s.phase = "Rezept"
		end
	elseif p == "Rezept" and action == "Zutat" and table.find(s.config.Zutaten, value) and not s.vorrat[value] then
		s.vorrat[value] = true
	elseif p == "Rezept" and action == "Giessen" then
		for _, name in s.config.Zutaten do
			if not s.vorrat[name] then
				return false
			end
		end
		s.phase = "Kuehlen"
	elseif p == "Kuehlen" and action == "Gekuehlt" then
		s.phase = "Schluessel"
	elseif p == "Schluessel" and action == "Nehmen" then
		s.phase = "Flucht"
	elseif p == "Flucht" and action == "Oeffnen" then
		s.phase = "Tor"
	elseif p == "Tor" and action == "Draussen" then
		s.phase = "Sieg"
	else
		return false
	end
	return true
end
return M
