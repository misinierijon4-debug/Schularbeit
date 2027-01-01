-- Regeln der Aufzüge und der Testtür in der Lobby, ohne Roblox-Aufrufe (tests/lobby.luau prüft sie).
-- Nur der Server rechnet damit. Der Client liest daraus bloß GROESSE und RUECKKEHR für die Anzeige.
local M = {
	ANZAHL = 4, -- Aufzüge
	GROESSE = 4, -- Spieler je Aufzug
	ZEITEN = { 30, 10, 10, 5 }, -- Sekunden bis zur Abfahrt, je nachdem wie viele drin stehen
	RUECKKEHR = 4, -- so viele Sekunden nach der Abfahrt ist er wieder da
	RAND = 1.2, -- so weit darf man wackeln, ohne dass man als ausgestiegen gilt
}

-- ende = Abfahrt, zurueck = Rückkehr nach einer Abfahrt (beides Serverzeit oder nil)
function M.neu(anzahl)
	local s = {}
	for i = 1, anzahl or M.ANZAHL do
		s[i] = { dabei = {}, voll = {}, ende = nil, zurueck = nil }
	end
	return s
end

-- Steht jemand im Feld? dx und dz sind der Abstand zur Mitte, halbX und halbZ die halbe Größe.
function M.imFeld(dx, dz, halbX, halbZ, warDrin)
	local rand = warDrin and M.RAND or 0
	return math.abs(dx) <= halbX + rand and math.abs(dz) <= halbZ + rand
end

-- Ein Schritt. anwesend[i] ist die Liste aller Spieler, die gerade im Aufzug i stehen.
-- Ergebnis: Liste der Gruppen, die jetzt losfahren: { { portal = 1, gruppe = { … } } }
function M.schritt(s, jetzt, anwesend, gastgeber)
	local abfahrt = {}
	for i, portal in s do
		local da = anwesend[i] or {}
		if portal.zurueck and jetzt < portal.zurueck then
			-- Unterwegs: Wer jetzt kommt, wartet und hat danach als Erster einen Platz
			local warten = {}
			for _, liste in { portal.voll, da } do
				for _, p in liste do
					if table.find(da, p) and not table.find(warten, p) then
						table.insert(warten, p)
					end
				end
			end
			portal.voll = warten
			continue
		end
		portal.zurueck = nil
		local vorher = #portal.dabei
		-- Wer schon dabei ist, behält seinen Platz. Freie Plätze gehen an die, die am längsten warten.
		local dabei, voll, weg = {}, {}, false
		for _, p in portal.dabei do
			if table.find(da, p) then
				table.insert(dabei, p)
			else
				weg = true
			end
		end
		for _, liste in { portal.voll, da } do
			for _, p in liste do
				if table.find(da, p) and not table.find(dabei, p) and not table.find(voll, p) then
					table.insert(#dabei < M.GROESSE and dabei or voll, p)
				end
			end
		end
		-- Ein Gast darf nur mit Begleitung fahren. Wenn alle Plätze an Gäste gegangen sind,
		-- tauscht der älteste wartende Gastgeber mit dem letzten Gast. Die übrige Reihenfolge bleibt.
		local frei = gastgeber and gastgeber[i]
		if frei and #voll > 0 then
			local begleitet = false
			for _, p in dabei do
				if frei(p) then
					begleitet = true
					break
				end
			end
			if not begleitet then
				for j, p in voll do
					if frei(p) then
						table.remove(voll, j)
						table.insert(voll, 1, dabei[#dabei])
						dabei[#dabei] = p
						break
					end
				end
			end
		end
		portal.dabei, portal.voll = dabei, voll
		if #dabei == 0 then
			portal.ende = nil
		elseif not portal.ende or (weg and #dabei <= vorher) then
			-- Neu, oder jemand ist ausgestiegen: Die Zeit beginnt von vorn, damit keiner plötzlich allein losfährt
			portal.ende = jetzt + M.ZEITEN[#dabei]
		elseif #dabei > vorher then
			portal.ende = math.min(portal.ende, jetzt + M.ZEITEN[#dabei])
		end
		if portal.ende and jetzt >= portal.ende then
			table.insert(abfahrt, { portal = i, gruppe = dabei })
			portal.dabei, portal.ende, portal.zurueck = {}, nil, jetzt + M.RUECKKEHR
		end
	end
	return abfahrt
end

return M
