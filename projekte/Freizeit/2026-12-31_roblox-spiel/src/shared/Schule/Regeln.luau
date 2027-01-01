-- Zahlen und reine Regeln für die Dinge, die man in der Schule benutzen kann. Alle Zahlen sind Testwerte.
-- Hier wird nichts bewegt und nichts gesendet, deshalb lässt sich alles ohne Roblox prüfen.
local M = {}

M.Zahlen = {
	Griff = 8.5, -- so nah muss man für jede Aktion sein
	RennenAb = 17, -- schneller als das zählt als Rennen (Schritt 13, Rennen 26)
	-- Stärke für laerm(ort, staerke): 0 = nichts, 1 = im ganzen Stockwerk zu hören
	Laerm = {
		TuerLeise = 0.08,
		TuerKnall = 0.7,
		Spind = 0.15,
		SpindKnall = 0.6,
		Brunnen = 0.55,
		Knall = 1,
		Licht = 0.05,
		Kaffee = 0.7,
		Ball = 0.75,
		Musik = 0.65,
		Durchsage = 0.95,
		Regal = 0.25,
	},
	Tuer = { Leise = 0.9, Knall = 0.2, Pause = 0.8, Nah = 1.7, Hoch = 7 },
	Licht = { Pause = 3 },
	Schreck = { Pause = 90 },
	Spind = {
		Auf = 0.7,
		Knall = 0.16,
		Pause = 0.6,
		KreideMax = 6,
		-- was pro Runde verteilt wird, der Rest ist leer
		Inhalt = { Kreide = 4, Zettel = 2, Schreck = 1 },
		SchreckNach = 1.3, -- so lange steht die Tür still offen, dann knallt sie zu
		Klopfen = 3,
	},
	Brunnen = { Dauer = 6, Pause = 25, Takt = 2, SelbstAb = 70, SelbstBis = 140 },
	Kaffee = { Dauer = 8, Takt = 2, Pause = 30 },
	Ball = { Pause = 8, Weite = 14 },
	Musik = { Umriss = 2, Pause = 5 },
	Regal = { Offen = 20, Pause = 3, Nah = 2.6 },
	Huepfspiel = { Still = 5, Pause = 45, Nah = 2.2 },
	Mischen = {
		Tragen = 45, -- so lange darf man ein Glas behalten
		Zurueck = 10, -- danach steht ein leeres Glas wieder gefüllt da
		Rest = 25, -- ein einzelnes Glas im Kolben verdampft nach dieser Zeit
		Lampe = 40,
		Nebel = 12,
		NebelWeite = 10,
	},
	Bild = { Weite = 34, Winkel = 46, Hinsehen = 0.7, Wegsehen = 0.5 },
}
local Z = M.Zahlen

-- Weiche Drehung von 0 bis 1. Ein Knall wird zum Ende hin schneller und federt ganz kurz nach
function M.schwung(zeit, dauer, knall)
	local t = math.clamp(zeit / dauer, 0, 1)
	if knall then
		return t * t
	end
	return t * t * (3 - 2 * t)
end

-- Wie weit ist ein Flügel gedreht? 0 = Stellung aus der Karte, 1 = andere Stellung
function M.drehung(grund, offen, seit, jetzt, dauer, knall)
	local s = M.schwung(jetzt - seit, dauer, knall)
	local ziel = offen == grund and 0 or 1
	return ziel == 1 and s or 1 - s
end

-- Steht jemand in der Türöffnung? laengs und quer vom Mittelpunkt der Tür aus
function M.inTuer(ort, tuer, achse, breit)
	local laengs = achse == "x" and ort.X - tuer.X or ort.Z - tuer.Z
	local quer = achse == "x" and ort.Z - tuer.Z or ort.X - tuer.X
	return math.abs(laengs) < breit / 2 and math.abs(quer) < Z.Tuer.Nah and math.abs(ort.Y - tuer.Y) < Z.Tuer.Hoch
end

-- Höchstens alle 90 Sekunden ein Schreck, egal wo
function M.darfSchreck(jetzt, letzter)
	return letzter == nil or jetzt - letzter >= Z.Schreck.Pause
end

-- Verteilt den Inhalt auf die Spinde. zufall(n) liefert 1 bis n
function M.verteile(anzahl, zufall)
	local liste = {}
	for _, art in { "Kreide", "Zettel", "Schreck" } do
		for _ = 1, Z.Spind.Inhalt[art] do
			table.insert(liste, art)
		end
	end
	while #liste < anzahl do
		table.insert(liste, "Leer")
	end
	for i = #liste, 2, -1 do
		local k = zufall(i)
		liste[i], liste[k] = liste[k], liste[i]
	end
	return liste
end

-- Zwei Gläser im Kolben. Die Anleitung hängt als Bild im Raum
local MISCHUNG = { ["Blau+Gelb"] = "Licht", ["Gelb+Rot"] = "Nebel", ["Blau+Rot"] = "Knall" }
function M.mische(a, b)
	if a == nil or b == nil or a == b then
		return nil
	end
	return MISCHUNG[a < b and a .. "+" .. b or b .. "+" .. a]
end

-- Liegt ein Ort im Blickfeld? auge: Ort der Kamera, blick: Richtung mit Länge 1
function M.imBlick(auge, blick, ort)
	local weg = ort - auge
	local lang = weg.Magnitude
	return lang < Z.Bild.Weite and lang > 0.1 and weg:Dot(blick) / lang > math.cos(math.rad(Z.Bild.Winkel))
end

-- Merkt sich, ob ein Bild angesehen wurde. Gibt true zurück, wenn es jetzt heimlich wechseln darf
function M.bildSchritt(z, sichtbar, dt)
	if z.fertig then
		return false
	end
	if sichtbar then
		z.an, z.weg = (z.an or 0) + dt, 0
	elseif (z.an or 0) >= Z.Bild.Hinsehen then
		z.weg = (z.weg or 0) + dt
		if z.weg >= Z.Bild.Wegsehen then
			z.fertig = true
			return true
		end
	else
		z.an = 0
	end
	return false
end

return M
