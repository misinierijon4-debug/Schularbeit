-- Verbindet die Zusatzregeln mit der Runde. Runde.luau ruft nur diese Datei auf.
-- Neue Regel: Datei anlegen und hier eintragen. Jede Datei darf diese Funktionen haben:
-- start(d), runde(), schluss(), schritt(dt, beast, phase), zurueck(p), gefangen(p), weg(p), befehl(p, name, wert),
-- faengt(p, grund, weiter)
local TEILE = {
	require(script.Parent.Duo),
	require(script.Parent.Flucht),
	require(script.Parent.Rufe),
	require(script.Parent.Halten),
	require(script.Parent.Hebetor),
	require(script.Parent.Tresor),
	require(script.Parent.Kurbeln),
	require(script.Parent.Zettel),
	require(script.Parent.Ereignisse),
	require(script.Parent.Luft),
	require(script.Parent.Dosen),
	require(script.Parent.Spieluhr),
	require(script.Parent.Batterie),
}
local M = {}
for _, name in { "start", "runde", "schluss", "schritt", "zurueck", "gefangen", "weg" } do
	M[name] = function(...)
		for _, teil in TEILE do
			if teil[name] then
				teil[name](...)
			end
		end
	end
end
function M.befehl(p, name, wert)
	for _, teil in TEILE do
		if teil.befehl and teil.befehl(p, name, wert) then
			return true
		end
	end
	return false
end
-- Schiebt eine Regel den Fang auf? weiter() fängt später wirklich
function M.faengt(p, grund, weiter)
	for _, teil in TEILE do
		if teil.faengt and teil.faengt(p, grund, weiter) then
			return true
		end
	end
	return false
end
return M
