-- Der Schichtzettel: Die eine Zeile nach der Runde muss genau zu dem passen, was passiert ist.
local r = require("@lune/roblox")
local cfg = require("../src/shared/Level/Fabrik")
local Sprache = require("../src/shared/Sprache")
local neuesSpiel = require("./spielrunde")
local gesehen = {}

local function zeile(s)
	local text = s.karte:GetAttribute("Schichtzettel")
	assert(text, "Der Schichtzettel fehlt")
	local fr, da = Sprache.franzoesisch(text)
	assert(da and fr ~= text, "Französisch fehlt: " .. text)
	assert(utf8.len(text) <= 60 and utf8.len(fr) <= 60, "Zu lang fürs Handy: " .. text)
	for _, p in s.leute do
		assert(not string.find(text, p.Name, 1, true), "Es steht ein Name auf dem Zettel")
	end
	gesehen[text] = fr
	return text
end
local function pruefe(s, erwartet)
	local text = zeile(s)
	assert(text == erwartet, `Erwartet: {erwartet}\nEs steht da: {text}`)
end
local function verliere(s)
	for i, p in s.leute do
		if not p:GetAttribute("Statue") then
			p:SetAttribute("Leben", 1)
			p.Character.PrimaryPart.CFrame = r.CFrame.new(60 * i, 3, -120)
			s.fange(p, "Welle")
		end
	end
	assert(s.phase() == "Verloren")
end
local function wirf(s, anzahl)
	local p = s.leute[1]
	for _ = 1, anzahl do
		p:SetAttribute("Dose", true)
		s.welt.shared.Steuerung.OnServerEvent.feuere(p, "Werfen", r.Vector3.new(0, 0, 1))
		assert(not p:GetAttribute("Dose"))
	end
end
local function rette(s)
	local a, b = s.leute[1], s.leute[2]
	a.Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, -120)
	b.Character.PrimaryPart.CFrame = r.CFrame.new(50, 3, -120)
	s.fange(a, "Welle")
	b.Character.PrimaryPart.CFrame = r.CFrame.new(4, 3, -120)
	s.laufe(cfg.Rettung + 0.4)
	assert(not a:GetAttribute("Statue"))
end
-- Spielt bis zu einem Abschnitt
local ZIELE = { "nichts", "Fund", "Strom", "Zutat", "Kuehlen", "Schluessel", "Flucht", "Tor", "Sieg" }
local function bis(s, ziel)
	local nr = table.find(ZIELE, ziel) :: number
	if nr >= 2 then
		s.benutze(s.funde("Sicherung")[1])
	end
	if nr >= 3 then
		while s.phase() == "Strom" do
			local fund = s.funde("Sicherung")[1]
			if fund then
				s.benutze(fund)
			end
			s.benutze(s.karte.Sicherungskasten, -3)
			s.laufe(0.1)
		end
	end
	if nr >= 4 then
		s.benutze(s.funde("Milch")[1])
	end
	if nr >= 5 then
		s.benutze(s.funde("Kakao")[1])
		s.benutze(s.funde("Zucker")[1])
		s.benutze(s.karte.Kessel, 0, 17)
	end
	if nr >= 6 then
		s.laufe(cfg.Kuehlzeit + 1)
	end
	if nr >= 7 then
		s.benutze(s.karte.Schluessel)
	end
	if nr >= 8 then
		s.benutze(s.karte.Ausgang, 0, 3, -3)
		s.benutze(s.karte.Kurbel, 0, 3, -2.4)
		s.laufe(cfg.Duo.Kurbel.Zeit[4] + 1)
	end
	if nr >= 9 then
		s.leute[1].Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, 34)
		s.laufe(0.5)
		assert(s.phase() == "Sieg")
	else
		assert(s.phase() ~= "Sieg")
	end
end
-- Ohne besonderes Ereignis: der weiteste Abschnitt, für 1 bis 4 Spieler
for n = 1, 4 do
	local soll = cfg.Gruppe.Sicherungen[n]
	for ziel, text in
		{
			nichts = "Kurze Schicht. Der Kaffee ist noch warm.",
			Fund = `Sicherungen: 1/{soll}. Es knistert schon.`,
			Strom = "Der Strom läuft. Die Stromrechnung auch.",
			Zutat = "Zutaten: 1/3. Das wird noch ein Kuchen.",
			Kuehlen = "Kessel 13 ist voll. Genascht hat natürlich niemand.",
			Schluessel = "Der Schlüssel lag schon bereit. So nah!",
			Flucht = "Den Schlüssel hattet ihr schon. Fast Feierabend!",
			Tor = "Das Tor stand schon offen. Alan mag keinen Durchzug.",
			Sieg = "Feierabend! Alan putzt heute allein.",
		}
	do
		local s = neuesSpiel(n)
		assert(s.karte:GetAttribute("Schichtzettel") == nil, "Während der Runde gibt es noch keinen Zettel")
		bis(s, ziel)
		if ziel ~= "Sieg" then
			verliere(s)
		end
		pruefe(s, text)
	end
end
-- Dosen: erst ab drei, und nur Würfe aus dieser Runde
do
	local s = neuesSpiel(2)
	bis(s, "Fund")
	wirf(s, 2)
	verliere(s)
	pruefe(s, "Sicherungen: 1/4. Es knistert schon.")
	-- Ein Wurf nach dem Ende zählt nirgends mit
	s.leute[1]:SetAttribute("Statue", false)
	wirf(s, 1)
	s.laufe(cfg.Pause + 1)
	assert(s.karte:GetAttribute("Runde") == 2 and s.karte:GetAttribute("Schichtzettel") == nil)
	wirf(s, 3)
	verliere(s)
	pruefe(s, "3 Dosen. Wer räumt das auf?")
	assert(Sprache.franzoesisch("3 Dosen. Wer räumt das auf?") == "3 boîtes. Qui va ranger tout ça ?")
	s.laufe(cfg.Pause + 1)
	verliere(s)
	pruefe(s, "Kurze Schicht. Der Kaffee ist noch warm.")
end
-- Ohne Dose ist es kein Wurf
do
	local s = neuesSpiel(1)
	for _ = 1, 5 do
		s.welt.shared.Steuerung.OnServerEvent.feuere(s.leute[1], "Werfen", r.Vector3.new(0, 0, 1))
	end
	verliere(s)
	pruefe(s, "Kurze Schicht. Der Kaffee ist noch warm.")
end
-- Die gemeinsame Rettung hat Vorrang, bei Sieg und Niederlage
do
	local s = neuesSpiel(2)
	wirf(s, 4)
	rette(s)
	bis(s, "Sieg")
	pruefe(s, "Gemeinsam eine Statue befreit!")
	s.laufe(cfg.Pause + 1)
	wirf(s, 4)
	rette(s)
	rette(s)
	verliere(s)
	pruefe(s, "2 Statuen befreit. Wer wischt die Schokolade weg?")
end
-- Wer von selbst freikommt oder eine Rettung abbricht, war nicht gemeinsam gerettet
do
	local s = neuesSpiel(2)
	local a, b = s.leute[1], s.leute[2]
	a.Character.PrimaryPart.CFrame = r.CFrame.new(0, 3, -120)
	b.Character.PrimaryPart.CFrame = r.CFrame.new(4, 3, -120)
	s.fange(a, "Welle")
	s.laufe(cfg.Rettung - 1)
	b.Character.PrimaryPart.CFrame = r.CFrame.new(90, 3, -120)
	s.laufe(cfg.Selbstfrei)
	assert(not a:GetAttribute("Statue") and a:GetAttribute("Leben") == cfg.Leben - 1)
	verliere(s)
	pruefe(s, "Kurze Schicht. Der Kaffee ist noch warm.")
end
-- Jemand geht nach dem Strom: Der Rest bekommt trotzdem einen passenden Zettel, und es dauert nicht länger
do
	local s = neuesSpiel(2)
	bis(s, "Strom")
	s.gehe(s.leute[2])
	verliere(s)
	pruefe(s, "Der Strom läuft. Die Stromrechnung auch.")
	s.laufe(cfg.Pause + 1)
	assert(s.karte:GetAttribute("Runde") == 2, "Der Zettel verlängert die Pause")
end
local anzahl = 0
for _ in gesehen do
	anzahl += 1
end
print(`Schichtzettel: {anzahl} verschiedene Zeilen passen genau zur Runde, auf Deutsch und Französisch.`)
