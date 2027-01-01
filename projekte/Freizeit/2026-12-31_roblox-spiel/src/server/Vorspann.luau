-- Entscheidet, wer welchen Film sieht und wann die Runde beginnt. Der Film selbst läuft bei den Spielern
-- (src/client/Film), sie melden „FilmBereit“ und „FilmFertig“. Oben die Regeln (ohne Studio testbar), unten die Verbindung zum Spiel.
local M = {}

function M.neu(grenze, nachzuegler, sprachwahl)
	return {
		grenze = grenze,
		nachzuegler = nachzuegler,
		sprachwahl = sprachwahl,
		gesehen = setmetatable({}, { __mode = "k" }), -- wer in dieser Sitzung schon einen Vorspann hatte
		offen = {}, -- wer gerade noch schaut
		seit = {}, -- wann sein Film begonnen hat
		beginn = -math.huge,
		art = "lang",
	}
end

-- Lang, wenn die ganze Gruppe neu ist, sonst kurz
function M.beginne(s, jetzt, spieler)
	s.art = "lang"
	for _, p in spieler do
		if s.gesehen[p] then
			s.art = "kurz"
		end
	end
	s.beginn = jetzt
	table.clear(s.offen)
	table.clear(s.seit)
	for _, p in spieler do
		s.offen[p] = true
		s.seit[p] = jetzt
		s.gesehen[p] = true
	end
	return s.art
end

-- Solange noch niemand eine Sprache gewählt hat, beginnt nichts. Aber nicht ewig.
function M.wartet(s, seit, jetzt, spieler, gewaehlt)
	return #spieler > 0 and #gewaehlt == 0 and jetzt - seit < s.sprachwahl
end

-- Jemand kommt während des Films dazu oder wählt erst jetzt seine Sprache. Ergebnis: Film oder "aus"
function M.dazu(s, jetzt, p)
	if s.art == "lang" and jetzt - s.beginn <= s.nachzuegler then
		s.offen[p] = true
		s.seit[p] = jetzt
		s.gesehen[p] = true
		return s.art
	end
	return "aus"
end

function M.fertig(s, p)
	s.offen[p] = nil
end

-- Lief sein langer Film bis hinter diese Sekunde? Dann hat er die Stellenanzeige gelesen
function M.gelesen(s, p, jetzt, sekunde)
	return s.art == "lang" and s.offen[p] == true and jetzt - s.seit[p] >= sekunde
end

function M.vorbei(s, jetzt)
	return next(s.offen) == nil or jetzt - s.beginn >= s.grenze
end

------------------------------------------------------------------ Verbindung zum Spiel
local stand, startTor
local laeuft = false
local function halte(p, fest)
	local c = p.Character
	if c and c.PrimaryPart then
		c.PrimaryPart.Anchored = fest
	end
end

local function gewaehlt(liste)
	local aus = {}
	for _, p in liste do
		if p:GetAttribute("Sprache") then
			table.insert(aus, p)
		end
	end
	return aus
end

-- Allein ahmt Alan später einen Satz aus der Anzeige nach (Ereignisse.luau). Dafür muss man sie gesehen haben
local anzeigeEnde
local function merke(p)
	if M.gelesen(stand, p, os.clock(), anzeigeEnde) then
		p:SetAttribute("AnzeigeGelesen", true)
	end
end

-- Zeigt allen den Vorspann und kehrt zurück, sobald die Runde beginnen darf. Kehrt immer zurück.
-- vorbereiten(p) stellt einen Spieler an seinen Startpunkt.
function M.zeigen(remote, vorbereiten)
	local players = game:GetService("Players")
	if not stand then
		local shared = game:GetService("ReplicatedStorage").Shared
		local drehbuch = require(shared.Drehbuch)
		local HandyStart = require(shared.HandyStart)
		startTor = HandyStart.neu(function()
			return gewaehlt(players:GetPlayers())
		end, os.clock, task.wait)
		stand = M.neu(drehbuch.GRENZE, drehbuch.NACHZUEGLER, drehbuch.SPRACHWAHL)
		for _, e in drehbuch.Filme.lang.einstellungen do
			-- Zwei Sekunden Reserve, weil der Film beim Spieler etwas später beginnt
			anzeigeEnde = e.name == "Anzeige" and e.bis + 2 or anzeigeEnde
		end
		remote.OnServerEvent:Connect(function(p, befehl)
			if befehl == "FilmBereit" then
				local c = p.Character
				if startTor and p.Parent == players and c and c.PrimaryPart and startTor.melden(p) then
					p:SetAttribute("FilmBereit", true)
				end
			elseif befehl == "FilmFertig" then
				merke(p)
				M.fertig(stand, p)
			end
		end)
		-- Wer mitten in einer Runde kommt, ist sofort im Spiel
		players.PlayerAdded:Connect(function(p)
			if not laeuft then
				p:SetAttribute("Film", "aus")
			end
		end)
		-- Schönere 3D-Teile für die Kulisse, sobald es die Ausstattung aus dem Karten-Zweig gibt
		local ausstattung = script.Parent:FindFirstChild("Ausstattung")
		local kulisse = game:GetService("ReplicatedStorage"):FindFirstChild("Kulisse")
		if ausstattung and kulisse then
			task.spawn(function()
				(require(ausstattung) :: any).laden(kulisse)
			end)
		end
	end
	laeuft = true
	local dabei = {}
	local ok, fehler = pcall(function()
		local seit = os.clock()
		while M.wartet(stand, seit, os.clock(), players:GetPlayers(), gewaehlt(players:GetPlayers())) do
			task.wait(0.1)
		end
		-- Die Sprache kommt meist schon aus der Lobby. Sie beweist noch nicht,
		-- dass Kamera und Film-Oberfläche tatsächlich bereit sind. Nur der erste
		-- Vorspann bekommt dieselbe begrenzte Startbarriere wie die anderen Nächte.
		if startTor then
			if #gewaehlt(players:GetPlayers()) > 0 then
				startTor.warte()
			end
			startTor = nil
		end
		local spieler = gewaehlt(players:GetPlayers())
		local art = M.beginne(stand, os.clock(), spieler)
		for _, p in spieler do
			dabei[p] = true
			p:SetAttribute("Film", art)
			vorbereiten(p)
		end
		while not M.vorbei(stand, os.clock()) do
			for _, p in players:GetPlayers() do
				if dabei[p] == nil and p:GetAttribute("Sprache") then
					local film = M.dazu(stand, os.clock(), p)
					dabei[p] = film ~= "aus"
					p:SetAttribute("Film", film)
					if dabei[p] then
						vorbereiten(p)
					end
				end
				if dabei[p] then
					halte(p, true) -- auch nach einem Neustart der Figur
				end
			end
			for p in stand.offen do
				if p.Parent ~= players then
					M.fertig(stand, p)
				end
			end
			task.wait(0.1)
		end
	end)
	if not ok then
		warn("Vorspann übersprungen: " .. tostring(fehler))
	end
	laeuft = false
	for _, p in players:GetPlayers() do
		if dabei[p] then
			halte(p, false)
		end
		p:SetAttribute("Film", "aus")
	end
end

return M
