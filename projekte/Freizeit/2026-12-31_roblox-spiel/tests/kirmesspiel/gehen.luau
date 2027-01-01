-- Niemand bleibt stecken: In Geisterbahn und Spiegelkabinett geht einer in jedem Abschnitt, kommt einer dazu, rührt sich einer
-- gar nicht oder sind auf einmal alle weg. Start: lune run tests/kirmesspiel/gehen [1 bis 3: nur dieser Teil]
local nur = tonumber(require("@lune/process").args[1])
local Welt = require("./welt")
local Spieler = require("./spieler")
local NAMEN = { "Eins", "Zwei", "Drei" }
local function neue(n, saat, akte, tausch)
	local s = Welt.neu({ table.unpack(NAMEN, 1, n) }, { saat = saat, akte = akte, tausch = tausch })
	local bots = {}
	for nr, p in s.leute do
		bots[nr] = Spieler.neu(s, p, { nr = nr, zufall = Welt.zufall(saat + nr), ueberspringt = true })
	end
	return s, bots
end
-- Wann jemand geht: ein Zustand, den man am Handy sieht
local FAELLE = {
	Geisterbahn = {
		{ "am Bild", "BahnKontakt", true },
		{ "im Halt", "BahnHalt", true },
		{ "mit der Laterne", "BahnStrom", true },
		{ "beim Merken", "BahnNr", 2 },
		{ "in Hasans Jagd", "BahnAngriff", 2 },
		{ "nach der letzten Fahrt", "Fertig", true },
	},
	Spiegelkabinett = {
		{ "beim Vergleichen", "Treffer", 0 },
		{ "beim Nachmachen", "Treffer", 1 },
		{ "in den Gängen", "Treffer", 2 },
		{ "am Ende", "Fertig", true },
	},
}
if nur ~= 2 and nur ~= 3 then
	for akt, liste in FAELLE do
		for i, fall in liste do
			for wer = 1, 2 do
				local s, bots = neue(2, 40 + i * 3 + wer, { akt }, function()
					return false, 0.1 -- Eins ist der Getauschte
				end)
				local weg, zuletzt, reise = nil, nil, s.leute[wer].Name
				Spieler.spiele(s, bots, 1500, function(phase)
					if not weg and phase == "Fahrt" and s.a(fall[2]) == fall[3] then
						weg = true
						s.geht(s.leute[wer])
					end
				end)
				for _, g in s.post do
					zuletzt = g.name == "Anklage" and not g.daten.stichwahl and g.daten.liste or zuletzt
				end
				assert(weg and s.a("Fertig"), `{akt}, {wer} geht {fall[1]}: nicht zu schaffen`)
				local da = 0
				for _, v in zuletzt do
					da += (v.id == "s:" .. reise and v.name ~= "") and 1 or 0
				end
				assert(da == 1, "Wer gegangen ist, fehlt auf den Bildern oder steht doppelt da")
			end
		end
	end
	print("Zehn Abschnitte, jeder der beiden geht einmal: Der andere bringt den Akt allein zu Ende.")
end
if nur ~= 1 and nur ~= 3 then
	-- Einer kommt mitten im zweiten und im dritten Akt dazu
	for _, akt in { "Geisterbahn", "Spiegelkabinett" } do
		local s, bots = neue(1, 9, { "Budengasse", akt })
		local dazu
		Spieler.spiele(s, bots, 2000, function(phase)
			if phase == "Fahrt" and s.a("Ort") == akt and s.a("Treffer") == 1 and not dazu then
				dazu = s.kommt("Spaet")
				s.welt.dienste.Players.PlayerAdded.feuere(dazu)
				dazu.CharacterAdded.feuere(dazu.Character)
				bots[2] = Spieler.neu(s, dazu, { nr = 2, zufall = Welt.zufall(5), ueberspringt = true })
			end
		end)
		assert(dazu and s.a("Fertig") and #s.geschafft == 1, akt .. ": mit Nachzügler nicht zu schaffen")
	end
	-- Der andere ist da, rührt sich aber nie: Nach der Zeitgrenze geht es trotzdem weiter bis zum Ende
	local s, bots = neue(2, 15, "alle")
	bots[2].schritt = function() end
	local d = Spieler.spiele(s, bots, 3000)
	assert(#s.geschafft == 1 and not s.a("Gut") and d.alles < 25 * 60, `{d.alles} {s.a("Chips")}`)
	print("Nachzügler im zweiten und dritten Akt und ein Partner, der nur dasteht: Die Show geht weiter.")
end
if nur ~= 1 and nur ~= 2 then
	-- Alle weg mitten im zweiten Akt, dann kommt jemand Neues: Die Show beginnt von vorn, ohne einen Eintrag
	local s, bots = neue(2, 21, "alle")
	local leer
	s.empfang = function(p, name, daten)
		for _, b in bots do
			if b.p == p then
				b.post(name, daten)
			end
		end
	end
	s.laufe(1500, function()
		for _, b in bots do
			b.schritt(0.03)
		end
		if not leer and s.a("Akt") == 2 and s.a("Phase") == "Fahrt" and s.a("Treffer") == 1 then
			leer = true
			s.geht(s.leute[2])
			s.geht(s.leute[1])
		end
		return leer and s.a("Phase") == "Ende"
	end)
	assert(leer and s.a("Phase") == "Ende" and #s.geschafft == 0, "Ein leerer Server spielt weiter")
	s.laufe(2)
	s.kommt("Neu")
	s.laufe(2)
	assert(s.a("Runde") == 2 and s.a("Akt") == 1 and s.a("Ort") == "Budengasse" and s.a("Chips") == 0)
	print("Alle gehen im zweiten Akt: Der Nächste beginnt von vorn.")
end
