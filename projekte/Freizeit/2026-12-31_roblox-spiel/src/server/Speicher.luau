-- Was dauerhaft bleibt: welche Zettel jemand selbst gelesen hat und ob er schon einmal gewonnen hat. Sonst nichts.
-- Regeln, damit nie etwas verloren geht:
--   * Geschrieben wird nur mit UpdateAsync: Das Neue kommt zum Gespeicherten dazu, es verschwindet nie etwas.
--   * Konnte der alte Stand nicht geladen werden, wird in dieser Sitzung gar nicht geschrieben.
--   * Fehler halten das Spiel nie auf. Dann gilt der Stand eben nur bis zum Verlassen.
-- Lobby und Spiel sind verschiedene Server: Vor der Fahrt zur Lobby und beim Verlassen wird fertig geschrieben,
-- und Ottos Heft liest beim Öffnen noch einmal nach.
local M = {
	VERSUCHE = 3,
	PAUSE = 2, -- Sekunden nach dem ersten Fehlschlag, danach jedes Mal länger
	FRISCH = 5, -- so lange gilt ein gelesener Stand, bevor das Heft noch einmal nachliest
	WARTEN = 4, -- so lange wartet das Heft höchstens
	NAME = "Nachtwache1",
}

-- Nummern aus einer gespeicherten Liste. Auch unbekannte bleiben erhalten, falls es später mehr Zettel gibt
local function nummern(liste)
	local satz = {}
	for _, nr in liste do
		if type(nr) == "number" and nr % 1 == 0 and nr >= 1 and nr <= 999 then
			satz[nr] = true
		end
	end
	return satz
end
-- Kennen wir diese Form? Einen fremden Stand fassen wir nicht an
function M.lesbar(alt)
	return alt == nil or type(alt) == "table" and (alt.Zettel == nil or type(alt.Zettel) == "table")
end
-- Vereinigt den gespeicherten mit dem eigenen Stand. nil heißt: nichts zu schreiben
function M.zusammen(alt, stand)
	if not M.lesbar(alt) then
		return nil
	end
	local neu = alt and table.clone(alt) or {} -- unbekannte Felder bleiben stehen
	local satz = nummern(neu.Zettel or {})
	local anders = false
	for nr in stand.zettel do
		if not satz[nr] then
			satz[nr], anders = true, true
		end
	end
	if stand.sieg and neu.Sieg ~= true then
		neu.Sieg, anders = true, true
	end
	if not anders then
		return nil
	end
	neu.Zettel = {}
	for nr in satz do
		table.insert(neu.Zettel, nr)
	end
	table.sort(neu.Zettel)
	return neu
end

-- d enthält alles, was Roblox braucht. So läuft die Logik auch im Test (tests/speicher.luau)
function M.neu(d)
	local api = {}
	local eintraege = {} -- Spieler -> Eintrag
	local gehend = {} -- schon weg, wird aber noch fertig geschrieben

	local function uebernimm(e, alt)
		if type(alt) == "table" and M.lesbar(alt) then
			for nr in nummern(alt.Zettel or {}) do
				e.stand.zettel[nr] = true
			end
			e.stand.sieg = e.stand.sieg or alt.Sieg == true
		end
	end
	-- Läuft höchstens einmal zugleich je Spieler. Kommt unterwegs etwas dazu, schreibt er gleich noch einmal
	local function schreibe(e)
		if e.schreibt or not e.darf or not e.neu then
			return
		end
		e.schreibt = true
		local versuch = 0
		while e.neu do
			e.neu = false
			local gesehen
			local ok, fehler = pcall(d.aktualisieren, e.nummer, function(alt)
				gesehen = alt
				return M.zusammen(alt, e.stand)
			end)
			if ok then
				versuch = 0
				uebernimm(e, gesehen)
			else
				e.neu = true
				versuch += 1
				d.warnung(`Speichern nicht möglich: {fehler}`)
				if versuch >= M.VERSUCHE then
					break -- beim nächsten Zettel, Sieg oder beim Verlassen geht es weiter
				end
				d.warte(M.PAUSE * versuch)
			end
		end
		e.schreibt = false
	end
	-- Wartet, bis alles geschrieben ist. Liefert false, wenn es nicht geklappt hat
	local function sichere(e, grenze)
		local seit = d.uhr()
		d.starte(schreibe, e)
		while (e.laedt or e.schreibt) and d.uhr() - seit < grenze do
			d.warte(0.1)
		end
		return not e.neu and not e.schreibt
	end
	local function lade(e)
		for versuch = 1, M.VERSUCHE do
			local ok, alt = pcall(d.laden, e.nummer)
			if ok then
				if M.lesbar(alt) then
					uebernimm(e, alt)
					e.darf, e.klemmt = true, false
				end
				break
			end
			d.warnung(`Laden nicht möglich: {alt}`)
			if versuch < M.VERSUCHE then
				d.warte(M.PAUSE * versuch)
			end
		end
		e.laedt, e.gelesen = false, d.uhr()
		schreibe(e) -- was er schon gelesen hat, während noch geladen wurde
	end
	local function eintrag(p)
		if not eintraege[p] then
			-- darf: Der alte Stand ist bekannt, also darf geschrieben werden
			eintraege[p] = { stand = { zettel = {}, sieg = false }, darf = false, neu = false, klemmt = true }
		end
		return eintraege[p]
	end

	function api.kommt(p, nummer)
		if eintraege[p] and eintraege[p].nummer then
			return
		end
		local e = eintrag(p)
		e.nummer, e.laedt = nummer, true
		d.starte(lade, e)
	end
	function api.zettel(p, nr)
		local e = eintrag(p)
		if not e.stand.zettel[nr] then
			e.stand.zettel[nr], e.neu = true, true
			d.starte(schreibe, e)
		end
	end
	function api.sieg(p)
		local e = eintrag(p)
		if not e.stand.sieg then
			e.stand.sieg, e.neu = true, true
		end
		d.starte(schreibe, e) -- auch ein zweiter Versuch für alles, was vorhin nicht ging
	end
	function api.hatSieg(p)
		return eintraege[p] ~= nil and eintraege[p].stand.sieg
	end
	-- Vor der Fahrt auf einen anderen Server
	function api.sichere(p, grenze)
		return not eintraege[p] or sichere(eintraege[p], grenze)
	end
	-- Für Ottos Heft: { zettel = { Nummern }, sieg, klemmt = konnte nicht geladen werden }
	function api.heft(p)
		local e = eintrag(p)
		local seit = d.uhr()
		while e.laedt and d.uhr() - seit < M.WARTEN do
			d.warte(0.1)
		end
		-- Vielleicht hat der Spielserver erst nach unserer Ankunft fertig geschrieben
		if e.nummer and not e.laedt and not e.liest and d.uhr() - e.gelesen >= M.FRISCH then
			e.liest = true
			d.starte(function()
				local ok, alt = pcall(d.laden, e.nummer)
				if ok and M.lesbar(alt) then
					uebernimm(e, alt)
					e.klemmt = false -- zeigen ja, schreiben aber weiterhin nicht
				end
				e.gelesen, e.liest = d.uhr(), false
			end)
			while e.liest and d.uhr() - seit < M.WARTEN do
				d.warte(0.1)
			end
		end
		local liste = {}
		for nr in e.stand.zettel do
			table.insert(liste, nr)
		end
		table.sort(liste)
		return { zettel = liste, sieg = e.stand.sieg, klemmt = e.klemmt }
	end
	function api.weg(p)
		local e = eintraege[p]
		eintraege[p] = nil
		if e and e.nummer then
			gehend[e] = true
			sichere(e, 25)
			gehend[e] = nil
		end
	end
	-- Der Server schließt: alle zugleich fertig schreiben
	function api.schluss(grenze)
		local offen = 0
		local function einer(e)
			offen += 1
			d.starte(function()
				sichere(e, grenze)
				offen -= 1
			end)
		end
		for _, e in eintraege do
			if e.nummer then
				einer(e)
			end
		end
		for e in gehend do
			einer(e)
		end
		local seit = d.uhr()
		while offen > 0 and d.uhr() - seit < grenze do
			d.warte(0.1)
		end
	end
	return api
end

------------------------------------------------------------------ Verbindung zu Roblox
local function verbindung(laden, aktualisieren)
	return M.neu({
		laden = laden,
		aktualisieren = aktualisieren,
		warte = task.wait,
		starte = task.spawn,
		uhr = os.clock,
		warnung = warn,
	})
end
-- Ohne start() gibt es keinen Speicher, dann gilt alles nur in dieser Sitzung
local dienst = verbindung(nil, nil)

function M.start()
	local players = game:GetService("Players")
	if game:GetService("RunService"):IsStudio() then
		-- Beim Ausprobieren in Studio nie an die echten Spielstände gehen
		local probe = {}
		dienst = verbindung(function(nummer)
			return probe[nummer]
		end, function(nummer, aendern)
			local neu = aendern(probe[nummer])
			if neu ~= nil then
				probe[nummer] = neu
			end
		end)
	else
		local lager
		local function holen()
			lager = lager or game:GetService("DataStoreService"):GetDataStore(M.NAME)
			return lager
		end
		dienst = verbindung(function(nummer)
			local frisch = Instance.new("DataStoreGetOptions")
			frisch.UseCache = false
			return (holen():GetAsync("s" .. nummer, frisch))
		end, function(nummer, aendern)
			holen():UpdateAsync("s" .. nummer, function(alt)
				return aendern(alt)
			end)
		end)
	end
	local function kommt(p)
		dienst.kommt(p, p.UserId)
	end
	players.PlayerAdded:Connect(kommt)
	players.PlayerRemoving:Connect(function(p)
		dienst.weg(p)
	end)
	for _, p in players:GetPlayers() do
		kommt(p)
	end
	game:BindToClose(function()
		dienst.schluss(25)
	end)
end
for _, name in { "zettel", "sieg", "hatSieg", "sichere", "heft" } do
	M[name] = function(...)
		return dienst[name](...)
	end
end
return M
