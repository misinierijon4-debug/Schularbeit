-- Der Regisseur: Ruhe, Aufbau, Höhepunkt, wieder Ruhe. Er entscheidet nur, was wann kommt.
-- Was dann passiert, steht in Ereignisse.luau. Hier ist reine Logik, damit man sie testen kann.
-- Regeln: nie zwei Ereignisse zugleich, nie dasselbe zweimal hintereinander, keins während einer Jagd.
local M = {}
M.ART = {
	Klopfen = "Aufbau",
	Schritte = "Aufbau",
	Spinde = "Aufbau",
	Lampen = "Aufbau",
	Rohrruf = "Aufbau",
	Stille = "Hoehepunkt",
	Kontrolle = "Hoehepunkt",
	Rohrbruch = "Hoehepunkt",
}
-- Feste Reihenfolge, damit der Zufall nachspielbar bleibt
M.NAMEN = { "Klopfen", "Schritte", "Spinde", "Lampen", "Rohrruf", "Stille", "Kontrolle", "Rohrbruch" }
-- Höchstens einmal pro Runde. Geht es, nimmt es den Platz des nächsten Vorboten ein
M.EINMAL = { Rohrruf = true }

local function zwischen(r, spanne)
	return spanne[1] + (spanne[2] - spanne[1]) * r.zufall()
end
-- zufall: Funktion, die eine Zahl von 0 bis 1 liefert
function M.neu(cfg, zufall, jetzt)
	local r = { cfg = cfg, zufall = zufall, stufe = "Ruhe", sperre = 0, mal = {} }
	r.naechstes = jetzt + zwischen(r, cfg.Ruhe)
	return r
end
-- Kurz warten, zum Beispiel weil gerade ein kleiner Schreckmoment lief
function M.warte(r, bis)
	r.sperre = math.max(r.sperre, bis)
end
function M.dauer(r, ende)
	r.ende = ende
end
local function auswahl(r, art, moeglich)
	local liste = {}
	for _, name in M.NAMEN do
		if M.ART[name] == art and name ~= r.letztes and not (M.EINMAL[name] and r.mal[name]) and moeglich(name) then
			if M.EINMAL[name] then
				return { name }
			end
			table.insert(liste, name)
		end
	end
	return liste
end
-- lage.jagd: Alan jagt oder starrt. lage.frei: Es darf etwas beginnen. lage.moeglich(name)
-- Ergebnis: "Ende" oder "Start" und der Name des Ereignisses, sonst nil
function M.schritt(r, jetzt, lage)
	if r.laeuft then
		if not lage.jagd and jetzt < (r.ende or jetzt) then
			return nil
		end
		local name = r.laeuft
		r.laeuft, r.ende = nil, nil
		if lage.jagd or M.ART[name] == "Hoehepunkt" then
			r.stufe = "Ruhe"
			r.naechstes = jetzt + zwischen(r, lage.jagd and r.cfg.NachJagd or r.cfg.Ruhe)
		else
			r.stufe = "Aufbau"
			r.naechstes = jetzt + zwischen(r, r.cfg.Aufbau)
		end
		return "Ende", name
	end
	if lage.jagd then
		-- Die Jagd selbst war der Höhepunkt
		r.stufe = "Ruhe"
		if not r.nachJagd then
			r.nachJagd = zwischen(r, r.cfg.NachJagd)
		end
		r.naechstes = jetzt + r.nachJagd
		return nil
	end
	r.nachJagd = nil
	if jetzt < r.naechstes or jetzt < r.sperre or not lage.frei then
		return nil
	end
	local art = r.stufe == "Ruhe" and "Aufbau" or "Hoehepunkt"
	local liste = auswahl(r, art, lage.moeglich)
	if #liste == 0 then
		liste = auswahl(r, art == "Aufbau" and "Hoehepunkt" or "Aufbau", lage.moeglich)
	end
	if #liste == 0 then
		return nil
	end
	local name = liste[math.min(#liste, 1 + math.floor(r.zufall() * #liste))]
	r.laeuft, r.letztes = name, name
	r.stufe = M.ART[name]
	r.mal[name] = (r.mal[name] or 0) + 1
	return "Start", name
end
return M
